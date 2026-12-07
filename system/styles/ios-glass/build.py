"""Motion Styles · стиль iOS Glass · сборка: vraw.json (слова озвучки) + template.tpl -> index.html.
Одна непрерывная камера: тёмный старт → значок → жидкое стекло → Заметки в телефоне → неоновый предмет
(кнопка → меню → поле → барабан → «Анимировать» → галочка) → взрыв цвета → призыв → логотип рисуется светом.
Меняешь только блок НАСТРОЙКИ. Запуск из папки ролика:
    python build.py          — по настоящей озвучке (vraw.json + assets/voice.wav)
    python build.py --demo   — без озвучки: слова DEMO расставляются по времени сами (для превью стиля)
Библиотека элементов и движений: assets/system/ios.css + ios.js (описание в STYLE.md стиля).
"""
import json, re, sys, wave, os, subprocess

# ===================== НАСТРОЙКИ =====================
TITLE = "iOS Glass"
DEMO = ("Я собрал систему для моушн-монтажа всего в одном плагине. И в нём новый стиль — iOS Glass. "
        "Жидкое стекло, заметки, уведомления, которые падают прямо в телефон. "
        "Курсор сам выбирает и нажимает, а текст печатается прямо в кадре. "
        "Ты пишешь текст, выбираешь стиль, а Claude сам анимирует ролик. "
        "Плагин — по ссылке в шапке профиля и в телеграм-канале. "
        "Подпишись, чтобы не пропустить новые стили.")
# Ключевые слова: имя -> начало слова (по порядку). Имена шаблон использует напрямую.
KEYS = [("sist", "систему"), ("mous", "моушн", "моушен"), ("vsego", "всего"), ("plag", "плагине"),
        ("s2", "и"), ("novyi", "новый"), ("ios", "ios", "айос"),
        ("s3", "жидкое"), ("zam", "заметки"), ("uved", "уведомления"), ("pad", "падают"), ("tel", "телефон"),
        ("s4", "курсор"), ("vyb", "выбирает"), ("naj", "нажимает"), ("tekst", "текст"), ("kadre", "кадре"),
        ("s5", "ты"), ("pish", "пишешь"), ("vybst", "выбираешь"), ("stil", "стиль"), ("claude", "claude", "клод"),
        ("anim", "анимирует"), ("rolik", "ролик"),
        ("s6", "плагин"), ("ssyl", "ссылке"), ("teleg", "телеграм"),
        ("s7", "подпишись"), ("fin", "стили")]
CAP1 = ("sist", "s2")   # подпись в стекле в первой сцене: слова от «Я» (начало) до этого ключа
TEXT = {"TAG": "Motion Styles", "STYLE": "iOS Glass", "CARDSUB": "Motion Styles · стиль 7", "NOTE": "Новый стиль",
        "ROW1": "Жидкое стекло", "ROW2": "Заметки", "ROW3": "Уведомления", "PICKH": "Выбор стиля",
        "BUBBLE": "Текст печатается сам", "TIME": "12:41", "CARDH": "Новый ролик",
        "R1": "Текст", "R2": "Стиль · iOS Glass", "R3": "Анимация", "C1": "Текст", "C2": "Стиль", "C3": "Анимировать",
        "CTA1": "Ссылка в шапке профиля", "CTA1S": "плагин Motion Styles", "CTA2": "Телеграм-канал", "CTA2S": "",
        "SUB": "Подписаться", "WORDMARK": "Motion Styles"}
