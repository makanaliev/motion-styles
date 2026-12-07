<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><title>Halo</title>
<script src="assets/gsap.min.js"></script>
<style>
/* Motion Styles · стиль Halo: монтаж под бит (~90 BPM), фото и ролики пользователя, жёсткие смены по очереди,
   мелкий текст «бежевое → коричневое», ручка-пометки, тепловые фигура и рука. Все времена — из build.py (T, G). */
@font-face{font-family:'Onest';src:url('assets/fonts/Onest.ttf') format('truetype');font-weight:100 900}
@font-face{font-family:'Oswald';src:url('assets/fonts/Oswald.ttf') format('truetype');font-weight:200 700}
@font-face{font-family:'JBMono';src:url('assets/fonts/JetBrainsMono.ttf') format('truetype');font-weight:100 800}
@font-face{font-family:'Marck Script';src:url('assets/fonts/MarckScript.ttf') format('truetype')}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:1080px;height:1920px;background:#0A0909;overflow:hidden}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;font-family:Onest;background:#0A0909;color:#3A2A22}
.sc{position:absolute;left:0;top:0;width:1080px;height:1920px;overflow:hidden;visibility:hidden}
.cam{position:absolute;left:0;top:0;width:1080px;height:1920px;transform-origin:50% 50%}
.paper{background:#E7E5E5}
.vig{position:absolute;left:0;top:0;width:1080px;height:1920px;pointer-events:none;background:radial-gradient(75% 62% at 50% 50%,rgba(0,0,0,0) 55%,rgba(40,36,40,.36) 100%)}
.ab{position:absolute}
.full{position:absolute;left:0;top:0;width:1080px;height:1920px}
#fl{position:absolute;left:0;top:0;width:1080px;height:1920px;opacity:0;z-index:95;pointer-events:none}
/* текст */
.txt{position:absolute;left:0;width:1080px;text-align:center;font-weight:600;font-size:64px;line-height:96px;letter-spacing:-.015em}
.ln{white-space:nowrap}
.w{display:inline-block;margin:0 .13em;opacity:0;position:relative}
svg.pen{position:absolute;overflow:visible;pointer-events:none}
svg.pen path,svg.pen ellipse{fill:none;stroke-linecap:round;stroke-linejoin:round;vector-effect:non-scaling-stroke}
.shot{position:absolute;left:0;top:0;width:1080px;height:1920px;overflow:hidden;visibility:hidden}
/* S2 */
#tealbg{position:absolute;left:-120px;top:-120px;width:1320px;height:2160px;background:radial-gradient(52% 40% at 56% 50%,#EEF1EF 0%,#B9CBC9 30%,#5C8280 62%,#0E4C52 100%)}
#star{position:absolute;left:-520px;top:520px;width:1000px;height:1000px;opacity:.9;filter:blur(1.5px);background:#E08A68;-webkit-mask:url(assets/logos/claude.svg) center/contain no-repeat;mask:url(assets/logos/claude.svg) center/contain no-repeat}
.em{position:absolute;width:150px;opacity:0;filter:drop-shadow(0 14px 18px rgba(20,40,40,.28))}
#sun{position:absolute;left:-10px;top:410px;width:1100px;height:1100px;border-radius:50%;opacity:0;background:radial-gradient(circle,#FFF6EA 0%,#F7C9A2 30%,#F2A06A 55%,rgba(245,120,60,0) 70%)}
.dust{position:absolute;width:10px;height:10px;border-radius:50%;background:#D98E75;opacity:0}
#tunnel{position:absolute;left:-1500px;top:-500px;width:4080px;height:2920px;opacity:0;background:radial-gradient(circle at 50% 50%,rgba(0,0,0,0) 0,rgba(0,0,0,0) 9%,#C2361C 16%,#5A0F08 30%,#0A0909 46%)}
/* S3 тепловая фигура */
#s3bg{position:absolute;left:0;top:0;width:1080px;height:1920px;background:#000}
#vper{position:absolute;left:-570px;top:330px;width:2048px;height:1152px;object-fit:fill;-webkit-mask-image:linear-gradient(180deg,#000 80%,rgba(0,0,0,0) 100%)}
#vsil{position:absolute;left:-570px;top:330px;width:2048px;height:1152px;object-fit:fill;mix-blend-mode:multiply;-webkit-mask-image:linear-gradient(180deg,#000 80%,rgba(0,0,0,0) 100%)}
#vperw{position:absolute;left:0;top:0;width:1080px;height:1920px;filter:hue-rotate(-100deg) brightness(.55)}
.bokeh{position:absolute;border-radius:50%;filter:blur(8px)}
#heat-w{position:absolute;left:0;width:1080px;text-align:center;top:1500px;font-size:104px;font-weight:700;color:#F4F1EC;letter-spacing:-.02em;text-shadow:0 0 40px rgba(255,150,60,.55)}
/* кольца карточек */
.cc{position:absolute;left:0;top:0;width:260px;height:390px;margin:-195px 0 0 -130px;border-radius:26px;overflow:hidden;background:#222;box-shadow:0 26px 40px rgba(30,30,30,.30),0 4px 10px rgba(30,30,30,.25);will-change:transform}
.cc img{position:absolute;left:-10%;top:-10%;width:120%;height:120%;object-fit:cover}
.cc .ov{position:absolute;inset:0;background:linear-gradient(135deg,#FF8A3C,#E84A1C)}
.tile{position:absolute;width:96px;height:64px;margin:-32px 0 0 -48px;background:linear-gradient(135deg,#FFB05A,#E8501C);opacity:0}
/* перебор кадров */
.hero{position:absolute;left:0;top:0;width:1080px;height:1920px;overflow:hidden;visibility:hidden;z-index:30;background:#000}
.hero img,.hero video{position:absolute;left:0;top:0;width:1080px;height:1920px;object-fit:cover}
#hword{position:absolute;left:56px;top:930px;width:900px;text-align:left;font-weight:700;font-size:52px;letter-spacing:-.015em;color:#F4F1EC;text-shadow:0 2px 6px rgba(0,0,0,.65),0 0 24px rgba(0,0,0,.55);z-index:40;visibility:hidden}
#hword span{display:inline-block;margin:0 .3em 0 0;opacity:0}
.sq{position:absolute;opacity:0;visibility:hidden}
#sqs{position:absolute;left:0;top:0;width:1080px;height:1920px;z-index:50;pointer-events:none}
/* S6 карточка с волной */
#cardA{position:absolute;left:370px;top:710px;width:340px;height:500px;border-radius:28px;overflow:hidden;box-shadow:0 30px 50px rgba(0,0,0,.6)}
#cardA img{width:100%;height:100%;object-fit:cover}
#wave{position:absolute;left:380px;top:770px;width:320px;height:560px;border-radius:40px;border:6px solid #F15A1E;opacity:0;box-shadow:0 0 30px #F15A1E,inset 0 0 30px #F15A1E}
#s6txt{position:absolute;left:470px;top:800px;width:560px;text-align:left;font-weight:600;font-size:54px;line-height:78px;color:#F4F1EC;letter-spacing:-.012em;visibility:hidden}
#s6txt .w{margin:0 .22em 0 0}
/* S8 рука */
.spark{position:absolute;left:0;top:0;width:8px;height:8px;margin:-4px;border-radius:50%;background:#FFC25A;box-shadow:0 0 14px 4px #FF8A2F;opacity:0}
#vhand{position:absolute;left:0;top:360px;width:1080px;height:1920px;object-fit:fill}
#s8txt{position:absolute;left:0;top:250px;width:1080px;text-align:center;font-weight:600;font-size:56px;line-height:84px;color:#F4F1EC;letter-spacing:-.012em}
#s8txt .w{margin:0 .12em}
#cur{display:inline-block;width:.42em;height:.82em;background:#F4F1EC;margin-left:.12em;vertical-align:-.06em;opacity:0}
.gl{position:absolute;left:-100px;width:1300px;height:6px;background:rgba(255,255,255,.7);opacity:0}
/* S9 карточка и буквы */
#s9bg{position:absolute;left:0;top:0;width:1080px;height:1920px;background:#E7E5E5}
#s9glow{position:absolute;left:-200px;top:260px;width:1480px;height:1480px;border-radius:50%;opacity:0;background:radial-gradient(circle,rgba(220,60,30,.85) 0,rgba(140,30,14,.5) 35%,rgba(0,0,0,0) 65%)}
#tcard{position:absolute;left:325px;top:610px;width:430px;height:640px;border-radius:30px;overflow:hidden;box-shadow:0 40px 60px rgba(0,0,0,.45)}
#tcard img{width:100%;height:100%;object-fit:cover}
.lt{position:absolute;top:900px;font-size:76px;font-weight:800;letter-spacing:-.02em;opacity:0;z-index:2;width:120px;margin-left:-60px;text-align:center}
#s9txt{position:absolute;left:0;top:1560px;width:1080px;text-align:center;font-weight:600;font-size:42px;line-height:62px;z-index:3}
#s9txt .w{margin:0 .13em}
.tgl{display:inline-block;width:48px;height:48px;vertical-align:-10px;margin:0 6px;opacity:0;background:#2AABEE;-webkit-mask:url(assets/logos/telegram.svg) center/contain no-repeat;mask:url(assets/logos/telegram.svg) center/contain no-repeat}
/* S10 */
.pdot{position:absolute;width:12px;height:12px;margin:-6px 0 0 -6px;border-radius:50%;background:#2A2020}
.pl{position:absolute;font-weight:800;font-size:44px;color:#2A2020;margin:-26px 0 0 -16px;opacity:0}
/* S11 финал */
#ft{position:absolute;left:0;top:680px;width:1080px;text-align:center;font-weight:800;font-size:116px;letter-spacing:-.03em;color:#3A2A22;opacity:0;line-height:130px}
#fs1,#fs3{position:absolute;left:0;width:1080px;text-align:center;font-weight:600;line-height:80px;letter-spacing:-.01em;color:#3A2A22}
#fs1 .tgl{width:56px;height:56px;vertical-align:-12px;margin:0 8px}
</style></head>
<body>
<div id="main" data-composition-id="main" data-start="0" data-duration="__END__" data-width="1080" data-height="1920">

<!-- ====== S0 строб первых слов (0–0,42) ====== -->
<div class="sc" id="s0">
  <div class="shot" id="k1" style="background:#E9E7E4"><div class="ab" style="left:0;width:1080px;top:380px;text-align:center;font-family:'Marck Script';font-size:1100px;line-height:1100px;color:#111;white-space:nowrap">__W1__</div></div>
  <div class="shot" id="k2" style="background:#F15A1E"><div class="ab" style="left:0;width:1080px;top:140px;text-align:center;font-family:Oswald;font-weight:700;font-size:2200px;line-height:2000px;color:#111;transform:scaleX(.82);white-space:nowrap">__W1__</div></div>
  <div class="shot" id="k3" style="background:#0E6B70"><div class="ab" style="left:0;top:690px;width:1080px;border-top:3px dashed rgba(255,255,255,.6)"></div><div class="ab" style="left:0;top:1230px;width:1080px;border-top:3px dashed rgba(255,255,255,.6)"></div><div class="ab" style="left:0;width:1080px;top:600px;text-align:center;font-weight:800;font-size:760px;line-height:760px;color:#fff;white-space:nowrap">__W1__</div></div>
  <div class="shot" id="k4" style="background:#E7E5E5"><div class="ab" style="left:-300px;top:720px;white-space:nowrap;font-weight:800;font-size:420px;line-height:420px;color:#1a1a1a;letter-spacing:-.04em">__W12__</div></div>
  <div class="shot" id="k5" style="background:#E7E5E5"><div class="ab" style="left:-700px;top:740px;white-space:nowrap;font-weight:800;font-size:380px;line-height:380px;color:#1a1a1a;letter-spacing:-.04em">__W123__</div><div class="ab" style="left:420px;top:700px;width:700px;height:420px;background:#111"></div></div>
  <div class="shot" id="k6" style="background:#E7E5E5"><div class="ab" style="left:-300px;top:820px;white-space:nowrap;font-weight:800;font-size:220px;line-height:220px;color:#1a1a1a;letter-spacing:-.04em">__W123__</div><div class="ab" style="left:520px;top:810px;width:260px;height:240px;background:#111"></div></div>
  <div class="shot" id="k7" style="background:#E7E5E5"><div class="ab" style="left:0;width:1080px;top:860px;text-align:center;font-family:JBMono;font-weight:800;font-size:130px;line-height:140px;color:#1a1a1a;filter:blur(1.5px) contrast(6);letter-spacing:-.02em;white-space:nowrap">__W23__</div></div>
  <div class="shot" id="k8" style="background:#E7E5E5"><div class="ab" style="left:200px;top:900px;width:680px;height:120px;background:repeating-linear-gradient(0deg,#222 0 4px,transparent 4px 28px)"></div></div>
</div>

<!-- ====== S1 бумага: мелкая строка и ручка ====== -->
<div class="sc paper" id="s1"><div class="cam" id="s1cam">
  <div class="ab" id="gbig" style="left:360px;top:60px;font-family:'Marck Script';font-size:560px;line-height:560px;color:#b9b2ad;filter:blur(18px);opacity:0;white-space:nowrap">__BIGHAND__</div>
  <div class="txt" id="s1txt" style="top:700px"></div>
  <div class="ab" id="frame1" style="left:150px;top:690px;width:780px;height:112px;border:2px dashed #3A2A22;opacity:0"><i class="ab" style="left:-6px;top:-6px;width:10px;height:10px;background:#3A2A22"></i><i class="ab" style="right:-6px;bottom:-6px;width:10px;height:10px;background:#3A2A22"></i></div>
  <div class="ab" id="draft" style="left:60px;top:1130px;width:960px;font-family:'Marck Script';font-size:66px;line-height:84px;color:#5a4e48;white-space:nowrap;clip-path:inset(0 100% 0 0);opacity:.8"></div>
  <svg class="pen" style="left:40px;top:690px;width:60px;height:400px" viewBox="0 0 60 400"><path id="pv" d="M10 8 L8 390" stroke="#2A1E18" stroke-width="2.4"/></svg>
  <svg class="pen" style="left:880px;top:560px;width:180px;height:200px" viewBox="0 0 180 200"><path id="parc" d="M20 12 C120 20 168 90 140 188" stroke="#2A1E18" stroke-width="2.4"/></svg>
  <svg class="pen" style="left:120px;top:650px;width:840px;height:40px" viewBox="0 0 840 40"><path id="phl" d="M0 22 L822 14 C832 12 836 8 828 4" stroke="#2A1E18" stroke-width="2"/></svg>
  <svg class="pen" id="lasso" style="left:0;top:0;width:1080px;height:1920px" viewBox="0 0 1080 1920"><path id="lasso1" d="M1060 380 C900 330 520 440 330 760 C260 880 520 930 600 860" stroke="#2A1E18" stroke-width="2.4" opacity="0"/></svg>
</div><div class="vig"></div></div>

<!-- ====== S2 бирюза, влёт ====== -->
<div class="sc" id="s2"><div class="cam" id="s2cam">
  <div id="tealbg"></div>
  <div id="star"></div>
  <div id="sun"></div>
  <div id="ems"></div>
  <div id="dusts"></div>
  <div class="txt" id="s2txt" style="top:920px;font-size:66px"><div class="ln" id="l4"></div></div>
  <svg class="pen" style="left:210px;top:820px;width:660px;height:300px" viewBox="0 0 660 300"><path id="po1" d="M60 150 C40 60 220 10 420 24 C610 40 650 190 520 260 C380 320 110 280 70 180 C60 150 80 120 120 100" stroke="#E8521C" stroke-width="3.5"/></svg>
  <svg class="pen" style="left:290px;top:740px;width:500px;height:460px" viewBox="0 0 500 460"><path id="po2" d="M250 30 C120 60 60 260 170 400 C260 470 420 380 430 220 C436 110 360 20 270 40 C250 44 236 56 226 70" stroke="#161616" stroke-width="3"/></svg>
  <svg class="pen" style="left:80px;top:420px;width:900px;height:120px" viewBox="0 0 900 120"><path id="parc2" d="M20 90 C300 10 640 6 880 70" stroke="#fff" stroke-width="3"/></svg>
  <div id="tunnel"></div>
</div></div>

<!-- ====== S3 тепловая фигура с нимбом ====== -->
<div class="sc" id="s3"><div class="cam" id="s3cam">
  <div id="s3bg"></div>
  <div id="vperw"><video id="vper" src="assets/heat/person.mp4" muted playsinline data-start="__S3__" data-duration="__S3D__" data-track-index="2"></video></div>
  <video id="vsil" src="assets/heat/sil.mp4" muted playsinline data-start="__SIL__" data-duration="__SILD__" data-media-start="0" data-track-index="3"></video>
  <div class="bokeh" id="bk1" style="left:150px;top:520px;width:70px;height:70px;background:#FFB13B"></div>
  <div class="bokeh" id="bk2" style="left:860px;top:1260px;width:56px;height:56px;background:#C8291E"></div>
  <div class="bokeh" id="bk3" style="left:250px;top:1420px;width:48px;height:48px;background:#C8291E"></div>
  <svg class="pen" id="ringsvg" style="left:0;top:0;width:1080px;height:1920px"><ellipse id="ring" cx="472" cy="318" rx="112" ry="30" transform="rotate(-7 472 318)" stroke="#E8B35A" stroke-width="3.5"/><ellipse id="ring2" cx="472" cy="318" rx="112" ry="30" transform="rotate(-7 472 318)" stroke="#FFD27A" stroke-width="9" opacity=".25"/></svg>
  <div class="ab" id="comet" style="left:0;top:0;width:90px;height:8px;opacity:0;border-radius:4px;background:linear-gradient(90deg,rgba(255,210,122,0),#FFD27A);box-shadow:0 0 18px #FF9A3C"></div>
  <div id="heat-w">__TITLE__</div>
</div></div>

<!-- ====== S4 плитки → кольцо фото (A); позже полёт обложек (B) ====== -->
<div class="sc paper" id="s4"><div class="cam" id="s4cam">
  <div id="cloud">__CARDS__</div><div class="txt" id="r2txt" style="top:230px;font-size:66px;z-index:90"></div><div id="tiles"></div>
</div><div class="vig"></div></div>

<!-- ====== S5 перебор кадров на полудолю ====== -->
__HEROES__
<div id="hword"></div>
<div id="sqs"></div>

<!-- ====== S6 карточка с волной ====== -->
<div class="sc" id="s6" style="background:#0A0909"><div class="cam" id="s6cam">
  <div id="wave"></div>
  <div id="cardA"><img src="__CARD__"></div>
  <div id="s6txt"></div>
  <svg class="pen" style="left:520px;top:700px;width:300px;height:140px" viewBox="0 0 300 140"><path id="zz1" d="M10 110 L70 20 L110 100 L170 14 L230 96 L290 30" stroke="#F4F1EC" stroke-width="3"/><path id="zz2" d="M20 120 L90 40 L140 112 L200 30 L270 100" stroke="#E8521C" stroke-width="3"/></svg>
</div></div>

<!-- ====== S8 тепловая рука и удар ====== -->
<div class="sc" id="s8" style="background:#000"><div class="cam" id="s8cam">
  <div id="vhw" class="ab" style="left:0;top:0;width:1080px;height:1920px"><video id="vhand" src="assets/heat/hand7.mp4" muted playsinline data-start="__HAND0__" data-media-start="__HANDMS__" data-duration="__HANDD__" data-track-index="4"></video></div>
  <div id="s8txt"></div>
  <div id="flash8" class="full" style="background:radial-gradient(circle at 50% 62%,#fff 0%,rgba(255,200,120,.9) 30%,rgba(255,120,40,0) 70%);opacity:0"></div>
  <div id="sparks" class="ab" style="left:0;top:0;width:1080px;height:1920px;visibility:hidden"></div><div id="gls"></div>
</div></div>

<!-- ====== S9 буквы названия на каждый удар ====== -->
<div class="sc" id="s9"><div id="s9bg"></div><div id="s9glow"></div><div class="vig" id="s9vig" style="opacity:0"></div>
  <div id="lts"></div>
  <div id="tcard"><img id="tcimg" src="assets/ph/p0.jpg"></div>
  <div id="s9txt"></div>
</div>

<!-- ====== S10 точки и буквы ====== -->
<div class="sc paper" id="s10"><div class="cam" id="s10cam"><div id="p10"></div></div><div class="vig"></div></div>

<!-- ====== S11 финал ====== -->
<div class="sc paper" id="s11"><div class="cam" id="s11cam">
  <div id="ft">__WORDMARK__</div>
  <svg class="pen" style="left:70px;top:630px;width:940px;height:290px" viewBox="0 0 900 300" preserveAspectRatio="none"><path id="fov" d="M70 160 C50 60 250 14 470 24 C720 36 860 110 820 210 C780 290 520 292 300 280 C140 270 40 240 62 170 C72 140 100 120 150 100" stroke="#E8653A" stroke-width="4.5"/></svg>
  <div id="fs1" style="top:930px;font-size:50px"></div>
  <div id="fs3" style="top:1090px;font-size:60px;font-weight:700;line-height:84px"></div>
</div><div class="vig"></div></div>

<div id="fl"></div>

__VOICE__
<audio id="fx" class="clip" src="assets/sfx_mix.wav" data-start="0" data-duration="__END__" data-track-index="6" data-volume="0.42"></audio>
<audio id="mu" class="clip" src="assets/music_bed.wav" data-start="0" data-duration="__END__" data-track-index="7" data-volume="0.66"></audio>
</div>

<script>
const T=__T__, G=__G__, HT=__HT__, HK=__HK__, TPH=__TPH__, NB=__NCV__;
const LETTERS=__LETTERS__, LINK=__LINK__, EMOJI=__EMOJI__;
const HX=472,HY=330;              // голова тепловой фигуры (под клип assets/heat/person.mp4)
const END=T.END, P=T.P;
const tl=gsap.timeline({paused:true});
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
const NS='http://www.w3.org/2000/svg';
const FR=n=>n/60;
const hash=n=>{const x=Math.sin(n*127.1+311.7)*43758.5453;return x-Math.floor(x)};
const clamp=(v,a=0,b=1)=>Math.min(b,Math.max(a,v));
const eio=x=>x<.5?4*x*x*x:1-Math.pow(-2*x+2,3)/2;
const BEIGE='#A59A92', BROWN='#3A2A22', WHITE='#F4F1EC';
const on=(sel,t0,t1)=>{tl.set(sel,{autoAlpha:1},t0);if(t1!=null)tl.set(sel,{autoAlpha:0},t1)};
function flash(col,t,n=2,peak=.95){tl.set('#fl',{background:col,opacity:peak},t).set('#fl',{opacity:0},t+FR(n))}
// ручка: штрих рисуется за dur, длина считается в экранных пикселях (иначе пунктир при неравном масштабе)
function pen(sel,t,dur,ease='power2.inOut'){const e=$(sel);if(!e)return;const svg=e.ownerSVGElement,cs=getComputedStyle(svg);
  const vb=svg.viewBox.baseVal,w=parseFloat(cs.width)||1080,h=parseFloat(cs.height)||1920;
  const sx=vb&&vb.width?w/vb.width:1,sy=vb&&vb.height?h/vb.height:1;
  const tot=e.getTotalLength();let L=0,pp=e.getPointAtLength(0);for(let i=1;i<=60;i++){const q=e.getPointAtLength(tot*i/60);L+=Math.hypot((q.x-pp.x)*sx,(q.y-pp.y)*sy);pp=q}
  L*=1.25;e.style.strokeDasharray=L+' '+L;e.style.opacity=0;
  tl.set(sel,{opacity:1},t).fromTo(sel,{strokeDashoffset:L},{strokeDashoffset:0,duration:dur,ease},t)}
function words(parent,items,cls='w'){return items.map(([txt,t])=>{const s=document.createElement('span');s.className=cls;s.textContent=txt;s.dataset.t=t;parent.appendChild(s);return s})}
function line(parent,id){const d=document.createElement('div');d.className='ln';if(id)d.id=id;parent.appendChild(d);return d}
// слово: на своём времени бежевое, через 2 кадра полного цвета (без выезда и размытия)
function wordIn(sp,t,col=BROWN,beige=BEIGE){tl.set(sp,{opacity:1,color:beige},t).set(sp,{color:col},t+FR(2))}
// строка растёт и шагами едет влево (камера следит за последним словом)
function growLine(el,sp,col=BROWN,beige=BEIGE){if(!sp.length)return;const ch=sp.map(s=>s.textContent.length+1);const tot=ch.reduce((a,b)=>a+b,0);const k=.52*parseFloat(getComputedStyle(el).fontSize||50);
  let shown=0;tl.set(el,{x:(tot-ch[0])*k/2},0);
  sp.forEach((s,i)=>{const t=+s.dataset.t;shown+=ch[i];wordIn(s,t,col,beige);tl.set(el,{x:(tot-shown)*k/2},t)});
  tl.set(el,{x:0},+sp[sp.length-1].dataset.t+FR(4))}
// печать по букве
function typeLetters(el,txt,t,step,col=WHITE){const sp=[...txt].map(ch=>{const s=document.createElement('span');s.textContent=ch;s.style.opacity=0;s.style.whiteSpace='pre';el.appendChild(s);return s});
  sp.forEach((s,i)=>tl.set(s,{opacity:1,color:col},t+i*step));return sp}
function penOn(span,html){const d=document.createElement('div');d.innerHTML=html;span.appendChild(d.firstChild)}
const tgLogo=()=>{const d=document.createElement('div');d.className='tgl';return d};

/* ---------- S0: строб первых слов ---------- */
(function(){
  const a=T.s1;on('#s0',0,a+.01);
  const sh=[['#k1',0,.12],['#k2',.12,.24],['#k3',.24,.36],['#k4',.36,.48],['#k5',.48,.6],['#k6',.6,.72],['#k7',.72,.89],['#k8',.89,1]];
  sh.forEach(([id,x,y])=>on(id,x*a,y*a));
  tl.fromTo('#k4 div',{x:260},{x:-60,duration:.12*a,ease:'none'},.36*a);
  tl.fromTo('#k5 div:first-child',{x:200},{x:-120,duration:.12*a,ease:'none'},.48*a);
  tl.fromTo('#k5 div:last-child',{scaleX:1},{scaleX:.4,transformOrigin:'100% 50%',duration:.12*a},.48*a);
})();

/* ---------- S1: мелкая строка и ручка ---------- */
(function(){
  const box=$('#s1txt');const all=[];
  // по 3 строки на «страницу»; новая страница сменяет старую жёстко, с первого слова
  G.s1.forEach((ln,i)=>{const el=line(box);const sp=words(el,ln);all.push(...sp);growLine(el,sp);
    const pg=Math.floor(i/3);if(i%3==0&&pg>0){const t=ln[0][1];$$('#s1txt .ln').slice((pg-1)*3,pg*3).forEach(e=>tl.set(e,{autoAlpha:0},t))}
    if(i%3==0&&pg>0)tl.set(el,{autoAlpha:0},0).set(el,{autoAlpha:1},ln[0][1]);
    else if(pg>0)tl.set(el,{autoAlpha:0},0).set(el,{autoAlpha:1},G.s1[pg*3][0][1]);
  });
  const L1=box.querySelector('.ln');
  on('#s1',T.s1,T.hit1);
  tl.fromTo('#s1cam',{scale:1},{scale:1.06,duration:T.hit1-T.s1,ease:'none'},T.s1);
  // наведение из расфокуса в пунктирной рамке
  tl.fromTo(L1,{filter:'blur(7px)'},{filter:'blur(0px)',duration:.17,ease:'power1.out'},T.s1);
  tl.set('#frame1',{opacity:1},T.s1).set('#frame1',{opacity:0},T.s1+.2);
  // рукописный черновик: те же слова, пишется быстро, гаснет за 2 кадра
  const dr=G.s1.slice(0,2).map(l=>l.map(w=>w[0].toLowerCase()).join(' '));$('#draft').innerHTML=dr.join('<br>');
  const pt=G.pen<all.length?+all[G.pen].dataset.t:T.s1+.9;   // слово с овалом
  tl.to('#draft',{clipPath:'inset(0 0% 0 0)',duration:.62,ease:'none'},T.s1+.06);
  tl.to('#draft',{opacity:0,duration:FR(2)},pt+.61);
  tl.fromTo('#gbig',{opacity:0,x:60},{opacity:.7,x:0,duration:.25,ease:'power2.out'},T.s1+.18).to('#gbig',{opacity:0,duration:FR(3)},pt+.96);
  // ручка: черта, дуга, надчерта, лассо, овал с хвостом, подчёркивание последнего слова
  pen('#pv',pt-.44,.13,'power2.out');pen('#parc',pt-.39,.16,'power2.out');pen('#phl',pt+.11,.2,'power2.out');
  $('#lasso1').style.opacity=1;pen('#lasso1',pt-.34,.4,'power2.inOut');
  const ids=['#pv','#parc','#phl','#lasso1'];
  if(G.pen<all.length){
    penOn(all[G.pen],`<svg class="pen" viewBox="0 0 100 100" preserveAspectRatio="none" style="left:-6%;top:-22%;width:112%;height:150%"><path id="oval1" d="M10 52 C6 20 40 6 72 8 C100 12 104 56 82 84 C58 104 14 96 8 60 C7 50 12 40 22 34" stroke="#2A1E18" stroke-width="2.6"/></svg>`);
    penOn(all[G.pen],`<svg class="pen" viewBox="0 0 100 100" preserveAspectRatio="none" style="left:30%;top:100%;width:20%;height:230%"><path id="tail1" d="M96 0 L6 100" stroke="#2A1E18" stroke-width="2.4"/></svg>`);
    pen('#oval1',pt+.44,.2);pen('#tail1',pt+.64,.1,'power2.out');ids.push('#oval1','#tail1')}
  const lw=all[all.length-1];
  penOn(lw,`<svg class="pen" viewBox="0 0 100 40" preserveAspectRatio="none" style="left:-20%;top:84%;width:140%;height:60%"><path id="und1" d="M2 24 C30 10 58 32 98 14" stroke="#2A1E18" stroke-width="2.6"/></svg>`);
  pen('#und1',+lw.dataset.t,.05,'none');
  // всё нарисованное стирается за 1 кадр
  ids.forEach(id=>tl.set(id,{opacity:0},pt+.96));
  tl.set('#und1',{opacity:0},T.hit1-.04);
})();

/* ---------- удар 1: оранжевый кадр ---------- */
(function(){
  const t=T.hit1;
  flash('#F15A1E',t,3,1);
  const d=document.createElement('div');d.id='f1';d.className='full';d.style.cssText='z-index:96;visibility:hidden;pointer-events:none';
  d.innerHTML='<svg width="1080" height="1920" viewBox="0 0 1080 1920"><path d="M180 1020 L260 900 L340 1040 L420 880 L500 1030 L580 900" stroke="#fff" stroke-width="5" fill="none"/><circle cx="820" cy="960" r="120" stroke="#111" stroke-width="10" fill="none" style="filter:drop-shadow(0 0 40px #FFE9C0)"/></svg><div class="ab" style="left:120px;top:1120px;font-family:Marck Script;font-size:90px;color:#fff">стиль</div>';
  $('#main').appendChild(d);on('#f1',t,t+FR(3));
})();

/* ---------- S2: бирюза, предметы, влёт в солнце ---------- */
(function(){
  const sp=words($('#l4'),G.s2);
  const t0=T.s2, tf=T.fly;
  on('#s2',t0,tf+FR(13));
  tl.set('#fl',{background:'#0E6B70',opacity:1},t0).set('#fl',{opacity:0},t0+FR(2));
  tl.fromTo('#s2cam',{scale:1.4,filter:'blur(16px)'},{scale:1,filter:'blur(0px)',duration:.26,ease:'expo.out'},t0+FR(2));
  tl.to('#s2cam',{scale:1.09,duration:Math.max(.3,tf-t0-.35),ease:'none'},t0+.3);
  tl.fromTo('#tealbg',{x:-60},{x:50,duration:tf-t0+.05,ease:'none'},t0);
  tl.fromTo('#star',{x:-120,rotate:-14},{x:0,rotate:8,duration:tf-t0+.05,ease:'sine.inOut'},t0);
  const POS=[[230,610,150],[700,560,150],[130,1160,150],[800,1230,150],[560,1350,120]];
  EMOJI.slice(0,5).forEach((nm,i)=>{const e=document.createElement('img');e.className='em';e.src='assets/emoji/'+nm+'.png';
    e.style.left=POS[i][0]+'px';e.style.top=POS[i][1]+'px';e.style.width=POS[i][2]+'px';$('#ems').appendChild(e);
    const t=t0+.1+i*.06;
    tl.fromTo(e,{opacity:0,scale:.3,y:50,rotate:-25},{opacity:1,scale:1,y:0,rotate:(i%2?8:-10),duration:.3,ease:'back.out(1.8)'},t);
    tl.to(e,{y:(i%2?-30:26),x:(i%2?12:-10),duration:1.3,ease:'sine.inOut'},t+.3);
    // рассыпаются в пыль по очереди
    const td=tf-.65+i*.07;tl.to(e,{scale:1.5,opacity:0,filter:'blur(10px)',duration:.07,ease:'power1.in'},td);
    for(let n=0;n<4;n++){const du=document.createElement('div');du.className='dust';du.style.left=(POS[i][0]+60)+'px';du.style.top=(POS[i][1]+60)+'px';$('#dusts').appendChild(du);
      tl.fromTo(du,{opacity:1,x:0,y:0,scale:1},{opacity:0,x:(hash(i*9+n)-.5)*220,y:(hash(i*7+n+3)-.5)*220,scale:.3,duration:.22,ease:'power2.out'},td)}});
  growLine($('#l4'),sp,BROWN,'#6A8A88');
  if(sp.length)tl.set(sp[sp.length-1],{color:'#fff'},+sp[sp.length-1].dataset.t+FR(3));   // ключевое слово белеет
  tl.fromTo('#sun',{opacity:0,scale:.2},{opacity:1,scale:1.5,duration:.9,ease:'power2.in'},tf-.8);
  pen('#parc2',t0+.31,.4,'power2.out');tl.set('#parc2',{opacity:0},t0+1.01);
  pen('#po1',tf-.35,.2);pen('#po2',tf-.3,.2);
  // влёт в солнце: кадр закручивается, красный туннель сжимается вокруг слова
  tl.to('#s2cam',{rotate:38,scale:2.4,filter:'blur(14px)',duration:.17,ease:'power3.in'},tf-FR(3));
  tl.set('#tunnel',{opacity:0},0);
  tl.fromTo('#tunnel',{opacity:1,scale:2.6},{scale:.9,duration:.17,ease:'power3.in'},tf-FR(3));tl.set('#tunnel',{opacity:0},tf+FR(10));
})();

/* ---------- S3: тепловая фигура, комета, нимб, остывание ---------- */
(function(){
  const t0=T.s3, h=T.title;
  on('#s3',t0,T.s4);
  tl.fromTo('#s3cam',{scale:1.14},{scale:1.0,duration:.6,ease:'power2.out'},t0);
  tl.fromTo('#vperw',{filter:'hue-rotate(-100deg) brightness(.5)'},{filter:'hue-rotate(0deg) brightness(1)',duration:.33,ease:'power2.inOut'},t0);
  tl.fromTo('#bk1,#bk2,#bk3',{opacity:0},{opacity:.85,duration:.2,stagger:.06},t0+.05);
  tl.to('#bk1',{x:20,y:-26,duration:1,ease:'sine.inOut'},t0);tl.to('#bk2',{x:-18,y:22,duration:1,ease:'sine.inOut'},t0);tl.to('#bk3',{x:22,y:-14,duration:1,ease:'sine.inOut'},t0);
  tl.set('#comet',{opacity:1,x:70,y:450,rotate:-12},t0+.05);
  tl.to('#comet',{x:HX-90,y:HY-30,rotate:-8,duration:Math.max(.12,h-t0-.06),ease:'power2.in'},t0+.05);
  tl.set('#comet',{opacity:0},h+.01);
  [$('#ring'),$('#ring2')].forEach(e=>{e.setAttribute('pathLength','1');e.style.strokeDasharray='1 1'});
  tl.fromTo('#ring,#ring2',{strokeDashoffset:1},{strokeDashoffset:0,duration:.14,ease:'power2.out'},h);
  tl.set('#ring,#ring2',{opacity:0},h+.16);
  tl.fromTo('#heat-w',{opacity:0,y:20},{opacity:1,y:0,duration:.12,ease:'power2.out'},h-.02);
  // остывание ~0,3 с: фон светлеет, фигура — чёрный силуэт
  [[.16,'#1A1A1D'],[.22,'#4A4A4D'],[.30,'#8A8A8D'],[.38,'#C4C4C7'],[.45,'#E2E2E4']].forEach(([d,c])=>tl.set('#s3bg',{background:c},h+d));
  tl.set('#vperw',{filter:'hue-rotate(0deg) brightness(.6) saturate(.6)'},h+.17).set('#vperw',{opacity:0},h+.2);
  tl.set('#bk1,#bk2,#bk3',{opacity:0},h+.2);
  tl.set('#heat-w',{color:BROWN,textShadow:'none'},h+.34);
  tl.set('#vsil',{opacity:0},0);tl.set('#vsil',{opacity:1},h+.2);
  // 1 кадр туман, 1 кадр огонь
  tl.set('#s3bg',{background:'#EFEEEE'},h+.47).set('#vsil',{opacity:0},h+.47).set('#heat-w',{opacity:0},h+.47);
  tl.set('#s3bg',{background:'linear-gradient(0deg,#FFD65A 0%,#FF7A2F 30%,#B2230F 65%,#0A0909 100%)'},h+.49);
})();

/* ---------- S4: плитки → ровное 3D-кольцо фото (A), полёт обложек → сетка (B) ---------- */
const TA=T.TA, TB0=T.TB0, TB1=T.TB1, OMA=6.2832/10, eo=x=>1-Math.pow(1-x,3);
function ringPos(i,n,t,t0,om,R,phi,cy,D,base){
  const th=6.2832*i/n+om*(t-t0), sn=Math.sin(th), cs=Math.cos(th), zc=R*sn*Math.cos(phi), sc=D/(D-zc);
  return {x:540+R*cs*sc, y:cy+R*sn*Math.sin(phi)*sc, s:base*sc, sn, cs}}
const posA=(i,t)=>ringPos(i,12,t,TA,OMA,150+310*eo(clamp((t-TA)/.4)),(46-30*eio(clamp((t-TA)/(T.list-TA))))*Math.PI/180,900,1700,.9);
const CH=[...Array(NB)].map((_,i)=>({ax:260+hash(i)*220,ay:380+hash(i+3)*260,az:420+hash(i+5)*400,wx:.9+hash(i+7)*.9,wy:.8+hash(i+9)*.9,wz:.6+hash(i+11)*.7,p1:hash(i+13)*6.28,p2:hash(i+15)*6.28,p3:hash(i+17)*6.28,rz:10+hash(i+19)*18,ry:25+hash(i+21)*35}));
const COLS=Math.min(5,NB), ROWS=Math.ceil(NB/COLS);
const GX=i=>540+((i%COLS)-(COLS-1)/2)*198, GY=i=>960+(Math.floor(i/COLS)-(ROWS-1)/2)*296;
function posB(i,t){const c=CH[i],u=t-TB0;
  const zc=c.az*Math.sin(c.wz*u+c.p3), sc=1700/(1700-zc);
  const ch={x:540+c.ax*Math.sin(c.wx*u+c.p1)*sc, y:960+c.ay*Math.sin(c.wy*u+c.p2)*sc, s:.62*sc, rz:c.rz*Math.sin(.9*u+c.p1), ry:c.ry*Math.sin(.8*u+c.p2), sn:zc/c.az};
  const g=eio(clamp((t-(TB1-.95-i*.02))/.7));
  return {x:ch.x+(GX(i)-ch.x)*g, y:ch.y+(GY(i)-ch.y)*g, s:ch.s+(.71-ch.s)*g, rz:ch.rz*(1-g), ry:ch.ry*(1-g), sn:ch.sn*(1-g)}}
(function(){
  for(let i=0;i<12;i++){const d=document.createElement('div');d.className='tile';d.id='tl'+i;$('#tiles').appendChild(d)}
  const put=(c,p,op)=>{c.style.transform=`translate(${p.x.toFixed(1)}px,${p.y.toFixed(1)}px) scale(${p.s.toFixed(3)}) rotate(${(p.rz||0).toFixed(1)}deg) perspective(900px) rotateY(${(p.cs!=null?-p.cs*24:p.ry).toFixed(1)}deg)`;c.style.zIndex=Math.round(p.sn*50+60);if(op!=null)c.style.opacity=op};
  const aEnd=T.list+.04, stA={t:TA-.4};
  const drawA=()=>{for(let i=0;i<12;i++)put($('#cc'+i),posA(i,stA.t))};
  tl.to(stA,{t:aEnd,duration:aEnd-(TA-.4),ease:'none',onUpdate:drawA},TA-.4);drawA();
  // кольцо плиток растёт шагами на светлеющем фоне
  const s4=T.s4, steps=[[s4,3,70,'#1C1C1E'],[s4+.07,6,120,'#3A3A3C'],[s4+.14,9,160,'#6C6C6E'],[s4+.21,12,200,'#A8A8AA']];
  on('#s4',s4,aEnd);
  steps.forEach(([t,n,rad,bg],si)=>{tl.set('#s4',{backgroundColor:bg},t);
    for(let i=0;i<12;i++){const a=i/12*6.2832;const x=540+Math.cos(a)*rad*1.6,y=900+Math.sin(a)*rad*.62;
      tl.set('#tl'+i,{x,y,rotate:hash(i+si*13)*30-15,opacity:i<n?1:0,scale:i<n?1:.3,filter:'blur(2px)'},t)}});
  tl.set('#s4',{backgroundColor:'#E7E5E5'},TA);
  tl.set('#tiles',{opacity:0},TA);
  for(let i=0;i<12;i++){tl.set('#cc'+i,{opacity:0},0);tl.set('#cc'+i,{opacity:1},TA+i*.012);
    tl.to('#cc'+i+' .ov',{opacity:0,duration:.25,ease:'power2.out'},TA+.02+i*.012);tl.set('#cc'+i,{opacity:0},aEnd)}
  tl.fromTo('#s4cam',{scale:1.15},{scale:1,duration:.4,ease:'power3.out'},TA);
  // ---- B: только обложки стилей, хаотичный 3D-полёт → ровная сетка ----
  on('#s4',TB0,TB1);tl.set('#s4',{backgroundColor:'#E7E5E5'},TB0);tl.set('#s4cam',{scale:1},TB0);tl.set('#tiles',{opacity:0},TB0);
  const stB={t:TB0},O=[250,960];
  const drawB=()=>{const t=stB.t;
    for(let i=0;i<NB;i++){const c=$('#cb'+i),p=posB(i,t),bf=eo(clamp((t-(TB0+i*.035))/.3)),q=Object.assign({},p);
      q.x=O[0]+(p.x-O[0])*bf;q.y=O[1]+(p.y-O[1])*bf;q.s=p.s*(.3+.7*bf);put(c,q,t>=TB0+i*.035?1:0)}};
  tl.to(stB,{t:TB1,duration:TB1-TB0,ease:'none',onUpdate:drawB},TB0);drawB();
  for(let i=0;i<NB;i++)tl.set('#cb'+i,{opacity:0},0);
  const sp=words($('#r2txt'),G.ringB);growLine($('#r2txt'),sp,BROWN,BEIGE);
})();

/* ---------- S5: перебор кадров на полудолю ---------- */
(function(){
  const END5=T.END5;
  HT.forEach((t,i)=>{const id='#hr'+i;const t1=i<HT.length-1?HT[i+1]:END5;
    on(id,t,t1);
    if(i==0){tl.fromTo(id,{x:430,y:520,scale:.34,borderRadius:90},{x:0,y:0,scale:1,borderRadius:0,duration:.26,ease:'expo.out'},t);
      tl.fromTo(id+' img, '+id+' video',{scale:1.2},{scale:1.0,duration:.3,ease:'expo.out'},t)}
    else if(HK[i]=='p'){tl.fromTo(id+' img',{scale:1.0},{scale:1.1,duration:t1-t,ease:'none'},t)}
  });
  // подпись: мелкая, стоит на месте, бежевая → белая, каждое слово сменяет прошлое
  const hw=$('#hword');tl.set('#hword',{autoAlpha:1},HT[0]-.03).set('#hword',{autoAlpha:0},END5);
  G.list.forEach(([txt,t],i)=>{const sp=document.createElement('span');sp.textContent=txt;hw.appendChild(sp);
    tl.set(sp,{opacity:1,color:BEIGE},t).set(sp,{color:WHITE},t+FR(2));
    if(i<G.list.length-1)tl.set(sp,{display:'none'},G.list[i+1][1])});
  if(HT.length>3)flash('#0E6B70',HT[3]-.03,2,.8);
  // конец: серый мутный кадр → сетка квадратов → разлёт
  tl.set('#hr'+(HT.length-1),{filter:'grayscale(1) blur(6px)'},END5-FR(2));
  const sq=$('#sqs');
  for(let i=0;i<264;i++){const d=document.createElement('div');d.className='sq';const c=i%12,r=Math.floor(i/12);d.style.cssText=`left:${c*90}px;top:${r*90}px;width:90px;height:90px;background:hsl(${20+hash(i+40)*14},60%,${10+hash(i)*30}%)`;sq.appendChild(d);
    tl.set(d,{autoAlpha:1,opacity:1},END5+FR(2));
    tl.to(d,{x:(hash(i+3)-.5)*600,y:(hash(i+5)-.5)*600,scale:.15,opacity:0,duration:.26,ease:'power2.in'},END5+FR(4)+hash(i+2)*.06);
    tl.set(d,{autoAlpha:0},END5+.32)}
})();

/* ---------- S6: карточка, оранжевая волна, текст справа ---------- */
(function(){
  const sp=words($('#s6txt'),G.s6);
  const t0=T.s6, tu=T.tuda;
  on('#s6',t0,TB0);tl.set('#s6txt',{autoAlpha:1},t0);
  tl.fromTo('#cardA',{scale:.85,opacity:0},{scale:1,opacity:1,duration:.1,ease:'power3.out'},t0);
  tl.fromTo('#wave',{opacity:1,scale:1},{opacity:0,scale:2.6,duration:.2,ease:'power2.out'},t0);
  tl.to('#cardA',{x:-290,duration:.12,ease:'power3.inOut'},t0+.14);
  sp.forEach(s=>wordIn(s,+s.dataset.t,WHITE,'#8A8480'));
  pen('#zz1',t0+.64,.06,'none');pen('#zz2',t0+.67,.06,'none');
  [[.79,.84],[.89,.95],[1.03,1.09]].forEach(([a,b])=>{tl.set('#zz1',{opacity:0},t0+a).set('#zz2',{opacity:0},t0+a).set('#zz1',{opacity:1},t0+b).set('#zz2',{opacity:1},t0+b)});
  tl.set('#zz1',{opacity:0},t0+1.19).set('#zz2',{opacity:0},t0+1.19);
  tl.to('#s6cam',{scale:1.05,duration:Math.max(.3,TB0-t0),ease:'none'},t0);
  // последнее слово: карточка серая → квадраты → разлёт
  tl.set('#cardA',{filter:'grayscale(1) blur(3px)'},tu-.06).set('#cardA',{opacity:0},tu-.02);
  tl.set('#s6txt',{opacity:0},tu);
  const g=document.createElement('div');g.className='ab';g.style.cssText='left:0;top:0;width:1080px;height:1920px';$('#s6cam').appendChild(g);
  for(let i=0;i<70;i++){const d=document.createElement('div');d.className='ab';const c=i%7,r=Math.floor(i/7);d.style.cssText=`left:${220+c*48}px;top:${710+r*50}px;width:46px;height:48px;background:hsl(0,0%,${25+hash(i)*45}%);opacity:0`;g.appendChild(d);
    tl.set(d,{opacity:1},tu-.02);
    tl.to(d,{x:(hash(i+3)-.5)*900,y:(hash(i+5)-.5)*900,scale:.2,opacity:0,duration:.3,ease:'power2.in'},tu+.02+hash(i)*.04)}
})();

/* ---------- S8: тепловая рука, удар, печать по букве ---------- */
(function(){
  const t0=TB1, D=T.drop, box=$('#s8txt');
  const lines=G.s8.map(ln=>{const el=line(box);const sp=words(el,ln);return [el,sp]});
  if(!lines.length)lines.push([line(box),[]]);
  on('#s8',t0,T.s9);
  tl.fromTo('#vhw',{y:320,opacity:.4,filter:'blur(22px)'},{y:0,opacity:1,filter:'blur(0px)',duration:.28,ease:'power3.out'},t0);
  tl.fromTo('#s8cam',{scale:1.15},{scale:1,duration:.4,ease:'power2.out'},t0);
  tl.to('#s8cam',{scale:1.07,duration:Math.max(.3,T.s9-t0-.4),ease:'none'},t0+.4);
  lines.slice(0,-1).forEach(([el,sp])=>growLine(el,sp,WHITE,'#8A8480'));
  // последняя строка: слова + слово удара (оранжевое) и следующие — по букве
  const [lc,c0]=lines[lines.length-1];
  c0.forEach(s=>wordIn(s,+s.dataset.t,WHITE,'#8A8480'));
  const cu=document.createElement('span');cu.id='cur';
  G.type.forEach(([txt,t],i)=>{const w=document.createElement('span');w.style.cssText='display:inline-block;margin:0 .12em'+(i==0?';color:#FFB05A':'');lc.appendChild(w);
    typeLetters(w,txt,t,FR(2),i==0?'#FFB05A':WHITE)});
  lc.appendChild(cu);
  // курсор: за 2 кадра до удара, мигает 4/4 кадра
  for(let k=0;k<14;k++)tl.set('#cur',{opacity:k%2==0?1:0},D-FR(2)+k*FR(4));
  tl.set('#cur',{opacity:0},T.s9);
  // удар: вспышка, тряска, ладонь раскрыта
  tl.set('#flash8',{opacity:1},D).set('#flash8',{opacity:.55},D+FR(1)).set('#flash8',{opacity:0},D+FR(3));
  for(let k=0;k<7;k++)tl.set('#s8cam',{x:(k%2?9:-9)*(1-k/7),y:(k%2?-6:6)*(1-k/7)},D+k*FR(1));
  tl.set('#s8cam',{x:0,y:0},D+FR(8));
  tl.to('#vhw',{scale:1.06,duration:.2,ease:'power3.out',transformOrigin:'50% 70%'},D);
  // живой кулак: лёгкий поворот, ядро разгорается, искры
  tl.set('#vhw',{transformOrigin:'50% 80%'},t0);
  tl.fromTo('#vhw',{rotate:-2.5},{rotate:2.5,duration:Math.max(.3,D-t0+.6),ease:'sine.inOut'},t0+.3);
  tl.fromTo('#vhw',{filter:'brightness(.9) blur(0px)'},{filter:'brightness(1.12) blur(0px)',duration:Math.max(.3,D-t0+.4),ease:'power1.in'},t0+.3);
  const spk=$('#sparks');
  for(let i=0;i<40;i++){const d=document.createElement('div');d.className='spark';const x0=330+hash(i)*420,y0=950+hash(i+9)*300,ts=t0+.3+hash(i+4)*Math.max(.3,D-t0-.5);
    spk.appendChild(d);tl.fromTo(d,{x:x0,y:y0,scale:.6+hash(i+2)},{x:x0+(hash(i+7)-.5)*160,y:y0-260-hash(i+5)*300,duration:.55,ease:'power1.out'},ts);
    tl.set(d,{opacity:.95},ts).to(d,{opacity:0,duration:.5,ease:'power1.in'},ts+.05)}
  tl.set('#sparks',{autoAlpha:1},t0+.3).set('#sparks',{autoAlpha:0},D);
  // глитч 2 кадра: серый, полосы
  const gl=$('#gls');for(let k=0;k<6;k++){const d=document.createElement('div');d.className='gl';d.style.top=(500+k*190+hash(k)*60)+'px';d.style.height=(4+hash(k+4)*8)+'px';gl.appendChild(d);
    tl.set(d,{opacity:1,x:(hash(k)-.5)*300},T.s9-FR(2)).set(d,{opacity:0},T.s9)}
  tl.set('#s8cam',{filter:'grayscale(1) brightness(1.1) blur(2px)',x:-40},T.s9-FR(2)).set('#s8cam',{filter:'none',x:0},T.s9);
})();

/* ---------- S9: буквы названия по одной на удар, фон меняется на каждый удар ---------- */
(function(){
  const KIND=['light','red','orange','dark','vig'], BG={light:'#E7E5E5',red:'#0A0909',orange:'#E8521C',dark:'#0A0909',vig:'#E7E5E5'}, ROT=[-8,7,-6,5,-3];
  const B=T.s9b, T9=T.s10, n=LETTERS.length;
  const lts=LETTERS.map((ch,i)=>{const s=document.createElement('span');s.className='lt';s.textContent=ch;s.style.left=(110+i*(860/Math.max(1,n-1)))+'px';$('#lts').appendChild(s);return s});
  on('#s9',T.s9-.05,T9);
  tl.set('#tcimg',{attr:{src:'assets/ph/'+TPH[0]}},T.s9-.05);
  B.forEach((t,i)=>{const kind=KIND[i%5], ph=TPH[i%TPH.length], dark=(kind=='red'||kind=='dark'||kind=='orange');
    tl.set('#s9bg',{background:BG[kind]},t);
    tl.set('#s9glow',{opacity:kind=='red'?1:0},t);
    tl.set('#s9vig',{opacity:kind=='vig'||kind=='light'?1:0},t);
    lts.forEach(e=>tl.set(e,{color:dark?WHITE:BROWN},t));
    const now=i<B.length-1?lts.slice(i,i+1):lts.slice(i);   // на последний удар — все оставшиеся буквы
    now.forEach(e=>{tl.set(e,{opacity:1,color:(kind=='orange'?'#14C4D0':(dark?WHITE:BROWN))},t);
      tl.fromTo(e,{scale:1.6,y:-30},{scale:1,y:0,duration:.12,ease:'back.out(2)'},t)});
    tl.set('#tcard',{rotation:ROT[i%5]},t);
    if(kind=='dark'){ // переворот через ребро
      tl.set('#tcimg',{attr:{src:'assets/ph/'+TPH[(i+3)%TPH.length]}},t-FR(5));
      tl.fromTo('#tcard',{scaleX:1},{scaleX:.03,duration:FR(2.5),ease:'power2.in'},t-FR(5)).set('#tcimg',{attr:{src:'assets/ph/'+ph}},t-FR(2)).to('#tcard',{scaleX:1,duration:FR(3),ease:'power2.out'},t-FR(2));
    }else{tl.set('#tcimg',{attr:{src:'assets/ph/'+ph}},t);tl.fromTo('#tcard',{scale:.84},{scale:kind=='vig'?1.18:1,duration:.14,ease:'back.out(1.8)'},t)}
    tl.set('#tcimg',{scale:1},t-.001);
    tl.to('#tcimg',{scale:1.12,duration:(i<B.length-1?B[i+1]:T9)-t,ease:'none'},t);
    tl.set('#s9txt',{color:dark?WHITE:BROWN},t);
  });
  // мелкий текст голоса снизу; логотип Telegram перед словом «телеграм…»
  const box=$('#s9txt'), all=[];
  G.s9.forEach(ln=>{const el=line(box);ln.forEach(w=>{if(/^телеграм|^telegram/i.test(w[0])){const lg=tgLogo();el.appendChild(lg);tl.set(lg,{opacity:1},w[1])}all.push(...words(el,[w]))})});
  all.forEach(s=>{const t=+s.dataset.t;tl.set(s,{opacity:1,color:BEIGE},t);tl.set(s,{color:'inherit'},t+FR(2))});
})();

/* ---------- S10: точки, повёрнутые буквы, кипящие петли → слово ---------- */
(function(){
  const t0=T.s10, TW=T.TW;
  on('#s10',t0,T.s11);
  const P10=$('#p10');
  const big=document.createElement('div');big.className='full';big.innerHTML='<svg width="1080" height="1920" viewBox="0 0 1080 1920" style="filter:blur(26px)"><g stroke="#8a8688" stroke-width="46" fill="none"><ellipse cx="260" cy="860" rx="210" ry="260"/><ellipse cx="520" cy="1000" rx="120" ry="240"/><ellipse cx="760" cy="880" rx="150" ry="230"/><ellipse cx="520" cy="620" rx="190" ry="150"/></g></svg>';
  P10.appendChild(big);tl.set(big,{opacity:1},t0).to(big,{opacity:0,scale:1.1,duration:FR(8),ease:'power2.out'},t0+FR(2));
  const pts=[[130,420],[540,300],[940,460],[200,780],[860,820],[110,1180],[960,1220],[330,1480],[760,1500],[540,1130],[420,640],[690,1010]];
  pts.forEach((p,i)=>{const d=document.createElement('div');d.className='pdot';d.style.left=p[0]+'px';d.style.top=p[1]+'px';P10.appendChild(d);tl.fromTo(d,{opacity:0},{opacity:1,duration:FR(2)},t0+FR(5)+hash(i)*.05)});
  const SPOT=[[300,640,-24],[770,520,18],[200,1330,32],[840,1360,-16],[540,860,0],[160,980,22],[900,1040,-28],[520,1450,12]];
  const low=LETTERS.map(c=>c.toLowerCase());
  const LET=low.map((ch,i)=>[ch].concat(SPOT[i%SPOT.length]));
  LET.forEach(([ch,x,y,r],i)=>{const d=document.createElement('div');d.className='pl';d.textContent=ch;d.style.left=x+'px';d.style.top=y+'px';d.style.transform='rotate('+r+'deg)';d.id='pl'+i;P10.appendChild(d);
    tl.fromTo(d,{opacity:0},{opacity:1,duration:FR(2)},t0+FR(6)+i*.02)});
  // кипящие петли: 3 варианта формы, меняются каждые 2 кадра; гаснут за 2 кадра до удара
  const svg=document.createElementNS(NS,'svg');svg.setAttribute('class','pen');svg.setAttribute('style','left:0;top:0;width:1080px;height:1920px');svg.setAttribute('viewBox','0 0 1080 1920');P10.appendChild(svg);
  LET.slice(0,4).forEach((L,li)=>{const vs=[];
    for(let v=0;v<3;v++){const p=document.createElementNS(NS,'path');const x=L[1],y=L[2],j=n=>(hash(li*17+v*5+n)-.5)*16;
      p.setAttribute('d',`M${x-30+j(1)} ${y+j(2)} C${x-24+j(3)} ${y-50+j(4)} ${x+44+j(5)} ${y-44+j(6)} ${x+44+j(7)} ${y+j(8)} C${x+40+j(9)} ${y+50+j(10)} ${x-40+j(11)} ${y+48+j(12)} ${x-44+j(13)} ${y+j(14)} C${x-46+j(15)} ${y-20+j(16)} ${x-16+j(17)} ${y-40+j(18)} ${x+8+j(19)} ${y-40+j(20)}`);
      p.setAttribute('stroke','#E8653A');p.setAttribute('stroke-width','3');p.setAttribute('fill','none');p.setAttribute('stroke-linecap','round');p.style.opacity=0;svg.appendChild(p);vs.push(p)}
    const a=t0+FR(6),bnd=TW-FR(2);
    for(let tt=a,k=0;tt<bnd;tt+=FR(2),k++){vs.forEach((p,pi)=>tl.set(p,{opacity:pi==k%3?1:0},tt))}
    vs.forEach(p=>tl.set(p,{opacity:0},bnd))});
  // слово голоса мелко
  const f=document.createElement('div');f.className='ab';f.style.cssText='left:0;top:1580px;width:1080px;text-align:center;font-weight:600;font-size:44px';P10.appendChild(f);
  G.sub.forEach(([txt,t])=>{const sp=document.createElement('span');sp.textContent=txt;f.appendChild(sp);tl.set(sp,{opacity:0},0).set(sp,{opacity:1,color:BEIGE},Math.max(t,t0)).set(sp,{color:BROWN},Math.max(t,t0)+FR(2))});
  // буквы слетаются в РОВНОЕ слово (позиции измерены по вёрстке) и держатся до финала
  const WD=document.createElement('div');WD.style.cssText='position:absolute;left:0;top:830px;width:1080px;text-align:center;font-weight:800;font-size:190px;line-height:190px;letter-spacing:-.02em;white-space:nowrap;visibility:hidden';
  $('#s10cam').appendChild(WD);
  const tsp=LET.map(([ch])=>{const e=document.createElement('span');e.textContent=ch;e.style.display='inline-block';WD.appendChild(e);return e});
  LET.forEach(([ch,x,y,r],i)=>{const e=$('#pl'+i),ow=e.offsetWidth,oh=e.offsetHeight,cx=x-16+ow/2,cy=y-26+oh/2;
    const tx=tsp[i].offsetLeft+tsp[i].offsetWidth/2,ty=830+tsp[i].offsetTop+tsp[i].offsetHeight/2;
    tl.to(e,{x:tx-cx,y:ty-cy,rotate:0,scale:190/44,duration:.16,ease:'power3.in'},TW+i*.012)});
  tl.set('#p10 .pdot',{opacity:0},TW);
  tl.set('#s10cam',{opacity:0},T.s11-FR(3));
})();

/* ---------- S11: финал — слово с овалом ручкой, ссылка, призыв ---------- */
(function(){
  const t0=T.s11;
  on('#s11',t0);
  tl.set('#ft',{opacity:1,color:BEIGE},t0+FR(1)).set('#ft',{color:BROWN},t0+FR(3));
  tl.fromTo('#ft',{scale:.72,filter:'blur(10px)'},{scale:1,filter:'blur(0px)',duration:.22,ease:'power3.out'},t0+FR(1));
  pen('#fov',t0+.12,.16,'power2.out');
  const f1=[];LINK.forEach((w,i)=>{const t=t0+.2+i*.05;
    if(w=='@TG'){const lg=tgLogo();$('#fs1').appendChild(lg);tl.set(lg,{opacity:1},t);tl.fromTo(lg,{scale:.3},{scale:1,duration:.15,ease:'back.out(2)'},t)}
    else f1.push(...words($('#fs1'),[[w,t]]))});
  growLine($('#fs1'),f1,BROWN);
  const fs3=$('#fs3'), g=[];
  G.s10.forEach(ln=>{const el=line(fs3);g.push(...words(el,ln))});
  g.forEach(s=>wordIn(s,+s.dataset.t,BROWN,BEIGE));
  tl.fromTo('#s11cam',{scale:1},{scale:1.08,y:-24,duration:Math.max(.5,END-t0),ease:'sine.inOut'},t0);
  if(g.length){const tl0=+g[g.length-1].dataset.t;tl.fromTo('#fs3',{scale:1},{scale:1.05,duration:.1,ease:'power2.out'},tl0).to('#fs3',{scale:1,duration:.25,ease:'back.out(2)'},tl0+.1)}
})();

tl.set({},{},END);
window.__timelines=window.__timelines||{};window.__timelines['main']=tl;
</script>
</body></html>
