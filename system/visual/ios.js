/* Motion Styles · библиотека движений iOS / macOS (стиль iOS Glass).
   Подключение после gsap.min.js и moves.js:
     const tl = gsap.timeline({ paused: true }); const I = moIOS(tl, END);
   Все функции детерминированные: только transform / opacity / filter / clip-path, без случайности и часов.
   Справка по каждому приёму и звукам: system/styles/ios-glass/STYLE.md */
function moIOS(tl, END) {
  const IR = { immediateRender: false };
  const $ = s => typeof s === 'string' ? document.querySelector(s) : s;
  const $$ = s => [].concat(s).flatMap(x => typeof x === 'string' ? [...document.querySelectorAll(x)] : x && x.length !== undefined && !x.nodeType ? [...x] : [x]);

  /* svg-фильтр «капли» для слияния стекла (класс .ios-goo) */
  if (!document.getElementById('ios-goo')) {
    const d = document.createElement('div');
    d.style.cssText = 'position:absolute;width:0;height:0;overflow:hidden';
    d.innerHTML = '<svg width="0" height="0"><filter id="ios-goo"><feGaussianBlur in="SourceGraphic" stdDeviation="14" result="b"/>' +
      '<feColorMatrix in="b" mode="matrix" values="1 0 0 0 0  0 1 0 0 0  0 0 1 0 0  0 0 0 26 -12" result="g"/><feComposite in="SourceGraphic" in2="g" operator="atop"/></filter></svg>';
    document.body.appendChild(d);
  }

  /* иконки .ic: путь из --i ставится прямо в стиль элемента, чтобы он считался от страницы, а не от ios.css */
  document.querySelectorAll('.ic').forEach(e => { const v = e.style.getPropertyValue('--i'); if (v) { e.style.webkitMaskImage = v; e.style.maskImage = v; } });

  /* центр элемента внутри родителя по его стилям (работает и для ещё скрытой сцены) */
  const center = el => { const c = getComputedStyle(el), num = v => parseFloat(v) || 0;
    const w = num(c.width) || el.offsetWidth, h = num(c.height) || el.offsetHeight;
    let x = num(c.left); const y = num(c.top);
    if (c.left === 'auto' && c.right !== 'auto') x = 1080 - num(c.right) - w;
    return [x + w / 2, y + h / 2]; };

  const I = {
    /* ===== ТЕКСТ ===== */
    /* печать текста с кареткой. el: <div class="ios-big"><span class="t"></span><span class="ios-caret"></span></div>
       text — строка; d — длительность печати; hold — сколько ещё мигает каретка после */
    type(el, text, t, d = .6, hold = .8) {
      el = $(el); const out = el.querySelector('.t') || el, chars = Array.from(text), o = { n: 0 };
      tl.set(el, { opacity: 1 }, t);
      tl.fromTo(o, { n: 0 }, { n: chars.length, duration: d, ease: 'none', ...IR,
        onUpdate: () => { out.textContent = chars.slice(0, Math.round(o.n)).join(''); } }, t);
      const c = el.querySelector('.ios-caret'); if (c) I.blink(c, t + d, hold);
    },
    /* печать по словам озвучки: каждый <span data-t> внутри el появляется на своём слове */
    words(sel = '.ty span[data-t]') {
      $$(sel).forEach(s => { const t = +s.dataset.t;
        tl.fromTo(s, { opacity: 0, y: 10, filter: 'blur(6px)' }, { opacity: 1, y: 0, filter: 'blur(0px)', duration: .24, ease: 'power2.out', ...IR }, t); });
    },
    /* мигание каретки (конечное) */
    blink(c, t, d = 1) { const n = Math.max(1, Math.floor(d / .5)) * 2 - 1;
      tl.fromTo(c, { opacity: 1 }, { opacity: 0, duration: .25, ease: 'steps(1)', yoyo: true, repeat: n, ...IR }, t); },
    /* смена слова с размытием: Send → Sent (два слоя друг на друге) */
    morph(a, b, t, d = .45) {
      tl.to(a, { opacity: 0, filter: 'blur(14px)', scale: 1.04, duration: d * .6, ease: 'power2.in' }, t);
      tl.fromTo(b, { opacity: 0, filter: 'blur(14px)', scale: .96 }, { opacity: 1, filter: 'blur(0px)', scale: 1, duration: d, ease: 'expo.out', ...IR }, t + d * .3);
    },
    /* выделение слова синей рамкой с ручками (.ios-sel .box) */
    select(box, t, d = .35) { tl.fromTo(box, { scaleX: 0 }, { scaleX: 1, duration: d, ease: 'power3.out', ...IR }, t); },
    /* текст «срывается» на камеру: растёт, размывается, тает (крупная фраза уходит) */
    liftOff(el, t, d = .45, s = 2.4) { tl.to(el, { scale: s, opacity: 0, filter: 'blur(18px)', duration: d, ease: 'power3.in' }, t); },
    /* крупный текст уезжает в угол и становится строкой окна (FLIP): dx, dy — куда, s — во сколько раз меньше */
    shrinkTo(el, t, dx, dy, s = .35, d = .7) {
      tl.to(el, { x: dx, y: dy, scale: s, transformOrigin: '0% 0%', duration: d, ease: 'expo.inOut' }, t); },

    /* ===== ШВЫ МЕЖДУ СЦЕНАМИ ===== */
    /* пролёт сквозь камеру: a растёт и размывается, b выходит из глубины (scale < 1) */
    zoom(a, b, t) {
      tl.to(a, { scale: 1.3, filter: 'blur(16px)', duration: .26, ease: 'power3.in' }, t - .26);
      tl.to(a, { opacity: 0, duration: .16, ease: 'none' }, t - .16);
      tl.fromTo(b, { scale: .8, filter: 'blur(16px)', opacity: .2 }, { scale: 1, filter: 'blur(0px)', opacity: 1, duration: .55, ease: 'expo.out', ...IR }, t);
    },
    /* обратный пролёт: a уходит вглубь, b надвигается из-за камеры (scale > 1) */
    zoomBack(a, b, t) {
      tl.to(a, { scale: .78, filter: 'blur(16px)', duration: .26, ease: 'power3.in' }, t - .26);
      tl.to(a, { opacity: 0, duration: .16, ease: 'none' }, t - .16);
      tl.fromTo(b, { scale: 1.25, filter: 'blur(16px)', opacity: .2 }, { scale: 1, filter: 'blur(0px)', opacity: 1, duration: .55, ease: 'expo.out', ...IR }, t);
    },
    /* сдвиг влево с размытием движения (как свайп между экранами) */
    swipe(a, b, t, dir = -1) {
      tl.to(a, { x: 300 * dir, filter: 'blur(10px)', duration: .3, ease: 'power4.in' }, t - .3);
      tl.to(a, { opacity: 0, duration: .18, ease: 'none' }, t - .18);
      tl.fromTo(b, { x: -300 * dir, opacity: .3, filter: 'blur(10px)' }, { x: 0, opacity: 1, filter: 'blur(0px)', duration: .42, ease: 'power4.out', ...IR }, t);
    },
    /* шторка: светлый лист со скруглённым верхом поднимается снизу и становится новым экраном */
    sheetUp(sheet, t, d = .6) { tl.fromTo(sheet, { yPercent: 100, borderRadius: '90px 90px 0 0' }, { yPercent: 0, borderRadius: '0px 0px 0 0', duration: d, ease: 'expo.inOut', ...IR }, t); },
    sheetDown(sheet, t, d = .55) { tl.to(sheet, { yPercent: 100, borderRadius: '90px 90px 0 0', duration: d, ease: 'expo.inOut' }, t); },
    /* круг раскрывает сцену из точки (x, y в px) — из кнопки, из курсора */
    circle(scn, t, x = 540, y = 960, d = .7) {
      tl.fromTo(scn, { clipPath: `circle(0px at ${x}px ${y}px)` }, { clipPath: `circle(2300px at ${x}px ${y}px)`, duration: d, ease: 'power3.in', ...IR }, t);
      tl.set(scn, { clipPath: 'none' }, t + d);
    },
    /* вспышка в белое (.ios-flash) */
    flash(el, t, d = .5) { tl.fromTo(el, { opacity: 0 }, { opacity: 1, duration: .08, ease: 'none', ...IR }, t); tl.to(el, { opacity: 0, duration: d, ease: 'power2.out' }, t + .1); },
    /* медленный наезд камеры внутри сцены */
    push(sel, t, d, s = 1.05) { tl.fromTo(sel, { scale: 1 }, { scale: s, duration: d, ease: 'none', ...IR }, t); },

    /* ===== ОКНА И КАРТОЧКИ ===== */
    /* окно / стеклянная карточка появляется: из глубины с размытием */
    winIn(el, t, d = .6, y = 90) { tl.fromTo(el, { opacity: 0, y, scale: .88, filter: 'blur(12px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: d, ease: 'expo.out', ...IR }, t); },
    winOut(el, t, d = .35) { tl.to(el, { opacity: 0, scale: .9, y: 40, filter: 'blur(10px)', duration: d, ease: 'power2.in' }, t); },
    /* окно сворачивается в точку (в док, в кнопку): x, y — куда */
    minimize(el, t, x, y, d = .55) { tl.to(el, { x, y, scale: .06, opacity: 0, filter: 'blur(4px)', duration: d, ease: 'power3.in' }, t); },
    /* стеклянная кнопка / ярлык выпрыгивает */
    pop(el, t, s = .4) { tl.fromTo(el, { opacity: 0, scale: s, filter: 'blur(8px)' }, { opacity: 1, scale: 1, filter: 'blur(0px)', duration: .5, ease: 'back.out(1.7)', ...IR }, t); },
    /* круглые кнопки разлетаются от центра по местам (как на обоях Gmail): каждая со своей задержкой */
    scatter(sel, t, cx = 540, cy = 960, gap = .05) {
      $$(sel).forEach((el, i) => { const [ex, ey] = center(el), dx = cx - ex, dy = cy - ey;
        tl.fromTo(el, { opacity: 0, x: dx, y: dy, scale: .3, filter: 'blur(10px)' }, { opacity: 1, x: 0, y: 0, scale: 1, filter: 'blur(0px)', duration: .7, ease: 'expo.out', ...IR }, t + i * gap); });
    },

    /* ===== СООБЩЕНИЯ ===== */
    /* пузырь iMessage: растёт из своего угла */
    bubble(el, t) { el = $(el); const me = el.classList.contains('me');
      tl.fromTo(el, { opacity: 0, scale: .4, y: 40, transformOrigin: me ? '100% 100%' : '0% 100%' }, { opacity: 1, scale: 1, y: 0, duration: .45, ease: 'back.out(1.6)', ...IR }, t); },
    /* «•••» печатает: точки прыгают d секунд, потом пузырь исчезает */
    dots(el, t, d = 1.2) { el = $(el); const ds = el.querySelectorAll('i'), n = Math.max(1, Math.round(d / .5));
      I.bubble(el, t);
      ds.forEach((x, i) => tl.fromTo(x, { y: 0, opacity: .45 }, { y: -12, opacity: 1, duration: .25, ease: 'sine.inOut', yoyo: true, repeat: n * 2 - 1, ...IR }, t + .1 + i * .12));
      tl.to(el, { opacity: 0, scale: .6, duration: .2, ease: 'power2.in' }, t + d);
    },
    /* пузырь отрывается и летит (из окна в чат): dx, dy */
    fly(el, t, dx, dy, d = .6) { tl.to(el, { x: dx, y: dy, duration: d, ease: 'expo.inOut' }, t); },

    /* ===== УВЕДОМЛЕНИЯ ===== */
    /* баннер падает сверху; older — баннеры, которые уже на экране (сдвигаются вниз и уменьшаются) */
    banner(el, t, older = [], step = 190) {
      tl.fromTo(el, { opacity: 0, y: -260, scale: .9, filter: 'blur(10px)' }, { opacity: 1, y: 0, scale: 1, filter: 'blur(0px)', duration: .6, ease: 'back.out(1.2)', ...IR }, t);
      $$(older).forEach((o, i) => tl.to(o, { y: '+=' + step, scale: .96 - i * .03, opacity: 1 - (i + 1) * .18, duration: .5, ease: 'expo.out' }, t));
    },
    /* значок приложения выпрыгивает, бейдж с цифрой щёлкает следом */
    app(el, t) { el = $(el); I.pop(el, t, .5); const b = el.querySelector('.badge'); if (b) I.pop(b, t + .35, 0); },

    /* ===== ВЫБОР И ВВОД ===== */
    /* барабан выбора: прокрутить к пункту idx. Пункты вдали бледнеют и уменьшаются */
    picker(reel, t, idx, d = .7, h = 120) {
      reel = $(reel); const items = [...reel.querySelectorAll('.it')], o = { y: +(reel.dataset.y || 0) }, to = -idx * h;
      /* барабан iOS: пункт в центре крупнее и приподнят, соседние меньше и заваливаются, как на цилиндре */
      const paint = () => { reel.style.transform = `translateY(${o.y}px)`;
        items.forEach((it, i) => { const off = (i * h + o.y) / h, k = Math.min(1, Math.abs(off) / 2), c = Math.max(0, 1 - Math.abs(off));
          const s = 1 - k * .3 + c * .22, rx = Math.max(-55, Math.min(55, -off * 24));
          it.style.opacity = (1 - k * .75).toFixed(3); it.style.filter = `blur(${(k * 3).toFixed(2)}px)`;
          it.style.transform = `perspective(900px) translateY(${(-c * 8).toFixed(1)}px) rotateX(${rx.toFixed(1)}deg) scale(${s.toFixed(3)})`; }); };
      if (!reel.dataset.init) { reel.dataset.init = 1; paint(); }
      tl.fromTo(o, { y: o.y }, { y: to, duration: d, ease: 'back.out(1.1)', ...IR, onUpdate: paint }, t);
      reel.dataset.y = to;
    },
    /* набор на клавиатуре: подсветить клавиши по буквам текста (клавиши .k с data-c="буква") */
    keys(kb, text, t, d) { kb = $(kb); const ch = Array.from(text.toLowerCase()).filter(c => c.trim()), st = d / Math.max(1, ch.length);
      ch.forEach((c, i) => { const k = kb.querySelector(`.k[data-c="${c}"]`); if (!k) return;
        tl.fromTo(k, { scale: 1, y: 0, backgroundColor: 'rgba(255,255,255,.55)' }, { scale: 1.18, y: -14, backgroundColor: '#ffffff', duration: .06, ease: 'power2.out', yoyo: true, repeat: 1, ...IR }, t + i * st); });
    },

    /* ===== КУРСОР ===== */
    /* курсор macOS: двигается по точкам, щёлкает (сжимается + синее кольцо) */
    cursor(el, x, y) { el = $(el); gsap.set(el, { x, y, opacity: 0 });
      return {
        show(t) { tl.fromTo(el, { opacity: 0, scale: .6 }, { opacity: 1, scale: 1, duration: .3, ease: 'back.out(2)', ...IR }, t); return this; },
        hide(t) { tl.to(el, { opacity: 0, scale: .6, duration: .2 }, t); return this; },
        to(t, x, y, d = .6) { tl.to(el, { x, y, duration: d, ease: 'power3.inOut' }, t); return this; },
        click(t) { tl.fromTo(el.querySelector('svg, .ic') || el, { scale: 1 }, { scale: .8, duration: .08, yoyo: true, repeat: 1, ease: 'power2.out', ...IR }, t);
          const r = el.querySelector('.clk'); if (r) tl.fromTo(r, { opacity: .9, scale: .4 }, { opacity: 0, scale: 1.8, duration: .45, ease: 'power2.out', ...IR }, t); return this; },
      };
    },

    /* ===== ЗВУК, ТОЧКИ, КАПЛИ ===== */
    /* волна звука: кольца расходятся от кнопки динамика n раз */
    ripple(el, t, n = 3, every = .5) { $(el).querySelectorAll('.r').forEach((r, i) => { for (let k = 0; k < n; k++)
      tl.fromTo(r, { scale: 1, opacity: .9 }, { scale: 2.6, opacity: 0, duration: 1.2, ease: 'power2.out', ...IR }, t + k * every + i * every / 3); }); },
    /* кольцо из цветных точек вокруг текста: точки загораются по кругу и медленно вращаются d секунд */
    dotRing(el, t, d = 2, n = 36, colors = ['#4285f4', '#ea4335', '#fbbc05', '#34a853'], r = 330) {
      el = $(el); if (!el.children.length) for (let i = 0; i < n; i++) { const dot = document.createElement('i'), a = i / n * Math.PI * 2;
        dot.style.background = colors[i % colors.length]; dot.style.transform = `translate(${Math.cos(a) * r}px,${Math.sin(a) * r}px) scale(${(.55 + .45 * ((i * 7) % 5) / 4).toFixed(2)})`; el.appendChild(dot); }
      tl.fromTo(el.children, { opacity: 0 }, { opacity: 1, duration: .2, stagger: .025, ease: 'none', ...IR }, t);
      tl.fromTo(el, { rotation: -20 }, { rotation: 40, duration: d, ease: 'none', ...IR }, t);
    },
    /* предмет рассыпается на точки (пузырь → точки): n точек цвета color разлетаются, сам предмет гаснет */
    burst(el, t, n = 14, color = '#0a84ff', dist = 260, at = null) {
      el = $(el); const box = el.parentNode, [cx, cy] = at || center(el);
      for (let i = 0; i < n; i++) { const dot = document.createElement('i'), a = i / n * Math.PI * 2 + .3, s = 14 + (i * 5) % 18, k = .6 + ((i * 3) % 5) / 10;
        dot.style.cssText = `position:absolute;left:${cx - s / 2}px;top:${cy - s / 2}px;width:${s}px;height:${s}px;border-radius:50%;background:${color};opacity:0`; box.appendChild(dot);
        tl.fromTo(dot, { opacity: 1, x: 0, y: 0, scale: 1 }, { x: Math.cos(a) * dist * k, y: Math.sin(a) * dist * k, scale: .2, opacity: 0, duration: .7, ease: 'expo.out', ...IR }, t); }
      tl.to(el, { scale: 1.15, opacity: 0, filter: 'blur(8px)', duration: .2, ease: 'power2.in' }, t);
    },
    /* стеклянные капли сливаются в одну (обёртка с классом .ios-goo): все els съезжаются в x, y */
    merge(els, t, x, y, d = .6) { $$(els).forEach(e => { const [ex, ey] = center(e);
      tl.to(e, { x: x - ex, y: y - ey, scale: .7, duration: d, ease: 'expo.inOut' }, t); }); },

    /* ===== 3D-ТЕЛЕФОН ===== */
    /* телефон влетает в лёгком 3D-повороте (from → to: rotationY градусы) */
    phoneIn(el, t, from = -45, to = -14, d = 1) {
      tl.fromTo(el, { opacity: 0, rotationY: from, rotationX: 14, z: -400, y: 160, transformPerspective: 2200 },
        { opacity: 1, rotationY: to, rotationX: 6, z: 0, y: 0, transformPerspective: 2200, duration: d, ease: 'expo.out', ...IR }, t); },
    /* поворот телефона к зрителю или от него */
    phoneTurn(el, t, ry, rx = 4, d = .8) { tl.to(el, { rotationY: ry, rotationX: rx, transformPerspective: 2200, duration: d, ease: 'expo.inOut' }, t); },
    /* палец нажимает: подъезжает, вдавливается */
    tap(el, t, d = .5) { tl.fromTo(el, { opacity: 0, y: 220 }, { opacity: 1, y: 0, duration: d, ease: 'expo.out', ...IR }, t);
      tl.fromTo(el, { scale: 1 }, { scale: .9, duration: .1, yoyo: true, repeat: 1, ease: 'power2.out', ...IR }, t + d); },

    /* ===== ПАПКА (ролик 06) ===== */
    folder(el, t) { el = $(el);
      tl.fromTo(el, { rotationY: -38, rotationX: 18, scale: .7, transformPerspective: 1400 }, { rotationY: -14, rotationX: 8, scale: 1, duration: .7, ease: 'expo.out', ...IR }, t);
      tl.fromTo(el.querySelector('.fr'), { rotationX: -35, transformPerspective: 900 }, { rotationX: 0, transformPerspective: 900, duration: .55, ease: 'back.out(1.6)', ...IR }, t + .15);
      tl.fromTo(el.querySelector('.num'), { y: -60, opacity: 0 }, { y: 0, opacity: 1, duration: .45, ease: 'back.out(1.8)', ...IR }, t + .2); },

    /* ===== v2: ПРЕМИАЛЬНЫЕ ПРИЁМЫ (по рефам, 2026-12-06) ===== */
    /* жидкое стекло: края элемента преломляют то, что под ним (как стекло iOS). Размер берётся из стилей элемента.
       scale — сила преломления, bez — ширина края-линзы в px. Работает в Chrome / HyperFrames (backdrop-filter: url()). */
    liquid(el, scale = 70, bez = null) {
      el = $(el); const c = getComputedStyle(el), w = Math.round(parseFloat(c.width)), h = Math.round(parseFloat(c.height));
      const r = Math.min(h / 2, w / 2, parseFloat(c.borderTopLeftRadius) || h / 2), b = bez || Math.min(r, 0.42 * Math.min(w, h));
      const id = 'ios-liq-' + (I._liq = (I._liq || 0) + 1);
      const cv = document.createElement('canvas'); cv.width = w; cv.height = h; const g = cv.getContext('2d'), im = g.createImageData(w, h);
      const sd = (x, y) => { const px = Math.abs(x - w / 2) - (w / 2 - r), py = Math.abs(y - h / 2) - (h / 2 - r);
        return Math.hypot(Math.max(px, 0), Math.max(py, 0)) + Math.min(Math.max(px, py), 0) - r; };
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const d = -sd(x, y), k = (y * w + x) * 4; let dx = 0, dy = 0;
        if (d > 0 && d < b) { const nx = sd(x + 1, y) - sd(x - 1, y), ny = sd(x, y + 1) - sd(x, y - 1), l = Math.hypot(nx, ny) || 1, u = 1 - d / b, m = u * u * (3 - 2 * u);
          dx = -nx / l * m; dy = -ny / l * m; }
        im.data[k] = 128 + dx * 127; im.data[k + 1] = 128 + dy * 127; im.data[k + 2] = 128; im.data[k + 3] = 255; }
      g.putImageData(im, 0, 0);
      let svg = document.getElementById('ios-liq-defs');
      if (!svg) { svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); svg.id = 'ios-liq-defs'; svg.setAttribute('width', 0); svg.setAttribute('height', 0); svg.style.position = 'absolute'; document.body.appendChild(svg); }
      /* три канала гнутся чуть по-разному: по краю линзы появляется радужный ободок, как у настоящего стекла */
      const ch = (s, m, r) => `<feDisplacementMap in="SourceGraphic" in2="mb" scale="${s}" xChannelSelector="R" yChannelSelector="G" result="${r}0"/>` +
        `<feColorMatrix in="${r}0" type="matrix" values="${m}" result="${r}"/>`;
      svg.insertAdjacentHTML('beforeend', `<filter id="${id}" x="0" y="0" width="${w}" height="${h}" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">` +
        `<feImage href="${cv.toDataURL()}" x="0" y="0" width="${w}" height="${h}" preserveAspectRatio="none" result="m"/><feGaussianBlur in="m" stdDeviation="4" result="mb"/>` +
        ch(scale * 1.03, '1 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0', 'cr') + ch(scale, '0 0 0 0 0  0 1 0 0 0  0 0 0 0 0  0 0 0 1 0', 'cg') +
        ch(scale * .97, '0 0 0 0 0  0 0 0 0 0  0 0 1 0 0  0 0 0 1 0', 'cb') +
        `<feComposite in="cr" in2="cg" operator="arithmetic" k2="1" k3="1" result="rg"/><feComposite in="rg" in2="cb" operator="arithmetic" k2="1" k3="1" result="d"/>` +
        `<feGaussianBlur in="d" stdDeviation="0.5"/></filter>`);
      el.style.backdropFilter = el.style.webkitBackdropFilter = `url(#${id}) saturate(1.25) brightness(1.06)`;
      return id;
    },
    /* жидкая линза едет как капля: в движении тянется (scaleX↑ scaleY↓), на остановке колышется и успокаивается */
    liquidMove(el, t, x, d = .9) {
      tl.to(el, { x, duration: d, ease: 'power3.inOut' }, t);
      tl.to(el, { scaleX: 1.14, scaleY: .86, duration: d * .45, ease: 'power2.in' }, t);
      tl.to(el, { scaleX: 1, scaleY: 1, duration: 1.1, ease: 'elastic.out(1.1,.32)' }, t + d * .45);
    },
    /* камера: [время, длительность, {x, y, z, scale, rotationX, rotationY, rotation}, ease] — переходы друг в друга, камера не стоит */
    cam(sel, keys) { keys.forEach(([t, d, p, ease]) => tl.to(sel, { ...p, duration: d, ease: ease || 'sine.inOut' }, t)); },
    /* превращение предмета: меняет размер, место, скругление, фон за d секунд со смазом движения */
    shape(el, t, p, d = .7, ease = 'expo.inOut') {
      tl.to(el, { ...p, duration: d, ease }, t);
      tl.fromTo(el, { filter: 'blur(0px)' }, { filter: 'blur(3px)', duration: d / 2, yoyo: true, repeat: 1, ease: 'sine.inOut', ...IR }, t);
    },
    /* смена содержимого внутри предмета: a уходит в размытие, b выходит */
    swap(a, b, t, d = .3) {
      if (a) tl.to(a, { opacity: 0, filter: 'blur(10px)', scale: .96, duration: d, ease: 'power2.in' }, t);
      if (b) tl.fromTo(b, { opacity: 0, filter: 'blur(10px)', scale: 1.04 }, { opacity: 1, filter: 'blur(0px)', scale: 1, duration: d + .15, ease: 'power3.out', ...IR }, t + d * .6);
    },
    /* нажатие: предмет наклоняется в 3D и пружинит обратно (реф 4) */
    press(el, t, rx = 16, ry = -12) {
      tl.to(el, { rotationX: rx, rotationY: ry, scale: .94, transformPerspective: 900, duration: .12, ease: 'power2.out' }, t);
      tl.to(el, { rotationX: 0, rotationY: 0, scale: 1, transformPerspective: 900, duration: 1, ease: 'elastic.out(1,.42)' }, t + .12);
    },
    /* свет-подложка: вспыхивает и меняет цвет. rgb — [r, g, b] */
    halo(el, t, rgb, d = .6, flash = true) {
      const [r, g, b] = rgb; el = $(el);
      const grad = (R, G, B) => `radial-gradient(circle, rgba(${R},${G},${B},0.55) 0%, rgba(${R},${G},${B},0.22) 35%, rgba(0,0,0,0) 68%)`;
      if (!el.dataset.h) { el.dataset.h = 1; el.style.background = grad(r, g, b); }   /* та же запись градиента, иначе первая смена даёт «бублик» */
      tl.to(el, { background: `radial-gradient(circle, rgba(${r},${g},${b},0.55) 0%, rgba(${r},${g},${b},0.22) 35%, rgba(0,0,0,0) 68%)`, duration: d, ease: 'sine.inOut' }, t);
      if (flash) tl.fromTo(el, { scale: 1 }, { scale: 1.35, duration: .25, yoyo: true, repeat: 1, ease: 'power2.out', ...IR }, t);
    },
    /* блик пробегает по предмету (внутри .ios-sheen с <i>) */
    sheen(el, t, d = .8) { const i = $(el).querySelector('.ios-sheen i'); if (i) tl.fromTo(i, { xPercent: 0 }, { xPercent: 520, duration: d, ease: 'power2.inOut', ...IR }, t); },
    /* кольца-эхо расходятся от нажатой кнопки */
    echo(el, t, n = 3) { el = $(el); let es = el.querySelectorAll(':scope > .ios-echo');   /* кольца внутри предмета: повторяют его форму в любой момент */
      if (!es.length) { for (let k = 0; k < n; k++) { const e = document.createElement('div'); e.className = 'ios-echo'; el.appendChild(e); } es = el.querySelectorAll(':scope > .ios-echo'); }
      es.forEach((e, k) => tl.fromTo(e, { opacity: .9, scale: 1 }, { opacity: 0, scale: 1.25 + k * .12, duration: .8, ease: 'power2.out', ...IR }, t + k * .1));
    },
    /* заливка кнопки слева направо (.fill внутри .ios-neon) */
    fill(el, t, d = .8) { tl.fromTo($(el).querySelector('.fill'), { scaleX: 0 }, { scaleX: 1, duration: d, ease: 'power1.inOut', ...IR }, t); },
    /* гигантское слово едет через кадр (камера скользит вдоль букв) */
    glide(el, t, d, from = 700, to = -700) {
      tl.fromTo(el, { x: from }, { x: to, duration: d, ease: 'power1.inOut', ...IR }, t);
      tl.fromTo(el, { opacity: 0, filter: 'blur(14px)' }, { opacity: 1, filter: 'blur(0px)', duration: .3, ease: 'power2.out', ...IR }, t);
      tl.to(el, { opacity: 0, filter: 'blur(14px)', duration: .3, ease: 'power2.in' }, t + d - .3);
    },
    /* по буквам бежит свечение и гаснет в белое (реф 3) */
    glowText(el, t, color = '#8fdcff', d = .9) { el = $(el);
      if (!el.dataset.split) { el.dataset.split = 1; el.classList.add('ios-glow'); el.innerHTML = Array.from(el.textContent).map(ch => `<span>${ch === ' ' ? '&nbsp;' : ch}</span>`).join(''); }
      tl.fromTo(el.children, { color: '#ffffff', textShadow: '0 0 0px rgba(120,210,255,0)' }, { color, textShadow: '0 0 28px rgba(120,210,255,0.95)', duration: .18, stagger: d / el.children.length, yoyo: true, repeat: 1, ease: 'sine.inOut', ...IR }, t);
    },
    /* глубина резкости: фон уходит в размытие / возвращается */
    focus(el, t, blur = 14, d = .4) { tl.to(el, { filter: `blur(${blur}px)`, scale: .97, duration: d, ease: 'power2.out' }, t); },
    unfocus(el, t, d = .4) { tl.to(el, { filter: 'blur(0px)', scale: 1, duration: d, ease: 'power2.out' }, t); },
    /* взрыв цвета: круг раздувается во весь экран, кольца расходятся (реф 5) */
    burstFill(el, t, s = 14, d = .9, rings = null, n = 3) {
      tl.fromTo(el, { scale: .55, opacity: 1 }, { scale: s, duration: d, ease: 'expo.inOut', ...IR }, t);
      if (rings) { rings = $(rings); if (!rings.children.length) for (let k = 0; k < n; k++) rings.insertAdjacentHTML('beforeend', '<i class="ios-ring"></i>');
        [...rings.children].forEach((r, k) => tl.fromTo(r, { width: 120, height: 120, marginLeft: -60, marginTop: -60, opacity: .9 },
          { width: 1500, height: 1500, marginLeft: -750, marginTop: -750, opacity: 0, duration: 1.4, ease: 'power2.out', ...IR }, t + .3 + k * .22)); }
    },
    /* линия рисуется светом с кометой-свечением (логотип в финале): path — svg-контур */
    draw(path, t, d = 1.2) { path = $(path); const L = path.getTotalLength(); path.style.strokeDasharray = L; path.style.strokeDashoffset = L;
      tl.fromTo(path, { strokeDashoffset: L }, { strokeDashoffset: 0, duration: d, ease: 'power2.inOut', ...IR }, t); },
    /* подсветка пункта меню едет под курсором */
    hover(hl, t, y, d = .28) { tl.to(hl, { y, duration: d, ease: 'power3.out' }, t); },

    /* ===== v3: ПЛАШКИ ПО РЕФУ 5 (мессенджер) ===== */
    /* пузырь вырастает из точки и растёт вместе с печатью; потом проявляется время и галочка (.stamp) */
    grow(el, text, t, d = 1, stampAt = null) { el = $(el);
      tl.fromTo(el, { opacity: 0, scale: .3, transformOrigin: '0% 100%' }, { opacity: 1, scale: 1, duration: .35, ease: 'back.out(1.8)', ...IR }, t - .1);
      I.type(el, text, t, d, .4);
      const s = el.querySelector('.stamp'); if (s) tl.fromTo(s, { opacity: 0, y: 8 }, { opacity: .85, y: 0, duration: .3, ease: 'power2.out', ...IR }, stampAt ?? t + d + .15);
    },
    /* капсула раскрывается в карточку: от размера w0×h0 к своему размеру, строки .r проявляются по очереди на временах times */
    unfold(el, t, w0 = 220, h0 = 90, d = .7, times = []) { el = $(el); const c = getComputedStyle(el), W = parseFloat(c.width), H = parseFloat(c.height), R = c.borderTopLeftRadius;
      tl.fromTo(el, { opacity: 0, width: w0, height: h0, borderRadius: h0 / 2, filter: 'blur(6px)' }, { opacity: 1, width: W, height: H, borderRadius: R, filter: 'blur(0px)', duration: d, ease: 'expo.inOut', ...IR }, t);
      el.querySelectorAll('.hd, .r').forEach((r, k) => { const tk = times[k] ?? t + d * .6 + k * .12;
        tl.fromTo(r, { opacity: 0, filter: 'blur(10px)', y: 14 }, { opacity: 1, filter: 'blur(0px)', y: 0, duration: .4, ease: 'power3.out', ...IR }, tk); });
    },
    /* ряд чипов въезжает сбоку со смазом движения */
    chips(el, t, from = 700, d = .8) { tl.fromTo(el, { x: from, opacity: 0, filter: 'blur(12px)' }, { x: 0, opacity: 1, filter: 'blur(0px)', duration: d, ease: 'expo.out', ...IR }, t); },
    /* панель реакций: капсула раскрывается, эмодзи выпрыгивают по одному */
    reactions(el, t) { el = $(el);
      tl.fromTo(el, { opacity: 0, scaleX: .2, scaleY: .6 }, { opacity: 1, scaleX: 1, scaleY: 1, duration: .45, ease: 'back.out(1.6)', ...IR }, t);
      tl.fromTo(el.querySelectorAll('img'), { scale: 0, y: 20 }, { scale: 1, y: 0, duration: .4, stagger: .07, ease: 'back.out(2.4)', ...IR }, t + .15);
    },
    /* предмет растёт, светится и летит в точку (реакция садится на угол пузыря) */
    flyTo(el, t, x, y, s = .5) {
      tl.to(el, { scale: 1.6, filter: 'drop-shadow(0 0 24px rgba(255,170,60,.9))', duration: .25, ease: 'power2.out' }, t);
      tl.to(el, { x, y, scale: s, duration: .5, ease: 'power3.inOut' }, t + .25);
    },

    /* ===== СЛУЖЕБНОЕ ===== */
    /* скрыть всё перечисленное в начале (элементы появляются своими приёмами) */
    hide(...sels) { sels.forEach(s => gsap.set(s, { opacity: 0 })); },
    /* клавиатура: построить ряды клавиш (буквы получают data-c для I.keys) */
    buildKb(kb, rows = ['qwertyuiop', 'asdfghjkl', 'zxcvbnm']) { kb = $(kb); if (kb.children.length) return;
      rows.forEach(r => { const d = document.createElement('div'); d.className = 'kr';
        Array.from(r).forEach(ch => { const k = document.createElement('div'); k.className = 'k'; k.dataset.c = ch; k.textContent = ch; d.appendChild(k); }); kb.appendChild(d); }); },
  };
  return I;
}