PICK = ["Dark Glass", "Soft Paper", "Red Grid", "Weave", "iOS Glass"]
PICK_ON = 4
LOGO = "assets/logos/claude-w.svg"
FIX = {"клод": "Claude", "Клод": "Claude", "айос": "iOS", "моушен": "моушн"}
TAIL = 2.8
MUSIC = "assets/mx/house-vibez.mp3"
MUSIC_VOL = (0.16, 0.5)
MUSIC_CUTS = ["s2", "s6"]
MUSIC_OUT = "fin"
def SFX(C):
    return [("pop2", C["sist"] - .05, .45), ("pop", C["mous"], .4), ("thud", C["plag"], .6),
            ("whoosh", C["s2"], .45), ("swipe", C["novyi"] - .15, .4), ("shimmer", C["ios"], .45),
            ("whoosh", C["s3"], .4), ("open", C["zam"] - .1, .45), ("swipe", C["uved"], .4),
            ("pop", C["uved"] + .6, .45), ("pop2", C["pad"] + .3, .45), ("pop", C["tel"], .45),
            ("whoosh", C["s4"] - .35, .45), ("scroll", C["vyb"], .45), ("tick", C["vyb"] + .24, .4), ("tick", C["vyb"] + .47, .4), ("thud", C["naj"], .55),
            ("type", C["tekst"], .35), ("blip2", C["kadre"] + .35, .4), ("open", C["s5"] - .05, .45),
            ("pop2", C["pish"] + .6, .4), ("whoosh", C["vybst"], .35), ("tick", C["stil"] + .3, .4),
            ("click", C["anim"], .6), ("rise_ui", C["anim"] + .25, .45), ("confirm", C["rolik"], .5),
            ("boom", C["s6"] - .5, .55), ("pop2", C["ssyl"] - .15, .45), ("pop", C["teleg"] - .15, .45),
            ("pop", C["s7"] - .2, .4), ("click", C["s7"] + .5, .55),
            ("bong", C["fin"] + 1.05, .55)]
# =====================================================

DEMO_MODE = "--demo" in sys.argv or not os.path.exists("vraw.json")
if DEMO_MODE:                  # ровный темп ~2,6 слова в секунду, паузы на точках
    RAW, t = [], .35
    for w in DEMO.split():
        d = .16 + .045 * len(w)
        RAW.append({"text": w, "start": round(t, 3), "end": round(t + d, 3)})
        t += d + (.42 if w[-1] in ".!?" else .2 if w[-1] in ",:—" else .07)
else:
    RAW = json.load(open("vraw.json", encoding="utf-8"))["words"]

toks = []
for w in RAW:
    x = w["text"].strip()
    if not x:
        continue
    if toks and x.startswith("-"):
        toks[-1]["text"] += x; toks[-1]["end"] = w["end"]; continue
    toks.append(dict(text=FIX.get(x, x), start=round(w["start"], 3), end=round(w["end"], 3)))
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
pos = 0


def find(*pre):
    global pos
    for i in range(pos, len(toks)):
        n = norm(toks[i]["text"])
        if any(n == norm(p) or (len(norm(p)) > 2 and n.startswith(norm(p))) for p in pre):
            pos = i + 1
            return i
    sys.exit(f"Слово не найдено: {pre} (после слова №{pos}). Проверь KEYS и vraw.json")


IDX = {k: find(*p) for k, *p in KEYS}
C = {k: toks[i]["start"] for k, i in IDX.items()}
VEND = toks[-1]["end"]
END = round(max(VEND, C["fin"] + .4) + TAIL, 2)
C["END"], C["VEND"] = END, VEND

# ---- звуки: длина из файла, 4 дорожки, ближе 0,22 с — пропуск ----
SFXDIR = "assets/sfx_soft"
def flen(p):
    try:
        with wave.open(p) as w:
            return round(w.getnframes() / w.getframerate(), 3)
    except Exception:
        return 1.0
