"""Motion Styles · стиль Halo · сборка: vraw.json (слова озвучки) + template.tpl -> index.html
+ assets/sfx_mix.wav (звуки) + assets/music_bed.wav (музыка, подогнанная под сетку бита).
Монтаж под бит ~90 BPM: строб-интро, мелкий текст «бежевое -> коричневое», ручка-пометки, влёт,
тепловая фигура с нимбом, кольцо фото, перебор кадров на полудолю, карточка с волной, полёт обложек,
тепловая рука и удар с печатью, буквы названия на каждый удар, петли и финал с овалом ручкой.
Меняешь только блок НАСТРОЙКИ. Запуск из папки ролика:
    python build.py          — по настоящей озвучке (vraw.json + assets/voice.wav)
    python build.py --demo   — без озвучки: слова и времена из DEMO (ритм ролика 31), для превью стиля
Нужны numpy и ffmpeg.
"""
import json, math, os, re, subprocess, sys, wave
import numpy as np

# ===================== НАСТРОЙКИ =====================
# Ключи сцен: имя -> начало слова (ищутся в озвучке по порядку, хватит начала слова).
KEYS = [("pen", "моушн"),        # слово, вокруг которого ручка рисует овал (сцена 1)
        ("s2", "и"),             # начало второй фразы: оранжевый удар и влёт
        ("title", "halo"),       # название стиля: тепловая фигура и нимб
        ("list", "стили"),       # начало перечисления: перебор кадров на полудолю
        ("s6", "каждый"),        # карточка с оранжевой волной
        ("s8", "ты"),            # полёт обложек, потом тепловая рука
        ("drop", "анимирует"),   # САМЫЙ СИЛЬНЫЙ УДАР: ладонь, печать по букве (на него встаёт сетка бита)
        ("s9", "плагин"),        # буквы названия на каждый удар
        ("s10", "подпишись")]    # петли, буквы слетаются в слово, финал
LIST = ["стили", "шрифты", "3D-иконки", "логотипы", "звуковые эффекты"]   # что подписывать на переборе (None — каждое слово)
TITLE = "Halo."                  # название на тепловой сцене; буквы для сцен 9-10 берутся из него
WORDMARK = "Motion Styles"       # крупное слово финала (обводится овалом ручкой)
LINK = ["ссылка", "в", "шапке", "профиля", "·", "@TG", "Telegram"]   # строка под ним; @TG — логотип Telegram
BIG_HAND = "система"             # огромное размытое рукописное слово сверху в сцене 1
EMOJI = ["clapper_board", "movie_camera", "artist_palette", "musical_notes", "sparkles"]   # 5 предметов влёта (assets/emoji)
CARD = "assets/covers/c0.jpg"    # картинка в карточке с волной (сцена «каждый новый…»)
FIX = {}                         # замены слов на экране, напр. {"клод": "Claude"}
BPM = 89.7                       # темп сетки; музыка растягивается под неё
MUSIC = "assets/mx/tonight-89.mp3"   # Mixkit «Tonight» (Michael Ramir C.), уже ~89,7 BPM
MUSIC_BEAT0, MUSIC_TP = 1.0477, 0.6695   # первый удар трека и период удара трека, с
MUSIC_LEVEL = .48                # громкость музыки в паузах (под голосом ~в 2 раза тише)
TAIL = .55
DEMO = ("Я собрал систему для моушн -монтажа всего в одном плагине. И в нём новый стиль – Halo. "
        "В плагине уже есть готовые стили, шрифты, 3D -иконки, логотипы и звуковые эффекты. "
        "Каждый новый стиль я добавляю туда. Ты пишешь текст, выбираешь стиль, а Клод сам анимирует ролик. "
        "Плагин. По ссылке в шапке профиля и в телеграм -канале. Подпишись, чтобы не пропустить новые стили.")
