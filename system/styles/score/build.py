"""Motion Styles · стиль Score · сборка: vraw.json + template.tpl -> index.html + assets/sfx_mix.wav
Один сквозной объект (оранжевая черта): код -> дорожка с нотами -> кадры -> видео -> карточка стиля -> ссылка.
Кадр считается функцией времени scene(t) в template.tpl, поэтому перемотка в любую сторону даёт тот же кадр.
Запуск из папки ролика:  python build.py      (нужны numpy и ffmpeg)
Меняешь только блок НАСТРОЙКИ.
"""
import json, re, subprocess
import numpy as np

# ===================== НАСТРОЙКИ =====================
TAIL = 2.3           # секунд покоя после слова «-канале» (голос обрезан по нему)
# Слова-якоря: имя -> начало слова. Ищутся в озвучке ПО ПОРЯДКУ.
ANCHORS = [
    ("etot", "этот"), ("ya", "я"), ("klod", "кло"), ("napisal", "написал"), ("kodom", "кодом"),
    ("kazhdaya", "каждая"), ("strochka", "строчка"), ("stanov", "становится"), ("dorozh", "дорожкой"),
    ("kak", "как"), ("noty", "ноты"),
    ("kazhdaya2", "каждая"), ("nota", "нота"), ("kadr", "кадр"), ("n60", "60"), ("kadrov", "кадров"), ("sek", "секунду"),
    ("sobir", "собираем"), ("kadry", "кадры"), ("i", "и"), ("vot", "вот"), ("gotov", "готовое"), ("video", "видео"),
    ("eto", "это"), ("noviy", "новый"), ("stil", "стиль"), ("plag", "плагине"), ("motion", "motion"), ("styles", "styles"),
    ("kazhdyi", "каждый"), ("dobav", "добавляю"), ("tuda", "туда"),
    ("plagin", "плагин"), ("po", "по"), ("ssylke", "ссылке"), ("shapke", "шапке"), ("profilya", "профиля"),
    ("telegram", "телеграм"), ("kanale", "канале"),
]
# Звуки: (якорь или число секунд, сдвиг, файл из assets/, громкость)
SFX = [
    ("kodom", 0.0, "sfx_soft/thud.wav", .35),
    ("klod", 0.0, "sfx_soft/pop.wav", .3),
    ("strochka", 0.0, "sfx_soft/fall_ui.wav", .3),
    ("dorozh", 0.0, "sfx_soft/whoosh.wav", .3),
    ("nota", -0.2, "sfx_soft/whoosh.wav", .3),
    ("kadr", 0.0, "sfx_soft/pop2.wav", .3),
    ("n60", 0.0, "sfx_soft/riser.wav", .22),
    ("sek", 0.0, "sfx_soft/click.wav", .3),
    ("sobir", 0.0, "sfx_soft/swipe.wav", .3),
    ("i", 0.0, "sfx_soft/click2.wav", .3),
    ("gotov", 0.0, "sfx_soft/kick.wav", .3),
    ("eto", 0.0, "sfx_soft/whoosh.wav", .28),
    ("dobav", 0.0, "sfx_soft/confirm.wav", .32),
    ("plagin", 0.0, "sfx_soft/whoosh.wav", .28),
    ("shapke", 0.0, "sfx_soft/pop.wav", .28),
    ("kanale", 0.0, "sfx_soft/shimmer.wav", .3),
]
TYPE_FROM, TYPE_TO, TYPE_CHARS = 0.15, 2.9, 19     # печать строки кода: клавиша на каждый знак
TICKS = "kak"                                      # на этом слове линия бежит по нотам: 4 тика
# =====================================================

RAW = json.load(open("vraw.json", encoding="utf-8"))["words"]
norm = lambda s: re.sub(r"[^\w]", "", s.lower().replace("ё", "е"))
C, pos = {}, 0
for name, pre in ANCHORS:
    p = norm(pre)
    while pos < len(RAW) and not norm(RAW[pos]["text"]).startswith(p):
        pos += 1
    if pos >= len(RAW):
        raise SystemExit(f"Слово «{pre}» ({name}) не найдено в озвучке после позиции {pos}")
    C[name] = round(RAW[pos]["start"], 3)
    C[name + "_e"] = round(RAW[pos]["end"], 3)
    pos += 1
VOICE_END = C["kanale_e"]          # конец слова 53 «-канале»; слова 54-56 («Там всё есть») убраны
DUR = round(VOICE_END + TAIL, 2)
C["dur"] = DUR

# ---------- голос: обрезка + затухание 0,08 с ----------
subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", "assets/voice.wav", "-t", str(VOICE_END),
                "-af", f"afade=t=out:st={VOICE_END - 0.08:.3f}:d=0.08", "assets/voice_cut.wav"], check=True)
SR = 48000
# громкость голоса по кадрам (60 в секунду), RMS, 0..1
_raw = subprocess.run(["ffmpeg", "-v", "error", "-i", "assets/voice_cut.wav", "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"],
                      capture_output=True, check=True).stdout
_v = np.frombuffer(_raw, dtype=np.float32)
_n = int(DUR * 60) + 1
_hop = SR // 60
_amp = np.zeros(_n)
for _i in range(_n):
    _seg = _v[_i * _hop:(_i + 1) * _hop]
    if len(_seg): _amp[_i] = float(np.sqrt(np.mean(_seg ** 2)))
_amp = np.clip(_amp / (np.percentile(_amp[_amp > 0], 98) or 1), 0, 1)
AMP = [round(float(x), 2) for x in _amp]

# ---------- звук ----------
def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", "assets/" + path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).reshape(-1, 2)

mix = np.zeros((int(DUR * SR) + SR, 2), dtype=np.float32)
def put(t, path, vol):
    a = load(path) * vol
    i = max(0, int(t * SR)); j = min(len(mix), i + len(a))
    mix[i:j] += a[: j - i]

for key, off, path, vol in SFX:
    t = (C[key] if isinstance(key, str) else key) + off
    put(t, path, vol)
step = (TYPE_TO - TYPE_FROM) / TYPE_CHARS
for k in range(TYPE_CHARS):
    put(TYPE_FROM + k * step, "sfx_soft/type.wav", .16 + .04 * (k % 3) / 2)
t0 = C[TICKS]
for k in range(4):
    put(t0 + k * 0.16, "sfx_soft/tick.wav", .22)

mix = mix[: int(DUR * SR)]
peak = float(np.max(np.abs(mix))) or 1.0
if peak > .95:
    mix *= .95 / peak
pcm = (np.clip(mix, -1, 1) * 32767).astype("<i2").tobytes()
import wave
with wave.open("assets/sfx_mix.wav", "wb") as wf:
    wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR); wf.writeframes(pcm)

# ---------- страница ----------
tpl = open("template.tpl", encoding="utf-8").read()
WJ = json.dumps([{"text": w["text"], "start": round(w["start"], 3), "end": round(w["end"], 3)} for w in RAW], ensure_ascii=False)
html = (tpl.replace("__C__", json.dumps(C, ensure_ascii=False)).replace("__W__", WJ)
           .replace("__DUR__", str(DUR))
           .replace("__VDUR__", str(round(VOICE_END, 2)))
           .replace("__AMP__", json.dumps(AMP)))
open("index.html", "w", encoding="utf-8").write(html)
print(f"index.html готов · {DUR} с · якорей {len(ANCHORS)} · звуков {len(SFX) + TYPE_CHARS + 4}")
