"""Motion Styles · стиль Pixel Pal · сборка: vraw.json (слова озвучки) + template.tpl + scenes.js -> index.html.
Белый фон в точку, оранжевый Claude, пиксельный мини-Клод, шапка-подпись сверху, мини-кадр «ролик.mp4».
Меняешь блок НАСТРОЙКИ и пишешь сцены в scenes.js (при первом запуске он появится из assets/pixel/scenes.js).
Запуск из папки ролика:
    python build.py          — по настоящей озвучке (vraw.json + голос VOICE)
    python build.py --demo   — без озвучки: слова из CAPS расставляются по времени сами (для превью стиля)
Звуки сцены ставит сама (window.snd в scenes.js); build.py прогоняет страницу в headless Chrome, собирает их
и пишет <audio>. Нужен Chrome: кэш HyperFrames, Playwright или обычный Chrome (или путь в переменной CHROME).
"""
import glob, html, json, os, re, shutil, struct, subprocess, sys

# ===================== НАСТРОЙКИ =====================
TITLE = "Pixel Pal"
# Шапка-подпись: одна строка = один блок. «тонкая строка | жирная строка», *слово* — оранжевое с подчёркиванием.
# Без «|» — только жирная строка. [слово слово слово] — ряд оранжевых таблеток (перечисление).
CAPS = [
    "Я собрал систему | моушн-монтажа в одном *плагине*",
    "и теперь мои ролики монтирует | *Клод*",
    "Вот как это | *работает*",
    "Даёшь ему тему — | он пишет *текст*",
    "[плашки иконки переходы субтитры звук]",
    "Этот ролик тоже | смонтировал *он*",
    "Плагин — по ссылке | в шапке *профиля*",
    "и в | *телеграм-канале*",
    "Подпишись, чтобы не пропустить | новые *стили*",
]
# Ключевые моменты: имя -> начало слова (ищется по порядку). Имена использует scenes.js (window.K.имя).
KEYS = [("frame", "вот"), ("work", "даёшь", "даешь"), ("done", "этот"), ("cta", "плагин"),
        ("link", "шапке"), ("tg", "телеграм"), ("sub", "подпишись")]
TEXT = {"FRAME": "ролик.mp4", "FRAME_TITLE": "Как Клод<br>монтирует",
        "NAME": "janclaude.ai", "NAME_SUB": "Claude и моушн-монтаж", "LINK": "Motion Styles — плагин", "TG": "t.me/janclaude_ai"}
VOICE = "assets/voice.mp3"      # или assets/voice.wav
TAIL = 2.4                      # секунд после последнего слова
SCENES = "scenes.js"            # сцены ролика (свои под каждый текст)
# =====================================================

DEMO_MODE = "--demo" in sys.argv or not os.path.exists("vraw.json")
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))


def parse_caps():
    out = []
    for line in CAPS:
        line = line.strip()
        if line.startswith("["):
            out.append(("chips", line.strip("[]").split()))
            continue
        parts = [p.strip() for p in line.split("|")] if "|" in line else ["", line]
        lines = []
        for kind, txt in zip(("thin", "bold"), parts):
            if txt:
                lines.append((kind, [(w.strip("*"), w.startswith("*")) for w in txt.split()]))
        out.append(("l", lines))
    return out


BLOCKS = parse_caps()
cap_words = [w for kind, b in BLOCKS for w in (b if kind == "chips" else [x[0] for _, ln in b for x in ln])]

if DEMO_MODE:   # ровный темп, паузы на знаках препинания
    toks, t = [], 0.4
    for w in cap_words:
        if w in ("—", "-"):
            continue
        toks.append(dict(text=w, start=round(t, 3), end=round(t + 0.3, 3)))
        t += 0.36 + (0.3 if w[-1] in ".,!?" else 0)
else:
    raw = json.load(open("vraw.json", encoding="utf-8"))["words"]
    toks = []
    for w in raw:
        tx = w["text"].strip()
        if not tx:
            continue
        if toks and tx.startswith("-"):
            toks[-1]["text"] += tx; toks[-1]["end"] = w["end"]; continue
        toks.append(dict(text=tx, start=round(w["start"], 3), end=round(w["end"], 3)))

# ключи
pos = 0
def find(*pre):
    global pos
    for i in range(pos, len(toks)):
        n = norm(toks[i]["text"])
        if any(n == norm(p) or (len(norm(p)) > 2 and n.startswith(norm(p))) for p in pre):
            pos = i + 1
            return toks[i]["start"]
    sys.exit(f"Слово не найдено: {pre} (после слова №{pos}). Проверь KEYS и vraw.json")
K = {k: find(*p) for k, *p in KEYS}

# время каждого слова подписи: ищем вперёд до 4 слов, иначе берём следующее по порядку
cur = 0
def tword(w):
    global cur
    n = norm(w)
    if not n:
        return toks[max(0, cur - 1)]["end"]
    for j in range(cur, min(cur + 4, len(toks))):
        m = norm(toks[j]["text"])
        if m == n or (len(n) > 3 and (m.startswith(n[:4]) or n.startswith(m[:4]))):
            cur = j + 1
            return toks[j]["start"]
    j = min(cur, len(toks) - 1); cur = j + 1
    return toks[j]["start"]

