/* Ролик 30 «Как Клод монтирует»: один GSAP-таймлайн, всё детерминированно (без rAF и Math.random). */
(function () {
  const OR = '#D97757', ORL = '#E8916F', ORD = '#B85C3E', INK = '#1d1a17', GREEN = '#2FA36B', GREY = '#8a8178';
  const SH = '0 10px 30px rgba(60,40,20,.08)';
  const END = 38.4, PB = 1300;
  const tl = gsap.timeline({ paused: true });
  const $ = s => document.querySelector(s);
  const sc = $('#sc');

  /* ---------- помощники ---------- */
  function D(parent, css, html, cls) {
    const d = document.createElement('div');
    d.style.cssText = 'position:absolute;' + (css || '');
    if (cls) d.className = cls;
    if (html != null) d.innerHTML = html;
    parent.appendChild(d);
    return d;
  }
  function C(parent, cx, cy, w, h, css, html) { return D(parent, 'left:' + (cx - w / 2) + 'px;top:' + (cy - h / 2) + 'px;width:' + w + 'px;height:' + h + 'px;' + (css || ''), html); }
  const img = (n, w, css) => '<img src="assets/emoji/' + n + '.png" style="width:' + w + 'px;height:' + w + 'px;display:block;' + (css || '') + '">';
  const card = 'background:#fff;box-shadow:' + SH + ';';

  /* ---------- слои ---------- */
  const dots = 'background-color:#fbfaf7;background-image:radial-gradient(circle at 15px 15px,#e4ded5 1.6px,transparent 2px);background-size:30px 30px;';
  const cam = D(sc, 'left:0;top:0;width:1080px;height:1920px;' + dots.replace('background-color:#fbfaf7;', 'background-color:#fbfaf7;'));
  cam.id = 'cam';
  // фон мира шире экрана: сетка точек идёт вместе с камерой
  const camBg = D(cam, 'left:-400px;top:-400px;width:3600px;height:2800px;' + dots);
  const w2 = D(sc, 'left:0;top:0;width:1080px;height:1920px;overflow:hidden;opacity:0;' + dots);
  const w2c = D(w2, 'left:0;top:0;width:1080px;height:1920px;');
  const w2Bg = D(w2c, 'left:-400px;top:-400px;width:3600px;height:2800px;' + dots);
  const hdr = D(sc, 'left:0;top:0;width:1080px;height:1920px;z-index:50;pointer-events:none');
  gsap.set(cam, { filter: 'blur(0px)' });
  gsap.set(w2c, { filter: 'blur(0px)' });

  function spark(t, x, y, parent, n, r) {
    n = n || 8; r = r || 90;
    const cols = [OR, ORL, '#F6C177', ORD];
    for (let i = 0; i < n; i++) {
      const a = (i * 360 / n + 15) * Math.PI / 180;
      const s = D(parent, 'left:' + (x - 7) + 'px;top:' + (y - 7) + 'px;width:14px;height:14px;background:' + cols[i % 4] + ';opacity:0;z-index:20;transform:rotate(45deg)');
      tl.fromTo(s, { x: 0, y: 0, opacity: 1, scale: 1 }, { x: Math.cos(a) * r, y: Math.sin(a) * r, opacity: 0, scale: 0.3, duration: 0.55, ease: 'power2.out', immediateRender: false }, t);
    }
  }
  function toss(el, t, x0, y0, x1, y1, dur, peak) {
    gsap.set(el, { x: x0, y: y0, opacity: 0, scale: 0.8 });
    tl.set(el, { opacity: 1 }, t);
    tl.to(el, { x: x1, scale: 1, duration: dur, ease: 'power1.inOut' }, t);
    tl.to(el, { y: Math.min(y0, y1) - peak, duration: dur * 0.45, ease: 'power2.out' }, t);
    tl.to(el, { y: y1, duration: dur * 0.55, ease: 'power2.in' }, t + dur * 0.45);
    tl.set(el, { opacity: 0 }, t + dur);
  }
  const pop = (el, t, d, from) => tl.fromTo(el, { scale: from == null ? 0.6 : from, opacity: 0 }, { scale: 1, opacity: 1, duration: d || 0.3, ease: 'back.out(2.2)' }, t);

  /* =====================================================
     ШАПКА-ПОДПИСЬ
     ===================================================== */
  const W = [ // [текст, время, ключевое]
  ];
  const blocks = [
    { l: [['thin', [['Я', 0.0], ['собрал', 0.32], ['систему', 0.66]]], ['bold', [['моушн-монтажа', 1.34], ['в', 2.20], ['одном', 2.38], ['плагине', 2.66, 1]]]] },
    { l: [['thin', [['и', 3.38], ['теперь', 3.60], ['мои', 3.86], ['ролики', 4.04], ['монтирует', 4.38]]], ['bold', [['Клод', 5.02, 1]]]] },
    { l: [['thin', [['Вот', 5.80], ['как', 6.04], ['это', 6.24]]], ['bold', [['работает', 6.48, 1]]]] },
    { l: [['thin', [['Даёшь', 7.44], ['ему', 7.78], ['тему', 8.04], ['—', 8.30]]], ['bold', [['он', 8.64], ['пишет', 8.84], ['текст', 9.18, 1]]]] },
    { l: [['bold', [['Ты', 9.94], ['правишь,', 10.18, 1]]]] },
    { l: [['thin', [['и', 10.78], ['дальше', 10.94], ['он', 11.10], ['пишет', 11.30]]], ['bold', [['так,', 11.86], ['как', 12.14], ['говоришь', 12.34], ['ты', 12.78, 1]]]] },
    { l: [['thin', [['Потом', 13.38], ['он', 13.62], ['записывает', 13.82]]], ['bold', [['голос', 14.32, 1]]]] },
    { l: [['thin', [['и', 14.68], ['раскладывает', 14.92], ['его', 15.52], ['по', 15.70]]], ['bold', [['словам', 15.94, 1]]]] },
    { l: [['thin', [['На', 16.64], ['каждую', 16.84], ['фразу', 17.20], ['—', 17.50]]], ['bold', [['анимацию', 17.88, 1]]]] },
    { chips: [['плашки', 18.78], ['иконки', 19.48], ['переходы', 20.16], ['субтитры', 20.80], ['звук', 21.54]], t0: 18.70 },
    { l: [['bold', [['Выбираешь', 22.82], ['стиль', 23.30, 1]]]] },
    { l: [['thin', [['и', 23.88], ['весь', 24.06], ['ролик', 24.32]]], ['bold', [['собирается', 24.64], ['в', 25.18], ['нём', 25.34]]]] },
    { l: [['thin', [['От', 25.80], ['меня', 26.00], ['—', 26.30]]], ['bold', [['тема', 26.62], ['и', 26.94], ['пара', 27.10], ['правок', 27.44, 1]]]] },
    { l: [['thin', [['Этот', 27.78], ['ролик', 28.38], ['тоже', 28.76]]], ['bold', [['смонтировал', 29.02], ['он', 29.72, 1]]]] },
    { l: [['thin', [['Плагин', 30.38], ['—', 30.70], ['по', 30.82], ['ссылке', 31.04]]], ['bold', [['в', 31.38], ['шапке', 31.46], ['профиля', 31.78, 1]]]] },
    { l: [['thin', [['и', 32.20], ['в', 32.42]]], ['bold', [['телеграм-канале', 32.52, 1]]]] },
    { l: [['thin', [['Подпишись,', 33.54], ['чтобы', 34.28], ['не', 34.38], ['пропустить', 34.56]]], ['bold', [['новые', 35.04], ['стили', 35.38, 1]]]] },
  ];
  blocks.forEach((b, bi) => {
    const first = b.chips ? b.t0 : b.l[0][1][0][1];
    const next = blocks[bi + 1];
    const nextStart = next ? (next.chips ? next.t0 : next.l[0][1][0][1]) : END;
    const exit = next ? nextStart - 0.12 : END - 0.4;
    const box = D(hdr, 'left:0;top:150px;width:1080px;height:270px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-family:Onest,sans-serif;color:' + INK + ';text-align:center;opacity:0');
    tl.set(box, { opacity: 1 }, Math.max(0, first - 0.3));
    const items = [];
    if (b.chips) {
      const row = D(box, 'display:flex;flex-wrap:wrap;justify-content:center;gap:16px;width:980px;position:relative');
      b.chips.forEach((c, ci) => {
        const ch = D(row, 'position:relative;padding:8px 32px 12px;border-radius:44px;font:800 56px/1.1 Onest;background:' + OR + ';color:#fff;box-shadow:' + SH + ';opacity:0', c[0]);
        gsap.set(ch, { y: 18, scale: 0.7 });
        tl.to(ch, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: 'back.out(2)' }, c[1]);
        tl.to(ch, { backgroundColor: '#ffffff', color: INK, duration: 0.2 }, b.chips[ci + 1] ? b.chips[ci + 1][1] : c[1] + 1.1);
        items.push(ch);
      });
    } else {
      b.l.forEach(ln => {
        const thin = ln[0] === 'thin';
        const chars = ln[1].reduce((a, w) => a + w[0].length + 1, 0);
        let fs = thin ? 46 : 84;
        fs = Math.min(fs, Math.floor(1000 / (chars * (thin ? 0.55 : 0.6))));
        const line = D(box, 'position:relative;white-space:nowrap;font:' + (thin ? 500 : 800) + ' ' + fs + 'px/1.18 Onest;letter-spacing:' + (thin ? 0 : -1) + 'px;margin:' + (thin ? '0 0 2px' : '0') + ';display:flex;gap:' + (fs * 0.28) + 'px;justify-content:center');
        ln[1].forEach(w => {
          const s = D(line, 'position:relative;display:inline-block;opacity:0;' + (w[2] ? 'color:' + OR : ''), w[0]);
          gsap.set(s, { y: 18 });
          tl.to(s, { y: 0, opacity: 1, duration: 0.22, ease: 'power3.out' }, w[1]);
          if (w[2]) {
            const u = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
            u.setAttribute('viewBox', '0 0 100 14'); u.setAttribute('preserveAspectRatio', 'none');
            u.style.cssText = 'position:absolute;left:-2%;bottom:-' + Math.round(fs * 0.12) + 'px;width:104%;height:' + Math.round(fs * 0.2) + 'px;overflow:visible';
            u.innerHTML = '<path d="M2 9 Q 22 1 46 8 T 98 5" fill="none" stroke="' + OR + '" stroke-width="5" stroke-linecap="round" pathLength="1" stroke-dasharray="1" stroke-dashoffset="1" vector-effect="non-scaling-stroke"/>';
            s.appendChild(u);
            const p = u.firstChild;
            p.setAttribute('stroke-width', Math.max(4, Math.round(fs * 0.06)));
            tl.to(p, { strokeDashoffset: 0, duration: 0.35, ease: 'power2.out' }, w[1] + 0.12);
          }
          items.push(s);
        });
      });
    }
    // смена блока: старое уходит вверх с размытием 8 px
    if (next) tl.to(box, { y: -34, opacity: 0, filter: 'blur(8px)', duration: 0.26, ease: 'power2.in' }, exit);
    else tl.to(box, { opacity: 0, duration: 0.3 }, exit);
  });

  /* =====================================================
     МИР: ПАНЕЛЬ A (сцены 1–4)
     ===================================================== */
  const c = makeClawd(tl, cam, { x: 390, y: 1330, z: 3, scale: 3.5 });
  c.face(0, 'neutral'); // no-op
  gsap.set(c.root, { opacity: 0 });

  // --- сцена 1: коробка-плагин
  const box = C(cam, 390, 1170, 480, 380, card + 'border-radius:40px;z-index:4;overflow:hidden',
    '<img src="assets/logos/claude.svg" style="position:absolute;left:44px;top:46px;width:120px;height:120px">' +
    '<div style="position:absolute;left:40px;top:210px;font:800 52px/1 Onest;letter-spacing:-2px;color:' + INK + '">Motion Styles</div>' +
    '<div style="position:absolute;left:42px;top:288px;font:500 30px/1 Onest;color:' + GREY + '">плагин для монтажа</div>' +
    '<div style="position:absolute;left:0;bottom:0;width:100%;height:16px;background:' + ORD + '"></div>');
  // крышка: ширина = ширина карточки, петля в верхнем левом углу карточки (150, 980)
  const lid = C(cam, 390, 942, 480, 76, 'background:' + OR + ';border-radius:30px 30px 6px 6px;box-shadow:inset 0 -8px 0 ' + ORD + ',' + '0 10px 30px rgba(60,40,20,.12);z-index:5');
  lid.style.transformOrigin = '0% 100%';
  gsap.set([box, lid], { y: -1200 });
  tl.to([box, lid], { y: 0, duration: 0.42, ease: 'power2.in' }, 0.30);
  tl.set(c.root, { opacity: 1 }, 0.72);
  box.style.transformOrigin = '50% 100%';
  tl.to(box, { scaleY: 0.9, scaleX: 1.04, duration: 0.08, ease: 'power2.out' }, 0.72);
  tl.to(box, { scaleY: 1, scaleX: 1, duration: 0.3, ease: 'back.out(3)' }, 0.80);
  tl.fromTo(lid, { rotation: 0 }, { rotation: 0, duration: 0.01 }, 0.72);
  tl.to(lid, { y: 8, duration: 0.08 }, 0.72);
  tl.to(lid, { y: 0, duration: 0.3, ease: 'back.out(3)' }, 0.80);
  window.snd('soft/thud', 0.72, 0.5, 3);
  // крышка откидывается на «плагине»
  tl.set(lid, { zIndex: 1 }, 2.66);
  tl.to(lid, { rotation: -78, duration: 0.45, ease: 'back.out(1.3)' }, 2.66);
  window.snd('soft/open', 2.66, 0.4, 2);
  // Клод выглядывает
  tl.to(c.root, { y: 1100, duration: 0.3, ease: 'power2.out' }, 3.02);
  c.cy = 1100;
  c.look(3.1, 0, -1);
  c.blink(3.28);
  c.squat(3.40, 0.88, 0.16);
  // 3.60 выпрыгивает, 4.10 приземляется справа от коробки
  c.hop(3.50, 400, 380, { air: 0.40, dy: 260, snd: 'soft/thud', vol: 0.4, apex: false });
  window.snd('soft/pop2', 3.62, 0.35, 2);
  // 5.02 «Клод»: excited, ручки вверх, искры
  c.face(4.98, 'excited');
  c.arm(5.02, 'both', 82, 0.16);
  spark(5.04, 790, 1060, cam, 10, 150);
  window.snd('real/sparkle', 5.04, 0.22, 2);
  c.face(5.56, 'happy');
  c.arm(5.5, 'both', -10, 0.2);
  c.cx = 790; c.cy = 1360;

  // --- сцена 2: поворот, показывает ручкой, выезжает мини-кадр, коробка уезжает
  tl.to([box, lid], { x: '-=800', duration: 0.5, ease: 'power3.in' }, 5.66);
  window.snd('soft/swipe', 5.66, 0.3, 2);
  c.face(5.62, 'neutral');
  c.turn(5.60, -1);
  c.walk(5.68, 6.20, -500);
  c.turn(6.26, 1);
  c.arm(6.42, 'R', 28, 0.2);
  c.look(6.42, 1, 0);

  // мини-кадр (сквозной предмет)
  const FX = 840, FY = 1000;
  const frW = C(cam, FX, FY, 300, 533, 'z-index:6');
  const label = D(frW, 'left:0;top:-52px;width:300px;text-align:center;font:700 30px/1 Onest;color:#6f675e', 'ролик.mp4');
  const screen = D(frW, 'left:0;top:0;width:300px;height:533px;border-radius:28px;overflow:hidden;background:#fff;box-shadow:0 28px 60px rgba(60,40,20,.22);');
  const frFill = D(screen, 'left:0;top:0;width:300px;height:533px;background:#fff'); // фон кадра (меняется шторкой)
  gsap.set(frW, { x: 600, opacity: 0, scale: 1.33 });
  tl.to(frW, { x: 0, opacity: 1, duration: 0.5, ease: 'power3.out' }, 5.90);
  window.snd('real/whoosh_air', 5.86, 0.18, 2);
  function frTo(t, X, Y, s, dur, ease) { tl.to(frW, { x: X - FX, y: Y - FY, scale: s, duration: dur, ease: ease || 'power3.inOut' }, t); }
  function fpos(X, Y, s, lx, ly) { return { x: X + (lx - 150) * s, y: Y + (ly - 266.5) * s }; }

  // --- сцена 3: тема → текст
  const bub = C(cam, 540, 570, 800, 130, card + 'border-radius:65px;z-index:7;display:flex;align-items:center;gap:20px;padding:0 40px;box-sizing:border-box',
    img('bust_in_silhouette', 78, 'flex:none') + '<div style="font:700 42px/1.1 Onest;color:' + INK + ';white-space:nowrap">Тема: как Клод монтирует</div>');
  gsap.set(bub, { y: -120, opacity: 0 });
  tl.to(bub, { opacity: 1, duration: 0.12 }, 7.44);
  tl.to(bub, { y: 0, duration: 0.42, ease: 'bounce.out' }, 7.44);
  window.snd('soft/pop', 7.74, 0.4, 2);
  c.look(7.62, 1, -1);
  tl.to(bub, { y: -30, opacity: 0, scale: 0.8, duration: 0.3, ease: 'power2.in' }, 8.45);
  c.look(8.55, 0, 0.6);
  const kb = C(cam, 290, 1462, 200, 200, 'z-index:8', img('keyboard', 200));
  gsap.set(kb, { scale: 0, opacity: 0 });
  pop(kb, 8.45, 0.3);
  window.snd('soft/pop2', 8.50, 0.35, 2);
  c.squat(8.64, 0.86, 0.18);
  c.blink(8.2);
  // листок
  const sheet = C(cam, 300, 830, 320, 380, card + 'border-radius:26px;z-index:2;box-sizing:border-box;overflow:visible');
  const L = ['Как Клод монтирует', 'Привет! Сегодня', 'расскажу про монтаж', 'роликов за минуту.'];
  const shLines = [];
  L.forEach((tx, i) => {
    const ln = D(sheet, 'left:24px;top:' + (24 + i * 52 + (i ? 14 : 0)) + 'px;white-space:nowrap;font:' + (i ? 500 : 800) + ' ' + (i ? 24 : 25) + 'px/34px Onest;color:' + INK + ';clip-path:inset(0 100% 0 0)', tx);
    shLines.push(ln);
  });
  gsap.set(sheet, { scale: 0.6, opacity: 0 });
  pop(sheet, 8.70, 0.3);
  // печатают строки (листок и кадр)
  const frTxt = [];
  ['Как Клод', 'монтирует'].forEach((tx, i) => {
    frTxt.push(D(screen, 'left:0;top:' + (82 + i * 46) + 'px;width:300px;text-align:center;font:800 38px/46px Onest;color:' + INK + ';clip-path:inset(0 100% 0 0)', tx));
  });
  const typeT = [8.86, 9.12, 9.38, 9.60];
  shLines.forEach((ln, i) => tl.to(ln, { clipPath: 'inset(0 0% 0 0)', duration: 0.24, ease: 'steps(10)' }, typeT[i]));
  frTxt.forEach((ln, i) => tl.to(ln, { clipPath: 'inset(0 0% 0 0)', duration: 0.3, ease: 'steps(9)' }, 9.0 + i * 0.3));
  window.snd('real/typing_mac', 8.86, 0.22, 2);
  // ручки печатают попеременно
  for (let k = 0; k < 8; k++) {
    const t0 = 8.84 + k * 0.16, side = k % 2 ? 'L' : 'R';
    c.arm(t0, side, -48, 0.06);
    c.arm(t0 + 0.08, side, -12, 0.08);
  }
  c.look(9.0, 0.6, 0.6);

  // --- сцена 4: правка
  // зачёркивание слова «расскажу» в листке и замена сверху
  const strike = D(sheet, 'left:22px;top:' + (24 + 2 * 52 + 14 + 2) + 'px;width:112px;height:30px;overflow:visible');
  strike.innerHTML = '<svg viewBox="0 0 112 30" width="112" height="30" style="overflow:visible"><path d="M0 18 L112 11" stroke="#e5484d" stroke-width="4" stroke-linecap="round" fill="none" pathLength="1" stroke-dasharray="1" stroke-dashoffset="1"/></svg>';
  tl.to(strike.querySelector('path'), { strokeDashoffset: 0, duration: 0.25, ease: 'power2.out' }, 10.18);
  window.snd('soft/swipe', 10.18, 0.3, 2);
  const repl = D(sheet, 'left:24px;top:' + (24 + 2 * 52 + 14 - 46) + 'px;font:400 46px/1 AnastasiaScript,Onest;color:#e5484d;opacity:0;white-space:nowrap;transform:rotate(-5deg)', 'покажу');
  tl.to(repl, { opacity: 1, y: 0, duration: 0.3, ease: 'power2.out' }, 10.40);
  gsap.set(repl, { y: 8 });
  c.look(10.0, 1, 0);
  c.face(10.30, 'surprised');
  c.face(10.90, 'neutral');
  c.nod(10.94);
  window.snd('soft/pop', 10.96, 0.3, 1);
  c.face(11.45, 'happy');
  // папка «память»
  const fo = C(cam, 555, 1330, 170, 170, 'z-index:7');
  const foOpen = D(fo, 'left:0;top:0', img('open_file_folder', 170));
  const foShut = D(fo, 'left:0;top:0;opacity:0', img('file_folder', 170));
  const foLab = C(cam, 555, 1440, 220, 44, 'z-index:7;text-align:center;font:700 34px/44px Onest;color:' + GREY, 'память');
  gsap.set([fo, foLab], { scale: 0, opacity: 0 });
  pop(fo, 11.55, 0.3); pop(foLab, 11.62, 0.3);
  window.snd('soft/pop2', 11.58, 0.3, 1);
  // 12.0 Клод берёт листок: ручка вверх, листок приподнимается; 12.2 бросок в папку
  c.arm(11.95, 'R', 80, 0.15);
  c.look(11.95, 0.6, -0.4);
  tl.to(sheet, { y: -26, scale: 1.05, duration: 0.2, ease: 'power2.out' }, 12.0);
  c.squat(12.1, 1, 0.12);
  c.hop(12.14, 0, 70, { air: 0.30, snd: null, keepArms: true, armUp: 80 });
  window.snd('soft/whoosh', 12.2, 0.3, 2);
  tl.to(sheet, { y: 500, scale: 0.35, duration: 0.4, ease: 'power2.in' }, 12.22);
  tl.to(sheet, { opacity: 0, duration: 0.08 }, 12.56);
  tl.set(foOpen, { opacity: 0 }, 12.62);
  tl.set(foShut, { opacity: 1 }, 12.62);
  tl.fromTo(fo, { scaleY: 1 }, { scaleY: 0.86, duration: 0.07, ease: 'power2.out' }, 12.62);
  tl.to(fo, { scaleY: 1, duration: 0.3, ease: 'back.out(3)' }, 12.69);
  window.snd('real/ding', 12.63, 0.28, 3);
  c.arm(12.62, 'R', -10, 0.2);
  c.cx = c.cx; // позиция после hop на месте
  c.face(12.7, 'happy');

  /* ---------- пролёт A -> B (13.05–13.50), Клод и кадр летят с камерой ---------- */
  gsap.set(cam, { x: 0 });
  tl.to(cam, { x: -26, duration: 13.05, ease: 'none' }, 0);
  tl.to(cam, { x: -PB, duration: 0.45, ease: 'power4.inOut' }, 13.05);
  tl.to(cam, { filter: 'blur(14px)', duration: 0.225, ease: 'power2.in' }, 13.05);
  tl.to(cam, { filter: 'blur(0px)', duration: 0.225, ease: 'power2.out' }, 13.275);
  window.snd('real/whoosh_air', 13.02, 0.3, 3);
  c.squat(12.88, 0.9, 0.1);
  // Клод: world cx сейчас 830? (после ходьбы он на 190) -> в панель B на локальный x=260
  const cxNow = c.cx;
  c.hop(12.96, PB + 290 - cxNow, 150, { air: 0.45, dy: 90, ease: 'power4.inOut', snd: 'soft/thud', vol: 0.4 });
  tl.to(frW, { x: PB, duration: 0.45, ease: 'power4.inOut' }, 13.05);

  /* =====================================================
     ПАНЕЛЬ B: сцены 5–8
     ===================================================== */
  gsap.set(cam, { x: 0 }); // (начальное значение; ниже дрейф)
  tl.to(cam, { x: -PB - 26, duration: 13.2, ease: 'none' }, 13.5);

  // --- сцена 5: голос → слова (мини-кадр на эту сцену прячется, чтобы не резался краем)
  frTo(13.56, PB + 540, 1000, 0.5, 0.35, 'power2.in');
  tl.to(frW, { opacity: 0, duration: 0.25 }, 13.56);
  const mic = C(cam, PB + 140, 620, 170, 170, 'z-index:5', img('microphone', 170));
  gsap.set(mic, { scale: 0, opacity: 0 });
  pop(mic, 13.60, 0.35);
  window.snd('soft/pop', 13.62, 0.35, 1);
  c.look(13.65, -1, -1);
  c.blink(14.1);
  const NB = 24, bars = [];
  for (let i = 0; i < NB; i++) {
    const b = D(cam, 'left:' + (PB + 250 + i * 26) + 'px;top:' + (620 - 110) + 'px;width:18px;height:220px;border-radius:9px;background:' + (i % 3 === 1 ? ORL : OR) + ';z-index:5');
    gsap.set(b, { scaleY: 0.04, opacity: 0 });
    tl.set(b, { opacity: 1 }, 13.62 + i * 0.01);
    const kf = [];
    for (let tt = 13.62; tt < 16.30; tt += 0.05) {
      const idx = Math.max(0, Math.round((tt - i * 0.05) / 0.05));
      kf.push({ scaleY: Math.max(0.05, window.AMP[idx] || 0), duration: 0.05, ease: 'none' });
    }
    tl.to(b, { keyframes: kf }, 13.62);
    bars.push(b);
  }
  const track = C(cam, PB + 540, 850, 960, 20, 'background:#e4ded5;border-radius:10px;z-index:4');
  gsap.set(track, { scaleX: 0, opacity: 0 });
  tl.to(track, { scaleX: 1, opacity: 1, duration: 0.4, ease: 'power3.out' }, 14.2);
  const slots = [250, 540, 830], words = ['Потом', 'голос', 'словам'], times = ['0:13', '0:14', '0:15'], H = [15.0, 15.5, 15.94];
  const pills = [];
  slots.forEach((sx, i) => {
    const lab = C(cam, PB + sx, 935, 160, 40, 'z-index:4;text-align:center;font:700 32px/40px Onest;color:#6f675e;opacity:0', times[i]);
    tl.to(lab, { opacity: 1, duration: 0.2 }, 14.3);
    tl.to(lab, { opacity: 0, duration: 0.25 }, 16.2);
    const p = C(cam, PB + sx, 740, 280, 84, card + 'border-radius:42px;z-index:9;display:flex;align-items:center;justify-content:center;gap:12px',
      '<span style="font:800 40px/1 Onest;color:' + OR + '">' + words[i] + '</span><span style="font:700 26px/1 Onest;color:#6f675e;background:#f3efe8;border-radius:13px;padding:6px 10px">' + times[i] + '</span>');
    gsap.set(p, { scale: 0, opacity: 0 });
    const hit = H[i];
    tl.to(p, { scale: 1, opacity: 1, duration: 0.22, ease: 'back.out(2.4)' }, hit - 0.66);
    tl.to(p, { y: 929 - 740, duration: 0.40, ease: 'power2.in' }, hit - 0.40);
    tl.to(p, { y: 850 - 740, duration: 0.34, ease: 'back.out(1.6)' }, hit);
    tl.to(p, { rotation: i % 2 ? 5 : -5, duration: 0.1 }, hit);
    tl.to(p, { rotation: 0, duration: 0.3, ease: 'back.out(3)' }, hit + 0.1);
    window.snd('real/ui_click', hit, 0.3, 3);
    pills.push(p);
  });
  c.hop(14.70, 0, 190, { air: 0.40, apex: true, snd: null });
  c.hop(15.20, 250, 190, { air: 0.40, apex: true, snd: null });
  c.hop(15.64, 250, 190, { air: 0.40, apex: true, snd: 'soft/thud', vol: 0.3 });
  c.face(15.0, 'happy'); c.face(15.2, 'neutral'); c.face(16.0, 'happy');
  tl.to([mic, track, ...bars], { opacity: 0, y: '+=30', duration: 0.3, ease: 'power2.in' }, 16.2);
  tl.to(pills, { scale: 0.6, opacity: 0, duration: 0.3, ease: 'power2.in' }, 16.2);

  // --- сцена 6: камера наезжает на кадр, Клод кидает предметы
  tl.to(frW, { opacity: 1, duration: 0.25 }, 16.30);
  frTo(16.30, PB + 800, 1030, 1.6, 0.6);
  c.face(16.3, 'neutral');
  c.hop(16.50, -250, 90, { air: 0.36, snd: 'soft/thud', vol: 0.25 });
  c.hop(17.05, -250, 90, { air: 0.36, snd: 'soft/thud', vol: 0.25 });
  c.look(17.7, 1, -0.2);
  c.blink(17.9);
  const FXc = PB + 800, FYc = 1030, FS = 1.6;
  const hand0 = { x: PB + 290 + 190, y: 1450 - 62 * 3.5 };
  const mkGhost = (html, w, h, css) => C(cam, 0, 0, w, h, 'z-index:15;' + (css || ''), html);
  // 18.78 плашка
  const plate = D(screen, 'left:25px;top:372px;width:250px;height:60px;border-radius:18px;background:rgba(255,255,255,.55);border:2px solid rgba(255,255,255,.95);box-shadow:0 8px 22px rgba(60,40,20,.14);backdrop-filter:blur(8px)',
    '<div style="position:absolute;left:16px;top:14px;width:30px;height:30px;border-radius:50%;background:' + OR + '"></div><div style="position:absolute;left:62px;top:14px;width:130px;height:10px;border-radius:5px;background:' + INK + ';opacity:.8"></div><div style="position:absolute;left:62px;top:34px;width:90px;height:8px;border-radius:4px;background:' + GREY + ';opacity:.6"></div>');
  gsap.set(plate, { scale: 0, opacity: 0 });
  const g1 = mkGhost('', 96, 36, 'border-radius:12px;background:rgba(255,255,255,.7);border:2px solid #fff;box-shadow:' + SH);
  c.arm(18.66, 'R', 85, 0.12);
  c.hop(18.68, 0, 70, { air: 0.30, snd: 'soft/thud', vol: 0.25, keepArms: true, armUp: 85 });
  let p1 = fpos(FXc, FYc, FS, 150, 402);
  toss(g1, 18.78, hand0.x, hand0.y, p1.x, p1.y, 0.32, 160);
  tl.fromTo(plate, { scale: 0, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.3, ease: 'back.out(2.4)' }, 19.10);
  window.snd('soft/pop', 18.78, 0.35, 2);
  // 19.48 три иконки по очереди
  const iconNames = ['artist_palette', 'film_frames', 'glowing_star'], iconPos = [[62, 290], [150, 270], [238, 290]];
  c.arm(19.38, 'R', 85, 0.1);
  iconNames.forEach((nm, i) => {
    const tt = 19.48 + i * 0.2;
    const ic = D(screen, 'left:' + (iconPos[i][0] - 34) + 'px;top:' + (iconPos[i][1] - 34) + 'px;width:68px;height:68px', img(nm, 68));
    gsap.set(ic, { scale: 0, opacity: 0 });
    const gh = mkGhost(img(nm, 56), 56, 56);
    const pp = fpos(FXc, FYc, FS, iconPos[i][0], iconPos[i][1]);
    toss(gh, tt, hand0.x, hand0.y, pp.x, pp.y, 0.26, 120);
    tl.fromTo(ic, { scale: 0, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.28, ease: 'back.out(2.6)' }, tt + 0.26);
    window.snd(i === 0 ? 'soft/pop' : 'soft/pop2', tt, 0.3, 2);
  });
  c.hop(19.46, 0, 60, { air: 0.30, snd: null, keepArms: true, armUp: 85 });
  c.hop(19.86, 0, 55, { air: 0.26, snd: 'soft/thud', vol: 0.22, keepArms: true, armUp: 85 });
  // 20.16 переход: шторка
  const curtain = D(screen, 'left:0;top:0;width:300px;height:533px;background:' + OR + ';z-index:30');
  gsap.set(curtain, { x: -320 });
  tl.to(curtain, { x: 0, duration: 0.2, ease: 'power3.in' }, 20.16);
  tl.set(frFill, { backgroundColor: '#fdeee6' }, 20.36);
  tl.to(curtain, { x: 320, duration: 0.22, ease: 'power3.out' }, 20.36);
  window.snd('soft/swipe', 20.16, 0.35, 2);
  c.hop(20.14, 0, 60, { air: 0.28, snd: 'soft/thud', vol: 0.22, keepArms: true, armUp: 85 });
  // 20.80 субтитры
  const sub = D(screen, 'left:30px;top:466px;width:240px;height:44px;border-radius:12px;background:rgba(29,26,23,.85);color:#fff;font:700 20px/44px Onest;text-align:center;white-space:nowrap', 'Как Клод монтирует');
  gsap.set(sub, { scale: 0.7, opacity: 0, y: 14 });
  const g3 = mkGhost('<div style="width:64px;height:30px;border-radius:9px;background:' + INK + ';color:#fff;font:700 18px/30px Onest;text-align:center">Aa</div>', 64, 30);
  let p3 = fpos(FXc, FYc, FS, 150, 488);
  toss(g3, 20.80, hand0.x, hand0.y, p3.x, p3.y, 0.28, 130);
  tl.to(sub, { scale: 1, opacity: 1, y: 0, duration: 0.25, ease: 'back.out(2)' }, 21.08);
  c.hop(20.76, 0, 60, { air: 0.30, snd: 'soft/thud', vol: 0.22, keepArms: true, armUp: 85 });
  window.snd('soft/blip', 20.80, 0.3, 2);
  // 21.54 звук: динамик и кольца
  const spX = PB + 930, spY = 535;
  const sp = C(cam, spX, spY, 130, 130, 'z-index:8', img('loudspeaker', 130));
  gsap.set(sp, { scale: 0, opacity: 0 });
  const g4 = mkGhost(img('loudspeaker', 84), 84, 84);
  toss(g4, 21.54, hand0.x, hand0.y, spX, spY, 0.34, 150);
  tl.fromTo(sp, { scale: 0, opacity: 0 }, { scale: 1, opacity: 1, duration: 0.3, ease: 'back.out(2.4)' }, 21.88);
  c.hop(21.50, 0, 70, { air: 0.30, snd: 'soft/thud', vol: 0.22 });
  window.snd('real/sparkle2', 21.88, 0.22, 2);
  for (let k = 0; k < 6; k++) {
    const ring = C(cam, spX, spY, 130, 130, 'border:6px solid ' + OR + ';border-radius:50%;z-index:7;opacity:0');
    tl.fromTo(ring, { scale: 0.6, opacity: 0.9 }, { scale: 1.6, opacity: 0, duration: 0.7, ease: 'power2.out', immediateRender: false }, 21.9 + k * 0.28);
  }
  c.face(21.94, 'excited');
  c.arm(21.96, 'both', 82, 0.16);
  spark(21.98, PB + 290, 1300, cam, 8, 90);
  c.arm(22.5, 'both', -10, 0.2);
  tl.to(sp, { scale: 0, opacity: 0, duration: 0.25, ease: 'power2.in' }, 22.45);

  // --- сцена 7: выбор стиля
  const covers = ['dark-glass', 'soft-paper', 'red-grid', 'ios-glass'];
  const cx7 = [195, 425, 655, 885], cy7 = [740, 710, 710, 740], rot7 = [-10, -3, 3, 10];
  tl.to(label, { opacity: 0, duration: 0.2 }, 22.4);
  frTo(22.50, PB + 780, 1245, 1.15, 0.5);
  c.face(22.5, 'neutral');
  c.hop(22.40, -0, 30, { air: 0.2, snd: null });
  const cds = covers.map((nm, i) => {
    const d = C(cam, PB + cx7[i], cy7[i], 215, 382, 'z-index:6;border-radius:18px;overflow:hidden;box-shadow:0 12px 30px rgba(60,40,20,.2);background:url(assets/covers/' + nm + '.jpg) center/cover');
    gsap.set(d, { rotation: rot7[i], y: 90, opacity: 0 });
    tl.to(d, { y: 0, opacity: 1, duration: 0.32, ease: 'back.out(1.7)' }, 22.62 + i * 0.07);
    return d;
  });
  const ring = C(cam, PB + cx7[0], cy7[0], 229, 396, 'z-index:7;border:6px solid ' + OR + ';border-radius:22px;opacity:0');
  gsap.set(ring, { rotation: rot7[0] });
  tl.set(ring, { opacity: 1 }, 22.9);
  const seq = [0, 1, 2, 3, 0, 1], seqT = [22.92, 23.04, 23.16, 23.30, 23.48, 23.76];
  seq.forEach((ix, k) => {
    tl.to(ring, { x: cx7[ix] - cx7[0], y: cy7[ix] - cy7[0], rotation: rot7[ix], duration: k ? 0.09 : 0.01, ease: 'power2.out' }, seqT[k]);
    window.snd('soft/tick', seqT[k], 0.3, 1);
  });
  c.arm(22.80, 'R', 80, 0.12);
  c.arm(22.95, 'R', 20, 0.1);
  c.arm(23.10, 'R', 80, 0.1);
  c.arm(23.25, 'R', 20, 0.1);
  c.arm(23.45, 'R', 80, 0.1);
  c.arm(23.70, 'R', -10, 0.2);
  c.look(22.9, 0.8, -0.8);
  // мини-зум на выбранной
  tl.to(cds[1], { scale: 1.12, duration: 0.2, ease: 'back.out(2)' }, 23.78);
  tl.to([cds[0], cds[2], cds[3]], { scale: 0.92, opacity: 0.4, duration: 0.2 }, 23.78);
  tl.to(ring, { scale: 1.12, duration: 0.2, ease: 'back.out(2)' }, 23.78);
  c.face(23.86, 'happy');
  // 24.32 обложка вливается в кадр
  const frCover = D(screen, 'left:0;top:0;width:300px;height:533px;z-index:25;background:url(assets/covers/soft-paper-full.jpg) center/cover;clip-path:circle(0% at 50% 50%)');
  tl.to(ring, { opacity: 0, duration: 0.1 }, 24.28);
  tl.to([cds[0], cds[2], cds[3]], { y: 70, opacity: 0, duration: 0.25, ease: 'power2.in' }, 24.30);
  tl.to(cds[1], { x: 780 - cx7[1], y: 1245 - cy7[1], scale: 1.6, rotation: 0, duration: 0.42, ease: 'power3.inOut' }, 24.30);
  tl.to(cds[1], { opacity: 0, duration: 0.12 }, 24.72);
  tl.to(frCover, { clipPath: 'circle(80% at 50% 50%)', duration: 0.4, ease: 'power2.out' }, 24.62);
  window.snd('real/gear', 24.30, 0.3, 2);
  window.snd('real/ding', 24.64, 0.26, 3);
  spark(24.70, PB + 780, 1245, cam, 10, 220);
  c.arm(24.70, 'both', 80, 0.15);
  c.arm(25.2, 'both', -10, 0.2);
  c.face(25.5, 'neutral');

  // --- сцена 8: пауза, коктейль (hot_beverage вместо tropical_drink)
  frTo(25.70, PB + 860, 1230, 1.2, 0.5, 'power2.inOut');
  c.hop(25.56, 180, 40, { air: 0.3, snd: 'soft/thud', vol: 0.25 });
  c.lean(26.12, -15, 0.45);
  c.face(26.10, 'relaxed');
  const drink = c.attach('R', 'assets/emoji/hot_beverage.png', 34, 14, -14, 20);
  gsap.set(drink, { opacity: 0 }); tl.to(drink, { opacity: 1, duration: 0.2 }, 26.1);
  c.arm(26.14, 'R', 50, 0.3);
  const bb1 = C(cam, PB + 860, 640, 340, 108, card + 'border-radius:54px;z-index:7;display:flex;align-items:center;gap:14px;padding:0 30px;box-sizing:border-box', img('bust_in_silhouette', 62, 'flex:none') + '<div style="font:700 42px/1 Onest;color:' + INK + '">тема</div>');
  const bb2 = C(cam, PB + 860, 770, 340, 108, card + 'border-radius:54px;z-index:7;display:flex;align-items:center;gap:14px;padding:0 30px;box-sizing:border-box', img('bust_in_silhouette', 62, 'flex:none') + '<div style="font:700 42px/1 Onest;color:' + INK + '">2 правки</div>');
  gsap.set([bb1, bb2], { scale: 0, opacity: 0 });
  pop(bb1, 26.62, 0.3); pop(bb2, 27.10, 0.3);
  window.snd('soft/pop', 26.64, 0.35, 2); window.snd('soft/pop2', 27.12, 0.35, 2);
  c.blink(27.0);

  /* ---------- нырок в кадр (27.78–28.55) ---------- */
  const cx8 = PB + 860, cy8 = 1230;
  tl.set(cam, { transformOrigin: cx8 + 'px ' + cy8 + 'px' }, 27.7);
  tl.to(cam, { scale: 3.0, x: 540 - cx8, y: 960 - cy8, duration: 0.74, ease: 'power3.in' }, 27.78);
  tl.to(cam, { filter: 'blur(18px)', duration: 0.5, ease: 'power2.in' }, 27.86);
  const frWhite = D(screen, 'left:0;top:0;width:300px;height:533px;z-index:40;opacity:0;' + dots);
  tl.to(frWhite, { opacity: 1, duration: 0.2 }, 28.28);
  window.snd('real/deep_whoosh', 27.76, 0.3, 3);

  /* =====================================================
     МИР 2 (белый): сцены 9–10 — «этот ролик»
     ===================================================== */
  tl.set(w2, { opacity: 1 }, 28.40);
  tl.fromTo(w2, { scale: 1.15, filter: 'blur(14px)' }, { scale: 1, filter: 'blur(0px)', duration: 0.5, ease: 'power2.out' }, 28.40);
  tl.set(cam, { opacity: 0 }, 28.56);
  const c2 = makeClawd(tl, w2c, { x: 540, y: -300, z: 3, scale: 3.5 });
  gsap.set(c2.face, { x: 9 }); c2.faceBase = 9;
  gsap.set(c2.root, { opacity: 0 });
  tl.set(c2.root, { opacity: 1 }, 28.46);
  tl.to(c2.root, { y: 1350, duration: 0.34, ease: 'power2.in' }, 28.50);
  tl.to(c2.sq, { scaleX: 1.14, scaleY: 0.84, duration: 0.08, ease: 'power2.out' }, 28.84);
  tl.to(c2.sq, { scaleX: 1, scaleY: 1, duration: 0.3, ease: 'back.out(2.6)' }, 28.92);
  window.snd('soft/thud', 28.84, 0.4, 3);
  c2.cx = 540; c2.cy = 1350;
  c2.face(29.0, 'neutral');
  c2.turn(29.05, 0);
  c2.blink(29.4);
  c2.arm(29.2, 'R', 40, 0.2);
  c2.arm(29.5, 'R', -10, 0.2);
  // 29.72 «он»: подмигивание + поклон + искры
  c2.face(29.70, 'wink');
  tl.to(c2.air, { y: 22 / 3.5, duration: 0.14, ease: 'power2.out' }, 29.72);
  tl.to(c2.sq, { scaleY: 0.86, scaleX: 1.06, duration: 0.14, ease: 'power2.out' }, 29.72);
  tl.to(c2.air, { y: 0, duration: 0.3, ease: 'back.out(2)' }, 29.90);
  tl.to(c2.sq, { scaleY: 1, scaleX: 1, duration: 0.3, ease: 'back.out(2)' }, 29.90);
  spark(29.78, 540, 1020, w2c, 10, 150);
  window.snd('real/sparkle', 29.74, 0.25, 3);
  c2.face(30.0, 'happy');

  // --- пролёт в панель D (30.10–30.55)
  tl.to(w2c, { x: -22, duration: 1.5, ease: 'none' }, 28.5);
  tl.to(w2c, { x: -PB, duration: 0.45, ease: 'power4.inOut' }, 30.10);
  tl.to(w2c, { filter: 'blur(14px)', duration: 0.225, ease: 'power2.in' }, 30.10);
  tl.to(w2c, { filter: 'blur(0px)', duration: 0.225, ease: 'power2.out' }, 30.325);
  tl.to(w2c, { x: -PB - 24, duration: 7.8, ease: 'none' }, 30.55);
  window.snd('real/whoosh_air', 30.06, 0.3, 3);
  c2.hop(30.00, PB + 290 - 540, 150, { air: 0.45, dy: 100, ease: 'power4.inOut', snd: 'soft/thud', vol: 0.4 });
  c2.face(30.6, 'neutral'); c2.turn(30.6, 1);

  // --- сцена 10: профиль, ссылка, телеграм, кнопка
  const px = PB + 540;
  const pc = C(w2c, px, 740, 920, 380, card + 'border-radius:44px;z-index:5');
  D(pc, 'left:44px;top:44px;width:170px;height:170px;border-radius:50%;background:linear-gradient(145deg,' + ORL + ',' + ORD + ');overflow:hidden', '<div style="margin:30px 0 0 34px">' + img('bust_in_silhouette', 104) + '</div>');
  D(pc, 'left:244px;top:56px;font:800 66px/1 Onest;letter-spacing:-1px;color:' + INK, 'janclaude.ai');
  D(pc, 'left:246px;top:142px;font:500 34px/1.2 Onest;color:' + GREY, 'Claude и моушн-монтаж');
  const linkRow = D(pc, 'left:40px;top:262px;width:840px;height:92px;border-radius:46px;background:#f4f0ea;border:3px solid transparent;display:flex;align-items:center;gap:16px;padding:0 24px;box-sizing:border-box;font:700 38px/1 Onest;color:' + INK, img('link', 54) + 'Motion Styles — плагин');
  gsap.set(pc, { y: 70, opacity: 0, scale: 0.9 });
  tl.to(pc, { y: 0, opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(1.8)' }, 30.38);
  window.snd('soft/pop', 30.50, 0.35, 2);
  tl.to(linkRow, { backgroundColor: '#fbe5da', borderColor: OR, scale: 1.04, duration: 0.25, ease: 'back.out(2)' }, 31.46);
  window.snd('soft/blip', 31.50, 0.3, 2);
  c2.arm(31.50, 'R', 70, 0.2);
  c2.look(31.5, 0.8, -1);
  const tg = C(w2c, px, 1045, 820, 130, card + 'border-radius:65px;z-index:5;display:flex;align-items:center;justify-content:center;gap:24px',
    '<img src="assets/logos/telegram.svg" style="width:84px;height:84px"><div style="font:700 52px/1 Onest;color:' + INK + '">t.me/janclaude_ai</div>');
  gsap.set(tg, { y: 60, opacity: 0, scale: 0.9 });
  tl.to(tg, { y: 0, opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(1.8)' }, 32.52);
  window.snd('soft/pop2', 32.60, 0.35, 2);
  c2.arm(32.55, 'R', 20, 0.2);
  const btn = C(w2c, px, 1500, 640, 130, 'border-radius:65px;background:' + OR + ';box-shadow:0 12px 30px rgba(184,92,62,.35);z-index:5;overflow:hidden');
  const bt1 = D(btn, 'left:0;top:0;width:640px;height:130px;text-align:center;font:800 54px/130px Onest;color:#fff', 'Подписаться');
  const bt2 = D(btn, 'left:0;top:0;width:640px;height:130px;text-align:center;font:800 50px/130px Onest;color:#fff;opacity:0', 'Вы подписаны ✓');
  gsap.set(btn, { scale: 0, opacity: 0 });
  tl.to(btn, { scale: 1, opacity: 1, duration: 0.35, ease: 'back.out(2)' }, 33.0);
  c2.face(33.0, 'excited'); c2.face(33.2, 'neutral');
  c2.hop(33.06, 250, 260, { air: 0.44, dy: -15, snd: null });
  tl.to(btn, { y: 12, scaleY: 0.92, scaleX: 1.02, duration: 0.08, ease: 'power2.out' }, 33.60);
  tl.to(btn, { y: 0, scaleY: 1, scaleX: 1, duration: 0.3, ease: 'back.out(3)' }, 33.68);
  tl.to(btn, { backgroundColor: GREEN, boxShadow: '0 12px 30px rgba(47,163,107,.35)', duration: 0.2 }, 33.66);
  tl.to(bt1, { opacity: 0, duration: 0.15 }, 33.66);
  tl.to(bt2, { opacity: 1, duration: 0.2 }, 33.72);
  window.snd('real/button1', 33.60, 0.35, 3);
  window.snd('real/sparkle', 33.86, 0.22, 2);
  spark(33.72, px, 1435, w2c, 10, 150);
  c2.face(33.8, 'happy');
  // машет ручкой
  for (let k = 0; k < 4; k++) {
    c2.arm(34.3 + k * 0.5, 'R', 85, 0.18);
    c2.arm(34.3 + k * 0.5 + 0.25, 'R', 45, 0.18);
  }
  c2.arm(36.4, 'R', -10, 0.25);
  c2.blink(36.9);
  c2.look(35.0, 0, 0);

  // скрытые начальные состояния для элементов, которые первые 28 с живут в cam, остаются на сцене
  window.__timelines = window.__timelines || {};
  window.__timelines['main'] = tl;
  document.title = JSON.stringify(window.SFX);
})();
