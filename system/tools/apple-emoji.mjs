// Motion Styles · эмодзи Apple в ролик.
//   node <плагин>/system/tools/apple-emoji.mjs <папка-ролика> fire peach 🚀   -> <ролик>/assets/emoji-apple/fire.png …
//   node <плагин>/system/tools/apple-emoji.mjs --find heart                     -> какие имена есть
// Картинки Apple в репозитории НЕ лежат (авторское право Apple, раздавать их нельзя).
// При первом запуске скрипт сам скачивает npm-пакет emoji-datasource-apple (~100 МБ, один раз)
// и хранит у вас в system/cache/apple-emoji (в git не уходит). Используйте в своих роликах на свой риск.
// Размер картинок 64×64: в кадре 1080×1920 держите эмодзи не крупнее ~100 px (в строке текста).
// Крупный эмодзи на весь экран — бери Fluent 3D из assets/emoji.
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';

const VERSION = '16.0.0';
const PLUGIN = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const CACHE = join(PLUGIN, 'system', 'cache', 'apple-emoji');

function download() {
  const tmp = join(tmpdir(), 'ms-apple-emoji');
  rmSync(tmp, { recursive: true, force: true });
  mkdirSync(tmp, { recursive: true });
  console.log(`Скачиваю эмодзи Apple (emoji-datasource-apple ${VERSION}, ~100 МБ, один раз)…`);
  const npm = process.platform === 'win32' ? 'npm.cmd' : 'npm';
  const tgz = execFileSync(npm, ['pack', `emoji-datasource-apple@${VERSION}`, '--silent'], { cwd: tmp, shell: process.platform === 'win32' })
    .toString().trim().split(/\r?\n/).pop();
  execFileSync('tar', ['-xzf', tgz, 'package/emoji.json', 'package/img/apple/64'], { cwd: tmp });
  const meta = JSON.parse(readFileSync(join(tmp, 'package', 'emoji.json'), 'utf8'));
  mkdirSync(CACHE, { recursive: true });
  let n = 0; const codes = {};
  for (const e of meta) {
    const src = join(tmp, 'package', 'img', 'apple', '64', e.image);
    if (!e.has_img_apple || !existsSync(src)) continue;
    cpSync(src, join(CACHE, e.short_name + '.png')); n++;
    codes[e.unified.toLowerCase().split('-').filter(h => h !== 'fe0f').join('-')] = e.short_name;
  }
  writeFileSync(join(CACHE, '_codes.json'), JSON.stringify(codes));
  rmSync(tmp, { recursive: true, force: true });
  console.log(`Готово: ${n} эмодзи в ${CACHE}`);
}

// имя файла по эмодзи-символу: 🔥 -> fire (таблица кодов _codes.json в кэше)
const codeOf = s => [...s].map(c => c.codePointAt(0).toString(16)).filter(h => h !== 'fe0f').join('-');
let byCode = null;
function nameFor(arg) {
  if (/^[\x20-\x7e]+$/.test(arg)) return arg.replace(/\.png$/, '');
  if (!byCode) {
    byCode = {};
    const metaFile = join(CACHE, '_codes.json');
    if (existsSync(metaFile)) byCode = JSON.parse(readFileSync(metaFile, 'utf8'));
  }
  return byCode[codeOf(arg)] || arg;
}

const args = process.argv.slice(2);
if (!args.length) { console.log(readFileSync(fileURLToPath(import.meta.url), 'utf8').split('\n').slice(1, 8).join('\n')); process.exit(0); }
if (!existsSync(CACHE) || readdirSync(CACHE).length < 100) download();

if (args[0] === '--find') {
  const q = (args[1] || '').toLowerCase();
  const hits = readdirSync(CACHE).filter(f => f.endsWith('.png') && f.includes(q)).map(f => f.slice(0, -4));
  console.log(hits.length ? hits.join('  ') : 'ничего не нашлось');
  process.exit(0);
}

const reel = resolve(args[0]);
if (!existsSync(reel)) { console.error('Нет папки ролика: ' + reel); process.exit(1); }
const out = join(reel, 'assets', 'emoji-apple');
mkdirSync(out, { recursive: true });
let bad = 0;
for (const a of args.slice(1)) {
  const name = nameFor(a);
  const src = join(CACHE, name + '.png');
  if (!existsSync(src)) { console.error(`✗ нет «${a}». Поищи: --find ${name.split(/[-_]/)[0]}`); bad++; continue; }
  cpSync(src, join(out, name + '.png'));
  console.log(`✓ assets/emoji-apple/${name}.png`);
}
process.exit(bad ? 1 : 0);
