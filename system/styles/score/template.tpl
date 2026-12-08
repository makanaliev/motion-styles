<!doctype html>
<html lang="ru"><head><meta charset="utf-8">
<script src="assets/gsap.min.js"></script>
<style>
@font-face{font-family:JBM;src:url('assets/fonts/JetBrainsMono.ttf')}
@font-face{font-family:Unb;src:url('assets/fonts/Unbounded.ttf')}
@font-face{font-family:Onest;src:url('assets/fonts/Onest.ttf')}
:root{--bg:#0a0908;--ember:#ff5a1f;--red:#e3261c;--ink:#f4efe9;--mute:#6f625b}
html,body{margin:0;background:var(--bg)}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;background:var(--bg);font-family:Onest,sans-serif;color:var(--ink)}
#bg{position:absolute;left:-120px;top:-120px;width:1320px;height:2160px;background:
 radial-gradient(ellipse 60% 30% at 50% 40%,rgba(255,90,31,.13),transparent 70%),
 radial-gradient(circle,#2a201b 1.6px,transparent 1.9px) 0 0/54px 54px}
#world{position:absolute;left:0;top:0;width:1080px;height:1920px}
#cam{position:absolute;left:0;top:240px;width:1080px;height:1920px;perspective:1500px;perspective-origin:540px 780px}
#air{position:absolute;left:0;top:0;width:1080px;height:1920px;perspective:1200px;perspective-origin:540px 1000px;pointer-events:none}
#scr{position:absolute;left:0;top:0;width:1080px;height:1920px;perspective:1100px;perspective-origin:540px 1250px}
.p{position:absolute;left:0;top:0;will-change:transform,opacity;transform-origin:50% 50%}
.a{position:absolute;left:0;top:0;transform-origin:50% 50%}
.mono{font-family:JBM;white-space:nowrap}
.unb{font-family:Unb;font-weight:700;white-space:nowrap}
/* редактор */
.edw{background:linear-gradient(160deg,#1b1411,#100c0a);border:2px solid #4a3a33;border-radius:26px;box-shadow:0 40px 120px rgba(0,0,0,.8),0 0 90px rgba(255,90,31,.14);overflow:hidden}
.ln{font-family:JBM;color:#c9bcb4;white-space:nowrap;font-size:30px;line-height:40px;height:40px}
.gt{font-family:JBM;color:#4a3d37;font-size:24px;line-height:40px;height:40px;text-align:right;width:44px}
.ch{font-family:JBM;font-size:44px;line-height:60px;height:60px;width:26.4px;text-align:center}
.dm{width:20px;height:20px;background:#ff5a1f;border-radius:3px}
.tl{height:2px;background:#3b2f2a}
.tk{font-family:JBM;font-size:22px;color:#6f625b;white-space:nowrap}
/* кадры плёнки */
.frm{border:3px solid #ff5a1f;border-radius:16px;background:radial-gradient(ellipse 80% 50% at 50% 45%,#2d170f,#120e0c 70%);overflow:hidden;box-sizing:border-box}
.frm b{position:absolute;left:50%;top:50%;width:70px;height:70px;margin:-35px 0 0 -35px;background:#ff5a1f;transform:rotate(45deg);border-radius:8px;opacity:.9}
.frm i{position:absolute;left:18px;right:18px;bottom:48px;height:5px;background:#4a3a33;border-radius:3px}
.frm u{position:absolute;left:16px;top:14px;font:600 22px JBM;color:#c9bcb4;text-decoration:none}
.perf{height:26px;background:repeating-linear-gradient(90deg,transparent 0 20px,#3a2c26 20px 44px);border-radius:4px}
/* файл и плеер */
.fpw{background:#120e0c;border:3px solid #ff5a1f;overflow:hidden;box-sizing:border-box;box-shadow:0 40px 100px rgba(0,0,0,.7)}
.fl{position:absolute;left:0;top:0;width:100%;height:100%;background:linear-gradient(160deg,#241712,#120e0c)}
.fl .fold{position:absolute;right:0;top:0;width:70px;height:70px;background:linear-gradient(225deg,#0a0908 50%,#4a3a33 50%)}
.fl .mp{position:absolute;left:0;right:0;top:28%;text-align:center;font:700 96px Unb;color:#ff5a1f;text-shadow:0 0 40px rgba(255,90,31,.4)}
.fl .nm{position:absolute;left:0;right:0;bottom:40px;text-align:center;font:500 30px JBM;color:#f4efe9}
.inr{position:absolute;left:50%;top:50%;width:520px;height:924px;margin:-462px 0 0 -260px;transform-origin:50% 50%;background:radial-gradient(ellipse 80% 50% at 50% 45%,#2a1610,#120e0c 70%)}
.inr .lay{position:absolute;inset:0}
.mcode{position:absolute;left:0;right:0;top:420px;text-align:center;font-family:JBM;font-size:36px;white-space:pre}
.mul{position:absolute;left:100px;top:478px;width:320px;height:6px;border-radius:3px;background:#ff5a1f}
.mtr{position:absolute;left:36px;right:36px;height:3px;background:#4a3a33}
.mtn{position:absolute;height:16px;border-radius:8px;top:-7px}
.mfr{position:absolute;top:350px;width:130px;height:230px;border:3px solid #ff5a1f;border-radius:10px;background:#1a110e}
.plb{position:absolute;left:200px;top:402px;width:120px;height:120px;border-radius:60px;background:rgba(255,90,31,.92);box-shadow:0 0 60px rgba(255,90,31,.6)}
.plb:after{content:"";position:absolute;left:46px;top:34px;border-left:42px solid #fff;border-top:26px solid transparent;border-bottom:26px solid transparent}
.pbar{position:absolute;left:40px;top:840px;width:440px;height:8px;border-radius:4px;background:#3a2e29;overflow:hidden}
.pfill{height:100%;width:0;background:#ff5a1f}
.cov{width:220px;height:391px;border-radius:16px;overflow:hidden;box-shadow:0 30px 60px rgba(0,0,0,.65);border:2px solid rgba(255,255,255,.14);background:#141010}
.cov img{width:100%;height:100%;object-fit:cover;display:block}
#pill{box-sizing:border-box;display:flex;align-items:center;justify-content:center;gap:22px;border-radius:60px;background:rgba(255,255,255,.07);border:1.5px solid rgba(255,255,255,.3);box-shadow:inset 0 1px 0 rgba(255,255,255,.25),0 30px 80px rgba(0,0,0,.6);font-weight:700;font-size:48px;white-space:nowrap}
#pill i{width:26px;height:26px;border-radius:13px;background:#ff5a1f;box-shadow:0 0 24px #ff5a1f}
#head{background:#17110f;border:2px solid #3a2c26;border-radius:44px;box-shadow:0 40px 100px rgba(0,0,0,.7)}
#ava{position:absolute;left:46px;top:70px;width:180px;height:180px;border-radius:90px;background:#2a201c;display:flex;align-items:center;justify-content:center}
#ava img{width:110px;height:110px}
.sk{position:absolute;height:28px;border-radius:14px;background:#3a2e29}
#link{position:absolute;left:270px;top:200px;font-size:46px;font-weight:600;color:#ffb08a;white-space:nowrap}
#lul{position:absolute;left:270px;top:262px;width:230px;height:6px;border-radius:3px;background:#ff5a1f;transform-origin:0 50%}
#tg svg{width:100%;height:100%}
#tglow{border-radius:50%;background:radial-gradient(circle,rgba(255,90,31,.38),transparent 65%)}
/* плашки */
.slab{background:#ff5a1f;color:#0a0908;text-align:center;font-family:Unb;font-weight:700;white-space:nowrap}
.cr{position:absolute;width:26px;height:26px;border:5px solid #f4efe9}
/* субтитры */
.ph{position:absolute;left:0;width:1080px;display:none;transform-origin:50% 50%}
.sl{display:flex;justify-content:center;align-items:center;gap:.36em;white-space:nowrap;font-family:Unb;font-weight:700;color:#f4efe9;text-shadow:0 4px 24px rgba(0,0,0,.8)}
.w{position:relative;display:inline-block;opacity:0}
.w .r{visibility:hidden}
.w .s{position:absolute;left:0;top:0;white-space:nowrap}
.w.k{background:#ff5a1f;padding:.04em .28em;margin:0 .06em;color:#0a0908;text-shadow:none;box-shadow:0 14px 40px rgba(255,90,31,.35)}
.w.k .s{left:.28em;top:.04em;color:#0a0908}
.w.k i{position:absolute;width:.2em;height:.2em;border:3px solid #f4efe9;box-sizing:border-box}
/* HUD */
.hd{position:absolute;white-space:nowrap;font-family:JBM;font-size:26px;color:#6f625b;letter-spacing:1px}
.hd b{color:#f4efe9;font-weight:500}
.cn{position:absolute;width:64px;height:64px;border:3px solid #8a7a72;box-sizing:border-box}
.bdg{position:absolute;border:2px solid #6f625b;font:500 20px JBM;color:#8a7a72;letter-spacing:2px;padding:10px 12px;white-space:nowrap}
.bdg:before,.bdg:after{content:"";position:absolute;width:8px;height:8px;background:#0a0908}
.xh{position:absolute;width:34px;height:34px}
.xh:before{content:"";position:absolute;left:16px;top:0;width:2px;height:34px;background:#6f625b}
.xh:after{content:"";position:absolute;left:0;top:16px;width:34px;height:2px;background:#6f625b}
#grain{position:absolute;left:-256px;top:-256px;width:1592px;height:2432px;background:url('assets/grain.png');opacity:.16;mix-blend-mode:overlay;pointer-events:none}
#vig{position:absolute;inset:0;background:radial-gradient(ellipse 85% 70% at 50% 48%,transparent 52%,rgba(0,0,0,.82));pointer-events:none}
#flare{position:absolute;left:0;top:0;width:900px;height:900px;border-radius:50%;background:radial-gradient(circle,rgba(255,150,90,.55),rgba(255,90,31,.15) 38%,transparent 66%);mix-blend-mode:screen;pointer-events:none}
#streak{position:absolute;left:0;top:0;width:1400px;height:6px;background:linear-gradient(90deg,transparent,rgba(255,170,120,.9),transparent);mix-blend-mode:screen;pointer-events:none}
#fade{position:absolute;inset:0;background:#000;opacity:0;pointer-events:none}

/* глубина: код, частицы, плашки в воздухе */
#bgc{position:absolute;inset:0;overflow:hidden}
.cc{position:absolute;left:0;top:0;font-family:JBM;white-space:pre;color:#ffb08a;will-change:transform}
#spot{position:absolute;left:0;top:0;width:1400px;height:1400px;border-radius:50%;background:radial-gradient(circle,rgba(255,110,50,.07),rgba(255,90,31,.02) 45%,transparent 70%)}
#iflash{position:absolute;inset:0;background:#ff5a1f;opacity:0;pointer-events:none}
.pt{position:absolute;left:0;top:0;border-radius:50%;will-change:transform,opacity}
.tgw{position:absolute;left:0;top:0;display:none;will-change:transform}
.tgw .sh{position:absolute;left:0;top:0;background:rgba(0,0,0,.8);border-radius:16px}
.tgw .bd{position:absolute;left:0;top:0;font-family:Unb;font-weight:700;white-space:nowrap;text-align:center;border-radius:12px;box-sizing:border-box}
.tgw .bd.o{background:#ff5a1f;color:#0a0908;box-shadow:0 0 40px rgba(255,90,31,.35),inset 0 2px 0 rgba(255,255,255,.35)}
.tgw .bd.d{background:#1b1411;color:#ff8a5c;border:2px solid #ff5a1f;box-shadow:0 0 30px rgba(255,90,31,.25),inset 0 1px 0 rgba(255,255,255,.12)}
.scan{position:absolute;left:0;top:0;height:3px;background:linear-gradient(90deg,transparent,rgba(255,140,90,.55),transparent)}
.tkr{position:absolute;left:0;top:0;background:repeating-linear-gradient(90deg,#4a3d37 0 2px,transparent 2px 18px)}
.wvc{background:#141110;border:2px solid #3a2c26;border-radius:24px;box-shadow:0 30px 80px rgba(0,0,0,.7),0 0 60px rgba(255,90,31,.12);overflow:hidden;box-sizing:border-box}
.wvb{position:absolute;width:8px;height:64px;border-radius:4px;background:#ff5a1f;transform-origin:50% 50%}
.sk{overflow:hidden}
.sk:after{content:"";position:absolute;inset:0;background:linear-gradient(90deg,transparent,rgba(255,255,255,.14),transparent);transform:translateX(var(--sw,-100%))}
</style></head>
<body>
<div id="main" data-composition-id="main" data-start="0" data-duration="__DUR__" data-width="1080" data-height="1920">
  <div id="bg"></div>
  <div id="spot"></div>
  <div id="bgc"><div class="cc" id="cc0"></div><div class="cc" id="cc1"></div><div id="pb"></div><div class="cc" id="cc2"></div></div>
  <div id="iflash"></div>
  <svg width="0" height="0" style="position:absolute"><filter id="fx" x="-5%" y="-3%" width="110%" height="106%" color-interpolation-filters="sRGB">
    <feGaussianBlur in="SourceGraphic" id="fxb" stdDeviation="0 0" result="b"/>
    <feColorMatrix in="b" type="matrix" values="1 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0" result="r"/>
    <feColorMatrix in="b" type="matrix" values="0 0 0 0 0  0 1 0 0 0  0 0 0 0 0  0 0 0 1 0" result="g"/>
    <feColorMatrix in="b" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 1 0 0  0 0 0 1 0" result="bl"/>
    <feOffset in="r" id="fxr" dx="0" dy="0" result="r2"/>
    <feOffset in="bl" id="fxl" dx="0" dy="0" result="b2"/>
    <feBlend in="r2" in2="g" mode="screen" result="rg"/>
    <feBlend in="rg" in2="b2" mode="screen"/>
  </filter></svg>
  <div id="world">
    <div id="cam"></div>
    <div id="scr"></div>
    <div id="air"></div>
  </div>
  <div id="pf2" style="position:absolute;inset:0;pointer-events:none"></div>
  <div id="flare"></div>
  <div id="streak"></div>
  <div id="hud"></div>
  <div id="vig"></div>
  <div id="grain"></div>
  <div id="fade"></div>
  <audio id="vo" class="clip" src="assets/voice_cut.wav" data-start="0" data-duration="__VDUR__" data-track-index="5" data-volume="0.96"></audio>
  <audio id="fx" class="clip" src="assets/sfx_mix.wav" data-start="0" data-duration="__DUR__" data-track-index="6" data-volume="1"></audio>
</div>
<script>
const C = __C__;
const W = __W__;
const DUR = __DUR__;
const AMP = __AMP__;
const amp = t => AMP[Math.min(AMP.length - 1, Math.max(0, Math.round(t * 60)))];
// ---------- помощники: всё зависит только от t ----------
const cl = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const lerp = (a, b, p) => a + (b - a) * p;
const seg = (t, a, b) => cl((t - a) / (b - a));
const eIO = p => p < .5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2;
const eOut = p => 1 - Math.pow(1 - p, 3);
const eIn = p => p * p * p;
const eBack = p => { const c = 1.7, c3 = c + 1; return 1 + c3 * Math.pow(p - 1, 3) + c * Math.pow(p - 1, 2); };
const $ = id => document.getElementById(id);
const pad = (n, k) => String(Math.max(0, Math.floor(n))).padStart(k, '0');
const hash = n => { n = Math.imul(n ^ 61, 1) ^ (n >>> 16); n = (n + (n << 3)) | 0; n = Math.imul(n, 0x27d4eb2d); n = n ^ (n >>> 15); return (n >>> 0) / 4294967296; };
const mk = (cls, par, html) => { const d = document.createElement('div'); d.className = cls; if (html) d.innerHTML = html; par.appendChild(d); return d; };
const sz = (el, w, h) => { el._w = w; el._h = h; el.style.width = w + 'px'; el.style.height = h + 'px'; return el; };
// положение внутри плоскости (центр x,y), размеры задаются числами, DOM не измеряем
function q(el, x, y, s = 1, o = 1, r = 0) {
  el.style.transform = `translate(${x - el._w / 2}px,${y - el._h / 2}px) rotate(${r}deg) scale(${s})`;
  el.style.opacity = o;
}
// плоскость в 3D-сцене (перспектива задана у родителя)
function pl(el, x, y, o) {
  const z = o.z || 0, rx = o.rx || 0, ry = o.ry || 0, rz = o.rz || 0, s = o.s == null ? 1 : o.s, op = o.op == null ? 1 : o.op, bl = o.bl || 0;
  el.style.transform = `translate3d(${x - el._w / 2}px,${y - el._h / 2}px,${z}px) rotateX(${rx}deg) rotateY(${ry}deg) rotateZ(${rz}deg) scale(${s})`;
  el.style.opacity = op;
  el.style.visibility = op <= 0.003 ? 'hidden' : 'visible';
  el.style.filter = bl > 0.05 ? `blur(${bl.toFixed(2)}px)` : 'none';
}
let K = { x: 0, y: 0, z: 0, yaw: 0, pitch: 0 };
function pc(el, x, y, o) {   // плоскость + движение камеры
  const p = o.par == null ? 1 : o.par;
  pl(el, x + K.x * p, y + K.y * p, Object.assign({}, o, { z: (o.z || 0) + K.z, ry: (o.ry || 0) + K.yaw, rx: (o.rx || 0) + K.pitch }));
}
function extr(n, c1, c2, dx, dy) {  // выдавливание: слои тени
  const a = [];
  for (let i = 1; i <= n; i++) a.push(`${(dx * i).toFixed(1)}px ${(dy * i).toFixed(1)}px 0 ${i < n / 2 ? c1 : c2}`);
  return a.join(',');
}
const CAM = $('cam'), SCR = $('scr'), HUD = $('hud');
// ---------- геометрия сцен ----------
const CODE = 'video = scene(time)';
const CH = 26.4, MY = 380, X0 = 450 - CODE.length * CH / 2;
const TX0 = 230, TXW = 620, TX1 = TX0 + TXW, ROWS = [250, 340, 430, 520];
const XD = i => TX0 + 14 + (i + 0.5) * (TXW - 28) / CODE.length;
const EXTRA = [[260, 380, 520, 690, 800], [300, 560, 750], [240, 470, 640, 830]];
const COL = i => (i >= 8 && i <= 12) ? '#ff5a1f' : (i === 6 ? '#8a7a72' : (i >= 13 ? '#c9bcb4' : '#f4efe9'));
const Y0 = 780;
const NF = 10, FS = 290, FW = 250, FH = 444, FWL = 1500, FHL = 560;
const WRAP = NF * FS, WL = 750 - WRAP / 2;
const COVERS = ['red-grid', 'dark-glass', 'soft-paper', 'ember-glass', 'live-code', 'weave', 'ios-glass'];
const COVDIR = 'assets/covers/';
// ---------- дальний фон: код на трёх глубинах (всего 60 строк) ----------
const TOK = ['scene(time)', 'frame += 1', 'camera.move(x, y)', 'for k in range(60):', 'render(video)', 'keyframe(0.0)', 'ease = "power3"', 'rotate(z=12)', 'light.pulse()', 'def update(t):', 'return frame', 'fps = 60', 'tracks[3].add(note)', 'style.load("score")', 'ms.preview()', 'x = lerp(a, b, t)', 'if hit: flash()', 'draw(letter)', 'timeline.seek(t)', 'out.write(png)', 'import motion_styles', 'W, H = 1080, 1920', 'for note in score:', 'camera.fov = 50', 'blur(radius=4)'];
function codeText(n, seed, w) {
  const a = [];
  for (let i = 0; i < n; i++) {
    const ind = '  '.repeat(Math.floor(hash(seed * 977 + i * 13 + 1) * 3));
    const t1 = ind + TOK[Math.floor(hash(seed * 977 + i * 13 + 2) * TOK.length)];
    const t2 = TOK[Math.floor(hash(seed * 977 + i * 13 + 3) * TOK.length)];
    a.push(t1.padEnd(w) + t2);
  }
  return a.join('\n');
}
const CCL = [
  { el: $('cc0'), n: 32, fs: 20, w: 44, x: 30, par: 0.3, sp: 12, bl: 5, op: 0.09 },
  { el: $('cc1'), n: 36, fs: 24, w: 36, x: 200, par: 0.7, sp: 22, bl: 2.5, op: 0.11 },
  { el: $('cc2'), n: 40, fs: 28, w: 30, x: 80, par: 1.3, sp: 34, bl: 0.8, op: 0.12 },
];
CCL.forEach((L, i) => { L.el.textContent = codeText(L.n, i + 1, L.w); L.el.style.fontSize = L.fs + 'px'; L.el.style.lineHeight = '80px'; L.el.style.filter = `blur(${L.bl}px)`; L.el.style.opacity = L.op; });
// ---------- частицы (64) ----------
const PT = [];
for (let i = 0; i < 64; i++) {
  const d = i < 28 ? 0 : (i < 50 ? 1 : 2);
  const size = d === 0 ? 3 + hash(i * 7 + 6) * 2 : d === 1 ? 5 + hash(i * 7 + 6) * 3 : 9 + hash(i * 7 + 6) * 6;
  const el = mk('pt', d === 2 ? $('pf2') : $('pb'));
  el.style.width = el.style.height = size.toFixed(1) + 'px';
  el.style.background = hash(i * 7 + 8) > 0.55 ? '#ffd0b0' : '#ff7a3c';
  el.style.filter = `blur(${[1.2, 0.5, 4][d]}px)`;
  PT.push({ el, d, size, x0: hash(i * 7 + 1) * 1200 - 60, y0: hash(i * 7 + 2) * 2200, ph: hash(i * 7 + 3) * 6.28, fq: 0.3 + hash(i * 7 + 4) * 0.8, ang: hash(i * 7 + 5) * 6.28, par: [0.3, 0.8, 1.7][d], sp: [10, 22, 46][d], opa: [0.45, 0.65, 0.4][d] });
}
function parts(t) {
  PT.forEach(P => {
    let y = (((P.y0 - P.sp * t) % 2200) + 2200) % 2200 - 140;
    let x = P.x0 + Math.sin(t * P.fq + P.ph) * 24 - K.x * P.par * 0.8;
    let bs = 0;
    HITS.forEach(([h]) => { const dd = t - h; if (dd >= 0 && dd < 2.2) { const e = (1 - Math.exp(-dd * 10)) * Math.exp(-dd * 1.6); bs += e; x += Math.cos(P.ang) * e * 620 * (0.5 + P.d * 0.4); y += Math.sin(P.ang) * e * 620 * (0.5 + P.d * 0.4); } });
    const op = Math.min(1, P.opa * (0.65 + 0.35 * Math.sin(t * 2.2 + P.ph * 3)) * (1 + bs * 1.6));
    P.el.style.transform = `translate(${x.toFixed(1)}px,${y.toFixed(1)}px) scale(${(1 + bs * 2).toFixed(2)})`;
    P.el.style.opacity = op.toFixed(3);
  });
}
// ---------- плашки, висящие в воздухе ----------
// [текст, вход, выход, откуда x,y, где x,y, rz, rx, ry, размер, вид (o/d), z]
const TAGS_DEF = [
  ['scene', 1.6, 3.7, 560, 1000, 240, 740, -6, 8, 10, 42, 'o', 90],
  ['time', 2.1, 3.7, 740, 1000, 830, 790, 5, 6, -10, 40, 'd', 60],
  ['60 к/с', 2.6, 3.8, 700, 1000, 700, 1290, -4, -6, -8, 38, 'o', 110],
  ['буква', C.dorozh - 0.9, 6.7, 300, 880, 190, 700, -5, 8, 10, 38, 'o', 90],
  ['форма', C.dorozh - 0.65, 6.7, 700, 960, 880, 690, 5, 6, -10, 38, 'd', 60],
  ['камера', C.dorozh - 0.4, 6.7, 300, 1000, 180, 1340, -4, -6, 10, 36, 'd', 100],
  ['свет', C.dorozh - 0.15, 6.7, 700, 1080, 880, 1330, 6, -6, -9, 38, 'o', 70],
  ['кадр', C.kadr + 0.15, C.sobir, 540, 1000, 190, 690, -6, 8, 10, 40, 'o', 100],
  ['3600', C.n60 + 0.55, C.sobir, 540, 1000, 880, 1340, 5, -6, -10, 40, 'd', 80],
  ['output.mp4', C.sobir + 0.4, C.eto - 0.1, 540, 1000, 230, 700, -5, 7, 10, 32, 'o', 100],
  ['1080×1920', C.vot - 0.15, C.eto - 0.1, 540, 1000, 860, 740, 5, 6, -10, 30, 'd', 70],
  ['H.264', C.gotov + 0.2, C.eto - 0.1, 540, 1000, 850, 1400, -4, -6, -9, 32, 'o', 90],
  ['новый', C.noviy - 0.4, C.kazhdyi, 540, 790, 250, 720, -6, 8, 10, 44, 'o', 100],
  ['стиль', C.stil, C.kazhdyi, 540, 790, 840, 700, 5, 6, -10, 38, 'd', 60],
  ['+1 стиль', C.dobav, C.plagin + 0.1, 540, 1240, 820, 1010, 5, -6, -8, 36, 'o', 100],
  ['plugin', C.plagin + 0.15, C.telegram + 0.1, 540, 1150, 190, 680, -6, 8, 10, 38, 'o', 90],
  ['t.me/…', C.ssylke, C.telegram + 0.3, 440, 880, 880, 1090, 5, 6, -10, 36, 'd', 80],
  ['ссылка', C.ssylke + 0.1, C.telegram + 0.3, 440, 880, 200, 1330, -4, -6, 9, 36, 'o', 70],
  ['канал', C.telegram + 0.1, DUR + 1, 540, 1170, 860, 1010, 5, 6, -10, 40, 'o', 100],
];
const AIR = $('air');
const ICON = { 'scene': 'assets/emoji/clapper_board.png', 'кадр': 'assets/emoji/film_frames.png', 'output.mp4': 'assets/emoji/movie_camera.png', '+1 стиль': 'assets/emoji/sparkles.png', 't.me/…': 'assets/emoji/link.png' };
const TGS = TAGS_DEF.map((d, i) => {
  const [txt, t0, t1, fx, fy, x, y, rz, rx, ry, fs, kind, z] = d;
  const ic = ICON[txt], w = Math.round(txt.length * fs * 0.8 + 48 + (ic ? fs * 1.3 : 0)), h = Math.round(fs * 1.75);
  const g = mk('tgw', AIR); const sh = mk('sh', g); const bd = mk('bd ' + kind, g, ic ? `<img src="${ic}" style="height:${Math.round(fs * 1.15)}px;vertical-align:-${Math.round(fs * 0.25)}px;margin-right:${Math.round(fs * 0.3)}px">${txt}` : txt);
  [sh, bd].forEach(e => { e.style.width = w + 'px'; e.style.height = h + 'px'; });
  bd.style.fontSize = fs + 'px'; bd.style.lineHeight = h + 'px';
  sh.style.filter = 'blur(18px)';
  return { g, sh, bd, t0, t1, fx, fy, x, y, rz, rx, ry, z, w, h, ph: hash(i * 11 + 4) * 6.28, on: false };
});
function tags(t) {
  TGS.forEach(T => {
    if (t < T.t0 - 0.01 || t > T.t1 + 0.4) { if (T.on) { T.g.style.display = 'none'; T.on = false; } return; }
    if (!T.on) { T.g.style.display = 'block'; T.on = true; }
    const a = t - T.t0, pin = seg(a, 0, 0.5), po = eIn(seg(t, T.t1, T.t1 + 0.35)), mv = eOut(pin), dd = seg(a, 0.3, 1);
    const x = lerp(T.fx, T.x, mv) + Math.sin(t * 0.9 + T.ph) * 12 * dd + K.x * 1.1;
    const y = lerp(T.fy, T.y, mv) + Math.sin(t * 0.7 + T.ph * 1.7) * 16 * dd + K.y * 1.1;
    const sc = lerp(0.25, 1, eBack(pin)) * (1 + 0.35 * po);
    const z = T.z + K.z + 40 * Math.sin(t * 0.6 + T.ph);
    const bl = (1 - eOut(seg(a, 0, 0.3))) * 8 + po * 10;
    const rz = T.rz + 3 * Math.sin(t * 0.8 + T.ph) - (1 - mv) * 40;
    const rx = T.rx + 4 * Math.sin(t * 0.55 + T.ph * 2), ry = T.ry + 5 * Math.sin(t * 0.65 + T.ph);
    T.g.style.transform = `translate3d(${(x - T.w / 2).toFixed(1)}px,${(y - T.h / 2).toFixed(1)}px,${z.toFixed(0)}px)`;
    T.g.style.opacity = (Math.min(1, a / 0.1) * (1 - po)).toFixed(3);
    T.bd.style.transform = `perspective(900px) rotateX(${rx.toFixed(2)}deg) rotateY(${ry.toFixed(2)}deg) rotateZ(${rz.toFixed(2)}deg) scale(${sc.toFixed(3)})`;
    T.bd.style.filter = bl > 0.05 ? `blur(${bl.toFixed(1)}px)` : 'none';
    const hov = 36 + 10 * Math.sin(t * 0.7 + T.ph * 1.7);
    T.sh.style.transform = `translate(${(-ry * 1.2 + 6).toFixed(1)}px,${(hov * sc).toFixed(1)}px) rotate(${rz.toFixed(2)}deg) scale(${(sc * 0.92).toFixed(3)})`;
    T.sh.style.opacity = 0.65;
  });
}
// ---------- волна голоса + плашка рендера ----------
const WVN = 60;
const WV = sz(mk('p wvc', CAM), 900, 160);
const wvL = mk('hd', WV); wvL.style.cssText += ';left:30px;top:16px;font-size:24px;color:#f4efe9';
const wvR = mk('hd', WV); wvR.style.cssText += ';right:30px;top:16px;font-size:22px;text-align:right';
const wvT = mk('', WV); wvT.style.cssText = 'position:absolute;left:30px;right:30px;top:56px;height:6px;border-radius:3px;background:#3a2e29;overflow:hidden';
const wvF = mk('', wvT); wvF.style.cssText = 'height:6px;width:0;background:#ff5a1f;box-shadow:0 0 14px #ff5a1f';
const WB = [];
for (let k = 0; k < WVN; k++) { const b = mk('wvb', WV); b.style.left = (30 + k * 14) + 'px'; b.style.top = (84 + 0) + 'px'; WB.push(b); }
function wave(t) {
  const p = seg(t, C.sobir, C.gotov - 0.05), fin = t >= C.gotov - 0.05;
  wvL.textContent = fin ? 'ГОТОВО 100% ✓' : 'РЕНДЕР ' + pad(100 * p, 3) + '%';
  wvR.textContent = fin ? 'ГОЛОС ●' : 'КАДР ' + pad(1 + 3599 * p, 4);
  wvF.style.width = (100 * (fin ? 1 : p)) + '%';
  WB.forEach((b, k) => { const a = amp(t - (WVN - 1 - k) * 0.022); b.style.transform = `scaleY(${(0.07 + 0.93 * a).toFixed(3)})`; b.style.opacity = (0.35 + 0.65 * k / WVN).toFixed(2); });
}


// ---------- S1/S2: редактор кода -> дорожки ----------
const ED = sz(mk('p edw', CAM), 900, 760);
const DL = ['import motion_styles as ms', 'style = ms.load("score")', 'fps = 60', 'W, H = 1080, 1920', 'camera = ms.Camera(fov=50)', '# сцена', '', 'ms.render(video, "output.mp4")', '# готово', 'if __name__ == "__main__":', '    ms.preview()', '', '# ...'];
const dlEls = [];
DL.forEach((s, i) => {
  const y = MY + (i - 6) * 54, bl = Math.abs(i - 6) * 1.5;
  const a = sz(mk('a ln', ED, s.replace(/&/g, '&amp;').replace(/</g, '&lt;')), 700, 40); a.style.filter = `blur(${bl}px)`; dlEls.push([a, y, i]);
  const g = sz(mk('a gt', ED, String(i + 1)), 44, 40); g.style.filter = `blur(${bl}px)`; dlEls.push([g, y, -1]);
});
const bar = sz(mk('a', ED), 900, 62); bar.style.cssText += ';border-bottom:2px solid #3a2c26;background:rgba(255,255,255,.03)';
['#ff5f57', '#febc2e', '#28c840'].forEach((c, i) => { const d = sz(mk('a', ED), 14, 14); d.style.background = c; d.style.borderRadius = '7px'; d.style.opacity = .85; d.style.left = (34 + i * 26 - 7) + 'px'; d.style.top = '24px'; });
const ttl1 = sz(mk('a mono', ED, 'score.py'), 300, 30), ttl2 = sz(mk('a mono', ED, 'timeline  0.0с — 3.0с'), 400, 30);
ttl1.style.cssText += ';font-size:24px;color:#8a7a72;text-align:center'; ttl2.style.cssText += ';font-size:24px;color:#ff8a5c;text-align:center';
const LET = [], DMS = [];
for (let i = 0; i < CODE.length; i++) {
  const s = sz(mk('a ch', ED, CODE[i]), CH, 60); s.style.color = COL(i); LET.push(s);
  const d = sz(mk('a dm', ED), 20, 20); DMS.push(d);
}
const ul = sz(mk('a', ED), 10, 5); ul.style.cssText += ';background:#ff5a1f;border-radius:3px';
const cur = sz(mk('a', ED), 4, 56); cur.style.background = '#ff5a1f';
const star = sz(mk('a', ED, '<svg viewBox="0 0 24 24" width="56" height="56"><path id="starp" fill="#D97757" d=""/></svg>'), 56, 56);
const names = ['буква', 'форма', 'камера', 'свет'];
const rowL = ROWS.map((y, k) => { const l = sz(mk('a tl', ED), 660, 2); const n = sz(mk('a tk', ED, names[k]), 150, 26); return [l, n]; });
const ticks = [0, 1, 2, 3].map(k => { const tk = sz(mk('a tk', ED, k + '.0с'), 60, 26); tk.style.textAlign = 'center'; const m = sz(mk('a', ED), 2, 14); m.style.background = '#4a3d37'; return [tk, m]; });
const xtra = EXTRA.map(arr => arr.map(x => sz(mk('a dm', ED), 20, 20)));
const scan = sz(mk('a scan', ED), 900, 3), tkr = sz(mk('a tkr', ED), 900, 12);
const phd = sz(mk('a', ED), 3, 420); phd.style.cssText += ';background:rgba(255,255,255,.9);box-shadow:0 0 18px rgba(255,150,100,.9)';
const phh = sz(mk('a', ED), 18, 18); phh.style.cssText += ';background:#fff;clip-path:polygon(0 0,100% 0,50% 100%)';

// ---------- S3: плёнка ----------
const FILM = sz(mk('p', CAM), FWL, FHL);
const perfs = [0, 1].map(j => sz(mk('a perf', FILM), 3000, 26));
const FR = [];
for (let k = 0; k < NF; k++) { const f = sz(mk('a frm', FILM, '<b></b><i></i><u>0001</u>'), FW, FH); FR.push({ el: f, u: f.querySelector('u'), b: f.querySelector('b') }); }
const kc = sz(mk('p mono', SCR), 700, 56); kc.style.cssText += ';font-size:40px;text-align:center;letter-spacing:3px';

// ---------- S4/S5: файл -> плеер -> карточка ----------
const FP = sz(mk('p fpw', CAM), 300, 400);
const FLY = mk('fl', FP, '<div class="fold"></div><div class="mp">MP4</div><div class="nm">output.mp4</div>');
const mini = [0, 1, 2].map(j => `<div class="mfr" style="left:${52 + j * 150}px"></div>`).join('');
const mtr = [0, 1, 2].map(j => `<div class="mtr" style="top:${400 + j * 70}px"><div class="mtn" style="left:${30 + j * 50}px;width:${160 - j * 24}px;background:${['#ff5a1f', '#ffb08a', '#e3261c'][j]}"></div><div class="mtn" style="left:${260 + j * 20}px;width:110px;background:${['#ff5a1f', '#ffb08a', '#e3261c'][j]}"></div></div>`).join('');
const INR = mk('inr', FP, `<div class="lay la"><div class="mcode"><span style="color:#f4efe9">video</span> <span style="color:#8a7a72">=</span> <span style="color:#ff5a1f">scene</span><span style="color:#c9bcb4">(time)</span></div><div class="mul"></div></div><div class="lay lb" style="opacity:0">${mtr}</div><div class="lay lc" style="opacity:0">${mini}</div><div class="plb"></div><div class="pbar"><div class="pfill"></div></div>`);
const mLa = INR.querySelector('.la'), mLb = INR.querySelector('.lb'), mLc = INR.querySelector('.lc'), mPlay = INR.querySelector('.plb'), mFill = INR.querySelector('.pfill');
const SLB = sz(mk('p unb', CAM, 'Score'), 400, 56); SLB.style.cssText += ';font-size:44px;color:#ff5a1f;text-align:center';
const covs = COVERS.map(n => { const c = sz(mk('p cov', CAM, `<img src="${COVDIR}${n}.jpg">`), 220, 391); return c; });
const PILL = sz(mk('p', CAM, '<i></i>Motion Styles'), 560, 120); PILL.id = 'pill';
const HEAD = sz(mk('p', CAM, '<div id="ava"><img src="assets/emoji/bust_in_silhouette.png"></div><div class="sk" style="left:270px;top:78px;width:330px"></div><div class="sk" style="left:270px;top:132px;width:480px;height:22px;background:#2c2320"></div><div id="link">t.me/…</div><div id="lul"></div>'), 900, 330); HEAD.id = 'head';
const lul = HEAD.querySelector('#lul'), link = HEAD.querySelector('#link');
const TGL = sz(mk('p', CAM), 560, 560); TGL.id = 'tglow';
const TG = sz(mk('p', CAM, '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="11.2" fill="#fff"/><path id="tgp" fill="#26A5E4" d=""/></svg>'), 300, 300); TG.id = 'tg';
const TL1 = sz(mk('p unb', CAM, 'Telegram-канал'), 1000, 70); TL1.style.cssText += ';font-size:54px;text-align:center';
const BGT = sz(mk('p unb', CAM, 'MOTION STYLES'), 900, 180); BGT.style.cssText += ';font-size:72px;line-height:180px;text-align:center;white-space:nowrap;color:#ff5a1f';
$('starp').setAttribute('d', 'm4.7144 15.9555 4.7174-2.6471.079-.2307-.079-.1275h-.2307l-.7893-.0486-2.6956-.0729-2.3375-.0971-2.2646-.1214-.5707-.1215-.5343-.7042.0546-.3522.4797-.3218.686.0608 1.5179.1032 2.2767.1578 1.6514.0972 2.4468.255h.3886l.0546-.1579-.1336-.0971-.1032-.0972L6.973 9.8356l-2.55-1.6879-1.3356-.9714-.7225-.4918-.3643-.4614-.1578-1.0078.6557-.7225.8803.0607.2246.0607.8925.686 1.9064 1.4754 2.4893 1.8336.3643.3035.1457-.1032.0182-.0728-.164-.2733-1.3539-2.4467-1.445-2.4893-.6435-1.032-.17-.6194c-.0607-.255-.1032-.4674-.1032-.7285L6.287.1335 6.6997 0l.9957.1336.419.3642.6192 1.4147 1.0018 2.2282 1.5543 3.0296.4553.8985.2429.8318.091.255h.1579v-.1457l.1275-1.706.2368-2.0947.2307-2.6957.0789-.7589.3764-.9107.7468-.4918.5828.2793.4797.686-.0668.4433-.2853 1.8517-.5586 2.9021-.3643 1.9429h.2125l.2429-.2429.9835-1.3053 1.6514-2.0643.7286-.8196.85-.9046.5464-.4311h1.0321l.759 1.1293-.34 1.1657-1.0625 1.3478-.8804 1.1414-1.2628 1.7-.7893 1.36.0729.1093.1882-.0183 2.8535-.607 1.5421-.2794 1.8396-.3157.8318.3886.091.3946-.3278.8075-1.967.4857-2.3072.4614-3.4364.8136-.0425.0304.0486.0607 1.5482.1457.6618.0364h1.621l3.0175.2247.7892.522.4736.6376-.079.4857-1.2142.6193-1.6393-.3886-3.825-.9107-1.3113-.3279h-.1822v.1093l1.0929 1.0686 2.0035 1.8092 2.5075 2.3314.1275.5768-.3218.4554-.34-.0486-2.2039-1.6575-.85-.7468-1.9246-1.621h-.1275v.17l.4432.6496 2.3436 3.5214.1214 1.0807-.17.3521-.6071.2125-.6679-.1214-1.3721-1.9246L14.38 17.959l-1.1414-1.9428-.1397.079-.674 7.2552-.3156.3703-.7286.2793-.6071-.4614-.3218-.7468.3218-1.4753.3886-1.9246.3157-1.53.2853-1.9004.17-.6314-.0121-.0425-.1397.0182-1.4328 1.9672-2.1796 2.9446-1.7243 1.8456-.4128.164-.7164-.3704.0667-.6618.4008-.5889 2.386-3.0357 1.4389-1.882.929-1.0868-.0062-.1579h-.0546l-6.3385 4.1164-1.1293.1457-.4857-.4554.0608-.7467.2307-.2429 1.9064-1.3114Z');
$('tgp').setAttribute('d', 'M11.944 0A12 12 0 0 0 0 12a12 12 0 0 0 12 12 12 12 0 0 0 12-12A12 12 0 0 0 12 0a12 12 0 0 0-.056 0zm4.962 7.224c.1-.002.321.023.465.14a.506.506 0 0 1 .171.325c.016.093.036.306.02.472-.18 1.898-.962 6.502-1.36 8.627-.168.9-.499 1.201-.82 1.23-.696.065-1.225-.46-1.9-.902-1.056-.693-1.653-1.124-2.678-1.8-1.185-.78-.417-1.21.258-1.91.177-.184 3.247-2.977 3.307-3.23.007-.032.014-.15-.056-.212s-.174-.041-.249-.024c-.106.024-1.793 1.14-5.061 3.345-.48.33-.913.49-1.302.48-.428-.008-1.252-.241-1.865-.44-.752-.245-1.349-.374-1.297-.789.027-.216.325-.437.893-.663 3.498-1.524 5.83-2.529 6.998-3.014 3.332-1.386 4.025-1.627 4.476-1.635z');

// ---------- плашки поверх (экранный слой) ----------
const SKOD = sz(mk('p slab', SCR, '<span style="position:relative;top:14px">КОДОМ</span>'), 780, 210);
SKOD.style.cssText += `;font-size:128px;line-height:150px;box-shadow:${extr(22, '#d4470f', '#8a2a08', 1, 1)},0 40px 80px rgba(0,0,0,.6)`;
['left:-14px;top:-14px;border-right:0;border-bottom:0', 'right:-14px;top:-14px;border-left:0;border-bottom:0', 'left:-14px;bottom:-14px;border-right:0;border-top:0', 'right:-14px;bottom:-14px;border-left:0;border-top:0'].forEach(s => { const c = mk('cr', SKOD); c.style.cssText = s; });
const N60 = sz(mk('p unb', SCR, '60'), 800, 300); N60.style.cssText += `;font-size:300px;line-height:300px;text-align:center;color:#ff5a1f;text-shadow:${extr(20, '#c2410c', '#6e2306', 0.7, 0.9)},0 40px 70px rgba(0,0,0,.6)`;
const L60 = sz(mk('p slab', SCR, '<span style="position:relative;top:3px">КАДРОВ В СЕКУНДУ</span>'), 600, 84); L60.style.cssText += ';font-size:44px;line-height:84px;box-shadow:0 12px 0 #8a2a08,0 30px 60px rgba(0,0,0,.6)';
['left:-12px;top:-12px;border-right:0;border-bottom:0', 'right:-12px;bottom:-12px;border-left:0;border-top:0'].forEach(s => { const c = mk('cr', L60); c.style.cssText = s; });

const CRN = ['left:-14px;top:-14px;border-right:0;border-bottom:0', 'right:-14px;top:-14px;border-left:0;border-bottom:0', 'left:-14px;bottom:-14px;border-right:0;border-top:0', 'right:-14px;bottom:-14px;border-left:0;border-top:0'];
function bigSlab(l1, l2, fs, w, h) {
  const e = sz(mk('p slab', SCR, `<div style="line-height:${Math.round(fs * 1.1)}px;padding-top:${Math.round(fs * 0.12)}px">${l1}<br>${l2}</div>`), w, h);
  e.style.cssText += `;font-size:${fs}px;box-shadow:${extr(22, '#d4470f', '#8a2a08', 1, 1)},0 50px 90px rgba(0,0,0,.65)`;
  CRN.forEach(c => { const x = mk('cr', e); x.style.cssText = c; });
  return e;
}
const SGV = bigSlab('ГОТОВОЕ', 'ВИДЕО', 112, 900, 310), SMS = bigSlab('MOTION', 'STYLES', 140, 900, 370);
function imp(el, t, h, hold, y, rz, rx, ry, up = 0) {
  const a = t - h, pin = seg(a, -0.02, 0.3), po = eIn(seg(a, hold, hold + 0.3)), k = 1 - eOut(pin);
  pl(el, 540, y - up * po, { s: lerp(1, 2.8, k) * (1 - po * (up ? 0.55 : 0.3)), ry: ry * (1 - 0.5 * pin) + 18 * k, rx, rz: rz + 6 * k, z: -po * 650, bl: k * 26 + po * 12, op: (a > -0.02 ? 1 : 0) * (1 - po) });
}
// ---------- субтитры ----------
const DISP = { 5: 'КЛОД', 18: '—', 52: 'ТЕЛЕГРАМ-КАНАЛЕ' };
const wtxt = i => DISP[i] || W[i].text.toUpperCase().replace(/[,.]+$/, '');
// фразы: строки из индексов слов, ключевые слова, момент ухода
const PH_DEF = [
  { L: [[0, 1], [2, 3, 4]], K: [4] },
  { L: [[5, 6, 7]], K: [5] },
  { L: [[9, 10], [11, 12], [13, 14, 15]], K: [13, 15] },
  { L: [[16, 17], [18, 19, 20]], K: [17, 20], ex: C.n60 - 0.02 },
  { L: [[25, 26], [27, 28], [29, 30]], K: [29, 30] },
  { L: [[31, 32, 33], [34, 35, 36], [37, 38]], K: [33, 37, 38] },
  { L: [[39, 40, 41], [42, 43, 44]], K: [43] },
  { L: [[45, 46, 47], [48, 49, 50], [51, 52]], K: [49, 50, 52], ex: DUR - 0.9 },
];
const SUBY = 430;
const PH = PH_DEF.map((D, pi) => {
  const first = D.L[0][0], last = D.L[D.L.length - 1][D.L[D.L.length - 1].length - 1];
  let fs = 64;
  D.L.forEach(line => { const chars = line.reduce((a, i) => a + wtxt(i).length, 0) + line.length - 1; const keys = line.filter(i => D.K.includes(i)).length; fs = Math.min(fs, (880 - keys * 44) / (chars * 0.92)); });
  fs = Math.floor(fs);
  const lh = Math.round(fs * 1.42), H = lh * D.L.length;
  const el = mk('ph', SCR); el.style.top = (SUBY - H / 2) + 'px'; el.style.height = H + 'px'; el.style.fontSize = fs + 'px'; el.style.lineHeight = lh + 'px';
  const words = [];
  D.L.forEach(line => {
    const ln = mk('sl', el); ln.style.height = lh + 'px';
    line.forEach(i => {
      const k = D.K.includes(i), str = wtxt(i);
      const w = mk('w' + (k ? ' k' : ''), ln, `<span class="r">${str}</span><span class="s"></span>`);
      if (k) { ['left:-.12em;top:-.12em;border-right:0;border-bottom:0', 'right:-.12em;top:-.12em;border-left:0;border-bottom:0', 'left:-.12em;bottom:-.12em;border-right:0;border-top:0', 'right:-.12em;bottom:-.12em;border-left:0;border-top:0'].forEach(cs => { const c = document.createElement('i'); c.style.cssText = cs; w.appendChild(c); }); }
      words.push({ el: w, s: w.querySelector('.s'), str, t0: W[i].start, state: 0, i });
    });
  });
  return { el, words, t0: W[first].start, shown: false, D };
});
PH.forEach((P, i) => { P.ex = P.D.ex != null ? P.D.ex : (i + 1 < PH.length ? PH[i + 1].t0 - 0.02 : DUR + 2); });
const GL = 'ЖЩЮЯФЦЧШБГДЭ0123456789#/%';
function decode(str, a, f) {   // a — сколько секунд прошло с начала слова
  const p = a / 0.15, n = str.length; let out = '';
  for (let i = 0; i < n; i++) {
    const ch = str[i];
    if (ch === ' ' || ch === '-' || ch === '—' || ch === '.') { out += ch; continue; }
    const res = 0.45 + 0.55 * (i + 1) / n;
    out += p >= res ? ch : GL[Math.floor(hash(f * 131 + i * 17 + 5) * GL.length)];
  }
  return out;
}
function subs(t) {
  const f = Math.floor(t * 60);
  PH.forEach(P => {
    const vis = t >= P.t0 - 0.001 && t < P.ex + 0.55;
    if (!vis) { if (P.shown) { P.el.style.display = 'none'; P.shown = false; } return; }
    if (!P.shown) { P.el.style.display = 'block'; P.shown = true; }
    const pe = seg(t, P.ex, P.ex + 0.5), e = Math.pow(pe, 1.6);
    P.words.forEach(w => {
      const a = t - w.t0;
      if (a < 0) { w.el.style.opacity = 0; w.state = 0; return; }
      const p = cl(a / 0.15);
      if (pe > 0) {
        const h1 = hash(w.i * 13 + 1), h2 = hash(w.i * 13 + 2), h3 = hash(w.i * 13 + 3), h4 = hash(w.i * 13 + 4);
        w.el.style.opacity = (1 - eIn(seg(pe, 0.35, 1))).toFixed(3);
        w.el.style.transform = `perspective(900px) translate3d(${((h1 - 0.5) * 1100 * e).toFixed(0)}px,${((h2 - 0.62) * 1100 * e).toFixed(0)}px,${((h3 - 0.55) * 900 * e).toFixed(0)}px) rotateX(${((h1 - 0.5) * 120 * e).toFixed(0)}deg) rotateY(${((h2 - 0.5) * 160 * e).toFixed(0)}deg) rotateZ(${((h4 - 0.5) * 140 * e).toFixed(0)}deg)`;
        w.el.style.filter = `blur(${(e * 14).toFixed(1)}px)`;
      } else {
        w.el.style.opacity = 1; w.el.style.filter = 'none';
        w.el.style.transform = `scale(${lerp(0.82, 1, eOut(p)).toFixed(3)})`;
      }
      if (a >= 0.15) { if (w.state !== 2) { w.s.textContent = w.str; w.state = 2; } }
      else { w.s.textContent = decode(w.str, a, f); w.state = 1; }
    });
  });
}

// ---------- HUD ----------
const H = {};
function hudEl(name, html, css) { const d = mk('hd', HUD, html); d.style.cssText += ';' + css; H[name] = d; return d; }
hudEl('rec', '', 'left:70px;top:206px');
hudEl('cam', '', 'left:70px;top:244px;font-size:22px');
hudEl('frm', '', 'left:70px;top:272px;font-size:22px');
hudEl('scn', '', 'left:70px;top:1636px;font-size:30px');
hudEl('fmt', '1080 × 1920 · 60 К/С', 'right:70px;top:1640px;font-size:24px');
hudEl('rt', '', 'left:912px;top:232px;width:96px;text-align:center;font-size:24px;color:#f4efe9;line-height:30px');
HUD.insertAdjacentHTML('beforeend', '<svg id="ring" width="96" height="96" viewBox="0 0 120 120" style="position:absolute;left:912px;top:200px"><circle cx="60" cy="60" r="50" fill="none" stroke="#2a211d" stroke-width="5"/><circle id="ringc" cx="60" cy="60" r="50" fill="none" stroke="#ff5a1f" stroke-width="5" stroke-dasharray="314.16" stroke-dashoffset="0" transform="rotate(-90 60 60)"/></svg>');
const pb = mk('', HUD); pb.style.cssText = 'position:absolute;left:70px;top:1688px;width:940px;height:4px;background:#2a211d';
const pf = mk('', pb); pf.style.cssText = 'height:4px;width:0;background:#ff5a1f;box-shadow:0 0 14px #ff5a1f';
[[60, 200, 'border-right:0;border-bottom:0'], [956, 200, 'border-left:0;border-bottom:0'], [60, 1620, 'border-right:0;border-top:0'], [956, 1620, 'border-left:0;border-top:0']].forEach(([x, y, b]) => { const c = mk('cn', HUD); c.style.cssText += `;left:${x}px;top:${y}px;${b}`; c.style.left = x + 'px'; c.style.top = y + 'px'; });
[[90, 430], [956, 520], [90, 1210], [956, 1230]].forEach(([x, y]) => { const c = mk('xh', HUD); c.style.left = x + 'px'; c.style.top = y + 'px'; });
const bdL = mk('bdg', HUD, '<span id="bdl">РЕНДЕР</span>'); bdL.style.left = '60px'; bdL.style.top = '1240px';
const bdR = mk('bdg', HUD, '<span id="bdr">ПЛЁНКА</span>'); bdR.style.left = '858px'; bdR.style.top = '1240px';
const bdl = $('bdl'), bdr = $('bdr');
const HXL = mk('hd', HUD), HXR = mk('hd', HUD);
HXL.style.cssText += ';left:30px;top:770px;font-size:13px;line-height:20px;color:#4a3d37;white-space:pre';
HXR.style.cssText += ';right:30px;top:770px;font-size:13px;line-height:20px;color:#4a3d37;white-space:pre;text-align:right';
const RULL = mk('', HUD), RULR = mk('', HUD);
[[RULL, 14], [RULR, 1056]].forEach(([e, x]) => { e.style.cssText = `position:absolute;left:${x}px;top:620px;width:10px;height:700px;background:repeating-linear-gradient(0deg,#4a3d37 0 2px,transparent 2px 14px)`; });
const VU = []; for (let k = 0; k < 18; k++) { const b = mk('', HUD); b.style.cssText = `position:absolute;left:${70 + k * 10}px;top:1596px;width:6px;height:28px;background:#ff5a1f;transform-origin:50% 100%;opacity:.8`; VU.push(b); }
const XHM = [[90, 430], [956, 520], [90, 1210], [956, 1230]];
const XHS = Array.from(HUD.querySelectorAll('.xh'));
hudEl('crd', '', 'right:70px;top:1598px;font-size:20px');
hudEl('tcn', '', 'left:290px;top:1622px;font-size:18px');
const hx = (f, i) => Math.floor(hash(f * 29 + i * 7 + 3) * 65536).toString(16).toUpperCase().padStart(4, '0');
function hud2(t) {
  const f = Math.floor(t * 20);
  let a = '', b = '';
  for (let i = 0; i < 16; i++) { a += hx(f, i) + '\n'; b += hx(f + 3, i + 40) + '\n'; }
  HXL.textContent = a; HXR.textContent = b;
  RULL.style.backgroundPosition = `0 ${(t * 80) % 14}px`; RULR.style.backgroundPosition = `0 ${(-t * 60) % 14}px`;
  VU.forEach((e, k) => e.style.transform = `scaleY(${(0.08 + 0.92 * amp(t - k * 0.03)).toFixed(3)})`);
  XHS.forEach((e, i) => { e.style.transform = `translate(${(Math.sin(t * 0.8 + i * 1.7) * 14).toFixed(1)}px,${(Math.cos(t * 0.6 + i) * 18).toFixed(1)}px) rotate(${((t * 30 + i * 45) % 90).toFixed(0)}deg)`; });
  H.crd.innerHTML = `ОБЗ <b>${K.yaw >= 0 ? '+' : '−'}${Math.abs(K.yaw).toFixed(1)}°</b> НАК <b>${K.pitch >= 0 ? '+' : '−'}${Math.abs(K.pitch).toFixed(1)}°</b>`;
  H.tcn.innerHTML = `ТРЕК <b>${pad(1 + (t * 7) % 9, 2)}</b> · ЧАСТИЦ <b>64</b> · СЛОЁВ <b>07</b>`;
}
function hud(t, objAng) {
  const fnum = Math.min(1410, Math.floor(t * 60));
  const end = t > C.kanale_e + 0.3;
  const dot = !end && Math.floor(t * 2) % 2 === 0;
  H.rec.innerHTML = `<span style="color:${end ? '#6f625b' : '#e3261c'};opacity:${dot || end ? 1 : 0.15}">${end ? '■' : '●'}</span> ${end ? '<b>КОНЕЦ ЗАПИСИ</b>' : 'ЗАП <b>00:00:' + pad(Math.floor(t), 2) + ':' + pad((t % 1) * 60, 2) + '</b>'}`;
  H.cam.innerHTML = `КАМ <b>X${K.x >= 0 ? '+' : '−'}${pad(Math.abs(K.x), 3)}</b> <b>Z${K.z >= 0 ? '+' : '−'}${pad(Math.abs(K.z), 3)}</b> ОБЪЕКТ <b>${objAng >= 0 ? '+' : '−'}${pad(Math.abs(objAng), 2)}°</b>`;
  H.frm.innerHTML = `КАДР <b>${pad(fnum, 4)}</b> / 1410`;
  const sc = t < C.strochka ? 0 : t < C.nota - 0.1 ? 1 : t < C.sobir ? 2 : t < C.eto ? 3 : t < C.plagin ? 4 : 5;
  const SN = ['КОД', 'ПАРТИТУРА', 'КАДРЫ', 'РЕНДЕР', 'СТИЛЬ', 'ССЫЛКА'];
  H.scn.innerHTML = `<b>0${sc + 1}</b> / 06 — <span style="color:#ff5a1f">${SN[sc]}</span>`;
  const rem = Math.max(0, DUR - t);
  H.rt.textContent = '00:' + pad(Math.ceil(rem - 0.0001), 2);
  $('ringc').setAttribute('stroke-dashoffset', (314.16 * cl(t / DUR)).toFixed(2));
  pf.style.width = (940 * cl(t / DUR)) + 'px';
  bdl.textContent = sc >= 3 ? 'РЕНДЕР ' + pad(100 * seg(t, C.sobir, C.eto), 3) + '%' : 'РЕНДЕР';
  bdr.textContent = sc === 2 ? 'ПЛЁНКА ' + pad(1 + 3599 * filmProg(t), 4) : 'ПЛЁНКА';
}
// ---------- камера: опорные точки, между ними плавно ----------
// [время, x, y, z (к зрителю), поворот влево-вправо, наклон]
const CAMP = [
  [0, -40, 30, -180, 10, -4],
  [C.klod, 0, 0, -60, 4, -1],
  [C.kodom, 10, -10, 70, -6, 2],
  [C.strochka + 0.2, 30, 0, 20, -8, 3],
  [C.dorozh + 0.4, -10, -20, 90, 6, -2],
  [C.kazhdaya2, -30, 10, 40, 12, 2],
  [C.nota, 0, 0, 0, 0, 0],
  [C.kadr + 0.3, 0, -10, 80, -6, 3],
  [C.n60, 20, 0, 30, 8, -2],
  [C.sek_e, 0, 0, 120, -4, 2],
  [C.sobir + 0.3, 0, 0, 0, 0, 0],
  [C.gotov, -10, 10, 70, 4, -2],
  [C.eto + 0.4, 0, -20, 0, -6, 2],
  [C.kazhdyi, 20, 0, 60, 8, -1],
  [C.dobav, 0, 0, 100, 0, 0],
  [C.plagin + 0.4, -10, 10, 20, -6, 2],
  [C.telegram, 0, 0, 60, 4, -2],
  [DUR, 0, 0, 140, 0, 0],
];
function camAt(t) {
  const b = camBase(t);
  b.x += 14 * Math.sin(t * 0.8) + 6 * Math.sin(t * 2.1); b.y += 10 * Math.cos(t * 0.6); b.z += 25 * Math.sin(t * 0.35); b.yaw += 2 * Math.sin(t * 0.5); b.pitch += 1.5 * Math.cos(t * 0.45);
  return b;
}
function camBase(t) {
  let i = 0; while (i < CAMP.length - 1 && t >= CAMP[i + 1][0]) i++;
  if (i >= CAMP.length - 1) { const l = CAMP[CAMP.length - 1]; return { x: l[1], y: l[2], z: l[3], yaw: l[4], pitch: l[5] }; }
  const a = CAMP[i], b = CAMP[i + 1], p = eIO(seg(t, a[0], b[0]));
  return { x: lerp(a[1], b[1], p), y: lerp(a[2], b[2], p), z: lerp(a[3], b[3], p), yaw: lerp(a[4], b[4], p), pitch: lerp(a[5], b[5], p) };
}
const HITS = [[C.klod, 6], [C.kodom, 22], [C.kadr, 14], [C.n60, 24], [C.gotov, 22], [C.motion, 24], [C.dobav, 16], [C.telegram, 10]];
const WH = [[C.strochka - 0.12, 1], [C.nota - 0.1, -1], [C.sobir - 0.05, 1], [C.eto - 0.05, -1], [C.plagin - 0.05, 1]];
const IMPH = [C.kodom, C.n60, C.gotov, C.motion];
function shake(t) {
  let dx = 0, dy = 0, dr = 0;
  HITS.forEach(([h, a]) => { if (t >= h) { const d = t - h, e = a * Math.exp(-d * 9); dx += e * Math.cos(d * 46); dy += e * 0.6 * Math.sin(d * 58); dr += e * 0.03 * Math.cos(d * 40); } });
  return [dx, dy, dr];
}
// ---------- плёнка: сдвиг и скорость считаются формулой ----------
const V = 3000, A0 = C.n60 - 0.05, A1 = A0 + 0.45, D0 = C.sek_e, D1 = C.sek_e + 0.45;
function stripOff(t) {
  if (t <= A0) return 0;
  const ta = A1 - A0, o1 = V * ta / 2;
  if (t <= A1) return V * (t - A0) * (t - A0) / (2 * ta);
  const o2 = o1 + V * (D0 - A1);
  if (t <= D0) return o1 + V * (t - A1);
  const td = D1 - D0, dt = Math.min(t, D1) - D0;
  return o2 + V * (dt - dt * dt / (2 * td));
}
function stripV(t) { if (t <= A0 || t >= D1) return 0; if (t <= A1) return V * (t - A0) / (A1 - A0); if (t <= D0) return V; return V * (1 - (t - D0) / (D1 - D0)); }
const OFFMAX = stripOff(D1);
const filmProg = t => cl(stripOff(t) / OFFMAX);
const rowDrift = t => -30 * eIO(seg(t, C.motion, C.kazhdyi)) + 30 * eIO(seg(t, C.kazhdyi, C.dobav));
const litAt = (phx, x) => seg(phx, x - 5, x + 5);

// ---------- кадр ролика ----------
function scene(t) {
  K = camAt(t);
  const [sx, sy, sr] = shake(t);
  let wb = 0, wo = 0;
  WH.forEach(([h, dir]) => { const b = Math.exp(-Math.pow((t - h) / 0.14, 2)); wb = Math.max(wb, b); wo += dir * 160 * b; });
  $('world').style.transform = `translate(${(sx + wo + Math.sin(t * 0.5) * 16).toFixed(2)}px,${(sy + Math.cos(t * 0.43) * 12).toFixed(2)}px) rotate(${(sr + Math.sin(t * 0.37) * 1.3).toFixed(3)}deg) scale(${(1 + 0.022 * Math.sin(t * 0.31 + 1)).toFixed(4)})`;
  CCL.forEach(L => { L.el.style.transform = `translate(${(L.x - K.x * L.par + Math.sin(t * 0.2 + L.par) * 30).toFixed(1)}px,${(-60 - t * L.sp - K.y * L.par).toFixed(1)}px)`; });
  $('spot').style.transform = `translate(${(-160 + 260 * Math.sin(t * 0.35) - K.x * 0.4).toFixed(0)}px,${(120 + 300 * Math.cos(t * 0.28) + 400 * t / DUR).toFixed(0)}px)`;
  $('spot').style.opacity = (0.8 + 0.2 * Math.sin(t * 1.3)).toFixed(2);
  let fl0 = 0; IMPH.forEach(h => { const a = t - h; if (a >= 0) fl0 = Math.max(fl0, 0.5 * Math.exp(-a * 8)); });
  $('iflash').style.opacity = fl0.toFixed(3);
  parts(t); tags(t);
  $('bg').style.transform = `translate(${(-K.x * 0.25 - K.yaw * 6).toFixed(1)}px,${(-(t * 14) % 54 - K.y * 0.25).toFixed(1)}px)`;
  let objAng = 0;

  // ===== S1/S2 редактор: печать, строчка -> дорожки =====
  const step = (2.9 - 0.15) / CODE.length;
  const typed = cl((t - 0.15) / step, 0, CODE.length), nT = Math.floor(typed + 0.0001);
  const T1 = C.strochka;
  const zs = eIn(seg(t, C.nota - 0.2, C.kadr + 0.02));
  const dimLines = 1 - seg(t, T1 - 0.1, T1 + 0.4);
  const rev = seg(t, C.dorozh - 0.1, C.dorozh + 0.4), revL = seg(t, T1 + 0.2, T1 + 0.6);
  bar.style.opacity = 1;
  q(scan, 450, 62 + ((t * 0.45) % 1) * 696, 1, 0.9); tkr.style.backgroundPosition = `${(-t * 90).toFixed(0)}px 0`; q(tkr, 450, 740, 1, 0.9);
  q(bar, 450, 31, 1, 1);
  dlEls.forEach(([e, y, i]) => q(e, i >= 0 ? 80 + 350 : 22 + 22, y, 1, 1 * dimLines));
  q(ttl1, 450, 31, 1, 1 - seg(t, T1, T1 + 0.3));
  q(ttl2, 450, 31, 1, seg(t, T1 + 0.2, T1 + 0.5));
  for (let i = 0; i < CODE.length; i++) {
    const x = X0 + CH * i + CH / 2, fs = T1 + i * 0.03, p = seg(t, fs, fs + 0.32);
    const sp = CODE[i] === ' ';
    const pop = i < nT ? eOut(seg(t, 0.15 + i * step, 0.15 + i * step + 0.08)) : 0;
    const xx = lerp(x, XD(i), eIO(p)), yy = lerp(MY, ROWS[0], eIn(p));
    q(LET[i], xx, yy, lerp(1, 0.5, p) * (0.7 + 0.3 * pop), (i < nT ? 1 : 0) * (1 - seg(p, 0.65, 0.95)), 45 * p);
    const dp = sp ? 0 : eBack(seg(p, 0.7, 1));
    const lit = litAt(phxAt(t), XD(i));
    DMS[i].style.background = lit > 0.5 ? '#ffd0b0' : '#ff5a1f';
    DMS[i].style.boxShadow = lit > 0.5 ? '0 0 22px #ff8a5c' : 'none';
    q(DMS[i], XD(i), ROWS[0], dp * (1 + 0.45 * lit), dp > 0 ? 1 : 0, 45);
  }
  const ulw = Math.max(0, CH * typed);
  const glow = Math.max(0, 1 - Math.abs(t - C.kodom - 0.1) / 0.5) * (t > C.kodom - 0.1 ? 1 : 0);
  ul.style.boxShadow = `0 0 ${10 + 40 * glow}px rgba(255,90,31,${0.4 + 0.6 * glow})`;
  ul.style.width = Math.max(1, ulw) + 'px'; ul._w = Math.max(1, ulw);
  q(ul, X0 + ulw / 2, MY + 38, 1, (t > 0.15 ? 1 : 0) * (1 - seg(t, T1, T1 + 0.25)), 0);
  const blink = (t < 0.15 || t > 2.95) ? (Math.floor(t * 2.4) % 2 === 0 ? 1 : 0.15) : 1;
  q(cur, X0 + CH * typed + 4, MY, 1, blink * (1 - seg(t, T1 - 0.1, T1)), 0);
  const sIn = eBack(seg(t, C.klod - 0.05, C.klod + 0.25)), sOut = eIn(seg(t, C.kodom_e, C.kodom_e + 0.3));
  q(star, X0 + CH * typed + 34, MY - 52, sIn * (1 - sOut), sIn > 0 ? 1 - sOut : 0, -40 + 40 * sIn + 90 * sOut);
  // дорожки
  rowL.forEach(([l, n], k) => {
    const r = k === 0 ? revL : seg(t, C.dorozh + (k - 1) * 0.1, C.dorozh + 0.4 + (k - 1) * 0.1);
    q(l, 540, ROWS[k], eOut(r), r * 0.9, 0); l.style.transformOrigin = '0 50%';
    l.style.transform = `translate(${210}px,${ROWS[k] - 1}px) scaleX(${eOut(r)})`;
    q(n, 112, ROWS[k] - 32, 1, r);
  });
  ticks.forEach(([tk, m], k) => { const x = TX0 + k * TXW / 3; q(tk, x, 160, 1, revL); q(m, x, 190, 1, revL); });
  const phx = phxAt(t);
  xtra.forEach((arr, ri) => arr.forEach((d, j) => {
    const pp = eBack(seg(t, C.dorozh + 0.05 + ri * 0.12 + j * 0.06, C.dorozh + 0.3 + ri * 0.12 + j * 0.06));
    const lit = litAt(phx, EXTRA[ri][j]);
    d.style.background = lit > 0.5 ? '#ffd0b0' : (ri === 0 ? '#ffb08a' : ri === 1 ? '#e3261c' : '#ff5a1f');
    d.style.boxShadow = lit > 0.5 ? '0 0 22px #ff8a5c' : 'none';
    q(d, EXTRA[ri][j], ROWS[ri + 1], pp * (1 + 0.45 * lit), pp > 0 ? 1 : 0, 45);
  }));
  const phO = seg(t, C.kak - 0.15, C.kak) * (1 - seg(t, C.kazhdaya2 + 0.12, C.kazhdaya2 + 0.4));
  q(phd, phx, 360, 1, phO); q(phh, phx, 158, 1, phO);
  // поза редактора
  const pe = eIO(seg(t, 2.9, C.dorozh + 0.3)), ent = eOut(seg(t, 0, 0.5));
  const FX = XD(9), FY = ROWS[0];
  const zsc = lerp(1, 9, zs);
  const edy = lerp(-16, 9, pe) * (1 - zs), edx = lerp(9, 5, pe) * (1 - zs);
  const ex = lerp(540, 540 - (FX - 450) * zsc, zs), ey = lerp(Y0 - 20, Y0 - 20 - (FY - 380) * zsc, zs);
  objAng = Math.round(edy);
  pc(ED, ex, ey, { ry: edy, rx: edx, rz: lerp(-2, 1, pe) * (1 - zs), s: zsc * lerp(0.88, 1, ent), op: ent * (1 - seg(zs, 0.25, 0.6)), bl: 0 });

  // ===== S3 плёнка =====
  const off = stripOff(t), v = stripV(t);
  const fe = eOut(seg(t, C.nota + 0.35, C.kadr + 0.1));
  const conv = eIO(seg(t, C.sobir, C.kadry_e - 0.05));
  const filmO = fe * (1 - seg(t, C.kadry_e - 0.05, C.kadry_e + 0.2));
  FR.forEach((F, k) => {
    const xu = 750 + (k - 4) * FS - off;
    const x = ((xu - WL) % WRAP + WRAP) % WRAP + WL;
    const m = Math.round((x - xu) / WRAP), n = k + m * NF;
    F.u.textContent = pad(1 + Math.round(cl(n * FS / OFFMAX) * 3599), 4);
    const far = Math.abs(x - 750) > 1000 ? 1 : 0;
    const xc = lerp(x, 750 + (k - 4) * 4, conv), yc = lerp(FHL / 2, FHL / 2 + (k % 3 - 1) * 6, conv);
    q(F.el, xc, yc, lerp(1, 0.55, conv), Math.max(0, 1 - far * conv * 0.9 - (k === 4 ? 0 : seg(conv, 0.85, 1))), (k - 4) * 1.4 * conv);
    F.b.style.transform = `rotate(${45 + n * 22}deg)`;
  });
  perfs.forEach((p, j) => { p.style.backgroundPosition = `${(-off).toFixed(0)}px 0`; q(p, 750, j ? FHL - 14 : 14, 1, 1 - conv); });
  const fry = lerp(-36, -18, eIO(seg(t, A0, D1))) * (1 - conv) - 0 * conv;
  const rxv = 12 * (1 - conv);
  if (filmO > 0.003) objAng = Math.round(fry);
  pc(FILM, 540, Y0 - 20, { ry: fry, rx: rxv, rz: -3 * (1 - conv), s: lerp(0.15, 1, fe) * lerp(1, 0.9, conv), op: filmO });
  const kcO = seg(t, C.kadr, C.kadr + 0.3) * (1 - seg(t, C.kadry_e, C.kadry_e + 0.2));
  kc.innerHTML = `КАДР <span style="color:#ff5a1f">${pad(1 + 3599 * filmProg(t), 4)}</span> / 3600`;
  pl(kc, 540, 1420, { op: kcO, ry: -8, z: 40 });

  // ===== S4/S5 файл -> плеер -> карточка =====
  const fi = eBack(seg(t, C.kadry_e - 0.25, C.kadry_e + 0.15));
  const gp = eIO(seg(t, C.vot - 0.1, C.vot + 0.4));
  const cp = eIO(seg(t, C.eto, C.stil));
  const dp = eIO(seg(t, C.dobav - 0.42, C.dobav + 0.02));
  const sq = eIO(seg(t, C.plagin + 0.05, C.plagin + 0.45));
  let fw = lerp(300, 460, gp), fh = lerp(400, 818, gp), fy = lerp(Y0, 780, gp);
  fw = lerp(fw, 200, cp); fh = lerp(fh, 356, cp); fy = lerp(fy, 540, cp);
  fw = lerp(fw, 220, dp); fh = lerp(fh, 391, dp); fy = lerp(fy, 1000, dp);
  const fry2 = lerp(-20, 0, gp);
  FP.style.width = fw + 'px'; FP.style.height = fh + 'px'; FP._w = fw; FP._h = fh;
  FP.style.borderRadius = lerp(14, 18, cp) + 'px';
  const flash = Math.max(0, 1 - Math.abs(t - C.dobav - 0.07) / 0.45);
  FP.style.boxShadow = `0 40px 100px rgba(0,0,0,.7),0 0 ${80 * flash}px rgba(255,90,31,${0.95 * flash})`;
  FLY.style.opacity = 1 - seg(gp, 0, 0.5);
  const kk = Math.max(fw / 520, fh / 924);
  INR.style.transform = `scale(${kk.toFixed(4)})`; INR.style.opacity = seg(gp, 0.3, 0.8);
  const pq = t - (C.gotov - 0.05);
  mLa.style.opacity = pq < 0 ? 1 : 1 - seg(pq, 0.4, 0.55);
  mLb.style.opacity = seg(pq, 0.4, 0.55) * (1 - seg(pq, 0.85, 1.0));
  mLc.style.opacity = seg(pq, 0.85, 1.0);
  const pIn = eBack(seg(t, C.vot - 0.05, C.vot + 0.2)), pPress = seg(t, C.gotov - 0.05, C.gotov + 0.25);
  mPlay.style.transform = `scale(${(pIn * (1 - 0.15 * Math.sin(Math.PI * pPress))).toFixed(3)})`; mPlay.style.opacity = pIn * (1 - pPress);
  mFill.style.width = (100 * seg(t, C.gotov, C.eto)) + '%';
  const fpO = fi * (1 - seg(sq, 0.6, 1)) * (t < C.kadry_e - 0.25 ? 0 : 1);
  const frx = 0, fz = lerp(0, 90, dp * (1 - sq));
  pc(FP, lerp(540, 540, sq), fy, { ry: lerp(fry2, 0, cp), rx: lerp(6, 0, gp), rz: lerp(-2, 0, gp), z: fz, s: fi * (1 - 0.85 * sq), op: Math.min(1, fpO * 2) * (fpO > 0 ? 1 : 0) });
  if (t > C.kadry_e - 0.2 && t < C.eto) objAng = Math.round(fry2);
  const wvO = seg(t, C.sobir + 0.1, C.sobir + 0.45) * (1 - seg(t, C.eto, C.eto + 0.35));
  wave(t);
  pc(WV, 540, 1250, { op: wvO, ry: -6 * (1 - wvO) + 3 * Math.sin(t * 0.7), rx: 4, z: 30 });
  const lIn = eOut(seg(t, C.noviy, C.noviy + 0.3)), lOut = seg(t, C.dobav - 0.42, C.dobav - 0.27);
  pc(SLB, 540, 540 + 178 + 36, { op: lIn * (1 - lOut), z: 20 });

  // ===== S5 ряд обложек по дуге =====
  covs.forEach((c, k) => {
    const d = Math.abs(k - 3);
    const ci = eOut(seg(t, C.stil + 0.1 + d * 0.06, C.stil + 0.55 + d * 0.06));
    const shift = k <= 3 ? -250 * eIO(seg(t, C.kazhdyi - 0.05, C.kazhdyi + 0.4)) : 0;
    let xo = (k - 3) * 250 + shift + rowDrift(t);
    const sqc = eIO(seg(t, C.plagin + 0.02 + d * 0.03, C.plagin + 0.42 + d * 0.03));
    xo *= (1 - sqc);
    const bump = Math.max(0, 1 - Math.abs(t - C.dobav - 0.07) / 0.3);
    const far = k % 2;
    pc(c, 540 + xo + 10 * Math.sin(t * 0.7 + k), 1000 + (1 - ci) * 110 + 14 * Math.sin(t * 0.9 + k * 1.3) - far * 30, { ry: -xo * 0.05 + 6 * Math.sin(t * 0.7 + k), rx: 3 * Math.sin(t * 0.6 + k * 2), rz: 3 * Math.sin(t * 0.6 + k * 2), z: xo * xo / 4200 - 30 - far * 150, s: (1 + 0.03 * bump) * (1 - 0.85 * sqc), op: ci * (1 - seg(sqc, 0.6, 1)), bl: (1 - ci) * 10 + far * 2 + (d >= 3 ? 1.5 : 0) });
  });

  // ===== S6 таблетка -> шапка -> Telegram =====
  const pin = eBack(seg(t, C.plagin + 0.25, C.plagin + 0.5));
  const fly = eIO(seg(t, C.po, C.shapke + 0.05));
  const bx = (1 - fly) * (1 - fly) * 540 + 2 * (1 - fly) * fly * 640 + fly * fly * 440;
  const by = (1 - fly) * (1 - fly) * 1000 + 2 * (1 - fly) * fly * 560 + fly * fly * 683;
  pc(PILL, bx, by, { s: pin * lerp(1, 0.25, fly), op: pin * (1 - seg(fly, 0.8, 1)), ry: lerp(-8, 0, fly), z: 30 });
  const hIn = eOut(seg(t, C.po - 0.05, C.po + 0.4));
  const hDim = seg(t, C.telegram, C.telegram + 0.4);
  pc(HEAD, 540, lerp(380, 620, hIn), { ry: lerp(14, -4, hIn), rx: 4, s: 1, op: hIn * (1 - 0.65 * hDim), z: 20 });
  HEAD.querySelectorAll('.sk').forEach((e, i) => e.style.setProperty('--sw', `${(-100 + 250 * (((t * 0.5 + i * 0.3) % 1))).toFixed(0)}%`));
  lul.style.transform = `scaleX(${eOut(seg(t, C.shapke, C.shapke + 0.3))})`;
  lul.style.boxShadow = `0 0 ${20 * seg(t, C.shapke, C.shapke + 0.3)}px #ff5a1f`;
  link.style.opacity = 1 - seg(t, C.telegram, C.telegram + 0.2);
  const tp = eIO(seg(t, C.telegram, C.telegram + 0.5));
  const tx = lerp(440, 540, tp), ty = lerp(683, 930, tp);
  pc(TG, tx, ty + 8 * Math.sin(t * 1.1), { s: lerp(0.2, 1, eBack(tp)) * (1 + 0.025 * Math.sin(t * 1.6)), op: seg(t, C.telegram, C.telegram + 0.12), z: 60, ry: lerp(-30, 0, tp) });
  pc(TGL, tx, ty, { op: tp * 0.9, z: 20 });
  const l1 = eOut(seg(t, C.kanale_e - 0.15, C.kanale_e + 0.2));
  pc(TL1, 540, 1160 + (1 - l1) * 24, { op: l1, z: 40 });
  const bgi = eOut(seg(t, C.stil + 0.2, C.stil + 0.8)), bgo = seg(t, C.plagin + 0.05, C.plagin + 0.4);
  pc(BGT, 540, 520, { op: 0.13 * bgi * (1 - bgo), z: -250, bl: 2 });

  // ===== плашки =====
  const no = eIn(seg(t, C.sobir - 0.25, C.sobir + 0.05));
  imp(SKOD, t, C.kodom, 0.95, 1110, -6, 8, -8);
  N60.textContent = Math.round(lerp(1, 60, eOut(seg(t, C.n60, C.kadrov_e + 0.1))));
  imp(N60, t, C.n60, C.sobir - 0.25 - C.n60, 1040, -4, 6, -8);
  imp(SGV, t, C.gotov, 1.0, 1110, -5, 6, -8);
  imp(SMS, t, C.motion, 0.7, 1090, 4, 6, 8, 520);
  const li = eBack(seg(t, C.sek - 0.05, C.sek + 0.25));
  pl(L60, 540, 1240, { s: lerp(0.5, 1, li) * (1 - no * 0.4), ry: -8 + 4 * li, rx: 4, rz: 2, z: -no * 700, op: (li > 0 ? 1 : 0) * (1 - no) });
  // стены субтитров
  subs(t);

  // ===== кино =====
  const fv = v / V, hitI = Math.max(0, ...HITS.map(([h, a]) => t >= h ? a * Math.exp(-(t - h) * 9) / 24 : 0));
  const zi = zs > 0 && zs < 1 ? zs * 0.9 : 0;
  const I = Math.max(fv * 0.9, hitI, zi, wb * 0.9, 0.25 * conv * (1 - seg(conv, 0.9, 1)));
  if (I > 0.04) {
    $('cam').style.filter = 'url(#fx)';
    $('fxb').setAttribute('stdDeviation', `${(fv * 9 + hitI * 2.5 + wb * 22).toFixed(2)} ${(hitI * 1.2).toFixed(2)}`);
    $('fxr').setAttribute('dx', (I * 7).toFixed(2)); $('fxl').setAttribute('dx', (-I * 7).toFixed(2));
  } else { $('cam').style.filter = 'none'; }
  const gf = Math.floor(t * 60);
  $('grain').style.transform = `translate(${Math.floor(hash(gf * 3 + 1) * 256)}px,${Math.floor(hash(gf * 3 + 2) * 256)}px)`;
  const fl = 0.25 + hitI * 0.7;
  const fx0 = lerp(-300, 1300, (t * 0.07) % 1), fy0 = lerp(300, 900, (t * 0.11) % 1);
  $('flare').style.transform = `translate(${fx0 - 450}px,${fy0 - 450}px) scale(${1 + hitI * 0.5})`; $('flare').style.opacity = fl * 0.55;
  const sk = ((t - 0.2) % 3.1) / 0.6; // ласт: блик-полоса раз в ~3 с
  $('streak').style.transform = `translate(${lerp(-1400, 1100, cl(sk))}px,${620 + 340 * Math.sin(t * 0.9)}px) rotate(-18deg)`;
  $('streak').style.opacity = (sk >= 0 && sk <= 1 ? Math.sin(Math.PI * sk) : 0) * 0.45;
  hud(t, objAng); hud2(t);
  $('fade').style.opacity = 0.6 * seg(t, DUR - 0.5, DUR);
}
function phxAt(t) {
  return lerp(TX0 - 20, TX1 - 8, seg(t, C.kak - 0.05, C.noty_e + 0.25));
}

const state = { t: 0 };
const tl = gsap.timeline({ paused: true });
tl.to(state, { t: DUR, duration: DUR, ease: 'none', onUpdate: () => scene(state.t) }, 0);
scene(0);
window.__timelines = window.__timelines || {}; window.__timelines['main'] = tl;
</script>
</body></html>
