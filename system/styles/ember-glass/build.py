"""Motion Styles · стиль Ember Glass · сборка: vraw.json + template.tpl -> index.html + assets/sfx_mix.wav + assets/music_bed.wav
Тёплый почти чёрный фон, нити и клетки сзади, звёздочка Claude, стеклянные плашки, карусель, подпись словами сверху.
Запуск из папки ролика:  python build.py      (нужны numpy, ffmpeg — для музыки)
Меняешь только блок НАСТРОЙКИ. Пример внутри — ролик 24 «Целая система, главное — стили».

Каждое слово в настройках ищется в озвучке (vraw.json) ПО ПОРЯДКУ: сначала HOOK, потом пункты и их плашки,
потом GATHER, CAROUSEL, FINALE. Хватит начала слова («монтир»). None — части нет.
Иконки: "captions" -> assets/icons/captions.svg (Lucide), "emoji:artist_palette" -> assets/emoji/artist_palette.png,
"logo" -> звёздочка Claude.
"""
import json, re, sys, wave, math, os, subprocess
import numpy as np

# ===================== НАСТРОЙКИ =====================
TITLE = "Целая система, главное — стили"
TAIL = 2.8                              # секунд после последнего слова
KEYWORDS = ["систему", "стили", "система"]   # слова подписи, которые горят угольком

# 1. Хук: на слове star звёздочка вспыхивает и от неё расходятся нити, на слове move она уходит влево и тянет нити к пунктам
HOOK = dict(star="систему", move="внутри")

# 2. Пункты (3–5): карточка на нити выходит ровно на своём слове.
#    chips — плашки под заголовком, каждая на своё слово: (слово, текст, вид, иконка)
#    вид: "" стекло · "acc" оранжевая · "card" карточка · "pill" таблетка (можно "pill acc"); иконка "" или как выше
#    eq=True — вместо плашек прыгающий эквалайзер (для звука)
ITEMS = [
    dict(word="субтитры", icon="captions", title="Субтитры", small="слово за словом",
         chips=[("такт", "в такт речи", "acc", "")]),
    dict(word="шрифты", icon="type", title="Шрифты", small="Onest · JetBrains",
         chips=[("3d", "3D-иконки", "", "emoji:artist_palette"), ("логотипы", "логотипы", "", "logo")]),
    dict(word="звуковые", icon="audio-lines", title="Звуковые эффекты", small="sfx", eq=True),
    dict(word="плашки", icon="layers", title="Плашки", small="под голос",
         chips=[("стекло", "стекло", "", ""), ("карточки", "карточки", "card", ""), ("таблетки", "таблетки", "pill acc", "")]),
    dict(word="скиллы", icon="wand-sparkles", title="Скиллы", small="для Claude Code",
         chips=[("ставит", "ставит программы", "", ""), ("сценарий", "пишет сценарий", "", ""), ("монтирует", "монтирует", "acc", "")]),
]

# 3. Сборка: после конца слова after звёздочка обегает рамку, пункты стягиваются в стеклянную плашку.
#    rows=None — строки плашки = пункты. beam — слово, на котором по стеклу пробегает луч (или None)
GATHER = dict(after="монтирует", title="система", small="Motion Styles", chrome="knot", rows=None, beam="важное")

# 4. Карусель (или None): на слове word плашка становится передней карточкой, вокруг встаёт карусель,
#    на каждое слово items вперёд выезжает ролик (clip из assets/clips/, постер из assets/posters/) с подписью.
#    pick — слово, на котором подсвечивается последний; full — последний ролик раскрывается на весь экран
CAROUSEL = dict(word="стили", pick="один", full="весь", items=[
    ("dark", "Dark Glass", "dg"), ("soft", "Soft Paper", "sp"), ("red", "Red Grid", "rg"),
    ("weave", "Weave", "wv"), ("live", "Live Code", "lc")])

