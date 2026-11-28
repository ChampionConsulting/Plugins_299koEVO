/**
 * Donkey Kong Classic Arcade (1981) Engine for 299ko EVO Arcade Hub
 */
window.ArcadeDK = (function () {
    'use strict';

    let canvas, ctx, W = 448, H = 520;
    const surf = (k, x) => {
        const b = 500 - 82 * k, a = (k % 2 ? 1 : -1) * 15;
        return b - a + 2 * a * x / W;
    };
    const LAD = [[0, 380], [1, 70], [2, 380], [3, 70], [4, 380]];

    let m, b, t, score, lives, lvl, state = 'title', hold = 0, keys = {};
    let animId = null, last = 0, acc = 0, isRunning = false;

    function spawnMario() {
        m = { x: 30, y: surf(0, 30), vy: 0, jx: 0, g: true, lv: 0, cl: false, lad: 0 };
        b = [];
        hold = 45;
    }

    function init() {
        canvas = document.getElementById('dk-canvas');
        if (!canvas) return;
        ctx = canvas.getContext('2d');
        if (!isRunning) {
            start();
        }
    }

    function start() {
        if (!canvas) init();
        if (!ctx) return;
        score = 0;
        lives = 3;
        lvl = 0;
        t = 0;
        spawnMario();
        state = 'play';
        isRunning = true;
        updateMsg('Prêt ! Utilisez les flèches pour courir/grimper, Espace pour sauter.');
        last = performance.now();
        acc = 0;
        if (!animId) requestAnimationFrame(loop);
    }

    function stop() {
        isRunning = false;
        if (animId) {
            cancelAnimationFrame(animId);
            animId = null;
        }
        keys = {};
    }

    function die() {
        if (--lives <= 0) return over();
        spawnMario();
        updateMsg('Ouch ! Vies restantes : ' + lives);
    }

    function over() {
        state = 'over';
        updateMsg('GAME OVER — Cliquez sur Jouer ou Entrée pour relancer');
        if (score > 0 && window.ArcadeHub) {
            window.ArcadeHub.recordScore('dk', score, lvl + 1);
        }
    }

    function updateMsg(txt) {
        const el = document.getElementById('arcade-msg');
        if (el) el.textContent = txt;
    }

    function step() {
        if (state !== 'play') return;
        if (hold > 0) { hold--; return; }
        t++;

        const L = keys.ArrowLeft ? -1 : 0, Rr = keys.ArrowRight ? 1 : 0, U = keys.ArrowUp, D = keys.ArrowDown;
        if (m.cl) {
            m.y += (D ? 1.5 : 0) - (U ? 1.5 : 0);
            const top = surf(m.lad + 1, m.x), bot = surf(m.lad, m.x);
            if (m.y <= top) { m.y = top; m.lv = m.lad + 1; m.cl = false; }
            else if (m.y >= bot) { m.y = bot; m.lv = m.lad; m.cl = false; }
        } else if (m.g) {
            m.x = Math.min(440, Math.max(8, m.x + (L + Rr) * 1.4));
            m.y = surf(m.lv, m.x);
            if (U || D) {
                const l = LAD.find(([k, x]) => Math.abs(x - m.x) < 7 && ((U && k === m.lv) || (D && k + 1 === m.lv)));
                if (l) { m.cl = true; m.lad = l[0]; m.x = l[1]; }
            }
            if ((keys[' '] || keys.Space) && !m.cl) {
                m.vy = -6.2;
                m.g = false;
                m.jx = L + Rr;
            }
        } else {
            m.x = Math.min(440, Math.max(8, m.x + m.jx * 1.4));
            const py = m.y;
            m.vy += .4;
            m.y += m.vy;
            if (m.vy > 0) {
                const s = surf(m.lv, m.x);
                if (py <= s + 1 && m.y >= s) { m.y = s; m.vy = 0; m.g = true; }
            }
        }

        if (t % Math.max(70, 150 - lvl * 12) === 0) {
            b.push({ x: 90, y: surf(5, 90), lv: 5, d: 1, st: 0, vy: 0, sk: -1 });
        }

        for (const o of b) {
            if (o.st === 0) {
                o.x += o.d * 1.3;
                if (o.x < 0 || o.x > W) {
                    o.x = Math.min(W - 6, Math.max(6, o.x));
                    o.st = 1;
                    o.vy = 0;
                } else {
                    o.y = surf(o.lv, o.x);
                    const l = LAD.find(([k, x]) => k + 1 === o.lv && Math.abs(x - o.x) < 1.4 && o.sk !== x);
                    if (l) {
                        o.sk = l[1];
                        if (Math.random() < .3) { o.st = 2; o.x = l[1]; }
                    }
                }
            } else if (o.st === 1) {
                o.vy += .35;
                const py = o.y;
                o.y += o.vy;
                if (o.lv === 0) {
                    if (o.y > H + 20) o.dead = 1;
                } else {
                    const s = surf(o.lv - 1, o.x);
                    if (py <= s + 1 && o.y >= s) {
                        o.y = s;
                        o.lv--;
                        o.st = 0;
                        o.sk = -1;
                        o.d = o.lv % 2 ? 1 : -1;
                    }
                }
            } else {
                o.y += 2;
                const s = surf(o.lv - 1, o.x);
                if (o.y >= s) {
                    o.y = s;
                    o.lv--;
                    o.st = 0;
                    o.sk = -1;
                    o.d = o.lv % 2 ? 1 : -1;
                }
            }
        }

        for (const o of b) {
            if (Math.hypot(o.x - m.x, (o.y - 7) - (m.y - 9)) < 12) return die();
            if (!m.g && !m.cl && !o.sc && Math.abs(o.x - m.x) < 12 && m.y < o.y - 14 && m.y > o.y - 45) {
                o.sc = 1;
                score += 100;
            }
        }

        b = b.filter(o => !o.dead);
        if (m.lv === 5 && m.x >= 170 && m.x <= 210) {
            score += 1000;
            lvl++;
            spawnMario();
            updateMsg('Bravo ! Niveau ' + (lvl + 1) + ' !');
        }
    }

    function draw() {
        if (!ctx) return;
        ctx.fillStyle = '#0a0a0f';
        ctx.fillRect(0, 0, W, H);

        for (let k = 0; k < 6; k++) {
            ctx.strokeStyle = '#d2461e';
            ctx.lineWidth = 8;
            ctx.beginPath();
            ctx.moveTo(0, surf(k, 0) + 4);
            ctx.lineTo(W, surf(k, W) + 4);
            ctx.stroke();

            ctx.strokeStyle = '#ff9a6a';
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.moveTo(0, surf(k, 0) + 1);
            ctx.lineTo(W, surf(k, W) + 1);
            ctx.stroke();
        }

        ctx.strokeStyle = '#5ff';
        ctx.lineWidth = 2;
        for (const [k, x] of LAD) {
            const y1 = surf(k + 1, x), y0 = surf(k, x);
            ctx.beginPath();
            ctx.moveTo(x - 6, y1);
            ctx.lineTo(x - 6, y0);
            ctx.moveTo(x + 6, y1);
            ctx.lineTo(x + 6, y0);
            for (let y = y1 + 6; y < y0; y += 8) {
                ctx.moveTo(x - 6, y);
                ctx.lineTo(x + 6, y);
            }
            ctx.stroke();
        }

        const dy = surf(5, 50);
        ctx.fillStyle = '#8b4a1a';
        ctx.fillRect(30, dy - 38, 40, 38);
        ctx.fillStyle = '#d9a066';
        ctx.fillRect(40, dy - 30, 20, 12);

        const py = surf(5, 190);
        ctx.fillStyle = '#f6a';
        ctx.fillRect(184, py - 20, 12, 20);
        ctx.fillStyle = '#fcb';
        ctx.fillRect(186, py - 26, 8, 6);

        ctx.fillStyle = '#e67e22';
        for (const o of b) {
            ctx.beginPath();
            ctx.arc(o.x, o.y - 7, 7, 0, Math.PI * 2);
            ctx.fill();
        }

        if (m && state !== 'title') {
            const mx = m.x - 6, my = m.y - 16;
            ctx.fillStyle = '#e22';
            ctx.fillRect(mx, my, 12, 6);
            ctx.fillStyle = '#fca';
            ctx.fillRect(mx + 2, my + 6, 8, 4);
            ctx.fillStyle = '#22e';
            ctx.fillRect(mx, my + 10, 12, 6);
        }

        ctx.fillStyle = '#fff';
        ctx.font = '14px Courier New';
        ctx.fillText('SCORE ' + String(score | 0).padStart(6, '0'), 8, 18);
        ctx.fillText('VIES ' + Math.max(0, lives | 0) + '  NIV ' + ((lvl | 0) + 1), 300, 18);

        if (state === 'title') {
            ctx.fillStyle = '#deb8a6';
            ctx.font = 'bold 16px Courier New';
            ctx.textAlign = 'center';
            ctx.fillText('ENTRÉE OU ▶ POUR JOUER', W / 2, 260);
            ctx.textAlign = 'left';
        } else if (state === 'pause') {
            ctx.fillStyle = 'rgba(0, 0, 0, 0.65)';
            ctx.fillRect(0, 0, W, H);
            ctx.fillStyle = '#ffea00';
            ctx.font = 'bold 24px Courier New';
            ctx.textAlign = 'center';
            ctx.fillText('PAUSE', W / 2, H / 2 - 10);
            ctx.font = '14px Courier New';
            ctx.fillStyle = '#ffffff';
            ctx.fillText('Appuyez sur P ou ENTRÉE pour reprendre', W / 2, H / 2 + 18);
            ctx.textAlign = 'left';
        }
    }

    function loop(ts) {
        if (!isRunning) return;
        acc += Math.min(.25, (ts - last) / 1000);
        last = ts;
        while (acc >= 1 / 60) {
            step();
            acc -= 1 / 60;
        }
        draw();
        animId = requestAnimationFrame(loop);
    }

    let pauseCooldown = 0;
    function handleKey(key, down) {
        keys[key] = down;
        if (!down) return;

        if (key === 'p' || key === 'P') {
            const now = Date.now();
            if (now - pauseCooldown < 250) return;
            pauseCooldown = now;

            if (state === 'play') {
                state = 'pause';
                updateMsg('⏸ JEU EN PAUSE — Appuyez sur P ou ENTRÉE pour reprendre');
            } else if (state === 'pause') {
                state = 'play';
                updateMsg('Reprise du jeu !');
            }
            return;
        }

        if (key === 'Enter' || key === 'Return') {
            if (state === 'pause') {
                state = 'play';
                updateMsg('Reprise du jeu !');
            } else if (state !== 'play') {
                start();
            }
        }
    }

    return {
        init: init,
        start: start,
        stop: stop,
        handleKey: handleKey,
        getState: () => state
    };
})();

