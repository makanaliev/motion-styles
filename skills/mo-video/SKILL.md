---
name: mo-video
description: Make a vertical reel (1080×1920, 60 fps) through Motion Styles: topic → style → script → voice → Whisper word timings → HyperFrames scenes built only from the system's tokens, plates and moves → hook-checked render → revision rounds → packaging. Use when the user says "новый ролик", "сделай рилс", "следующий ролик", "предложи темы", "круг правок", "правки", or wants another reel like the previous one. Also use when the user asks "покажи стили", "какие есть стили", "сделай в стиле …".
---

# Motion Styles: новый ролик

PLUGIN = the folder two levels above this skill's base directory. The user's working folder (cwd) holds their reels (`video-projects/`) and their memory (`память/`).
Talk to the user in Russian, simply, one step at a time. One finished result and one short question per message. Never re-ask choices that are already settled in `память/`.

## 0. Before anything
- No `память/` in cwd → this is the first run: use the `mo-setup` skill first.
- Read, in this order:
  1. `память/ПРАВИЛА.md`: who the author is, the voice, the CTA, style, money and file rules. They override this skill.
  2. `память/РЕШЕНИЯ.md` and `память/УРОКИ.md`: what was approved or rejected, and the technical traps.
  3. `PLUGIN/system/visual/ВИЗУАЛ.md`: themes, colours, the 1080×1920 grid, the plates (`components.css`) and the moves (`moves.js`).

## Стили
The system has several editing STYLES. Each lives in `PLUGIN/system/styles/<name>/`: `STYLE.md` (what defines it, layout, motion, how to build), `cover.png` (one frame), `preview.gif`, `template.tpl` + `build.py`.
- List them: `node PLUGIN/system/tools/new-reel.mjs --styles` (name, one line, cover path).
- «покажи стили» → show each cover image (send the files or read them so the user sees them) with its name and the one line, and ask which one. Mention the gallery `PLUGIN/system/styles/СТИЛИ.md`.
- «сделай в стиле X» / «в тёмном», «в бумажном» → map the words to a style name; if unsure, show the covers and ask.
- The chosen style is fixed for the whole reel. A style the user picks often → note it in `память/РЕШЕНИЯ.md` as the default; then do not ask again, just say which one is used.
- Colours inside a style may change on request («сделай светлее», «акцент оранжевый»): override the variables in the reel's own `<style>`, never the plugin files.

## 1. Новый ролик
1. **Topic.** Offer 3 one-line options (from `память/СТАТУС.md` queue or the author's niche). The user answers «беру N».
   **Style.** If `память/РЕШЕНИЯ.md` has no default style and the user named none, show the covers and ask (see «Стили»).
2. **Script** → `ТЕКСТ.txt`. The first sentence is a hook with a proof number, not a soft intro. Last sentence is the CTA from ПРАВИЛА.
3. **Project:** `node PLUGIN/system/tools/new-reel.mjs NN-slug --style <name>`. Run it from cwd. Then read `PLUGIN/system/styles/<name>/STYLE.md`.
4. **Voice** as ПРАВИЛА says:
   - ElevenLabs: the user generates it (or you do it in their logged-in browser); downloads from the in-app browser go through `python PLUGIN/system/tools/voice-receiver.py video-projects/NN-slug/voice`.
   - Own voice: the user records on a phone and drops the file into `voice/`.
   - Convert to `assets/voice.wav` with ffmpeg. If there are two takes, transcribe both and keep the clean one.
5. **Word timings:** `python PLUGIN/system/tools/transcribe.py assets/voice.wav vraw.json medium ru` (faster-whisper, local, free). Compare the text with ТЕКСТ.txt.
6. **build.py, block НАСТРОЙКИ:** the settings the style's build.py lists (TITLE, KEYS anchor words, FIX display spellings, SFX; dark-glass: TAG, KEYW; soft-paper: SCENES; red-grid: WHITE, ZONES, LABELS, CHUNKS; weave: CARDS, CODE, EDITS, SEAMS, BG3, WALL, KEYW; live-code: CODE, BLOCKS, POP, GROW, PULL, CTA, READY, MUSIC — no KEYS, the code words bind to the voice by themselves; ember-glass: KEYWORDS, HOOK, ITEMS, GATHER, CAROUSEL, FINALE, MUSIC — every word is found in the voice in order; ios-glass: KEYS with scene letters A…H, TYPE, PICK, DEMO — `python build.py --demo` builds without a voice).
7. **Scenes** in `template.tpl`: follow the style's `STYLE.md`; for `dark-glass` also use the `mo-dark-glass` skill. ONLY system plates and moves. If something is missing, write it in the reel's own `<style>` and tell the user.
   - Apple emoji (iPhone look, e.g. 🍑 instead of a word): `node PLUGIN/system/tools/apple-emoji.mjs <reel> fire peach 🚀` -> `assets/emoji-apple/<name>.png` (`--find <word>` lists names). 64×64 px: inline with text, max ~100 px; for a big emoji use Fluent 3D from `assets/emoji`. Never commit these files.
8. **Build and check:**
   - `python build.py`. The PostToolUse hook `check-reel.mjs` runs after every edit of template.tpl / index.html / build.py: fix every ✗.
   - `npx hyperframes lint`
   - `npx hyperframes snapshot . --at …` and look at every beat.
   - `npx hyperframes render . --fps 60 --quality high --output renders/NN-slug-v1.mp4`
   - check duration, loudness (about −16 LUFS, peak ≤ −1 dBTP via ffmpeg `loudnorm`), black frames, 6–9 frames from the mp4.
   - write `VERIFY.md`, including what was NOT checked (for example, by ear).

## 2. Круг правок
1. The user writes a list. Copy each item into `VERIFY.md` as «правка → что сделал».
2. Change only what was asked. Keep the structure.
3. After the edits: hook, lint, frames of the changed places, a new render with a new name (`v2`, `v3`).
4. A general lesson («подписи не поверх карточек») → `память/УРОКИ.md`. A taste decision → `память/РЕШЕНИЯ.md`.

## 3. Звук
- Sounds: `assets/sfx/*.wav` (pop, whoosh, swish, ding, click, impact, riser, chord, msg, signal, stamp, type, drill, motor). All synthesized, free to use.
- They go into `SFX(C)` in build.py, tied to words. build.py spreads them over 4 tracks.
- The voice leads: sounds at 0.25–0.4 volume.

## 4. Концовка
- The last scene is the CTA (chat bubbles `.bub` or a pill «напишите слово …»).
- 2–3 s of rest after the last word (`TAIL` in build.py), so the reel does not cut off.

## 5. Упаковка
1. Copy the final render to `готовые-ролики/Ролик_NN_Название.mp4`.
2. Post caption → `ОПИСАНИЕ.txt` (2 variants).
3. Add a line to `память/СТАТУС.md`.
4. The author publishes it themself. Never upload anywhere.