CAPS_JS = []
for kind, b in BLOCKS:
    if kind == "chips":
        ch = [[w, tword(w)] for w in b]
        CAPS_JS.append({"chips": ch, "t0": ch[0][1] - 0.08})
    else:
        CAPS_JS.append({"l": [[k, [[w, tword(w), 1] if key else [w, tword(w)] for w, key in ln]] for k, ln in b]})

VEND = toks[-1]["end"]
END = round(VEND + TAIL, 2)


def probe(p):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p], capture_output=True, text=True)
    return float(r.stdout.strip())


def amp(p):   # громкость голоса шагом 50 мс (для звуковой волны в сценах: window.AMP)
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-ac", "1", "-ar", "8000", "-f", "s16le", "-"], capture_output=True)
    d = r.stdout; n = len(d) // 2; s = struct.unpack("<%dh" % n, d[:n * 2]); out = []
    for i in range(0, n, 400):
        ch = s[i:i + 400]; out.append((sum(x * x for x in ch) / max(1, len(ch))) ** 0.5)
    mx = max(out) or 1
    return [round(x / mx, 3) for x in out]


if not os.path.exists(SCENES):
    shutil.copy("assets/pixel/scenes.js", SCENES)
    print("Создан", SCENES, "из стартовых сцен стиля")

has_voice = not DEMO_MODE and os.path.exists(VOICE)
AMP = amp(VOICE) if has_voice else []
rd = lambda p: open(p, encoding="utf-8").read()
TPL = rd("template.tpl")


def render(sfx):
    aud = []
    if has_voice:
        aud.append(f'<audio id="vo" class="clip" src="{VOICE}" data-start="0" data-duration="{probe(VOICE):.2f}" data-track-index="5" data-volume="1"></audio>')
    ends = {}
    for i, s in enumerate(sfx):
        kind, name = s["n"].split("/")
        f = f"assets/{'sfx_soft' if kind == 'soft' else 'sfx_real'}/{name}.wav"
        if not os.path.exists(f):
            print("нет звука", f); continue
        d = min(probe(f), 1.6, END - s["t"])
        tr = next(k for k in range(6, 30) if ends.get(k, -1) <= s["t"] + 1e-6)
        ends[tr] = s["t"] + d
        aud.append(f'<audio id="fx{i}" class="clip" src="{f}" data-start="{s["t"]:.3f}" data-duration="{d:.3f}" data-track-index="{tr}" data-volume="{s["v"]}"></audio>')
    data = (f"window.END={END};window.K={json.dumps(K)};window.CAPS={json.dumps(CAPS_JS, ensure_ascii=False)};"
            f"window.TEXT={json.dumps(TEXT, ensure_ascii=False)};window.AMP={json.dumps(AMP)};")
    out = (TPL.replace("{{TITLE}}", html.escape(TITLE)).replace("{{END}}", str(END)).replace("{{AUDIO}}", "\n".join(aud))
           .replace("{{DATA}}", data).replace("{{CLAWD}}", rd("assets/pixel/clawd.js"))
           .replace("{{PIXEL}}", rd("assets/pixel/pixel.js")).replace("{{SCENES}}", rd(SCENES)))
    open("index.html", "w", encoding="utf-8").write(out)
    return len(aud)


def chrome():
    if os.environ.get("CHROME"):
        return os.environ["CHROME"]
    home = os.path.expanduser("~")
    pats = [home + "/.cache/hyperframes/chrome/*/*/*/chrome-headless-shell*", home + "/AppData/Local/ms-playwright/chromium*/chrome-win*/chrome.exe",
            home + "/.cache/ms-playwright/chromium*/chrome-linux*/chrome", home + "/Library/Caches/ms-playwright/chromium*/chrome-mac*/*.app/Contents/MacOS/*",
            "C:/Program Files/Google/Chrome/Application/chrome.exe", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"]
    for p in pats:
        for f in sorted(glob.glob(p), reverse=True):
            if os.path.isfile(f) and not f.endswith((".zip", ".json")):
                return f
    return shutil.which("chromium") or shutil.which("google-chrome") or shutil.which("chrome")


def collect_sfx():
    c = chrome()
    if not c:
        print("Chrome не найден: звуки не собраны (задай путь в переменной CHROME)"); return []
    url = "file:///" + os.path.abspath("index.html").replace("\\", "/")
    r = subprocess.run([c, "--headless", "--no-sandbox", "--allow-file-access-from-files", "--virtual-time-budget=3000", "--dump-dom", url],
                       capture_output=True, text=True, encoding="utf-8")
    m = re.search(r"<title>(.*?)</title>", r.stdout, re.S)
    try:
        ev = json.loads(html.unescape(m.group(1)))
    except Exception:
        print("Не удалось прочитать звуки со страницы (ошибка в scenes.js?)", (m.group(1)[:200] if m else r.stderr[:500])); return []
    ev.sort(key=lambda e: (e["t"], -e["p"]))
    out = []
    for e in ev:   # между звуками не меньше 0,22 с, при споре остаётся более важный
        if e["t"] < 0 or e["t"] >= END:
            continue
        if out and e["t"] - out[-1]["t"] < 0.22:
            if e["p"] > out[-1]["p"]:
                out[-1] = e
            continue
        out.append(e)
    return out


render([])
SFX = collect_sfx()
n = render(SFX)
print("ДЕМО (без голоса)" if DEMO_MODE else "по озвучке", "END", END, "ключи", {k: round(v, 2) for k, v in K.items()}, "звуков:", len(SFX))