# 5. Финал: на shrink всё уходит в клетки, клетки заполняются картинками (assets/thumbs/), на add загораются 3 новые клетки «+»,
#    на pill — стеклянная таблетка с текстом. cta — окно комментария (или None): на word появляется, на type печатается text, на send — отправка
FINALE = dict(shrink="новые", add="добавляю", pill="систему", pill_text="Motion Styles",
              cta=dict(word="напиши", type="система", text="СИСТЕМА", send="ссылку", hint="напиши в комментариях…"))

MUSIC = "house-vibez"                   # фоновая музыка assets/mx/<имя>.mp3 (Mixkit) или None
MUSIC_LEVEL = .2
# =====================================================

RAW = json.load(open("vraw.json", encoding="utf-8"))["words"]
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
pos = 0
NEVER = 1e6


def find(word, end=False):
    """следующее после предыдущего слово озвучки, которое начинается с word"""
    global pos
    if not word:
        return NEVER
    for i in range(pos, len(RAW)):
        if norm(RAW[i]["text"]).startswith(norm(word)):
            pos = i + 1
            return round(RAW[i]["end" if end else "start"], 3)
    sys.exit(f"Слово не найдено: «{word}» (после слова №{pos}). Проверь настройки и vraw.json")


def ico(name, cls=""):
    if not name:
        return ""
    if name == "logo":
        return '<i class="lg"></i>'
    if name.startswith("emoji:"):
        return f'<img{cls} src="assets/emoji/{name[6:]}.png">'
    return f'<img{cls} src="assets/icons/{name}.svg">'


# ---------- время ключевых моментов ----------
C = {"sys": find(HOOK["star"]), "vn": find(HOOK["move"])}
NODES = []
for k, it in enumerate(ITEMS):
    C[f"i{k}"] = find(it["word"])
    chips = ""
    for j, (w, txt, kind, ic) in enumerate(it.get("chips", [])):
        C[f"i{k}c{j}"] = find(w)
        chips += f'<div class="chip {kind}" data-w="i{k}c{j}">{ico(ic)}{txt}</div>'
    body = f'<div class="eq" data-w="i{k}"></div>' if it.get("eq") else f'<div class="chips">{chips}</div>'
    NODES.append(f'<div class="nd" data-w="i{k}"><i class="dot"></i><div class="bx"><div class="ic">{ico(it["icon"])}</div><div>'
                 f'<div class="tt"><b>{it["title"]}</b><small>{it["small"]}</small></div>{body}</div></div></div>')
pos = max(0, pos - 1)                   # слово after может быть последней плашкой последнего пункта
C["G0"] = find(GATHER["after"], end=True) + .1
C["beam"] = find(GATHER.get("beam"))
rows = GATHER.get("rows") or [(it["icon"], it["title"].lower()) for it in ITEMS]
ROWS = "".join(f"<li>{ico(i)}{t}<span></span></li>" for i, t in rows)
CHROME = f'assets/chrome/{GATHER["chrome"]}.png'

CAR = CAROUSEL
VID = []
if CAR:
    C["M"] = find(CAR["word"])
    for i, (w, lab, f) in enumerate(CAR["items"]):
        C[f"n{i}"] = find(w)
    C["pick"] = find(CAR.get("pick"))
    C["full"] = find(CAR.get("full"))
else:
    C["M"] = C["pick"] = C["full"] = NEVER
C["shrink"] = find(FINALE.get("shrink"))
C["add"] = find(FINALE.get("add"))
C["pill"] = find(FINALE.get("pill"))
CTA = FINALE.get("cta")
if CTA:
    C["cta"], C["type"], C["send"] = find(CTA["word"]), find(CTA["type"]), find(CTA["send"])
else:
    C["cta"] = C["type"] = C["send"] = NEVER
VEND = RAW[-1]["end"]
END = round(VEND + TAIL, 2)
C["END"] = END

# ---------- ролики карусели: каждый выезжает на своё название ----------
if CAR:
    n = len(CAR["items"])
    for i, (w, lab, f) in enumerate(CAR["items"]):
        a = round(C[f"n{i}"] - .5, 3)
        b = C[f"n{i + 1}"] if i < n - 1 else min(C["shrink"], END) + .9
        b = min(b, END)
        if os.path.exists(f"assets/clips/{f}.mp4"):
            VID.append(f'<div class="hero" id="h{i}"><video src="assets/clips/{f}.mp4" muted playsinline '
                       f'data-start="{a:.3f}" data-duration="{b - a:.3f}" data-track-index="{20 + i}"></video></div>')
        else:
            VID.append(f'<div class="hero" id="h{i}"><img src="assets/posters/{f}.jpg"></div>')