DEMO_T = [0, .30, .66, 1.14, 1.34, 1.74, 2.34, 2.72, 2.94, 3.16, 4.04, 4.24, 4.32, 4.70, 5.02, 5.52, 5.86, 6.60, 6.74, 7.12,
          7.50, 7.78, 8.34, 8.84, 9.54, 9.84, 10.48, 11.12, 11.34, 11.92, 12.92, 13.16, 13.36, 13.68, 13.92, 14.40, 15.00,
          15.18, 15.56, 16.20, 16.68, 17.28, 17.44, 17.72, 18.06, 18.72, 19.46, 20.16, 20.36, 20.64, 20.72, 21.06, 21.50,
          21.72, 21.82, 22.18, 22.96, 23.70, 23.82, 24.02, 24.48, 24.84, 25.20]   # ритм одобренного ролика 31
# =====================================================

DEMO_MODE = "--demo" in sys.argv or not os.path.exists("vraw.json")
if DEMO_MODE:
    ws = DEMO.split()
    RAW = [{"text": w, "start": DEMO_T[i], "end": DEMO_T[i + 1]} for i, w in enumerate(ws)]
else:
    RAW = json.load(open("vraw.json", encoding="utf-8"))["words"]

toks = []
for w in RAW:
    x = w["text"].strip()
    if not x:
        continue
    if toks and x.startswith("-"):           # «моушн» + «-монтажа» -> одно слово
        toks[-1]["text"] += x; toks[-1]["end"] = w["end"]; continue
    if not re.search(r"\w", x):              # тире и знаки отдельно не показываем
        continue
    toks.append(dict(text=FIX.get(x.lower().strip(".,!?"), x), start=round(w["start"], 3), end=round(w["end"], 3)))
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
K, pos = {}, 0
for name, pre in KEYS:
    for j in range(pos, len(toks)):
        if norm(toks[j]["text"]).startswith(norm(pre)):
            K[name] = j; pos = j + 1; break
    else:
        sys.exit(f"Не нашёл слово «{pre}» (ключ {name}) в озвучке после слова №{pos}. Поправь KEYS.")
C = {n: toks[j]["start"] for n, j in K.items()}
VEND = toks[-1]["end"]
END = round(VEND + TAIL, 2)
wt = lambda a, b: [[t["text"], t["start"]] for t in toks[a:b]]

# ---------- сетка бита: самый сильный удар (drop) ровно на ударе ----------
P = 60 / BPM
B0 = C["drop"] % P
BEAT = lambda k: B0 + k * P
kb = lambda t: math.floor((t - B0) / P + 1e-6)         # номер удара <= t
last_beat = lambda t: BEAT(kb(t))
first_beat = lambda t: BEAT(kb(t - 1e-6) + 1)
FR = lambda n: n / 60
T = {}
T["s1"] = .42                              # строб первых слов длится 0,42 с
T["hit1"] = last_beat(C["s2"] - .6)
T["s2"] = T["hit1"] + FR(3)
T["fly"] = last_beat(C["title"] - .4)
T["title"] = C["title"]
T["s3"] = T["fly"] + FR(9)
T["s4"] = C["title"] + .51
T["TA"] = first_beat(T["s4"] + .2)
hb = lambda t: B0 + (math.floor((t - B0) / (P / 2)) + 1) * P / 2       # первая полудоля > t
T["s6"] = last_beat(C["s6"] - .1)
T["END5"] = T["s6"] - P / 2
HT = []
t = hb(C["list"] - .05 - 1e-6) if C["list"] - .05 > B0 else C["list"]
while t < T["END5"] - .05:
    HT.append(round(t, 3)); t += P / 2
T["list"] = HT[0]
T["tuda"] = toks[K["s8"] - 1]["start"]                  # последнее слово перед s8
T["TB0"] = T["tuda"] + .15
T["drop"] = C["drop"]
T["TB1"] = min(T["TB0"] + 1.5, T["drop"] - 1.2)
T["s9"] = T["drop"] + .84
T["s10"] = max(BEAT(kb(T["drop"]) + 4), last_beat(C["s10"] - .6))
s9b = [T["s9"] + .05] + [BEAT(k) for k in range(kb(T["drop"]) + 2, kb(T["s10"]))]
T["s9b"] = [round(x, 3) for x in s9b]
T["TW"] = T["s10"] + P / 2
T["s11"] = T["s10"] + 2 * P
T["END"] = END
T["P"] = P
# рука: ладонь раскрывается в клипе на 3,01 с
HAND_OPEN = 3.01
hand_ms = max(0.0, HAND_OPEN - (T["drop"] - T["TB1"]))
T["hand0"] = T["drop"] - (HAND_OPEN - hand_ms)
T = {k: (round(v, 3) if isinstance(v, float) else v) for k, v in T.items()}