lanes = {6: 0.0, 7: 0.0, 8: 0.0, 9: 0.0}
AUD, last = [], -9
for k, (name, t, vol) in enumerate(sorted(SFX(C), key=lambda x: x[1]), 1):
    t = max(0.0, round(t, 3))
    if t - last < .22:
        print("звук пропущен (ближе 0,22 с к прошлому):", name, t); continue
    lane = next((q for q, free in lanes.items() if free <= t), None)
    if lane is None:
        print("звук пропущен (нет свободной дорожки):", name, t); continue
    src = f"assets/sfx_real/{name[5:]}.wav" if name.startswith("real/") else f"{SFXDIR}/{name}.wav"  # "real/имя" — живые звуки
    L = max(.05, flen(src)); lanes[lane] = t + L + .01; last = t
    AUD.append(f'<audio id="fx{k}" class="clip" src="{src}" data-start="{t:.3f}" data-duration="{L}" data-track-index="{lane}" data-volume="{vol}"></audio>')

# ---- музыка: обрывы перед ударами, уход в финале, приседание под голосом (ffmpeg) ----
MU = ""
if MUSIC and os.path.exists(MUSIC):
    out = "assets/music_bed.wav"
    cuts = "+".join(f"between(t,{C[k] - .35:.3f},{C[k] - .05:.3f})" for k in MUSIC_CUTS)
    mout = C[MUSIC_OUT]
    vol = MUSIC_VOL[1] if DEMO_MODE else MUSIC_VOL[0]
    af = (f"atrim=0:{END:.2f},volume='if({cuts},0,1)':eval=frame,afade=t=out:st={mout - .2:.2f}:d=1.2,"
          f"afade=t=in:st=0:d=0.4,volume={vol}")
    cmd = ["ffmpeg", "-v", "error", "-y", "-i", MUSIC]
    if not DEMO_MODE and os.path.exists("assets/voice.wav"):   # приседание: музыка тише, пока звучит голос
        cmd += ["-i", "assets/voice.wav", "-filter_complex",
                f"[0:a]{af}[m];[1:a]aformat=channel_layouts=stereo,apad[v];[m][v]sidechaincompress=threshold=0.03:ratio=6:attack=20:release=300[o]",
                "-map", "[o]", "-t", f"{END:.2f}"]
    else:
        cmd += ["-af", af]
    cmd += ["-ar", "48000", "-ac", "2", out]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode == 0:
        MU = f'<audio id="mu" class="clip" src="{out}" data-start="0" data-duration="{END:.2f}" data-track-index="10" data-volume="1"></audio>'
    else:
        print("музыка не собрана (нужен ffmpeg):", r.stderr[-300:])

VO = "" if DEMO_MODE else f'<audio id="vo" class="clip" src="assets/voice.wav" data-start="0" data-duration="{VEND + .4:.2f}" data-track-index="5" data-volume="1"></audio>'
PK = "".join(f'<div class="it">{p}</div>' for p in PICK)
CP = " ".join(f'<span data-t="{t['start']:.3f}">{t['text']}</span>' for t in toks[:IDX[CAP1[1]]])
LD = re.search(r'<path[^>]*\sd="([^"]+)"', open(LOGO, encoding="utf-8").read()).group(1)

html = open("template.tpl", encoding="utf-8").read()
for k, v in TEXT.items():
    html = html.replace(f"__{k}__", v.replace("'", "\\'"))
for k, v in {"__TITLE__": TITLE, "__AUDIO__": "\n".join(AUD), "__VOICE__": VO, "__MUSIC__": MU, "__PICK__": PK, "__CAP1__": CP,
             "__PICKON__": str(PICK_ON), "__LOGO_D__": LD, "__END__": f"{END}", "__CUES__": json.dumps(C, ensure_ascii=False)}.items():
    html = html.replace(k, v)
left = re.findall(r"__[A-Z0-9_]+__", html)
if left:
    sys.exit(f"Не заполнено в шаблоне: {left}")
open("index.html", "w", encoding="utf-8").write(html)
print("ДЕМО (без голоса)" if DEMO_MODE else "по озвучке", "END", END, "звуков:", len(AUD), "музыка:", "да" if MU else "нет")
print({k: C[k] for k, *_ in KEYS})
