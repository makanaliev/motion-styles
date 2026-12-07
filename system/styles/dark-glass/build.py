"""Motion Styles · стиль Dark Glass · сборка ролика: vraw.json (слова озвучки с таймингами) + template.tpl -> index.html.
Меняешь только блок НАСТРОЙКИ. Запуск из папки ролика:  python build.py
"""
import json, re, sys, wave

# ===================== НАСТРОЙКИ =====================
TITLE = "Название ролика"
TAG = "Рубрика · тема"          # тег рубрики сверху
THEME = "theme-dark cap-say"                # тёмная тема + подпись словами по центру
# Ключевые моменты: имя -> начало слова (ищется по порядку, после предыдущего найденного)
KEYS = [("k1", "первое"), ("k2", "второе")]
# Слова, которые в подписи остаются белыми и берутся в рамку
KEYW = re.compile(r"^(100|главное)$", re.I)
# Исправления распознанных слов для подписи: {"как распозналось": "как показать"}
FIX = {}
# Звуки: ("soft/имя" — мягкий набор assets/sfx_soft, "real/имя" — живые звуки assets/sfx_real, или имя из assets/sfx; без .wav, время, громкость). Время через C["имя"].
def SFX(C):
    return [("soft/swipe", .05, .45), ("soft/confirm", C.get("k1", 1) + .3, .45)]
GROUP_MIN = 4                              # подпись: делить на запятой, если в куске уже столько слов
TAIL = 2.8                                  # секунд после последнего слова
# =====================================================

RAW = json.load(open("vraw.json", encoding="utf-8"))["words"]
toks = []
for w in RAW:
    t = w["text"].strip()
    if not t:
        continue
    if toks and t in ("–", "—"):
        toks[-1]["text"] += " —"; continue
    if toks and t.startswith("-"):
        toks[-1]["text"] += t; toks[-1]["end"] = w["end"]; continue
    toks.append(dict(text=t, start=round(w["start"], 3), end=round(w["end"], 3)))
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
pos = 0


def find(*pre):
    global pos
    for i in range(pos, len(toks)):
        if any(norm(toks[i]["text"]).startswith(norm(p)) for p in pre):
            pos = i + 1
            return toks[i]["start"]
    sys.exit(f"Слово не найдено: {pre} (после слова №{pos}). Проверь KEYS и vraw.json")


C = {k: find(*p) for k, *p in KEYS}
VEND = toks[-1]["end"]
END = round(VEND + TAIL, 2)
C["END"] = END

# подпись по центру: группа = предложение (или длинный кусок до запятой)
groups, cur = [], []
for t in toks:
    txt = FIX.get(t["text"], t["text"])
    cur.append((t, txt))
    if txt[-1:] in ".?!" or (txt.endswith(",") and len(cur) >= GROUP_MIN):
        groups.append(cur); cur = []
if cur:
    groups.append(cur)
# после точки группа начинается с большой буквы
for gi in range(1, len(groups)):
    if groups[gi - 1][-1][1][-1:] in ".?!":
        t0, w0 = groups[gi][0]; groups[gi][0] = (t0, w0[:1].upper() + w0[1:])
HL = []
for gi, g in enumerate(groups):
    a = g[0][0]["start"] - .12
    spans = []
    for t, txt in g:
        core = txt.rstrip(".,?!— ").strip("«»")
        if KEYW.match(core):
            m = re.match(r"^(«?)(.*?)([».,?!— ]*)$", txt)
            spans.append(f'<span class="w" data-t="{t["start"]:.3f}">{m.group(1)}<span class="w k" data-t="{t["start"]:.3f}">{m.group(2)}<i></i></span>{m.group(3)}</span>')
        else:
            spans.append(f'<span class="w" data-t="{t["start"]:.3f}">{txt}</span>')
    HL.append(f'<div class="hl" id="g{gi}" data-a="{max(0, a):.3f}">{" ".join(spans)}</div>')

# звуки раскладываются по 4 дорожкам без наложений
L = {"pop": .12, "whoosh": .45, "swish": .22, "signal": .32, "ding": 1.2, "stamp": .35, "msg": .5, "chord": 2.4,
     "click": .09, "riser": 2.2, "impact": .9, "type": .6, "drill": 1.0, "motor": 1.5}
lanes = {6: 0.0, 7: 0.0, 8: 0.0, 9: 0.0}
AUD = []
for n, (name, t, vol) in enumerate(sorted(SFX(C), key=lambda x: x[1]), 1):
    t = max(0.0, round(t, 3))
    path = f"assets/sfx_soft/{name[5:]}.wav" if name.startswith("soft/") else f"assets/sfx_real/{name[5:]}.wav" if name.startswith("real/") else f"assets/sfx/{name}.wav"
    try:
        with wave.open(path) as wf:
            dur = round(wf.getnframes() / wf.getframerate(), 3)
    except (FileNotFoundError, wave.Error):
        print("нет звука:", path); continue
    lane = next((k for k, free in lanes.items() if free <= t), None)
    if lane is None:
        print("звук пропущен (нет свободной дорожки):", name, t); continue
    lanes[lane] = t + dur + .01
    AUD.append(f'<audio id="fx{n}" class="clip" src="{path}" data-start="{t:.3f}" data-duration="{dur}" data-track-index="{lane}" data-volume="{vol}"></audio>')

html = open("template.tpl", encoding="utf-8").read()
for k, v in {"__TITLE__": TITLE, "__TAG__": TAG, "__THEME__": THEME, "__HL__": "\n".join(HL), "__AUDIO__": "\n".join(AUD),
             "__END__": f"{END}", "__CUES__": json.dumps(C), "__VDUR__": f"{VEND + .4:.2f}"}.items():
    html = html.replace(k, v)
open("index.html", "w", encoding="utf-8").write(html)
print("END", END, "групп заголовка:", len(groups))
for g in groups:
    print("  ", " ".join(x for _, x in g))