# ---------- группы слов по сценам ----------
def lines(items, maxc):
    out, cur, n = [], [], 0
    for it in items:
        L = len(it[0]) + (1 if cur else 0)
        if cur and n + L > maxc:
            out.append(cur); cur, n = [], 0; L = len(it[0])
        cur.append(it); n += L
    if cur: out.append(cur)
    return out
s1w = [[x, max(t, T["s1"])] for x, t in wt(0, K["s2"])]
listw = wt(K["list"], K["s6"])
if LIST:
    items, p = [], 0
    for it in LIST:
        first = norm(it.split()[0])
        for j in range(p, len(listw)):
            if norm(listw[j][0]).startswith(first[:5]):
                items.append([it, listw[j][1]]); p = j + 1; break
else:
    items = [w for w in listw if len(norm(w[0])) > 2]
s8w = wt(K["s8"], K["s9"])
pre = [w for w in s8w if w[1] < C["drop"]]
G = {"s1": lines(s1w, 21),
     "s2": wt(K["s2"], K["title"]),
     "list": items,
     "s6": wt(K["s6"], K["s8"]),
     "ringB": [w for w in pre if w[1] < T["TB1"]][:4],
     "s8": lines(pre, 20),
     "type": [w for w in s8w if w[1] >= C["drop"]],
     "s9": lines(wt(K["s9"], K["s10"]), 34),
     "s10": lines([[x, max(t, T["s11"])] for x, t in wt(K["s10"], len(toks))], 24),
     "sub": wt(K["s10"], K["s10"] + 1),
     "pen": K["pen"]}

