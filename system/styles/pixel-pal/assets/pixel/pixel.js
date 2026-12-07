/* Motion Styles · стиль Pixel Pal · библиотека приёмов.
   const P = moPixel(tl, END);  дальше P.имя(...). Всё добавляется в ОДИН переданный GSAP-таймлайн, без rAF и случайностей.
   Мини-Клод — отдельный файл clawd.js: const c = makeClawd(tl, слой, { x, y, scale }).
   Описание всех приёмов: STYLE.md стиля. */
(function () {
  window.moPixel = function (tl, END) {
    const P = {};
    const OR = P.OR = '#D97757', ORL = P.ORL = '#E8916F', ORD = P.ORD = '#B85C3E', INK = P.INK = '#1d1a17';
    const GREEN = P.GREEN = '#2FA36B', GREY = P.GREY = '#8a8178';
    const SH = P.SH = '0 10px 30px rgba(60,40,20,.08)';
    P.card = 'background:#fff;box-shadow:' + SH + ';';
    P.dots = 'background-color:#fbfaf7;background-image:radial-gradient(circle at 15px 15px,#e4ded5 1.6px,transparent 2px);background-size:30px 30px;';

    /* div по углу / по центру */
    const D = P.D = function (parent, css, html, cls) {
      const d = document.createElement('div');
      d.style.cssText = 'position:absolute;' + (css || '');
      if (cls) d.className = cls;
      if (html != null) d.innerHTML = html;
      parent.appendChild(d);
      return d;
    };
    const C = P.C = function (parent, cx, cy, w, h, css, html) {
      return D(parent, 'left:' + (cx - w / 2) + 'px;top:' + (cy - h / 2) + 'px;width:' + w + 'px;height:' + h + 'px;' + (css || ''), html);
    };
    /* 3D-эмодзи Fluent из assets/emoji (руками иконки не рисовать) */
    const img = P.img = (n, w, css) => '<img src="assets/emoji/' + n + '.png" style="width:' + w + 'px;height:' + w + 'px;display:block;' + (css || '') + '">';

    /* мир: cam — камера (двигай её x/y/scale), фон точками шире экрана; hdr — слой шапки-подписи поверх */
    P.world = function (sc) {
      const cam = D(sc, 'left:0;top:0;width:1080px;height:1920px;' + P.dots);
      D(cam, 'left:-1200px;top:-800px;width:4800px;height:3600px;' + P.dots);
      const hdr = D(sc, 'left:0;top:0;width:1080px;height:1920px;z-index:50;pointer-events:none');
      gsap.set(cam, { filter: 'blur(0px)' });
      return { cam, hdr };
    };

    /* искры-ромбики (галочка, нажатие, успех) */
    P.spark = function (t, x, y, parent, n, r) {
      n = n || 8; r = r || 90;
      const cols = [OR, ORL, '#F6C177', ORD];
      for (let i = 0; i < n; i++) {
        const a = (i * 360 / n + 15) * Math.PI / 180;
        const s = D(parent, 'left:' + (x - 7) + 'px;top:' + (y - 7) + 'px;width:14px;height:14px;background:' + cols[i % 4] + ';opacity:0;z-index:20;transform:rotate(45deg)');
        tl.fromTo(s, { x: 0, y: 0, opacity: 1, scale: 1 }, { x: Math.cos(a) * r, y: Math.sin(a) * r, opacity: 0, scale: 0.3, duration: 0.55, ease: 'power2.out', immediateRender: false }, t);
      }
    };
    /* бросок предмета дугой из (x0,y0) в (x1,y1) */
    P.toss = function (el, t, x0, y0, x1, y1, dur, peak) {
      gsap.set(el, { x: x0, y: y0, opacity: 0, scale: 0.8 });
      tl.set(el, { opacity: 1 }, t);
      tl.to(el, { x: x1, scale: 1, duration: dur, ease: 'power1.inOut' }, t);
      tl.to(el, { y: Math.min(y0, y1) - peak, duration: dur * 0.45, ease: 'power2.out' }, t);
      tl.to(el, { y: y1, duration: dur * 0.55, ease: 'power2.in' }, t + dur * 0.45);
    };
    /* появление с пружиной */
    P.pop = (el, t, d, from) => tl.fromTo(el, { scale: from == null ? 0.6 : from, opacity: 0 }, { scale: 1, opacity: 1, duration: d || 0.3, ease: 'back.out(2.2)' }, t);

    /* рукописное подчёркивание под элементом (рисуется за 0,35 с) */
    P.underline = function (el, t, fs) {
      fs = fs || 84;
      const u = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
      u.setAttribute('viewBox', '0 0 100 14'); u.setAttribute('preserveAspectRatio', 'none');
      u.style.cssText = 'position:absolute;left:-2%;bottom:-' + Math.round(fs * 0.12) + 'px;width:104%;height:' + Math.round(fs * 0.2) + 'px;overflow:visible';
      u.innerHTML = '<path d="M2 9 Q 22 1 46 8 T 98 5" fill="none" stroke="' + OR + '" stroke-linecap="round" pathLength="1" stroke-dasharray="1" stroke-dashoffset="1" vector-effect="non-scaling-stroke"/>';
      el.appendChild(u);
      const p = u.firstChild;
      p.setAttribute('stroke-width', Math.max(4, Math.round(fs * 0.06)));
      tl.to(p, { strokeDashoffset: 0, duration: 0.35, ease: 'power2.out' }, t);
      return u;
    };

    /* ШАПКА-ПОДПИСЬ вместо субтитров (зона y 150–420).
       blocks — из build.py (window.CAPS):
         { l: [['thin', [[слово, время, ключевое?], ...]], ['bold', [...]]] }  — тонкая строка + жирная, ключевое слово оранжевое с подчёркиванием
         { chips: [[слово, время], ...], t0 }                                — ряд оранжевых таблеток (перечисление) */
    P.header = function (hdr, blocks) {
      blocks.forEach((b, bi) => {
        const first = b.chips ? b.t0 : b.l[0][1][0][1];
        const next = blocks[bi + 1];
        const nextStart = next ? (next.chips ? next.t0 : next.l[0][1][0][1]) : END;
        const exit = next ? nextStart - 0.12 : END - 0.4;
        const box = D(hdr, 'left:0;top:150px;width:1080px;height:270px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-family:Onest,sans-serif;color:' + INK + ';text-align:center;opacity:0');
        tl.set(box, { opacity: 1 }, Math.max(0, first - 0.3));
        if (b.chips) {
          const row = D(box, 'display:flex;flex-wrap:wrap;justify-content:center;gap:16px;width:980px;position:relative');
          b.chips.forEach((c, ci) => {
            const ch = D(row, 'position:relative;padding:8px 32px 12px;border-radius:44px;font:800 56px/1.1 Onest;background:' + OR + ';color:#fff;box-shadow:' + SH + ';opacity:0', c[0]);
            gsap.set(ch, { y: 18, scale: 0.7 });
            tl.to(ch, { opacity: 1, y: 0, scale: 1, duration: 0.28, ease: 'back.out(2)' }, c[1]);
            tl.to(ch, { backgroundColor: '#ffffff', color: INK, duration: 0.2 }, b.chips[ci + 1] ? b.chips[ci + 1][1] : c[1] + 1.1);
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
              if (w[2]) P.underline(s, w[1] + 0.12, fs);
            });
          });
        }
        if (next) tl.to(box, { y: -34, opacity: 0, filter: 'blur(8px)', duration: 0.26, ease: 'power2.in' }, exit);
        else tl.to(box, { opacity: 0, duration: 0.3 }, exit);
      });
    };

    /* МИНИ-КАДР «ролик.mp4» — сквозной предмет: в нём собирается ролик.
       const F = P.frame(cam, cx, cy, { label, w, h }); F.show(t); F.title(t, 'Как Клод<br>монтирует'); F.tint(t, '#fdeee6');
       F.add(html, css) — положить что-то внутрь экрана; F.moveTo(t, cx, cy, scale, dur) — переехать. */
    P.frame = function (parent, cx, cy, o) {
      o = o || {};
      const w = o.w || 300, h = o.h || 533;
      const wrap = C(parent, cx, cy, w, h, 'z-index:' + (o.z || 6));
      D(wrap, 'left:0;top:-52px;width:' + w + 'px;text-align:center;font:700 30px/1 Onest;color:#6f675e', o.label || 'ролик.mp4');
      const screen = D(wrap, 'left:0;top:0;width:' + w + 'px;height:' + h + 'px;border-radius:28px;overflow:hidden;background:#fff;box-shadow:0 28px 60px rgba(60,40,20,.22)');
      const F = { wrap, screen, cx, cy };
      gsap.set(wrap, { opacity: 0, scale: 0.8 });
      F.show = (t, fromX) => { if (fromX) gsap.set(wrap, { x: fromX }); tl.to(wrap, { x: 0, opacity: 1, scale: 1, duration: 0.45, ease: 'back.out(1.6)' }, t); };
      F.hide = t => tl.to(wrap, { opacity: 0, scale: 0.85, duration: 0.3, ease: 'power2.in' }, t);
      F.add = (html, css) => D(screen, css || '', html);
      F.title = (t, text) => { const e = D(screen, 'left:0;right:0;top:56px;text-align:center;font:800 40px/1.12 Onest;color:' + INK + ';opacity:0', text); tl.fromTo(e, { y: 16, opacity: 0 }, { y: 0, opacity: 1, duration: 0.3, ease: 'power3.out', immediateRender: false }, t); return e; };
      F.tint = (t, color) => tl.to(screen, { backgroundColor: color, duration: 0.35 }, t);
      F.moveTo = (t, x, y, s, dur) => tl.to(wrap, { x: x - cx, y: y - cy, scale: s || 1, duration: dur || 0.6, ease: 'power3.inOut' }, t);
      F.done = (t) => { const ok = D(wrap, 'right:-26px;top:-26px;width:76px;height:76px;border-radius:50%;background:' + GREEN + ';color:#fff;font:800 44px/76px Onest;text-align:center;box-shadow:0 10px 24px rgba(47,163,107,.35);opacity:0', '✓'); P.pop(ok, t, 0.35, 0.3); P.spark(t + 0.05, cx + w / 2, cy - h / 2, parent, 8, 80); return ok; };
      return F;
    };

    /* ПРИЗЫВ: карточка профиля, строка-ссылка, телеграм, кнопка «Подписаться» → «Вы подписаны ✓».
       times: { card, link, tg, btn, press } ; o: { name, sub, link, tg } */
    P.cta = function (parent, cx, times, o) {
      o = o || {};
      const R = {};
      if (times.card != null) {
        const pc = R.card = C(parent, cx, 740, 920, 380, P.card + 'border-radius:44px;z-index:5');
        D(pc, 'left:44px;top:44px;width:170px;height:170px;border-radius:50%;background:linear-gradient(145deg,' + ORL + ',' + ORD + ');overflow:hidden', '<div style="margin:30px 0 0 34px">' + img('bust_in_silhouette', 104) + '</div>');
        D(pc, 'left:244px;top:56px;font:800 66px/1 Onest;letter-spacing:-1px;color:' + INK, o.name || 'профиль');
        D(pc, 'left:246px;top:142px;font:500 34px/1.2 Onest;color:' + GREY, o.sub || '');
        const linkRow = R.link = D(pc, 'left:40px;top:262px;width:840px;height:92px;border-radius:46px;background:#f4f0ea;border:3px solid transparent;display:flex;align-items:center;gap:16px;padding:0 24px;box-sizing:border-box;font:700 38px/1 Onest;color:' + INK, img('link', 54) + (o.link || 'Motion Styles — плагин'));
        gsap.set(pc, { y: 70, opacity: 0, scale: 0.9 });
        tl.to(pc, { y: 0, opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(1.8)' }, times.card);
        window.snd('soft/pop', times.card + 0.1, 0.35, 2);
        if (times.link != null) {
          tl.to(linkRow, { backgroundColor: '#fbe5da', borderColor: OR, scale: 1.04, duration: 0.25, ease: 'back.out(2)' }, times.link);
          window.snd('soft/blip', times.link, 0.3, 2);
        }
      }
      if (times.tg != null) {
        const tg = R.tg = C(parent, cx, 1045, 820, 130, P.card + 'border-radius:65px;z-index:5;display:flex;align-items:center;justify-content:center;gap:24px',
          '<img src="assets/logos/telegram.svg" style="width:84px;height:84px"><div style="font:700 52px/1 Onest;color:' + INK + '">' + (o.tg || 'Телеграм-канал') + '</div>');
        gsap.set(tg, { y: 60, opacity: 0, scale: 0.9 });
        tl.to(tg, { y: 0, opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(1.8)' }, times.tg);
        window.snd('soft/pop2', times.tg + 0.08, 0.35, 2);
      }
      if (times.btn != null) {
        const btn = R.btn = C(parent, cx, 1500, 640, 130, 'border-radius:65px;background:' + OR + ';box-shadow:0 12px 30px rgba(184,92,62,.35);z-index:5;overflow:hidden');
        const bt1 = D(btn, 'left:0;top:0;width:640px;height:130px;text-align:center;font:800 54px/130px Onest;color:#fff', 'Подписаться');
        const bt2 = D(btn, 'left:0;top:0;width:640px;height:130px;text-align:center;font:800 50px/130px Onest;color:#fff;opacity:0', 'Вы подписаны ✓');
        gsap.set(btn, { scale: 0, opacity: 0 });
        tl.to(btn, { scale: 1, opacity: 1, duration: 0.35, ease: 'back.out(2)' }, times.btn);
        const tp = times.press != null ? times.press : times.btn + 0.6;
        tl.to(btn, { y: 12, scaleY: 0.92, scaleX: 1.02, duration: 0.08, ease: 'power2.out' }, tp);
        tl.to(btn, { y: 0, scaleY: 1, scaleX: 1, duration: 0.3, ease: 'back.out(3)' }, tp + 0.08);
        tl.to(btn, { backgroundColor: GREEN, boxShadow: '0 12px 30px rgba(47,163,107,.35)', duration: 0.2 }, tp + 0.06);
        tl.to(bt1, { opacity: 0, duration: 0.15 }, tp + 0.06);
        tl.to(bt2, { opacity: 1, duration: 0.2 }, tp + 0.12);
        window.snd('soft/confirm', tp, 0.35, 3);
        window.snd('soft/shimmer', tp + 0.26, 0.22, 2);
        P.spark(tp + 0.12, cx, 1435, parent, 10, 150);
      }
      return R;
    };

    /* регистрация таймлайна и список звуков для build.py (он читает заголовок страницы) */
    P.finish = function (id) {
      window.__timelines = window.__timelines || {};
      window.__timelines[id || 'main'] = tl;
      document.title = JSON.stringify(window.SFX || []);
    };
    return P;
  };
})();
