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
    let particles = [], shake = 0;
    const bgImg = new Image();
    let bgReady = false;
    bgImg.onload = () => { bgReady = true; };
    bgImg.src = '/plugin/game/assets/img/bg_dk.jpg';

    function spawnParticles(x, y, col, count = 8, spread = 3) {
        for (let i = 0; i < count; i++) {
            particles.push({
                x, y,
                vx: (Math.random() - 0.5) * spread * 2,
                vy: -Math.random() * spread - 0.5,
                life: 18 + Math.floor(Math.random() * 10),
                maxLife: 28,
                col,
                r: 1.8 + Math.random() * 2.2
            });
        }
    }

    function spawnMario() {
        m = { x: 30, y: surf(0, 30), vy: 0, jx: 0, g: true, lv: 0, cl: false, lad: 0 };
        b = [];
        hold = 45;
    }

    function init() {
        canvas = document.getElementById('dk-canvas');
        if (!canvas) return;
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        canvas.width = W * dpr;
        canvas.height = H * dpr;
        ctx = canvas.getContext('2d');
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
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
        if (shake > 0) shake *= 0.85;
        particles = particles.filter(p => {
            p.x += p.vx;
            p.y += p.vy;
            p.vy += 0.12;
            p.life--;
            return p.life > 0;
        });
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
                m.sq = 1.28;
                spawnParticles(m.x, m.y, '#e2e8f0', 6, 2.2);
            }
        } else {
            m.x = Math.min(440, Math.max(8, m.x + m.jx * 1.4));
            const py = m.y;
            m.vy += .4;
            m.y += m.vy;
            if (m.vy > 0) {
                const s = surf(m.lv, m.x);
                if (py <= s + 1 && m.y >= s) { m.y = s; m.vy = 0; m.g = true; m.sq = 0.78; spawnParticles(m.x, m.y, '#cbd5e1', 5, 1.8); }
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
            if (Math.hypot(o.x - m.x, (o.y - 7) - (m.y - 9)) < 12) {
                shake = 10;
                spawnParticles(m.x, m.y - 8, '#f97316', 14, 3.8);
                return die();
            }
            if (!m.g && !m.cl && !o.sc && Math.abs(o.x - m.x) < 12 && m.y < o.y - 14 && m.y > o.y - 45) {
                o.sc = 1;
                score += 100;
                spawnParticles(m.x, m.y - 16, '#fde047', 8, 2.5);
            }
        }

        b = b.filter(o => !o.dead);
        if (m.lv === 5 && m.x >= 170 && m.x <= 210) {
            score += 1000;
            lvl++;
            shake = 6;
            spawnParticles(m.x, m.y - 10, '#fde047', 22, 4.5);
            spawnMario();
            updateMsg('Bravo ! Niveau ' + (lvl + 1) + ' !');
        }
    }

    function draw() {
        if (!ctx) return;
        ctx.save();
        if (shake > 0.4) {
            ctx.translate((Math.random() - 0.5) * shake, (Math.random() - 0.5) * shake);
        }
        const bgGrad = ctx.createLinearGradient(0, 0, 0, H);
        bgGrad.addColorStop(0, '#070913');
        bgGrad.addColorStop(1, '#111827');
        ctx.fillStyle = bgGrad;
        ctx.fillRect(0, 0, W, H);
        if (bgReady) {
            ctx.save();
            ctx.globalAlpha = 0.36;
            ctx.drawImage(bgImg, 0, 0, W, H);
            ctx.restore();
        }

        // Poutres métalliques HD avec rivets et reflets
        for (let k = 0; k < 6; k++) {
            const y0 = surf(k, 0), y1 = surf(k, W);
            ctx.strokeStyle = '#7c2d12';
            ctx.lineWidth = 10;
            ctx.beginPath();
            ctx.moveTo(0, y0 + 5);
            ctx.lineTo(W, y1 + 5);
            ctx.stroke();

            ctx.strokeStyle = '#ea580c';
            ctx.lineWidth = 7;
            ctx.beginPath();
            ctx.moveTo(0, y0 + 4);
            ctx.lineTo(W, y1 + 4);
            ctx.stroke();

            ctx.strokeStyle = '#fdba74';
            ctx.lineWidth = 1.5;
            ctx.beginPath();
            ctx.moveTo(0, y0 + 1);
            ctx.lineTo(W, y1 + 1);
            ctx.stroke();

            // Rivets
            ctx.fillStyle = '#431407';
            for (let rx = 14; rx < W; rx += 28) {
                const ry = surf(k, rx) + 4.5;
                ctx.beginPath();
                ctx.arc(rx, ry, 1.5, 0, Math.PI * 2);
                ctx.fill();
            }
        }

        // Échelles métalliques cyan ombrées
        ctx.lineCap = 'round';
        for (const [k, x] of LAD) {
            const y1 = surf(k + 1, x), y0 = surf(k, x);
            ctx.strokeStyle = '#0891b2';
            ctx.lineWidth = 3;
            ctx.beginPath();
            ctx.moveTo(x - 6, y1);
            ctx.lineTo(x - 6, y0);
            ctx.moveTo(x + 6, y1);
            ctx.lineTo(x + 6, y0);
            ctx.stroke();

            ctx.strokeStyle = '#67e8f9';
            ctx.lineWidth = 2;
            ctx.beginPath();
            for (let y = y1 + 6; y < y0; y += 8) {
                ctx.moveTo(x - 6, y);
                ctx.lineTo(x + 6, y);
            }
            ctx.stroke();
        }

        // Donkey Kong (HD Vector)
        const dy = surf(5, 50);
        ctx.fillStyle = '#78350f';
        ctx.beginPath();
        ctx.roundRect(26, dy - 38, 48, 36, 10);
        ctx.fill();
        ctx.fillStyle = '#d97706';
        ctx.beginPath();
        ctx.ellipse(50, dy - 18, 15, 11, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#92400e';
        ctx.beginPath();
        ctx.arc(50, dy - 36, 13, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#fcd34d';
        ctx.beginPath();
        ctx.ellipse(50, dy - 33, 9, 6, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#111827';
        ctx.beginPath();
        ctx.arc(46, dy - 38, 2, 0, Math.PI * 2);
        ctx.arc(54, dy - 38, 2, 0, Math.PI * 2);
        ctx.fill();

        // Pauline (HD Vector)
        const py = surf(5, 190);
        ctx.fillStyle = '#ec4899';
        ctx.beginPath();
        ctx.moveTo(183, py);
        ctx.lineTo(197, py);
        ctx.lineTo(194, py - 18);
        ctx.lineTo(186, py - 18);
        ctx.closePath();
        ctx.fill();
        ctx.fillStyle = '#fde68a';
        ctx.beginPath();
        ctx.arc(190, py - 24, 5.5, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#92400e';
        ctx.beginPath();
        ctx.arc(190, py - 26, 6, Math.PI, 0);
        ctx.fill();

        // Tonneaux 3D avec bandes acier
        for (const o of b) {
            const bx = o.x, by = o.y - 7;
            const bGrad = ctx.createRadialGradient(bx - 2, by - 2, 1, bx, by, 8);
            bGrad.addColorStop(0, '#fbbf24');
            bGrad.addColorStop(0.55, '#d97706');
            bGrad.addColorStop(1, '#78350f');
            ctx.fillStyle = bGrad;
            ctx.beginPath();
            ctx.arc(bx, by, 7.5, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = '#451a03';
            ctx.lineWidth = 1.4;
            ctx.stroke();
        }

        // Mario (HD Vector + Squash & Stretch + Ombre portée)
        if (m && state !== 'title') {
            m.sq = m.sq ? m.sq + (1 - m.sq) * 0.18 : 1;
            const sy = m.sq, sx = 1 / Math.sqrt(sy);
            ctx.save();
            ctx.fillStyle = 'rgba(0, 0, 0, 0.42)';
            ctx.beginPath();
            ctx.ellipse(m.x, m.y + 1, 7, 2.5, 0, 0, Math.PI * 2);
            ctx.fill();
            ctx.translate(m.x, m.y);
            ctx.scale(sx, sy);
            // Salopette bleue
            ctx.fillStyle = '#2563eb';
            ctx.beginPath();
            ctx.roundRect(-6, -10, 12, 8, 3);
            ctx.fill();
            // Bottes
            ctx.fillStyle = '#78350f';
            ctx.fillRect(-6, -3, 5, 3);
            ctx.fillRect(1, -3, 5, 3);
            // Visage + Moustache
            ctx.fillStyle = '#fed7aa';
            ctx.beginPath();
            ctx.arc(0, -13, 5, 0, Math.PI * 2);
            ctx.fill();
            ctx.fillStyle = '#451a03';
            ctx.fillRect(-2, -12, 5, 2);
            // Casquette rouge
            ctx.fillStyle = '#dc2626';
            ctx.beginPath();
            ctx.arc(0, -16, 6, Math.PI, 0);
            ctx.fill();
            ctx.fillRect(-6, -16, 14, 2.5);
            ctx.restore();
        }

        // Particules Studio Mobile (lighter)
        if (particles.length > 0) {
            ctx.save();
            ctx.globalCompositeOperation = 'lighter';
            particles.forEach(p => {
                ctx.globalAlpha = Math.max(0, p.life / p.maxLife);
                ctx.fillStyle = p.col;
                ctx.beginPath();
                ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
                ctx.fill();
            });
            ctx.restore();
        }
        ctx.restore();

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