# ---------- подпись: слова группами, ключевые — уголёк ----------
KEYW = re.compile("^(" + "|".join(re.escape(norm(k)) for k in KEYWORDS) + ")$")
groups, cur = [], []
for w in RAW:
    cur.append(w)
    if w["text"][-1:] in ".?!" or (w["text"].endswith(",") and len(cur) >= 4):
        groups.append(cur); cur = []
if cur:
    groups.append(cur)
HL = []
for g in groups:
    sp = []
    for wi, w in enumerate(g):
        u = '<i class="u%s"></i>' % (' last' if wi == len(g) - 1 else '')
        dt = f'data-t="{w["start"]:.3f}" data-e="{max(w["end"], w["start"] + .25):.3f}"'
        txt = w["text"].replace("-", "&#8209;")
        if KEYWORDS and KEYW.match(norm(txt)):
            m = re.match(r"^(«?)(.*?)([».,?!—: ]*)$", txt)
            sp.append(f'<span class="w" {dt}>{m.group(1)}<span class="k">{m.group(2)}</span>{m.group(3)}{u}</span>')
        else:
            sp.append(f'<span class="w" {dt}>{txt}{u}</span>')
    HL.append(f'<div class="hl" data-a="{max(0, g[0]["start"] - .12):.3f}">{" ".join(sp)}</div>')

THUMBS = sorted(f[:-4] for f in os.listdir("assets/thumbs") if f.endswith(".jpg")) if os.path.isdir("assets/thumbs") else []
CFG = dict(n=len(ITEMS), rows=len(rows), chrome=CHROME, title=GATHER["title"], thumbs=THUMBS,
           car=[[lab, f] for w, lab, f in CAR["items"]] if CAR else [], adds=3 if FINALE.get("add") else 0)

# ---------- звук: мягкие звуки assets/sfx_soft ----------
SR = 48000
N = int((END + .5) * SR)
mix = np.zeros((N, 2), np.float32)


def load(path):
    with wave.open(path) as w:
        ch, sr = w.getnchannels(), w.getframerate()
        a = np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(np.float32) / 32768
    a = a.reshape(-1, ch)
    if sr != SR:
        a = np.stack([np.interp(np.arange(int(len(a) * SR / sr)) * sr / SR, np.arange(len(a)), a[:, c]) for c in range(ch)], 1).astype(np.float32)
    return a


S = {}


def fx(name, t, gain, pan=0.0):
    if t >= NEVER / 2:
        return
    if name not in S:
        S[name] = load(f"assets/sfx_real/{name[5:]}.wav" if name.startswith("real/") else f"assets/sfx_soft/{name}.wav").mean(1)  # "real/имя" — живые звуки
    s = S[name]
    i = int(max(0, t) * SR)
    if i >= N:
        return
    s = s[:N - i] * gain
    l, r = math.cos((pan + 1) * math.pi / 4) * 1.414, math.sin((pan + 1) * math.pi / 4) * 1.414
    mix[i:i + len(s), 0] += s * l
    mix[i:i + len(s), 1] += s * r


fx("shimmer", .15, .5); fx("rise_ui", .1, .35)
fx("whoosh", C["sys"] - .1, .4)
fx("swipe", C["vn"] - .05, .35)
for k, it in enumerate(ITEMS):
    fx("pop", C[f"i{k}"] - .03, .55, -.3 if k % 2 == 0 else .3)
    if it.get("eq"):
        fx("shimmer", C[f"i{k}"] + .2, .3)
    for j in range(len(it.get("chips", []))):
        t = C[f"i{k}c{j}"]
        if k == len(ITEMS) - 1:
            fx("tick", t, .6); fx("blip", t + .02, .25)
        else:
            fx(["blip", "blip2", "pop2"][k % 3], t, .38)
