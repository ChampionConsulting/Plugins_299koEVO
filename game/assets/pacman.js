/**
 * Pac-Man Authentic Arcade Engine (1980) for 299ko EVO Arcade Hub
 */
window.ArcadePacman = (function () {
    'use strict';

    const MAP = [
        "############################", "#............##............#", "#.####.#####.##.#####.####.#", "#o####.#####.##.#####.####o#", "#.####.#####.##.#####.####.#",
        "#..........................#", "#.####.##.########.##.####.#", "#.####.##.########.##.####.#", "#......##....##....##......#", "######.##### ## #####.######",
        "######.##### ## #####.######", "######.##          ##.######", "######.## ###--### ##.######", "######.## #      # ##.######", "      .   #      #   .      ",
        "######.## #      # ##.######", "######.## ######## ##.######", "######.##          ##.######", "######.## ######## ##.######", "######.## ######## ##.######",
        "#............##............#", "#.####.#####.##.#####.####.#", "#.####.#####.##.#####.####.#", "#o..##.......  .......##..o#", "###.##.##.########.##.##.###",
        "###.##.##.########.##.##.###", "#......##....##....##......#", "#.##########.##.##########.#", "#.##########.##.##########.#", "#..........................#",
        "############################"
    ];

    const T = 16, OY = 32, K = .1578;
    const SC = [[25, -3], [2, -3], [27, 31], [0, 31]], COL = ['#f00', '#fbb', '#0ff', '#fb5'];
    const FR = [6, 5, 4, 3, 2, 5, 2, 2, 1, 5, 2, 1, 1, 3, 1, 1, 0, 1], ELR = [20, 30, 40, 40, 40, 50, 50, 50, 60, 60, 60, 80, 80, 80, 100, 100, 100, 100, 120];
    const FP = [100, 300, 500, 500, 700, 700, 1000, 1000, 2000, 2000, 3000, 3000, 5000], FC = ['#f22', '#f66', '#f93', '#f93', '#e22', '#e22', '#6c3', '#6c3', '#58f', '#58f', '#fd0', '#fd0', '#9ff'];
    const SCH = [[7, 20, 7, 20, 5, 20, 5], [7, 20, 7, 20, 5, 1033, 1 / 60], [5, 20, 5, 20, 5, 1037, 1 / 60]];
    const spd = l => ({ pn: l < 1 ? .8 : l < 4 ? .9 : l < 20 ? 1 : .9, gn: l < 1 ? .75 : l < 4 ? .85 : .95, pf: l < 1 ? .9 : l < 4 ? .95 : 1, gf: l < 1 ? .5 : l < 4 ? .55 : .6, tn: l < 1 ? .4 : l < 4 ? .45 : .5 });

    let canvas, X;
    let g, pac, gh, lvl = 0, score = 0, lives = 2, dots = 0, eaten = 0, rb = 0, mode, modeT, modeI, fright, combo, idle, hold, dying, clear, fruit, skip, bonus, frame = 0, state = 'title';
    let animId = null, last = 0, acc = 0, isRunning = false;
    let mz, particles = [], popups = [], shake = 0;

    function spawnPacParticles(gx, gy, col, count = 10) {
        const px = gx * T + 8, py = gy * T + 8 + OY;
        for (let i = 0; i < count; i++) {
            particles.push({
                x: px, y: py,
                vx: (Math.random() - 0.5) * 4,
                vy: (Math.random() - 0.5) * 4,
                life: 20, maxLife: 20, col
            });
        }
    }

    const wall = (c, r) => (c < 0 || c > 27) ? r !== 14 : (r < 0 || r > 30 ? true : ((g[r] || [])[c] === '#' || (g[r] || [])[c] === '-'));

    function renderMaze() {
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        mz = document.createElement('canvas');
        mz.width = 448 * dpr;
        mz.height = 496 * dpr;
        const q = mz.getContext('2d');
        q.setTransform(dpr, 0, 0, dpr, 0, 0);
        q.lineCap = 'round';
        q.lineJoin = 'round';

        const traceWalls = () => {
            q.beginPath();
            const E = [[0, -1, 0, 0, 1, 0], [1, 0, 1, 0, 1, 1], [0, 1, 0, 1, 1, 1], [-1, 0, 0, 0, 0, 1]];
            MAP.forEach((row, r) => [...row].forEach((ch, c) => {
                if (ch !== '#') return;
                E.forEach(([dx, dy, a, b, e, f]) => {
                    const n = (MAP[r + dy] || '')[c + dx];
                    if (n !== undefined && n !== '#') {
                        q.moveTo((c + a) * T, (r + b) * T);
                        q.lineTo((c + e) * T, (r + f) * T);
                    }
                });
            }));
        };

        q.save();
        q.shadowColor = '#3b82f6';
        q.shadowBlur = 8;
        q.strokeStyle = '#1d4ed8';
        q.lineWidth = 4;
        traceWalls();
        q.stroke();
        q.restore();

        q.strokeStyle = '#60a5fa';
        q.lineWidth = 1.5;
        traceWalls();
        q.stroke();

        q.strokeStyle = '#f9a8d4';
        q.lineWidth = 3;
        q.beginPath();
        q.moveTo(13 * T, 12 * T + 8);
        q.lineTo(15 * T, 12 * T + 8);
        q.stroke();
    }

    function init() {
        canvas = document.getElementById('pacman-canvas');
        if (!canvas) return;
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        canvas.width = 448 * dpr;
        canvas.height = 560 * dpr;
        X = canvas.getContext('2d');
        X.setTransform(dpr, 0, 0, dpr, 0, 0);
        if (!mz) renderMaze();
        if (!isRunning) {
            start();
        } else {
            draw();
        }
    }

    function newLevel() {
        g = MAP.map(r => r.split(''));
        dots = g.flat().filter(c => c === '.' || c === 'o').length;
        eaten = 0;
        fruit = 0;
        resetPos();
    }

    function resetPos() {
        pac = { x: 13.5, y: 23, dir: [-1, 0], nd: [-1, 0], fd: [-1, 0] };
        gh = [0, 1, 2, 3].map(n => ({ n, col: COL[n], x: [13.5, 13.5, 11.5, 15.5][n], y: n ? 14 : 11, dir: [-1, 0], st: n ? 'house' : 'norm', fr: false, rev: false }));
        modeI = modeT = fright = combo = idle = skip = 0;
        rb = eaten;
        hold = 120;
        dying = clear = false;
    }

    function start() {
        if (!canvas) init();
        score = 0;
        lives = 2;
        lvl = 0;
        bonus = 0;
        newLevel();
        state = 'play';
        isRunning = true;
        updateMsg('Mange toutes les pastilles ! Évite les fantômes, prends les grosses pastilles pour les croquer !');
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
    }

    function over() {
        state = 'over';
        updateMsg('GAME OVER — Cliquez sur Jouer ou Entrée pour relancer');
        if (score > 0 && window.ArcadeHub) {
            window.ArcadeHub.recordScore('pacman', score, lvl + 1);
        }
    }

    function updateMsg(txt) {
        const el = document.getElementById('arcade-msg');
        if (el) el.textContent = txt;
    }

    function adv(e, sp, dec) {
        for (let n = 0; n < 4 && sp > 1e-9; n++) {
            const ax = Math.round(e.x), ay = Math.round(e.y);
            if (Math.abs(e.x - ax) < 1e-6 && Math.abs(e.y - ay) < 1e-6) { e.x = ax; e.y = ay; dec(e); }
            const [dx, dy] = e.dir;
            if (!dx && !dy) return;
            const d = dx > 0 ? Math.floor(e.x + 1e-6) + 1 - e.x : dx < 0 ? e.x - (Math.ceil(e.x - 1e-6) - 1) : dy > 0 ? Math.floor(e.y + 1e-6) + 1 - e.y : e.y - (Math.ceil(e.y - 1e-6) - 1);
            const s = Math.min(sp, d);
            e.x += dx * s;
            e.y += dy * s;
            sp -= s;
            if (e.x < -1) e.x = 28;
            else if (e.x > 28) e.x = -1;
        }
    }

    function startFright() {
        const d = FR[lvl] || 0;
        gh.forEach(e => { if (e.st === 'norm') { e.rev = true; if (d) e.fr = true; } });
        if (d) { fright = d * 60; combo = 0; }
    }

    function pdec(e) {
        const c = e.x, r = e.y, ch = (g[r] || [])[c];
        if (ch === '.' || ch === 'o') {
            g[r][c] = ' ';
            eaten++;
            idle = 0;
            if (ch === '.') { score += 10; skip = 1; } else { score += 50; skip = 3; startFright(); }
            if (eaten === 70 || eaten === 170) fruit = 600;
            if (eaten === dots) { clear = true; hold = 90; }
            if (score >= 10000 && !bonus) { bonus = 1; lives++; updateMsg('Vie supplémentaire gagnée !'); }
        }
        if (!wall(c + e.nd[0], r + e.nd[1])) e.dir = e.nd;
        if (wall(c + e.dir[0], r + e.dir[1])) e.dir = [0, 0];
    }

    function tgt(e) {
        if (e.st === 'eaten') return [13.5, 11];
        if (mode === 'scatter' && !(e.n === 0 && e.el)) return SC[e.n];
        const px = Math.round(pac.x), py = Math.round(pac.y), [dx, dy] = pac.fd;
        if (e.n === 0) return [px, py];
        if (e.n === 1) return [px + 4 * dx - (dy < 0 ? 4 : 0), py + 4 * dy];
        if (e.n === 2) { const ax = px + 2 * dx - (dy < 0 ? 2 : 0), ay = py + 2 * dy; return [2 * ax - gh[0].x, 2 * ay - gh[0].y]; }
        return Math.hypot(e.x - px, e.y - py) > 8 ? [px, py] : SC[3];
    }

    function gdec(e) {
        const c = e.x, r = e.y;
        if (e.st === 'eaten' && r === 11 && Math.abs(c - 13.5) <= .5) { e.st = 'enter'; e.dir = [0, 0]; return; }
        if (e.rev) { e.dir = [-e.dir[0], -e.dir[1]]; e.rev = false; return; }
        let o = [[0, -1], [-1, 0], [0, 1], [1, 0]].filter(d => !(d[0] === -e.dir[0] && d[1] === -e.dir[1]) && !wall(c + d[0], r + d[1]));
        if (e.st === 'norm' && !e.fr && (r === 11 || r === 23) && (c === 12 || c === 15)) o = o.filter(d => d[1] >= 0);
        if (!o.length) { e.dir = [-e.dir[0], -e.dir[1]]; return; }
        if (e.fr) { e.dir = o[Math.floor(Math.random() * o.length)]; return; }
        const [tx, ty] = tgt(e);
        let best = 1e9;
        for (const d of o) { const v = (c + d[0] - tx) ** 2 + (r + d[1] - ty) ** 2; if (v < best) { best = v; e.dir = d; } }
    }

    function step() {
        frame++;
        if (state !== 'play') return;
        if (hold > 0) {
            if (--hold === 0) {
                if (dying) {
                    if (--lives < 0) return over();
                    resetPos();
                } else if (clear) {
                    lvl++;
                    newLevel();
                    updateMsg('Niveau ' + (lvl + 1) + ' complété !');
                }
            }
            return;
        }

        const s = spd(lvl);
        if (fright > 0) {
            if (--fright === 0) gh.forEach(e => e.fr = false);
        } else {
            const sc = SCH[lvl < 1 ? 0 : lvl < 4 ? 1 : 2];
            if (++modeT >= (sc[modeI] ?? 1e9) * 60) {
                modeT = 0;
                modeI++;
                gh.forEach(e => { if (e.st === 'norm') e.rev = true; });
            }
        }

        mode = modeI % 2 ? 'chase' : 'scatter';
        if (skip > 0) skip--;
        else adv(pac, (fright > 0 ? s.pf : s.pn) * K, pdec);
        if (pac.dir[0] || pac.dir[1]) pac.fd = pac.dir;

        idle++;
        const nx = gh.slice(1).find(e => e.st === 'house'), lim = lvl < 1 ? [0, 30, 60] : lvl < 2 ? [0, 0, 50] : [0, 0, 0];
        if (nx && (eaten - rb >= lim[nx.n - 1] || idle > (lvl < 4 ? 240 : 180))) { nx.st = 'leave'; idle = 0; }
        const dl = dots - eaten, th = ELR[Math.min(lvl, 18)], el = dl <= th ? (dl <= th / 2 ? 2 : 1) : 0;
        gh[0].el = el > 0;

        for (const e of gh) {
            if (e.st === 'house') continue;
            if (e.st === 'leave' || e.st === 'enter') {
                const dn = e.st === 'enter';
                if (Math.abs(e.x - 13.5) > .001) e.x += Math.sign(13.5 - e.x) * Math.min(.08, Math.abs(13.5 - e.x));
                else if (dn) { e.y = Math.min(14, e.y + .08); if (e.y >= 14) { e.st = 'leave'; e.fr = false; } }
                else { e.y = Math.max(11, e.y - .08); if (e.y <= 11) { e.st = 'norm'; e.dir = [-1, 0]; e.fr = fright > 0; } }
                continue;
            }
            const p = e.st === 'eaten' ? 1.8 : e.fr ? s.gf : (e.y === 14 && (e.x < 5.5 || e.x > 21.5)) ? s.tn : s.gn + (e.n === 0 ? .05 * el : 0);
            adv(e, p * K, gdec);
        }

        if (shake > 0) shake *= 0.84;
        particles = particles.filter(p => { p.x += p.vx; p.y += p.vy; p.life--; return p.life > 0; });
        popups = popups.filter(p => { p.y -= 0.5; p.life--; return p.life > 0; });

        for (const e of gh) {
            if (e.st !== 'norm' || dying || Math.hypot(e.x - pac.x, e.y - pac.y) >= .6) continue;
            if (e.fr) {
                const pts = 200 * (1 << combo);
                score += pts;
                combo = Math.min(combo + 1, 3);
                e.st = 'eaten';
                e.fr = false;
                e.rev = false;
                hold = 30;
                shake = 6;
                spawnPacParticles(e.x, e.y, '#38bdf8', 14);
                popups.push({ x: e.x * T + 8, y: e.y * T + 8 + OY, txt: '+' + pts, life: 45 });
            } else {
                dying = true;
                hold = 90;
                shake = 9;
                spawnPacParticles(pac.x, pac.y, '#facc15', 16);
                break;
            }
        }

        if (fruit > 0) {
            fruit--;
            if (Math.hypot(pac.x - 13.5, pac.y - 17) < .8) {
                score += FP[Math.min(lvl, 12)];
                fruit = 0;
            }
        }
    }

    function dg(e) {
        if (e.st === 'house' && state !== 'play') return;
        const renderGhostAt = (gx) => {
            const x = gx * T + 8, y = e.y * T + 8 + OY;
            if (e.st !== 'eaten' && e.st !== 'enter') {
                X.fillStyle = e.fr ? ((fright < 120 && (frame >> 3 & 1)) ? '#fff' : '#2121de') : e.col;
                X.beginPath();
                X.arc(x, y - 1, 7, Math.PI, 0);
                X.lineTo(x + 7, y + 7);
                X.lineTo(x + 3.5, y + 4);
                X.lineTo(x, y + 7);
                X.lineTo(x - 3.5, y + 4);
                X.lineTo(x - 7, y + 7);
                X.fill();
            }
            if (!e.fr) {
                X.fillStyle = '#fff';
                [-3, 3].forEach(o => { X.beginPath(); X.arc(x + o, y - 2, 2.5, 0, Math.PI * 2); X.fill(); });
                X.fillStyle = '#22f';
                [-3, 3].forEach(o => { X.beginPath(); X.arc(x + o + e.dir[0] * 1.5, y - 2 + e.dir[1] * 1.5, 1.3, 0, Math.PI * 2); X.fill(); });
            }
        };

        renderGhostAt(e.x);
        if (e.x < 1) renderGhostAt(e.x + 28);
        else if (e.x > 26) renderGhostAt(e.x - 28);
    }

    function draw() {
        if (!X) return;
        X.save();
        if (shake > 0.4) {
            X.translate((Math.random() - 0.5) * shake, (Math.random() - 0.5) * shake);
        }
        X.fillStyle = '#070913';
        X.fillRect(0, 0, 448, 560);
        if (mz) X.drawImage(mz, 0, OY, 448, 496);

        if (g) {
            g.forEach((row, r) => row.forEach((ch, c) => {
                if (ch === '.') {
                    X.fillStyle = '#fed7aa';
                    X.beginPath();
                    X.arc(c * T + 8, r * T + 8 + OY, 2.2, 0, Math.PI * 2);
                    X.fill();
                } else if (ch === 'o') {
                    const pulse = 4.8 + Math.sin(frame * 0.2) * 1.4;
                    X.save();
                    X.shadowColor = '#fbbf24';
                    X.shadowBlur = 8;
                    X.fillStyle = '#fef08a';
                    X.beginPath();
                    X.arc(c * T + 8, r * T + 8 + OY, pulse, 0, Math.PI * 2);
                    X.fill();
                    X.restore();
                }
            }));

            if (fruit > 0) {
                X.fillStyle = FC[Math.min(lvl, 12)];
                X.beginPath();
                X.arc(13.5 * T + 8, 17 * T + 8 + OY, 6.5, 0, Math.PI * 2);
                X.fill();
            }

            gh.forEach(dg);

            const renderPacAt = (px) => {
                const x = px * T + 8, y = pac.y * T + 8 + OY, a = Math.atan2(pac.fd[1], pac.fd[0]);
                const m = dying ? Math.PI * (1 - hold / 90) : .05 + .3 * Math.abs(Math.sin(frame * .25));
                const grad = X.createRadialGradient(x - 2, y - 2, 1, x, y, 8.5);
                grad.addColorStop(0, '#fef9c3');
                grad.addColorStop(0.6, '#facc15');
                grad.addColorStop(1, '#ca8a04');
                X.save();
                X.shadowColor = '#facc15';
                X.shadowBlur = 6;
                X.fillStyle = grad;
                X.beginPath();
                X.moveTo(x, y);
                X.arc(x, y, 8, a + m, a + Math.PI * 2 - m);
                X.closePath();
                X.fill();
                X.restore();
            };

            renderPacAt(pac.x);
            if (pac.x < 1) renderPacAt(pac.x + 28);
            else if (pac.x > 26) renderPacAt(pac.x - 28);

            X.fillStyle = '#ff0';
            for (let i = 0; i < Math.max(0, lives); i++) {
                X.beginPath();
                X.arc(20 + i * 20, 540, 7, .5, Math.PI * 2 - .5);
                X.lineTo(20 + i * 20, 540);
                X.fill();
            }

            X.fillStyle = FC[Math.min(lvl, 12)];
            X.beginPath();
            X.arc(420, 540, 6, 0, Math.PI * 2);
            X.fill();
        }

        if (particles.length > 0) {
            X.save();
            X.globalCompositeOperation = 'lighter';
            particles.forEach(p => {
                X.globalAlpha = Math.max(0, p.life / p.maxLife);
                X.fillStyle = p.col;
                X.beginPath();
                X.arc(p.x, p.y, 2.5, 0, Math.PI * 2);
                X.fill();
            });
            X.restore();
        }
        popups.forEach(p => {
            X.fillStyle = '#38bdf8';
            X.font = 'bold 13px system-ui, sans-serif';
            X.textAlign = 'center';
            X.fillText(p.txt, p.x, p.y);
        });

        X.fillStyle = '#fff';
        X.font = 'bold 16px Courier New';
        X.textAlign = 'left';
        X.fillText('SCORE ' + String(score).padStart(6, '0'), 8, 20);
        X.textAlign = 'right';
        X.fillText('NIV ' + (lvl + 1), 440, 20);

        X.textAlign = 'center';
        if (state === 'title') {
            X.fillStyle = '#deb8a6';
            X.fillText('ENTRÉE OU ▶ POUR JOUER', 224, 17 * T + OY + 14);
        } else if (state === 'play' && hold > 0 && !dying && !clear && hold > 30) {
            X.fillStyle = '#ff0';
            X.fillText('READY!', 224, 17 * T + OY + 14);
        } else if (state === 'over') {
            X.fillStyle = '#f00';
            X.fillText('GAME OVER', 224, 17 * T + OY + 14);
        } else if (state === 'pause') {
            X.fillStyle = '#0ff';
            X.fillText('PAUSE', 224, 17 * T + OY + 14);
        }
        X.restore();
    }

    const DIR = {
        ArrowLeft: [-1, 0], q: [-1, 0], Q: [-1, 0],
        ArrowRight: [1, 0], d: [1, 0], D: [1, 0],
        ArrowUp: [0, -1], z: [0, -1], Z: [0, -1],
        ArrowDown: [0, 1], s: [0, 1], S: [0, 1]
    };

    let lastPauseToggle = 0;

    function handleKey(key, down) {
        if (!down) return;
        if (key === 'Enter' || key === 'Return') {
            if (state === 'pause') {
                state = 'play';
                updateMsg('Partie reprise !');
            } else if (state !== 'play') {
                start();
            }
            return;
        }
        if (key === 'p' || key === 'P') {
            const now = Date.now();
            if (now - lastPauseToggle < 300) return;
            lastPauseToggle = now;
            if (state === 'play') {
                state = 'pause';
                updateMsg('⏸ JEU EN PAUSE — Appuyez sur P ou PAUSE pour reprendre');
            } else if (state === 'pause') {
                state = 'play';
                updateMsg('▶ Partie reprise !');
            }
            return;
        }
        const d = DIR[key];
        if (d && state === 'play') {
            pac.nd = d;
            if (d[0] === -pac.dir[0] && d[1] === -pac.dir[1] && (d[0] || d[1])) {
                pac.dir = d;
            }
        }
    }

    function loop(t) {
        if (!isRunning) return;
        acc += Math.min(.25, (t - last) / 1000);
        last = t;
        while (acc >= 1 / 60) {
            step();
            acc -= 1 / 60;
        }
        draw();
        animId = requestAnimationFrame(loop);
    }

    return {
        init: init,
        start: start,
        stop: stop,
        handleKey: handleKey,
        togglePause: () => {
            if (state === 'play' || state === 'pause') {
                state = state === 'play' ? 'pause' : 'play';
                updateMsg(state === 'pause' ? 'PAUSE' : 'REPRISE');
            }
        },
        getState: () => state
    };
})();

