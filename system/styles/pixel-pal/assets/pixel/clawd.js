/* Мини-Клод «Пиксель-объём». Всё движение добавляется в ОДИН переданный GSAP-таймлайн.
   Без requestAnimationFrame и случайностей. Единицы внутри SVG: 1 ед. = S пикселей (S=2.6, корпус 100 ед. = 260 px).
   Порядок вызовов по времени у одного Клода — хронологический (состояние cx, cy, emo, faceBase ведётся при сборке). */
(function () {
  const NS = 'http://www.w3.org/2000/svg';
  const OR = '#D97757', ORL = '#E8916F', ORD = '#B85C3E', INK = '#1d1a17';
  window.SFX = window.SFX || [];
  window.snd = function (name, t, vol, pri) { window.SFX.push({ n: name, t: +t.toFixed(3), v: vol, p: pri || 1 }); };

  function el(tag, attrs, parent) {
    const e = document.createElementNS(NS, tag);
    for (const k in attrs) e.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(e);
    return e;
  }

  window.makeClawd = function (tl, host, o) {
    o = o || {};
    const S = o.scale || 2.6;
    const root = document.createElement('div');
    root.style.cssText = 'position:absolute;left:0;top:0;width:0;height:0;z-index:' + (o.z || 3);
    host.appendChild(root);
    const svg = el('svg', { viewBox: '-110 -130 220 150', width: 220 * S, height: 150 * S });
    svg.style.cssText = 'position:absolute;left:' + (-110 * S) + 'px;top:' + (-130 * S) + 'px;overflow:visible';
    root.appendChild(svg);

    const shadow = el('ellipse', { cx: 0, cy: 2, rx: 56, ry: 7, fill: '#3b2a20', opacity: 0.14 }, svg);
    const air = el('g', {}, svg);
    const flip = el('g', {}, air);
    const sq = el('g', {}, flip);
    // ножки (4 шт.), тёмные
    const legs = [-40, -22, 12, 30].map(x => {
      const g = el('g', {}, sq);
      el('rect', { x: x, y: -22, width: 10, height: 22, fill: ORD }, g);
      return g;
    });
    // ручки-обрубки: g(перенос) > rotor(вращение)
    function mkArm(side) {
      const g = el('g', { transform: 'translate(' + (side * 50) + ' -48)' }, sq);
      const r = el('g', {}, g);
      el('rect', { x: side > 0 ? -2 : -14, y: -5, width: 16, height: 10, fill: OR }, r);
      return r;
    }
    const aL = mkArm(-1), aR = mkArm(1);
    // корпус 10x6 «пикселей» со светом сверху и тенью снизу
    el('rect', { x: -50, y: -82, width: 100, height: 62, fill: OR }, sq);
    for (let x = -50; x < 50; x += 10) {
      el('rect', { x: x, y: -82, width: 10, height: 6, fill: ORL }, sq);
      el('rect', { x: x, y: -28, width: 10, height: 8, fill: ORD }, sq);
    }
    el('rect', { x: 40, y: -76, width: 10, height: 48, fill: ORD, opacity: 0.55 }, sq);
    // лицо
    const face = el('g', {}, sq);
    const E = {};
    const eg = () => el('g', { opacity: 0 }, face);
    const stk = { fill: 'none', stroke: INK, 'stroke-width': 5.5, 'stroke-linecap': 'square', 'stroke-linejoin': 'miter' };
    E.neutral = eg();
    [-25, 25].forEach(x => el('rect', { x: x - 4.5, y: -67, width: 9, height: 20, fill: INK }, E.neutral));
    E.happy = eg();
    [-25, 25].forEach(x => el('path', Object.assign({ d: 'M' + (x - 9) + ' -52 L' + x + ' -61 L' + (x + 9) + ' -52' }, stk), E.happy));
    E.excited = eg();
    [-25, 25].forEach((x, i) => { const s = i ? -1 : 1; el('path', Object.assign({ d: 'M' + (x - 7 * s) + ' -66 L' + (x + 7 * s) + ' -57 L' + (x - 7 * s) + ' -48' }, stk), E.excited); });
    el('path', { d: 'M-7 -42 Q0 -32 7 -42 Z', fill: INK }, E.excited);
    E.wink = eg();
    el('rect', { x: -29.5, y: -67, width: 9, height: 20, fill: INK }, E.wink);
    el('path', Object.assign({ d: 'M16 -57 L34 -57' }, stk), E.wink);
    E.surprised = eg();
    [-25, 25].forEach(x => el('rect', { x: x - 5.5, y: -76, width: 11, height: 28, rx: 5.5, fill: INK }, E.surprised));
    el('ellipse', { cx: 0, cy: -38, rx: 4, ry: 5, fill: INK }, E.surprised);
    E.relaxed = eg();
    [-25, 25].forEach(x => el('rect', { x: x - 9, y: -59, width: 18, height: 5, fill: INK }, E.relaxed));
    for (const k in E) gsap.set(E[k], { svgOrigin: '0 -57' });
    gsap.set(E.neutral, { opacity: 1 });

    gsap.set(root, { x: o.x || 0, y: o.y || 0 });
    gsap.set([flip, sq], { svgOrigin: '0 0' });
    gsap.set([aL, aR], { transformOrigin: '0px 0px', rotation: 10 }); // покой: ручки чуть вниз (aL: +10, aR: -10)
    gsap.set(aR, { rotation: -10 });
    gsap.set(aL, { rotation: 10 });
    gsap.set(shadow, { svgOrigin: '0 2' });
    gsap.set(legs, { y: 0 });

    const C = { root, shadow, air, flip, sq, face, aL, aR, legs, E, S, cx: o.x || 0, cy: o.y || 0, emo: 'neutral', faceBase: 0, aLa: -10, aRa: -10 };
    const arot = (side, a) => (side > 0 ? -a : a); // side>0 — правая; a>0 — вверх

    /* прыжок: присед .10, взлёт, воздух A, приземление-присед .08, отскок back.out
       opts: air (сек), apex (x и y достигаются к верхней точке), dy (смена высоты земли), snd (имя звука приземления или null), vol */
    C.hop = function (t, dx, h, opts) {
      opts = opts || {};
      const A = opts.air || 0.44, dy = opts.dy || 0;
      const t1 = t + 0.10, tL = t1 + A;
      tl.to(sq, { scaleX: 1.14, scaleY: 0.84, duration: 0.10, ease: 'power2.out' }, t);
      tl.to(aL, { rotation: arot(-1, 14), duration: 0.08 }, t);
      tl.to(aR, { rotation: arot(1, 14), duration: 0.08 }, t);
      tl.to(sq, { scaleX: 0.93, scaleY: 1.10, duration: 0.12, ease: 'power2.out' }, t1);
      tl.to(sq, { scaleX: 1.0, scaleY: 1.0, duration: A * 0.5, ease: 'sine.inOut' }, t1 + 0.12);
      tl.to(sq, { scaleX: 0.96, scaleY: 1.06, duration: A * 0.35, ease: 'power1.in' }, t1 + A * 0.62);
      tl.to(aL, { rotation: arot(-1, opts.armUp == null ? 62 : opts.armUp), duration: 0.14, ease: 'power2.out' }, t1);
      tl.to(aR, { rotation: arot(1, opts.armUp == null ? 62 : opts.armUp), duration: 0.14, ease: 'power2.out' }, t1);
      tl.to(air, { y: -h / S, duration: A * 0.5, ease: 'power2.out' }, t1);
      tl.to(air, { y: 0, duration: A * 0.5, ease: 'power2.in' }, t1 + A * 0.5);
      const mv = opts.apex ? A * 0.5 : A;
      if (dx) tl.to(root, { x: C.cx + dx, duration: mv, ease: opts.ease || (opts.apex ? 'power2.out' : 'sine.inOut') }, t1);
      if (dy) tl.to(root, { y: C.cy + dy, duration: mv, ease: opts.ease || (opts.apex ? 'power2.out' : 'sine.inOut') }, t1);
      tl.to(shadow, { scaleX: 0.55, scaleY: 0.55, opacity: 0.06, duration: A * 0.5, ease: 'power2.out' }, t1);
      tl.to(shadow, { scaleX: 1, scaleY: 1, opacity: 0.14, duration: A * 0.5, ease: 'power2.in' }, t1 + A * 0.5);
      tl.to(sq, { scaleX: 1.12, scaleY: 0.86, duration: 0.08, ease: 'power2.out' }, tL);
      tl.to(sq, { scaleX: 1, scaleY: 1, duration: 0.26, ease: 'back.out(2.6)' }, tL + 0.08);
      if (!opts.keepArms) {
        tl.to(aL, { rotation: arot(-1, -10), duration: 0.16, ease: 'power2.out' }, tL);
        tl.to(aR, { rotation: arot(1, -10), duration: 0.16, ease: 'power2.out' }, tL);
        C.aLa = C.aRa = -10;
      }
      C.cx += dx; C.cy += dy;
      if (opts.snd !== null) window.snd(opts.snd || 'soft/thud', tL, opts.vol || 0.32, 1);
      return tL + 0.34;
    };

    /* шаг: ножки попарно (6 px), корпус качнулся на 3 px в такт, шаг .16 с */
    C.walk = function (t0, t1, dx) {
      const n = Math.max(1, Math.round((t1 - t0) / 0.16)), st = (t1 - t0) / n;
      tl.to(root, { x: C.cx + dx, duration: t1 - t0, ease: 'none' }, t0);
      for (let k = 0; k < n; k++) {
        const tt = t0 + k * st, pair = k % 2 ? [legs[1], legs[3]] : [legs[0], legs[2]];
        tl.to(pair, { y: -6 / S, duration: st / 2, ease: 'power1.out' }, tt);
        tl.to(pair, { y: 0, duration: st / 2, ease: 'power1.in' }, tt + st / 2);
        tl.to(air, { y: -3 / S, duration: st / 2, ease: 'power1.out' }, tt);
        tl.to(air, { y: 0, duration: st / 2, ease: 'power1.in' }, tt + st / 2);
      }
      C.cx += dx;
    };

    /* разворот: scaleX 1 -> .15 -> 1 с приседом; dir: -1 влево, 0 к зрителю, 1 вправо */
    C.turn = function (t, dir) {
      tl.to(flip, { scaleX: 0.15, duration: 0.07, ease: 'power2.in' }, t);
      tl.to(sq, { scaleY: 0.92, duration: 0.07 }, t);
      tl.to(face, { x: dir * 9, duration: 0.07 }, t + 0.03);
      tl.to(flip, { scaleX: 1, duration: 0.07, ease: 'power2.out' }, t + 0.07);
      tl.to(sq, { scaleY: 1, duration: 0.12, ease: 'back.out(2)' }, t + 0.07);
      C.faceBase = dir * 9;
    };

    /* эмоции: глаза сжимаются в полоску 0,05 с и раскрываются новыми */
    C.face = function (t, emo) {
      const a = E[C.emo], b = E[emo];
      if (a === b) return;
      tl.to(a, { scaleY: 0.1, duration: 0.05 }, t);
      tl.set(a, { opacity: 0 }, t + 0.05);
      tl.set(b, { opacity: 1, scaleY: 0.1 }, t + 0.05);
      tl.to(b, { scaleY: 1, duration: 0.05, ease: 'power2.out' }, t + 0.05);
      C.emo = emo;
    };
    C.blink = function (t) {
      const g = E[C.emo];
      tl.to(g, { scaleY: 0.1, duration: 0.05 }, t);
      tl.to(g, { scaleY: 1, duration: 0.05 }, t + 0.05);
    };
    C.look = function (t, x, y) {
      tl.to(face, { x: C.faceBase + x * 3, y: (y || 0) * 3, duration: 0.12, ease: 'power2.out' }, t);
    };
    C.arm = function (t, side, angle, dur, ease) {
      const sides = side === 'both' ? [-1, 1] : [side === 'L' ? -1 : 1];
      sides.forEach(s => tl.to(s < 0 ? aL : aR, { rotation: arot(s, angle), duration: dur || 0.18, ease: ease || 'power2.out' }, t));
    };
    C.nod = function (t) {
      for (let i = 0; i < 2; i++) {
        tl.to(air, { y: 6 / S, duration: 0.07, ease: 'power1.out' }, t + i * 0.16);
        tl.to(air, { y: 0, duration: 0.08, ease: 'power1.in' }, t + i * 0.16 + 0.07);
      }
    };
    C.lean = function (t, deg, dur) { tl.to(root, { rotation: deg, duration: dur || 0.4, ease: 'power2.out' }, t); };
    C.squat = function (t, k, dur) { tl.to(sq, { scaleY: k, scaleX: 1 + (1 - k) * 0.5, duration: dur || 0.2, ease: 'power2.out' }, t); };
    // предмет, прикреплённый к ручке (картинка внутри SVG ручки)
    C.attach = function (side, href, w, x, y, rot) {
      const r = side === 'L' ? aL : aR;
      return el('image', { href: href, x: x - w / 2, y: y - w / 2, width: w, height: w, transform: 'rotate(' + (rot || 0) + ' ' + x + ' ' + y + ')' }, r);
    };
    // положение руки (кончик) в координатах родителя — приближённо, для бросков
    C.hand = function (side, up) {
      const s = side === 'L' ? -1 : 1, a = (up == null ? 60 : up) * Math.PI / 180;
      return { x: C.cx + s * (50 + 14 * Math.cos(a)) * S, y: C.cy - (48 + 14 * Math.sin(a)) * S };
    };
    return C;
  };
})();