G0 = C["G0"]
fx("swipe", G0, .45); fx("riser", G0 - .2, .22)
fx("confirm", G0 + 1.05, .45); fx("shimmer", G0 + 1.1, .4)
fx("shimmer", C["beam"] + .1, .3)
if CAR:
    fx("whoosh", C["M"] - .05, .45); fx("boom", C["M"] + .55, .35)
    for i in range(len(CAR["items"])):
        fx("swipe", C[f"n{i}"] - .38, .3); fx("pop2", C[f"n{i}"] - .02, .45)
    fx("select", C["pick"], .55)
    fx("whoosh", C["full"] - .05, .5); fx("drop808", C["full"] + .55, .3)
fx("swipe", C["shrink"], .4)
for j in range(CFG["adds"]):
    fx("blip2", C["add"] + j * .13, .35)
fx("confirm2", C["pill"], .5); fx("shimmer", C["pill"] + .05, .45)
if CTA:
    fx("pop", C["cta"], .4)
    for j in range(len(CTA["text"])):
        fx("tick", C["type"] + .05 + j * .075, .5)
    fx("confirm", C["send"], .5)

mix *= min(1.0, .8 / (np.abs(mix).max() or 1))


def wav_out(path, a):
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR)
        wf.writeframes((np.clip(a, -1, 1) * 32767).astype("<i2").tobytes())


wav_out("assets/sfx_mix.wav", mix)

# ---------- музыка: тихо и с приседанием под голос ----------
if MUSIC:
    src = f"assets/mx/{MUSIC}.wav"
    if not os.path.exists(src):
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"assets/mx/{MUSIC}.mp3", "-ar", str(SR), "-ac", "2", src], check=True)
    mus = load(src)
    mus = mus[:N] if len(mus) >= N else np.pad(mus, ((0, N - len(mus)), (0, 0)))
    vo = load("assets/voice.wav").mean(1)
    vo = np.pad(vo, (0, max(0, N - len(vo))))[:N]
    act = np.clip(np.sqrt(np.convolve(vo ** 2, np.ones(1920) / 1920, "same")) / .03, 0, 1)
    sm, acc = np.zeros(N), 0.0
    for i in range(0, N, 480):       # быстро приседает, медленно отпускает
        acc += (act[i] - acc) * (.35 if act[i] > acc else .04); sm[i:i + 480] = acc
    t = np.arange(N) / SR
    gain = MUSIC_LEVEL * (1 - .45 * sm) * np.clip(t, 0, 1) * np.clip((END - t) / 2.5, 0, 1)
    wav_out("assets/music_bed.wav", mus * gain[:, None])
else:
    wav_out("assets/music_bed.wav", np.zeros((SR, 2), np.float32))

CTA_HTML = ""
if CTA:
    letters = "".join(f"<span>{ch}</span>" for ch in CTA["text"])
    CTA_HTML = (f'<div class="gl" id="cta" style="left:170px;top:1110px;width:740px;height:130px;border-radius:40px;opacity:0">'
                f'<img class="em" src="assets/emoji/speech_balloon.png"><div class="in"><em id="ph">{CTA["hint"]}</em>{letters}<u id="caret"></u></div>'
                f'<div class="go" id="go"><span></span></div></div>')

html = open("template.tpl", encoding="utf-8").read()
for k, v in {"__TITLE__": TITLE, "__END__": f"{END}", "__HL__": "\n".join(HL), "__VID__": "\n  ".join(VID),
             "__NODES__": "\n  ".join(NODES), "__ROWS__": ROWS, "__CHROME__": CHROME, "__GT__": GATHER["title"],
             "__GS__": GATHER["small"], "__PILL__": FINALE.get("pill_text", ""), "__CTA__": CTA_HTML,
             "__CUES__": json.dumps(C), "__CFG__": json.dumps(CFG, ensure_ascii=False), "__VDUR__": f"{VEND + .4:.2f}"}.items():
    html = html.replace(k, v)
open("index.html", "w", encoding="utf-8").write(html)
print("END", END, "групп подписи:", len(groups))
print({k: v for k, v in C.items() if v < NEVER / 2})
