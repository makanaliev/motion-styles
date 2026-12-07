/* Motion Styles · Pixel Pal · стартовые сцены. build.py кладёт этот файл в папку ролика как scenes.js —
   дальше сцены пишутся под свой текст (пример полного ролика: assets/pixel/example-30.js, ролик 30 «Как Клод монтирует»).
   Из build.py приходят: window.END, window.K (время ключевых слов), window.CAPS (шапка-подпись), window.TEXT (надписи). */
(function () {
  const END = window.END, K = window.K, T = window.TEXT || {};
  const tl = gsap.timeline({ paused: true });
  const P = moPixel(tl, END);
  const sc = document.querySelector('#sc');
  const { cam, hdr } = P.world(sc);
  P.header(hdr, window.CAPS || []);
  const PB = 1300; // вторая «панель» мира правее, камера туда переезжает к призыву

  // --- 1. Клод выпрыгивает и радуется
  const c = makeClawd(tl, cam, { x: 390, y: 1330, scale: 3.4, z: 4 });
  gsap.set(c.root, { opacity: 0, y: 1330 + 220 });
  tl.to(c.root, { opacity: 1, duration: 0.1 }, 0.05);
  tl.to(c.root, { y: 1330, duration: 0.42, ease: 'back.out(2)' }, 0.05);
  window.snd('soft/pop', 0.1, 0.4, 2);
  c.face(0.3, 'happy');
  c.arm(0.5, 'R', 80, 0.18); c.arm(0.75, 'R', 40, 0.18); c.arm(1.0, 'R', 80, 0.18); c.arm(1.25, 'R', -10, 0.2);
  c.blink(1.8);

  // --- 2. мини-кадр «ролик.mp4» выезжает справа
  const F = P.frame(cam, 800, 1000, { label: T.FRAME || 'ролик.mp4' });
  F.show(K.frame, 400);
  window.snd('soft/whoosh', K.frame - 0.04, 0.18, 2);
  c.look(K.frame + 0.1, 1, 0);
  c.arm(K.frame + 0.15, 'R', 28, 0.2);

  // --- 3. Клод работает: кидает в кадр заголовок и иконки
  c.face(K.work, 'excited');
  F.title(K.work + 0.1, T.FRAME_TITLE || 'Новый<br>ролик');
  F.tint(K.work + 0.1, '#fdeee6');
  const icons = ['artist_palette', 'film_frames', 'glowing_star'];
  icons.forEach((n, i) => {
    const t = K.work + 0.45 + i * 0.35;
    const h = c.hand('R', 60);
    const ic = P.D(cam, 'left:0;top:0;z-index:7', P.img(n, 62));
    P.toss(ic, t, h.x - 31, h.y - 31, 800 - 31 - 78 + i * 78, 1000 - 266 + 200, 0.32, 140);
    c.arm(t - 0.08, 'R', 85, 0.1); c.arm(t + 0.08, 'R', 20, 0.16);
    c.squat(t, 0.9, 0.1); c.squat(t + 0.12, 1, 0.16);
    window.snd(i % 2 ? 'soft/pop2' : 'soft/pop', t + 0.3, 0.32, 2);
  });
  c.face(K.work + 1.6, 'happy');
  F.done(K.done);
  window.snd('soft/shimmer', K.done + 0.05, 0.25, 3);
  c.hop(K.done + 0.1, 0, 120, { air: 0.36 });

  // --- 4. призыв: камера уезжает вправо, второй Клод показывает ссылку и жмёт «Подписаться»
  tl.to(cam, { x: -PB, duration: 0.6, ease: 'power3.inOut' }, K.cta - 0.35);
  window.snd('soft/whoosh', K.cta - 0.35, 0.2, 2);
  const cx = PB + 540;
  P.cta(cam, cx, { card: K.cta, link: K.link, tg: K.tg, btn: K.sub, press: K.sub + 0.6 },
    { name: T.NAME, sub: T.NAME_SUB, link: T.LINK, tg: T.TG });
  const c2 = makeClawd(tl, cam, { x: cx - 260, y: 1400, scale: 2.4, z: 6 });
  c2.face(K.cta, 'happy');
  c2.arm(K.link, 'R', 70, 0.2); c2.look(K.link, 0.8, -1);
  c2.arm(K.tg, 'R', 20, 0.2);
  c2.hop(K.sub + 0.05, 250, 200, { air: 0.44, snd: null });
  c2.face(K.sub + 0.7, 'excited'); c2.face(K.sub + 1.1, 'happy');
  for (let k = 0; k < 3; k++) { c2.arm(K.sub + 1.2 + k * 0.5, 'R', 85, 0.18); c2.arm(K.sub + 1.45 + k * 0.5, 'R', 45, 0.18); }
  c2.blink(END - 0.8);

  window.__timelines = window.__timelines || {};
  window.__timelines['main'] = tl;
  P.finish('main'); // список звуков для build.py
})();
