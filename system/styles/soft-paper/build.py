"""Motion Styles · стиль Soft Paper · сборка: vraw.json (слова озвучки) + template.tpl -> index.html.
Ролик = несколько сцен-«страниц». У каждой сцены шапка (надзаголовок, заголовок, таблетка) и тело из template.tpl.
Меняешь только блок НАСТРОЙКИ. Запуск из папки ролика:  python build.py
"""
import json, re, sys, wave

# ===================== НАСТРОЙКИ =====================
TITLE = "Название ролика"
# Якорные слова: имя -> начало слова (ищется по порядку, после предыдущего найденного)
KEYS = [("k1", "первое"), ("k2", "второе")]
# Сцены по порядку: (якорь начала или None для первой, надзаголовок, заголовок, текст таблетки, цвет таблетки)
# цвет: "" (тёмная), "blue", "green", "red". Заголовок короткий: 1–2 слова, таблетка: 1–3 слова.
SCENES = [
    (None, "Рубрика", "Заголовок", "главное", ""),
    ("k2", "Рубрика", "Вторая", "сцена", "blue"),
]
# Исправления распознанных слов для субтитров: {"как распозналось": "как показать"}
FIX = {}
# Звуки: ("soft/имя" — мягкий набор assets/sfx_soft, "real/имя" — живые звуки assets/sfx_real, или имя из assets/sfx; без .wav, время, громкость). Время через C["имя"]; S — начала сцен.
def SFX(C, S):
    return [("soft/swipe", .05, .45)] + [("soft/whoosh", s - .2, .45) for s in S[1:-1]]
CAP_CHARS = 24                              # субтитры: не больше знаков в строке
CAP_WORDS = 4                               # и не больше слов
TAIL = 2.6                                  # секунд после последнего слова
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
S = [0.0] + [round(C[a] - .3, 3) for a, *_ in SCENES[1:]] + [END]
if any(b - a < 1.2 for a, b in zip(S, S[1:])):
    sys.exit(f"Сцена короче 1,2 с: {S}. Проверь якоря SCENES")

# субтитры: короткие строки, слово появляется, когда звучит
groups, cur = [], []
for t in toks:
    raw = FIX.get(t["text"], t["text"])
    if cur and sum(len(x) + 1 for x, _ in cur) + len(raw) > CAP_CHARS:
        groups.append(cur); cur = []
    cur.append((raw, t["start"]))
    if (raw[-1:] in ",:—" and len(cur) >= 2) or len(cur) >= CAP_WORDS or raw[-1:] in ".?!":
        groups.append(cur); cur = []
if cur:
    groups.append(cur)
CAPS = []
for gi, g in enumerate(groups):
    a = max(0, g[0][1] - .05)
    b = groups[gi + 1][0][1] - .05 if gi + 1 < len(groups) else END
    spans = " ".join(f'<span class="cw" data-t="{s:.3f}">{raw}</span>' for raw, s in g)
    CAPS.append(f'<div class="cap clip" id="k{gi}" data-start="{a:.3f}" data-duration="{b - a:.3f}" data-track-index="3">{spans}</div>')

# сцены: шапка + тело из template.tpl (блоки <!--S1--> … <!--/S1-->)
html = open("template.tpl", encoding="utf-8").read()
SC = []
for k, (_, eb, line, pill, color) in enumerate(SCENES, 1):
    m = re.search(rf"<!--S{k}-->(.*?)<!--/S{k}-->", html, re.S)
    if not m:
        sys.exit(f"В template.tpl нет блока <!--S{k}--> … <!--/S{k}-->")
    html = html.replace(m.group(0), "")
    ws = " ".join(f'<span class="w">{x}</span>' for x in line.split())
    head = f'<div class="eb h" id="e{k}">{eb}</div><div class="head" id="h{k}"><div class="l1">{ws}</div>'
    head += (f'<div class="bigpill h {color}" id="p{k}"><span>{pill}</span></div>' if pill else "") + "</div>"
    SC.append(f'<div id="sc{k}" class="scn clip" data-start="{S[k-1]:.3f}" data-duration="{S[k] - S[k-1]:.3f}" data-track-index="1">'
              f'<div class="wrap" id="w{k}">{head}{m.group(1)}</div></div>')

# звуки раскладываются по 4 дорожкам без наложений
L = {"pop": .12, "whoosh": .45, "swish": .22, "signal": .32, "ding": 1.2, "stamp": .35, "msg": .5, "chord": 2.4,
     "click": .09, "riser": 2.2, "impact": .9, "type": .6, "drill": 1.0, "motor": 1.5}
lanes = {6: 0.0, 7: 0.0, 8: 0.0, 9: 0.0}
AUD = []
for n, (name, t, vol) in enumerate(sorted(SFX(C, S), key=lambda x: x[1]), 1):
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

for k, v in {"__TITLE__": TITLE, "__SCENES__": "\n".join(SC), "__CAPS__": "\n".join(CAPS), "__AUDIO__": "\n".join(AUD),
             "__END__": f"{END}", "__CUES__": json.dumps(C), "__S__": json.dumps(S), "__VDUR__": f"{VEND + .4:.2f}"}.items():
    html = html.replace(k, v)
open("index.html", "w", encoding="utf-8").write(html)
print("END", END, "сцены:", [round(b - a, 2) for a, b in zip(S, S[1:])])
for g in groups:
    print("  ", " ".join(x for x, _ in g))