# ---------- медиа: фото assets/ph/*.jpg, ролики assets/cl/*.mp4 ----------
num = lambda f: int(re.sub(r"\D", "", f) or 0)
PH = sorted([f for f in os.listdir("assets/ph") if f.lower().endswith((".jpg", ".png"))], key=num)
CL = sorted([f for f in os.listdir("assets/cl") if f.lower().endswith(".mp4")], key=num) if os.path.isdir("assets/cl") else []
CV = sorted([f for f in os.listdir("assets/covers") if f.lower().endswith((".jpg", ".png"))], key=num)
if not PH: sys.exit("Нет фото в assets/ph/ — положи туда свои кадры (jpg).")
cards = "".join(f'<div class="cc" id="cc{i}"><img src="assets/ph/{PH[i % len(PH)]}"><div class="ov"></div></div>' for i in range(12))
cards += "".join(f'<div class="cc cb" id="cb{i}"><img src="assets/covers/{f}"></div>' for i, f in enumerate(CV))
HERO = []
for i in range(len(HT)):                  # по очереди: ролик, фото, ролик, фото…
    if CL and i % 2 == 0: HERO.append(("k", CL[(i // 2) % len(CL)]))
    else: HERO.append(("p", PH[(i if not CL else i // 2) % len(PH)]))
heroes = ""
for i, (k, f) in enumerate(HERO):
    if k == "k":
        heroes += (f'<div class="hero" id="hr{i}"><video id="hv{i}" src="assets/cl/{f}" muted playsinline data-start="{max(0, HT[i] - .05):.3f}" '
                   f'data-duration="0.75" data-media-start="0" data-track-index="{20 + i}"></video></div>')
    else:
        heroes += f'<div class="hero" id="hr{i}"><img src="assets/ph/{f}"></div>'
TPH = [PH[(5 + i) % len(PH)] for i in range(6)]     # фото в карточке сцены 9

# ---------- звуки ----------
EV = []
def e(name, t, g, pr): EV.append((name, round(t, 3), g, pr))
tick_on = lambda ws, g=.42: [e("tick", t, g, 1) for _, t in ws]
e("click2", 0, .45, 3); e("click2", .25, .45, 3)
tick_on([w for l in G["s1"] for w in l][1:], .45)
pen_t = C["pen"]
for t in [pen_t - .34, pen_t + .11, pen_t + .44, toks[K["s2"] - 1]["start"]]: e("click2", t, .3, 2)
e("whoosh", T["hit1"] - .12, .6, 5); e("thud", T["hit1"], .5, 5)
for k in range(4): e("pop", T["hit1"] + .2 + k * .24, .35, 2)
tick_on(G["s2"], .45)
e("riser", T["fly"] - .75, .28, 2); e("swipe", T["fly"] - .35, .35, 2)
e("whoosh", T["fly"] - .1, .55, 5); e("boom", T["fly"] + .15, .55, 5)
e("pop2", C["title"], .45, 3); e("shimmer", C["title"] + .12, .45, 3)
e("whoosh", T["s4"] - .03, .45, 4)
for k in range(3): e("blip", T["s4"] + .03 + k * .07, .3, 1)
e("pop", T["TA"], .5, 4)
tick_on(wt(K["title"] + 1, K["list"]), .4)
e("whoosh", HT[0] - .1, .5, 5)
for t in HT[1:]: e("click", t - .01, .5, 4)
e("drop808", T["END5"], .5, 5)
e("pop", T["s6"], .45, 3); e("boom", T["s6"] + .02, .35, 3)
tick_on(G["s6"], .42)
e("whoosh", T["tuda"], .45, 4)
for k in range(4): e("pop" if k % 2 == 0 else "pop2", T["TB0"] + .166 + k * P / 2, .4, 4)
e("whoosh", T["TB1"], .4, 3)
tick_on(pre, .42)
e("riser", T["drop"] - 1.06, .2, 2)
e("boom", T["drop"], .6, 6); e("shimmer", T["drop"] + .03, .5, 5); e("whoosh", T["drop"] + .72, .45, 4)
for k in range(len(G["type"][0][0]) if G["type"] else 0): e("type", T["drop"] + .06 + k * FR(4), .28, 0)
for t in T["s9b"][1:6]: e("pop2", t, .4, 3)
e("thud", T["s9"] + .05, .4, 4)
tick_on([w for l in G["s9"] for w in l], .4)
e("whoosh", T["s10"] - .05, .5, 5); e("pop", T["s10"], .45, 4)
tick_on(wt(K["s10"], len(toks)), .4)
e("swipe", T["s11"], .4, 3); e("confirm", toks[-1]["start"] + .21, .35, 3); e("shimmer", toks[-1]["start"] + .26, .4, 2)

SR = 48000
N = int((END + .5) * SR)
def load(path):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True)
    return np.frombuffer(r.stdout, np.float32).reshape(-1, 2)
MIN_GAP = .22
kept = []
for name, t, g, pr in sorted(EV, key=lambda x: (-x[3], x[1])):
    gap = .1 if name == "type" else MIN_GAP
    if all(abs(t - k[1]) >= (.06 if (name == "type" and k[0] == "type") else gap) for k in kept):
        kept.append((name, t, g, pr))
kept.sort(key=lambda x: x[1])
cache, mix = {}, np.zeros((N, 2), np.float32)
for name, t, g, pr in kept:
    if name not in cache: cache[name] = load(f"assets/sfx_soft/{name}.wav").mean(1)
    s = cache[name]; i = int(t * SR)
    if i >= N or i < 0: continue
    s = s[:N - i] * g
    pan = math.sin(t * 2.3) * .25
    l, r = math.cos((pan + 1) * math.pi / 4) * 1.414, math.sin((pan + 1) * math.pi / 4) * 1.414
    mix[i:i + len(s), 0] += s * l; mix[i:i + len(s), 1] += s * r
mix *= min(1.0, .85 / (np.abs(mix).max() or 1))
def wav_out(path, a):
    with wave.open(path, "wb") as wf:
        wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR)
        wf.writeframes((np.clip(a, -1, 1) * 32767).astype("<i2").tobytes())
wav_out("assets/sfx_mix.wav", mix)

# ---------- музыка: удары трека -> сетка бита, приседает под голос, провал перед drop ----------
mus = load(MUSIC)
ratio = MUSIC_TP / P
K0 = math.ceil(max(0.0, B0 * ratio - MUSIC_BEAT0) / MUSIC_TP)
idx = (MUSIC_BEAT0 + K0 * MUSIC_TP + (np.arange(N) / SR - B0) * ratio) * SR
idx0 = np.clip(idx, 0, len(mus) - 2).astype(int); fr = (idx - idx0)[:, None]
mus = mus[idx0] * (1 - fr) + mus[idx0 + 1] * fr
HAS_VO = (not DEMO_MODE) and os.path.exists("assets/voice.wav")
vo = load("assets/voice.wav").mean(1) if HAS_VO else np.zeros(N, np.float32)
vo = np.pad(vo, (0, max(0, N - len(vo))))[:N]
act = np.clip(np.sqrt(np.convolve(vo ** 2, np.ones(1920) / 1920, "same")) / .03, 0, 1)
sm, acc = np.zeros(N), 0.0
for i in range(0, N, 480):
    acc += (act[i] - acc) * (.35 if act[i] > acc else .05); sm[i:i + 480] = acc
tt = np.arange(N) / SR
gain = MUSIC_LEVEL * (1 - .45 * sm)
gain *= np.clip(tt / .05, 0, 1) * np.clip((END - tt) / 1.8, 0, 1)
FL = T["drop"]
dip = np.where((tt > FL - .81) & (tt < FL), 1 - .93 * np.clip((tt - (FL - .81)) / .18, 0, 1), 1)
dip = np.where(tt >= FL - .02, 1.0, dip)
gain *= dip
gain *= 1 + .2 * np.clip(1 - (tt - FL) / .5, 0, 1) * (tt >= FL)
wav_out("assets/music_bed.wav", mus * gain[:, None])

# ---------- страница ----------
VO = ('<audio id="vo" class="clip" src="assets/voice.wav" data-start="0" data-duration="%.2f" data-track-index="5" data-volume="0.86"></audio>' % (VEND + .4)) if HAS_VO else ""
first3 = [t["text"].strip(".,!?") for t in toks[:3]]
html = open("template.tpl", encoding="utf-8").read()
rep = {"__CARDS__": cards, "__HEROES__": heroes, "__VOICE__": VO, "__END__": f"{END}",
       "__T__": json.dumps(T), "__HT__": json.dumps(HT), "__HK__": json.dumps([k for k, f in HERO]),
       "__G__": json.dumps(G, ensure_ascii=False), "__TPH__": json.dumps(TPH), "__NCV__": str(len(CV)),
       "__W1__": first3[0], "__W12__": " ".join(first3[:2]), "__W123__": " ".join(first3), "__W23__": " ".join(first3[1:]),
       "__TITLE__": TITLE, "__LETTERS__": json.dumps([c for c in TITLE.upper() if c.strip()], ensure_ascii=False),
       "__WORDMARK__": WORDMARK, "__LINK__": json.dumps(LINK, ensure_ascii=False), "__BIGHAND__": BIG_HAND,
       "__CARD__": CARD, "__EMOJI__": json.dumps(EMOJI),
       "__S3__": f"{T['s3']:.3f}", "__S3D__": f"{T['s4'] - T['s3'] + .05:.3f}",
       "__SIL__": f"{C['title'] + .2:.3f}", "__SILD__": "0.9",
       "__HAND0__": f"{T['hand0']:.3f}", "__HANDMS__": f"{hand_ms:.3f}", "__HANDD__": f"{T['s9'] - T['hand0'] + .1:.3f}"}
for k, v in rep.items(): html = html.replace(k, v)
open("index.html", "w", encoding="utf-8").write(html)
print(("ДЕМО (без озвучки). " if DEMO_MODE else "") + f"END {END} c, удар drop {T['drop']}, кадров перебора {len(HT)}, звуков {len(kept)} из {len(EV)}")
