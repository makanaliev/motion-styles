<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><title>__TITLE__</title>
<script src="assets/gsap.min.js"></script>
<script src="assets/system/ios.js"></script>
<link rel="stylesheet" href="assets/system/ios.css">
<style>
@font-face{font-family:'Onest';src:url('assets/fonts/Onest.ttf') format('truetype');font-weight:100 900}
@font-face{font-family:'JBMono';src:url('assets/fonts/JetBrainsMono.ttf') format('truetype');font-weight:100 800}
*{box-sizing:border-box}
html,body{margin:0;width:1080px;height:1920px;overflow:hidden;background:#000}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;background:#000;font-family:Onest,sans-serif;color:#fff}
.ios-layer > .ios-wp{inset:-14%}
.cen{position:absolute;left:0;right:0;text-align:center}
.blk{position:absolute;inset:-14%;background:radial-gradient(ellipse 70% 50% at 50% 48%,#0a1636 0%,#03060f 60%,#000 100%)}
/* подпись в стекле (ролик 06) */
.cap{position:absolute;left:60px;right:60px;top:260px;padding:28px 44px 32px;border-radius:52px;text-align:center;font:700 52px/1.22 Onest}
.cap span{display:inline-block;opacity:0}
/* папка и ярлык (ролик 06) */
#fo{left:330px;top:700px}
#fo .num img{width:150px;height:150px;margin-top:10px;filter:drop-shadow(0 0 20px rgba(170,215,255,.9))}
.ftag{position:absolute;left:50%;top:1150px;padding:22px 44px 26px;border-radius:18px;background:linear-gradient(180deg,#24344f,#141d2e);border:2px solid #4a8dff;font:700 50px/1 Onest;white-space:nowrap;box-shadow:0 0 40px rgba(47,125,255,.45)}
.ftag:before,.ftag:after{content:"";position:absolute;width:22px;height:22px;border-radius:50%;background:#2f7dff;box-shadow:0 0 14px #2f7dff}
.ftag:before{left:-11px;top:-11px}.ftag:after{right:-11px;bottom:-11px}
/* стеклянная карта */
#gc{left:200px;top:720px;width:680px;height:420px}
#gc .lg{position:absolute;left:44px;top:42px;width:70px;height:70px}
#gc .nm{position:absolute;left:44px;top:170px;font:800 110px/1 Onest;letter-spacing:-4px;white-space:nowrap}
#gc .sb{position:absolute;left:46px;bottom:40px;font:500 30px/1 JBMono;opacity:.8}
/* стекло и телефон */
#Lw{opacity:0}
#bigT{top:890px;font:700 140px/1 Onest;letter-spacing:-5px;text-shadow:0 6px 40px rgba(20,50,160,.35)}
#lens{left:100px;top:815px;width:880px;height:290px;border-radius:145px}
/* телефон: тонкая плоская рамка (как в рефе), экран 540×960 = кадр /2 */
#phG{position:absolute;left:263px;top:473px;width:554px;height:974px;transform:scale(2);transform-origin:50% 50%}
#phG .body{position:absolute;inset:0;border-radius:78px;background:#16181e;box-shadow:inset 0 0 0 1.5px rgba(255,255,255,.4),0 30px 80px rgba(10,20,70,.35)}
#phG .scr{position:absolute;left:7px;top:7px;width:540px;height:960px;border-radius:72px;overflow:hidden;background:#fff;color:#111318}
#phG .isl{position:absolute;left:50%;top:16px;width:128px;height:38px;margin-left:-64px;border-radius:20px;background:#000;z-index:5}
.nh{position:absolute;left:30px;right:30px;top:86px;display:flex;align-items:center;gap:10px;font:500 22px/1 Onest;color:#e5a50a}
.nh .sp{flex:1}
.nt{position:absolute;left:34px;top:150px;font:800 52px/1 Onest;letter-spacing:-1.5px}
.nt .ios-caret{background:#e5a50a}
.nr{position:absolute;left:34px;right:30px;display:flex;align-items:center;gap:14px;font:600 28px/1 Onest}
.nr .rd{width:28px;height:28px;border-radius:50%;border:3px solid #c9ced6;position:relative;flex:none}
.nr .rd i{position:absolute;inset:4px;border-radius:50%;background:#0a84ff;transform:scale(0)}
.ban{position:absolute;left:16px;right:16px;height:96px;border-radius:30px;display:flex;align-items:center;gap:14px;padding:0 18px;color:#111318;
  background:rgba(245,246,250,.82);backdrop-filter:blur(18px) saturate(1.6);box-shadow:0 14px 40px rgba(0,0,0,.18),inset 0 1px 0 #fff}
.ban .ap{width:56px;height:56px;border-radius:14px;background:#fff;display:flex;align-items:center;justify-content:center;flex:none;box-shadow:0 2px 6px rgba(0,0,0,.08)}
.ban .ap img{width:34px;height:34px}
.ban b{display:block;font:700 22px/1.2 Onest}.ban span{display:block;font:500 20px/1.25 Onest;opacity:.75}
.ban .tm{margin-left:auto;align-self:flex-start;margin-top:16px;font:500 17px/1 Onest;opacity:.5}
/* бумага: барабан, пузырь, карточка */
#Lp{opacity:0}
#pkH{top:420px;font:600 44px/1 Onest;color:#8a8f98}
.ios-pick .it{color:#111318}
#bub{left:110px;top:880px}
#uc{left:140px;top:520px;width:800px;height:640px}
#uc .r .ic{font-size:44px;color:#2f7dff}
#ch{left:60px;top:1260px}
#ch .c .ic{font-size:40px;color:#2f7dff}
#chA{color:#fff!important;background:linear-gradient(180deg,#1b2a55,#0e1733)!important;border-color:#4a8dff!important;box-shadow:0 0 30px rgba(47,125,255,.45)!important}
#chA .ic{color:#9fd0ff!important}
#chOk{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0;font-size:56px}
/* синий взрыв и призыв */
#Lb{opacity:0}
#bg2{position:absolute;inset:-14%;background:radial-gradient(circle at 50% 46%,#bfe0ff 0%,#5aa2ff 28%,#2f6bff 58%,#0b2a8a 100%)}
#burst{background:radial-gradient(circle,#d4ecff 0%,#6fb0ff 30%,#2f7dff 62%,#123fc0 100%)}
.gl{display:flex;align-items:center;gap:30px;padding:0 44px;color:#fff;font:600 46px/1.1 Onest;white-space:nowrap}
.gl .ap{width:96px;height:96px;border-radius:26px;background:#fff;display:flex;align-items:center;justify-content:center;flex:none;color:#2f6bff;font-size:54px}
.gl .ap img{width:60px;height:60px}
.gl small{display:block;font:500 34px/1.2 Onest;opacity:.85}
#sub{position:absolute;left:240px;top:1320px;width:600px;height:150px;border-radius:75px;display:flex;align-items:center;justify-content:center;gap:20px;background:#fff;color:#1f4fd8;font:700 52px/1 Onest;box-shadow:0 30px 80px rgba(10,30,120,.45)}
/* финал */
#Lf{opacity:0}
#logo{position:absolute;left:390px;top:700px;width:300px;height:300px;overflow:visible}
#logo .st{fill:none;stroke:#bfe0ff;stroke-width:.22;stroke-linecap:round;filter:drop-shadow(0 0 .5px #8fd0ff) drop-shadow(0 0 1.2px #4a8dff)}
#logo .fi{fill:#fff;opacity:0}
#wm{top:1080px;font:600 84px/1 Onest;letter-spacing:-2.5px}
#wm .ios-caret{background:#8fb4ff}
</style></head><body>
<div id="main" data-composition-id="main" data-start="0" data-duration="__END__" data-width="1080" data-height="1920">
<div id="sc" class="clip" data-start="0" data-duration="__END__" data-track-index="1" style="position:absolute;inset:0">
<div class="ios-stage"><div class="ios-cam" id="cam">

  <!-- 1 · тьма: подпись в стекле, светящаяся папка с логотипом, ярлык (ролик 06) -->
  <div class="ios-layer" id="Ld">
    <div class="blk"></div>
    <div class="ios-halo" id="halo1" style="left:540px;top:900px"></div>
    <div class="ios-glass dark cap" id="cap1">__CAP1__</div>
    <div class="ios-fold" id="fo"><div class="tab"></div><div class="bk"></div><div class="fr"><div class="num"><img src="assets/logos/claude-w.svg" alt=""></div></div></div>
    <div class="ftag" id="ftag">__TAG__</div>
  </div>

  <!-- 2–3 · волны: стеклянная карта вылетает из папки, жидкая линза, Заметки, телефон -->
  <div class="ios-layer" id="Lw">
    <div class="ios-wp waves"><i></i><i></i><i></i></div>
    <div class="cen" id="bigT">__STYLE__</div>
    <div class="ios-gcard" id="gc"><img class="lg" src="assets/logos/claude-w.svg" alt=""><div class="nm" id="gcN">__STYLE__</div><div class="sb">__CARDSUB__</div><div class="ios-sheen"><i></i></div></div>
    <div class="ios-liquid" id="lens"><div class="ios-sheen"><i></i></div></div>
    <div id="phG"><div class="body"></div><div class="scr">
      <div class="isl"></div>
      <div class="nh"><i class="ic" style="--i:url(assets/icons/chevron-left.svg)"></i>Заметки<span class="sp"></span>Готово</div>
      <div class="nt" id="nT"><span class="t"></span><span class="ios-caret"></span></div>
      <div class="nr" id="nr1" style="top:250px"><span class="rd"><i></i></span>__ROW1__</div>
      <div class="nr" id="nr2" style="top:310px"><span class="rd"><i></i></span>__ROW2__</div>
      <div class="nr" id="nr3" style="top:370px"><span class="rd"><i></i></span>__ROW3__</div>
      <div class="ban" id="b1" style="top:520px"><div class="ap"><img src="assets/logos/gmail.svg" alt=""></div><div><b>Рендер готов</b><span>ролик_v2.mp4</span></div><div class="tm">сейчас</div></div>
      <div class="ban" id="b2" style="top:520px"><div class="ap"><img src="assets/logos/telegram.svg" alt=""></div><div><b>Аня</b><span>Смотри, что вышло!</span></div><div class="tm">сейчас</div></div>
      <div class="ban" id="b3" style="top:520px"><div class="ap"><img src="assets/logos/instagram.svg" alt=""></div><div><b>Новые комментарии</b><span>«Как ты это сделал?»</span></div><div class="tm">сейчас</div></div>
    </div></div>
  </div>

  <!-- 4–5 · бумага: барабан с курсором, пузырь растёт с текстом, капсула раскрывается в карточку, ряд кнопок -->
  <div class="ios-layer" id="Lp">
    <div class="ios-wp paper"></div>
    <div id="pkG">
      <div class="cen" id="pkH">__PICKH__</div>
      <div class="ios-pick" style="top:520px"><div class="lead">стиль</div><div class="reel" id="pReel">__PICK__</div></div>
    </div>
    <div class="ios-grow" id="bub"><span class="t"></span><span class="ios-caret"></span><div class="stamp">__TIME__ <i class="ic" style="--i:url(assets/icons/check.svg)"></i></div></div>
    <div class="ios-unf" id="uc">
      <div class="hd">__CARDH__</div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/file-text.svg)"></i>__R1__<span class="ck" id="ck1"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/sparkles.svg)"></i>__R2__<span class="ck" id="ck2"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
      <div class="r"><i class="ic" style="--i:url(assets/icons/clapperboard.svg)"></i>__R3__<span class="ck" id="ck3"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
    </div>
    <div class="ios-chips" id="ch">
      <div class="c"><i class="ic" style="--i:url(assets/icons/file-text.svg)"></i>__C1__</div>
      <div class="c"><i class="ic" style="--i:url(assets/icons/sparkles.svg)"></i>__C2__</div>
      <div class="c" id="chA"><div class="fill"></div><span id="chT" style="display:flex;align-items:center;gap:16px"><i class="ic" style="--i:url(assets/icons/wand-sparkles.svg)"></i>__C3__</span><span id="chOk"><i class="ic" style="--i:url(assets/icons/check.svg)"></i></span></div>
    </div>
  </div>

  <!-- 6–7 · синий взрыв, стеклянные карточки призыва, «Подписаться», реакции -->
  <div class="ios-layer" id="Lb">
    <div id="bg2"></div>
    <div id="rings2" style="position:absolute;inset:0"></div>
    <div class="ios-liquid gl" id="c1" style="left:90px;top:640px;width:900px;height:180px;border-radius:90px"><div class="ap"><i class="ic" style="--i:url(assets/icons/link.svg)"></i></div><div>__CTA1__<small>__CTA1S__</small></div></div>
    <div class="ios-liquid gl" id="c2" style="left:90px;top:870px;width:900px;height:180px;border-radius:90px"><div class="ap"><img src="assets/logos/telegram.svg" alt=""></div><div>__CTA2__<small>__CTA2S__</small></div></div>
    <div id="sub"><i class="ic" style="--i:url(assets/icons/user-plus.svg)"></i>__SUB__</div>
  </div>
  <div class="ios-burst" id="burst" style="opacity:0"></div>
  <div class="ios-cur" id="mc"><i class="clk"></i><svg viewBox="0 0 24 24"><path d="M4.037 4.688a.495.495 0 0 1 .651-.651l16 6.5a.5.5 0 0 1-.063.947l-6.124 1.58a2 2 0 0 0-1.438 1.435l-1.579 6.126a.5.5 0 0 1-.947.063z" fill="#0a84ff" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg><span class="tag">Claude</span></div>

  <!-- финал: логотип рисуется светом -->
  <div class="ios-layer" id="Lf">
    <div class="ios-wp dark"></div>
    <div class="ios-halo" id="halo3" style="left:540px;top:850px"></div>
    <svg id="logo" viewBox="0 0 24 24"><path class="fi" d="__LOGO_D__"/><path class="st" id="logoP" d="__LOGO_D__"/></svg>
    <div class="cen" id="wm"><span class="t"></span><span class="ios-caret"></span></div>
  </div>

</div></div>
</div>
__VOICE__
__MUSIC__
__AUDIO__
</div>
<script>
const C = __CUES__, END = C.END;
const tl = gsap.timeline({ paused: true });
const I = moIOS(tl, END);
const T = s => C[s];

I.hide('#cap1', '#fo', '#ftag', '#gc', '#bigT', '#lens', '#phG', '#nT', '#nr1', '#nr2', '#nr3', '#b1', '#b2', '#b3',
  '#bub', '#uc', '#ch', '#ck1', '#ck2', '#ck3', '#c1', '#c2', '#sub', '#wm');
I.liquid('#lens', 120, 78); I.liquid('#c1', 60); I.liquid('#c2', 60);
I.halo('#halo1', 0, [47, 125, 255], .01, false);

/* ===== КАМЕРА ===== */
I.cam('#cam', [
  [0, T('plag'), { scale: 1.07, rotationY: -4, rotationX: 3 }],
  [T('plag'), T('s2') - T('plag') + .4, { scale: 1.12, rotationY: 0, rotationX: 0 }, 'power2.in'],
  [T('s2') + .4, T('s3') - T('s2') - .4, { scale: 1.02, rotationZ: -1.2, rotationY: 4 }],
  [T('s3'), T('uved') - T('s3'), { scale: 1.07, rotationZ: 0, rotationY: -3 }],
  [T('uved'), T('s4') - T('uved'), { scale: 1, rotationY: 2, rotationX: -2 }],
  [T('s4'), T('tekst') - T('s4'), { scale: 1.05, rotationY: -3, rotationX: 2 }],
  [T('tekst'), T('s5') - T('tekst'), { scale: 1.02, rotationY: 2, rotationX: -1 }],
  [T('s5'), T('anim') - T('s5'), { scale: 1.06, rotationY: -2, rotationX: 2 }],
  [T('anim'), T('s6') - T('anim'), { scale: 1.12, rotationY: 0, rotationX: 0 }],
  [T('s6'), T('s7') - T('s6'), { scale: 1, rotationZ: 1, rotationY: 3 }],
  [T('s7'), T('fin') - T('s7'), { scale: 1.06, rotationZ: 0, rotationY: -2 }],
  [T('fin'), END - T('fin'), { scale: 1.03, rotationY: 0, y: -10 }],
]);

/* ===== 1 · тьма: подпись, папка, ярлык ===== */
tl.fromTo('#cap1', { opacity: 0, y: 40, scale: .92, filter: 'blur(10px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: .5, ease: 'expo.out', immediateRender: false }, .02);
I.words('#cap1 span[data-t]');
tl.set('#fo', { opacity: 1 }, T('sist') - .1); I.folder('#fo', T('sist') - .1);
tl.fromTo('#ftag', { opacity: 0, y: 60, xPercent: -50, rotation: -5 }, { opacity: 1, y: 0, xPercent: -50, rotation: -5, duration: .5, ease: 'back.out(1.6)', immediateRender: false }, T('mous'));
I.halo('#halo1', T('sist'), [47, 125, 255], .6);
I.press('#fo', T('plag')); I.halo('#halo1', T('plag'), [120, 170, 255], .3);

/* ===== 2 · карта вылетает из папки, обои раскрываются кругом ===== */
tl.to('#cap1', { opacity: 0, y: -40, filter: 'blur(10px)', duration: .3 }, T('s2') - .1);
tl.fromTo('#gc', { opacity: 0, scale: .25, y: 120, rotationX: 70, rotationY: -20, transformPerspective: 1400 },
  { opacity: 1, scale: 1, y: 0, rotationX: 0, rotationY: -8, transformPerspective: 1400, duration: .9, ease: 'expo.out', immediateRender: false }, T('s2'));
tl.to('#gc', { rotationY: 6, rotationX: 4, duration: T('s3') - T('s2') - .9, ease: 'sine.inOut' }, T('s2') + .9);
tl.to(['#fo', '#ftag'], { opacity: 0, scale: .8, filter: 'blur(12px)', duration: .4, ease: 'power2.in' }, T('s2') + .15);
tl.fromTo('#Lw', { opacity: 0, scale: 1.08, filter: 'blur(24px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: 1, ease: 'power2.inOut', immediateRender: false }, T('s2') + .15);
tl.set('#Lw', { filter: 'none' }, T('s2') + 1.2);
tl.to('#Ld', { opacity: 0, filter: 'blur(16px)', duration: .9, ease: 'power2.inOut' }, T('s2') + .25);
tl.set('#Ld', { opacity: 0 }, T('novyi') + .75);
I.glowText('#gcN', T('ios'));
I.sheen('#gc', T('ios') + .35, .8);

/* ===== 3 · жидкое стекло → Заметки → телефон ===== */
tl.to('#gc', { opacity: 0, scale: .9, filter: 'blur(14px)', duration: .35, ease: 'power2.in' }, T('s3') - .15);
tl.fromTo('#bigT', { opacity: 0, scale: 1.1, filter: 'blur(14px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .45, ease: 'expo.out', immediateRender: false }, T('s3') - .05);
tl.set('#lens', { opacity: 1, x: 1000 }, T('s3'));
I.liquidMove('#lens', T('s3'), 0, .9);
tl.to('#lens', { x: -30, duration: T('zam') - T('s3') - 1.05, ease: 'sine.inOut' }, T('s3') + .9);
I.sheen('#lens', T('s3') + .5, .7);
tl.set('#lens', { backdropFilter: 'blur(26px) saturate(1.5)', webkitBackdropFilter: 'blur(26px) saturate(1.5)' }, T('zam') - .15);
I.shape('#lens', T('zam') - .15, { left: 0, top: 0, width: 1080, height: 1920, borderRadius: 0, x: 0, background: 'rgba(255,255,255,1)' }, .6);
tl.to('#bigT', { opacity: 0, scale: 1.2, filter: 'blur(12px)', duration: .35 }, T('zam') - .1);
tl.set('#phG', { opacity: 1 }, T('zam') + .45); tl.set('#lens', { opacity: 0 }, T('zam') + .5);
I.type('#nT', '__NOTE__', T('zam') + .45, .35, .3);
[['#nr1', .55], ['#nr2', .7], ['#nr3', .85]].forEach(([r, k]) => { const t = T('zam') + k;
  tl.fromTo(r, { opacity: 0, x: -20 }, { opacity: 1, x: 0, duration: .25, ease: 'power3.out', immediateRender: false }, t);
  tl.to(r + ' .rd', { borderColor: '#0a84ff', duration: .12 }, t + .08);
  tl.fromTo(r + ' .rd i', { scale: 0 }, { scale: 1, duration: .25, ease: 'back.out(2)', immediateRender: false }, t + .08); });
tl.to('#phG', { scale: 1, rotationY: -18, rotationX: 6, transformPerspective: 2200, duration: 1, ease: 'expo.inOut' }, T('uved') - .1);
tl.to('#phG', { rotationY: 14, rotationX: 2, duration: T('s4') - T('uved') - .9, ease: 'sine.inOut' }, T('uved') + .9);
I.banner('#b1', T('uved') + .6);
I.banner('#b2', T('pad') + .3, ['#b1'], 112);
I.banner('#b3', T('tel'), ['#b2', '#b1'], 112);

/* ===== 4 · нырок в телефон → барабан, курсор выбирает и нажимает → пузырь растёт с текстом ===== */
tl.to('#phG', { scale: 3.2, opacity: 0, filter: 'blur(14px)', duration: .5, ease: 'power3.in' }, T('s4') - .4);
tl.to('#Lw', { opacity: 0, duration: .25 }, T('s4') - .12);
tl.fromTo('#Lp', { opacity: 0, scale: 1.25, filter: 'blur(14px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .55, ease: 'expo.out', immediateRender: false }, T('s4') - .12);
I.picker('#pReel', T('s4'), 0, .01);
const m = I.cursor('#mc', 900, 1500);
m.show(T('s4') + .1).to(T('s4') + .15, 760, 860, .5);
I.picker('#pReel', T('vyb'), __PICKON__, .75);
m.to(T('vyb') + .55, 860, 860, .5);
m.click(T('naj'));
const sel = '#pReel .it:nth-child(' + (__PICKON__ + 1) + ')';
tl.fromTo(sel, { textShadow: '0 0 0px rgba(10,132,255,0)' }, { textShadow: '0 0 30px rgba(10,132,255,.55)', duration: .25, yoyo: true, repeat: 1, immediateRender: false }, T('naj'));
tl.to(sel, { color: '#0a84ff', duration: .15 }, T('naj'));
I.focus('#pkG', T('tekst') - .3, 16, .4);
tl.to('#pkG', { opacity: 0, duration: .3 }, T('tekst') - .05);
m.hide(T('tekst') - .2);
I.grow('#bub', '__BUBBLE__', T('tekst'), Math.max(.8, T('kadre') - T('tekst') + .2), T('kadre') + .35);

/* ===== 5 · пузырь → капсула → карточка, строки по очереди, ряд кнопок, «Анимировать» ===== */
tl.to('#bub', { scale: .3, opacity: 0, y: -260, filter: 'blur(8px)', duration: .4, ease: 'power3.in' }, T('s5') - .25);
I.unfold('#uc', T('s5') - .05, 320, 110, .7, [T('s5') + .35, T('pish') + .35, T('stil'), T('claude')]);
[['#ck1', T('pish') + .6], ['#ck2', T('stil') + .3]].forEach(([c, t]) => I.pop(c, t, .2));
I.chips('#ch', T('vybst'), 800, .8);
m.show(T('claude') - .2); m.to(T('claude') - .2, 900, 1320, .45); m.click(T('anim'));
I.press('#chA', T('anim'), 14, 10);
I.fill('#chA', T('anim') + .1, Math.max(.45, T('rolik') - T('anim') - .1));
tl.to('#chT', { opacity: 0, x: 60, duration: .25 }, T('rolik') - .05);
tl.to('#chOk', { opacity: 1, duration: .2 }, T('rolik'));
I.pop('#ck3', T('rolik'), .2);
m.hide(T('rolik') + .1);

/* ===== 6 · синий взрыв, карточки призыва ===== */
gsap.set('#burst', { left: 820, top: 1315 });
tl.set('#burst', { opacity: 1 }, T('s6') - .5);
I.burstFill('#burst', T('s6') - .5, 26, .8, '#rings2');
tl.set('#Lb', { opacity: 1 }, T('s6') + .25); tl.set(['#Lp', '#burst'], { opacity: 0 }, T('s6') + .3);
I.banner('#c1', T('ssyl') - .15);
I.banner('#c2', T('teleg') - .15);
I.sheen('#c1', T('teleg') + .5, .8); I.sheen('#c2', T('teleg') + .75, .8);

/* ===== 7 · «Подписаться», реакции, огонь садится на кнопку ===== */
tl.fromTo('#sub', { opacity: 0, y: 120, scale: .85, filter: 'blur(10px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: .5, ease: 'back.out(1.5)', immediateRender: false }, T('s7') - .2);
m.show(T('s7')); tl.set('#mc', { x: 900, y: 1700 }, T('s7')); m.to(T('s7') + .05, 560, 1400, .4).click(T('s7') + .5);
I.press('#sub', T('s7') + .5); I.echo('#sub', T('s7') + .5);
tl.to('#sub', { backgroundColor: '#30d158', color: '#ffffff', duration: .2 }, T('s7') + .55);
m.hide(T('s7') + .9);

/* ===== финал: логотип рисуется светом ===== */
tl.to('#Lb', { opacity: 0, filter: 'blur(16px)', duration: .45, ease: 'power2.in' }, T('fin') - .35);
tl.set('#Lf', { opacity: 1 }, T('fin') - .05);
I.halo('#halo3', T('fin'), [80, 120, 255], .8, false);
I.draw('#logoP', T('fin'), 1.2);
tl.to('#logo .fi', { opacity: 1, duration: .45 }, T('fin') + 1.0);
tl.to('#logoP', { opacity: 0, duration: .45 }, T('fin') + 1.2);
I.type('#wm', '__WORDMARK__', T('fin') + 1.1, .55, 1.2);

window.__timelines = window.__timelines || {};
window.__timelines['main'] = tl;
</script></body></html>
