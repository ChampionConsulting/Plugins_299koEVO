/**
 * Authentic Game Boy & Game Boy Color Tetris Engine for 299ko EVO
 * Strictly Zero External Dependencies - Fixed Timestep Loop at 59.73 Hz
 */

window.ArcadeTetris = (function () {
    'use strict';

    // Game Boy Original Constants
    const W = 10, H = 18, FPS = 59.7275;
    const GRAV = [53, 49, 45, 41, 37, 33, 28, 22, 17, 11, 10, 9, 8, 7, 6, 6, 5, 5, 4, 4, 3];
    const PTS = [0, 40, 100, 300, 1200];
    const DAS_WAIT = 24, DAS_REP = 9, CLEAR_FR = 20, SOFT = 3;

    // Tetromino definitions (0: I, 1: J, 2: L, 3: O, 4: S, 5: T, 6: Z)
    const PIECE_NAMES = ['i', 'j', 'l', 'o', 's', 't', 'z'];
    const SHAPES = [
        [[0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0], [0, 0, 0, 0]], // I
        [[1, 0, 0], [1, 1, 1], [0, 0, 0]],                         // J
        [[0, 0, 1], [1, 1, 1], [0, 0, 0]],                         // L
        [[1, 1], [1, 1]],                                         // O
        [[0, 1, 1], [1, 1, 0], [0, 0, 0]],                         // S
        [[0, 1, 0], [1, 1, 1], [0, 0, 0]],                         // T
        [[1, 1, 0], [0, 1, 1], [0, 0, 0]]                          // Z
    ];

    const $ = id => document.getElementById(id);
    let boardEl = null, nextEl = null;
    let cells = [], nextCells = [];

    function initBoard() {
        boardEl = $('gb-board');
        nextEl = $('gb-next');
        if (!boardEl || !nextEl) return false;
        if (cells.length > 0) return true;

        boardEl.innerHTML = '';
        cells = [];
        for (let i = 0; i < W * H; i++) {
            const d = document.createElement('div');
            d.className = 'evo-gb-cell';
            boardEl.appendChild(d);
            cells.push(d);
        }

        nextEl.innerHTML = '';
        nextCells = [];
        for (let i = 0; i < 16; i++) {
            const d = document.createElement('div');
            d.className = 'evo-gb-cell';
            nextEl.appendChild(d);
            nextCells.push(d);
        }
        return true;
    }

    // State Variables
    let g = null;
    let state = 'title'; // 'title', 'play', 'pause', 'clear', 'over'
    let keys = {};
    let acc = 0, lastTime = 0, loopRunning = false;
    let currentPalette = localStorage.getItem('game_tetris_palette') || 'gbc_color';
    let soundEnabled = localStorage.getItem('game_tetris_sound') !== '0';

    // Player Identification & Token
    let playerToken = localStorage.getItem('game_tetris_token');
    if (!playerToken) {
        playerToken = 'p_' + Math.random().toString(36).substring(2, 10) + Date.now().toString(36);
        localStorage.setItem('game_tetris_token', playerToken);
    }

    let playerName = localStorage.getItem('game_tetris_pseudo') || 'JOUEUR1';
    let personalBest = parseInt(localStorage.getItem('game_tetris_best') || '0', 10);
    let totalGames = parseInt(localStorage.getItem('game_tetris_games') || '0', 10);

    // Audio Synthesizer (Web Audio API)
    let audioCtx = null;
    function playBeep(freq, type, duration, gainVal) {
        const isEnabled = window.ArcadeAudio ? window.ArcadeAudio.isEnabled() : soundEnabled;
        if (!isEnabled) return;
        try {
            if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
            if (audioCtx.state === 'suspended') audioCtx.resume();
            const osc = audioCtx.createOscillator();
            const gain = audioCtx.createGain();
            osc.type = type || 'square';
            osc.frequency.setValueAtTime(freq, audioCtx.currentTime);
            gain.gain.setValueAtTime(gainVal || 0.12, audioCtx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + duration);
            osc.connect(gain);
            gain.connect(audioCtx.destination);
            osc.start();
            osc.stop(audioCtx.currentTime + duration);
        } catch (e) {}
    }

    const sound = {
        move: () => playBeep(140, 'square', 0.03, 0.08),
        turn: () => playBeep(260, 'square', 0.04, 0.1),
        drop: () => playBeep(90, 'triangle', 0.02, 0.06),
        lock: () => playBeep(100, 'square', 0.06, 0.14),
        clear: () => {
            playBeep(440, 'square', 0.08, 0.12);
            setTimeout(() => playBeep(660, 'square', 0.09, 0.12), 70);
            setTimeout(() => playBeep(880, 'square', 0.12, 0.14), 140);
        },
        tetris: () => {
            playBeep(523, 'square', 0.08, 0.15);
            setTimeout(() => playBeep(659, 'square', 0.08, 0.15), 80);
            setTimeout(() => playBeep(784, 'square', 0.08, 0.15), 160);
            setTimeout(() => playBeep(1046, 'square', 0.22, 0.18), 240);
        },
        over: () => {
            playBeep(440, 'sawtooth', 0.1, 0.15);
            setTimeout(() => playBeep(370, 'sawtooth', 0.12, 0.15), 100);
            setTimeout(() => playBeep(311, 'sawtooth', 0.14, 0.15), 220);
            setTimeout(() => playBeep(260, 'sawtooth', 0.3, 0.18), 360);
        }
    };

    // Matrix Rotation without wall-kick (Original Game Boy)
    function rot(m, cw) {
        const n = m.length;
        return m.map((_, y) => m.map((_, x) => cw ? m[n - 1 - x][y] : m[x][n - 1 - y]));
    }

    // Collision detection
    function hit(m, px, py) {
        for (let y = 0; y < m.length; y++) {
            for (let x = 0; x < m.length; x++) {
                if (m[y][x]) {
                    const X = px + x, Y = py + y;
                    if (X < 0 || X >= W || Y >= H || (Y >= 0 && g.f[Y][X])) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    // Authentic Game Boy Randomizer: rerolls once on duplicate
    function rnd() {
        let r = Math.floor(Math.random() * 7);
        if (r === g.prev) {
            r = Math.floor(Math.random() * 7);
        }
        g.prev = r;
        return r;
    }

    // Spawn new falling piece
    function spawn() {
        g.type = g.n;
        g.m = SHAPES[g.type].map(r => [...r]);
        g.x = Math.floor((W - g.m.length) / 2);
        g.y = g.m.length === 4 ? -1 : 0;
        g.n = rnd();
        g.t = 0;
        g.dir = 0;
        g.das = 0;

        if (hit(g.m, g.x, g.y)) {
            gameOver();
        }
    }

    function updateStatus(txt) {
        const el = $('arcade-msg') || $('gb-status');
        if (el) el.textContent = txt;
    }

    // Start a new game
    function start() {
        if (!initBoard()) return;
        g = {
            f: Array.from({ length: H }, () => Array(W).fill(0)), // field
            fc: Array.from({ length: H }, () => Array(W).fill('')), // field colors
            s: 0,
            l: 0,
            lv: 0,
            prev: -1,
            n: 0,
            type: 0,
            t: 0,
            dir: 0,
            das: 0,
            clr: null,
            ct: 0
        };
        g.n = rnd();
        spawn();
        state = 'play';
        updateStatus('Partie en cours ! Flèches pour bouger, Espace / ↑ pour tourner');
        draw();
        lastTime = performance.now();
        acc = 0;
        if (!loopRunning) {
            loopRunning = true;
            requestAnimationFrame(loop);
        }
    }

    // Game Over Handler
    function gameOver() {
        state = 'over';
        sound.over();
        updateStatus('GAME OVER • Cliquez sur JOUER ou Entrée pour relancer');

        totalGames++;
        localStorage.setItem('game_tetris_games', totalGames);
        const pTotalEl = $('player-total-games') || $('arcade-player-total');
        if (pTotalEl) pTotalEl.textContent = totalGames;

        if (g.s > personalBest) {
            personalBest = g.s;
            localStorage.setItem('game_tetris_best', personalBest);
            const pBestEl = $('player-best-score') || $('arcade-player-pb');
            if (pBestEl) pBestEl.textContent = personalBest;
        }

        if (g.s > 0) {
            const finalScore = g.s;
            const finalLines = g.l;
            const finalLevel = g.lv;

            setTimeout(() => {
                if (window.ArcadeHub) {
                    window.ArcadeHub.recordScore('tetris', finalScore, finalLevel);
                } else {
                    submitScore(playerName, finalScore, finalLines, finalLevel);
                }
            }, 100);
        }
    }

    // Submit score to 299ko API
    function submitScore(name, score, lines, level) {
        fetch('/game/api/score', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                name: name,
                score: score,
                lines: lines,
                level: level,
                palette: currentPalette,
                player_token: playerToken
            })
        })
        .then(res => res.json())
        .then(data => {
            if (data.ok) {
                loadLeaderboards();
            }
        })
        .catch(() => {});
    }

    // Lock piece on board
    function lock() {
        sound.lock();
        g.m.forEach((r, y) => r.forEach((v, x) => {
            if (v && g.y + y >= 0) {
                g.f[g.y + y][g.x + x] = 1;
                g.fc[g.y + y][g.x + x] = PIECE_NAMES[g.type];
            }
        }));

        const full = [];
        g.f.forEach((r, y) => {
            if (r.every(v => v)) full.push(y);
        });

        if (full.length) {
            g.clr = full;
            g.ct = CLEAR_FR;
            state = 'clear';
            g.m = null;
            if (full.length === 4) {
                sound.tetris();
            } else {
                sound.clear();
            }
        } else {
            spawn();
        }
    }

    // Finish row clear animation and award points
    function finishClear() {
        const n = g.clr.length;
        g.f = g.f.filter((_, y) => !g.clr.includes(y));
        g.fc = g.fc.filter((_, y) => !g.clr.includes(y));
        while (g.f.length < H) {
            g.f.unshift(Array(W).fill(0));
            g.fc.unshift(Array(W).fill(''));
        }

        g.s += PTS[n] * (g.lv + 1);
        g.l += n;
        g.lv = Math.max(g.lv, Math.floor(g.l / 10));

        g.clr = null;
        state = 'play';
        spawn();
    }

    // Move left/right
    function move(dx) {
        if (!hit(g.m, g.x + dx, g.y)) {
            g.x += dx;
            sound.move();
        }
    }

    // Turn piece
    function turn(cw) {
        if (state !== 'play') return;
        const r = rot(g.m, cw);
        if (!hit(r, g.x, g.y)) {
            g.m = r;
            sound.turn();
        }
    }

    // Fixed timestep frame tick (runs at ~59.73 Hz)
    function tick() {
        if (state === 'clear') {
            if (--g.ct <= 0) finishClear();
            return;
        }
        if (state !== 'play') return;

        // Delayed Auto Shift (DAS)
        const d = (keys.ArrowLeft ? -1 : 0) + (keys.ArrowRight ? 1 : 0);
        if (d !== g.dir) {
            g.dir = d;
            g.das = 0;
            if (d) move(d);
        } else if (d) {
            g.das++;
            if (g.das >= DAS_WAIT && (g.das - DAS_WAIT) % DAS_REP === 0) {
                move(d);
            }
        }

        // Gravity Drop
        g.t++;
        const speedIndex = Math.min(g.lv, 20);
        const lim = keys.ArrowDown ? Math.min(SOFT, GRAV[speedIndex]) : GRAV[speedIndex];

        if (g.t >= lim) {
            g.t = 0;
            if (!hit(g.m, g.x, g.y + 1)) {
                g.y++;
                if (keys.ArrowDown) {
                    g.s++;
                    sound.drop();
                }
            } else {
                lock();
            }
        }
    }

    // Render loop
    function draw() {
        if (!cells || cells.length === 0 || !g) return;
        const v = g.f.map(r => [...r]);
        const vc = g.fc.map(r => [...r]);

        if (g.m) {
            g.m.forEach((r, y) => r.forEach((c, x) => {
                if (c && g.y + y >= 0 && g.y + y < H) {
                    v[g.y + y][g.x + x] = 1;
                    vc[g.y + y][g.x + x] = PIECE_NAMES[g.type];
                }
            }));
        }

        const blink = g.clr && Math.floor(g.ct / 4) % 2;

        v.forEach((r, y) => r.forEach((c, x) => {
            const e = cells[y * W + x];
            if (!e) return;
            if (c) {
                if (g.clr && g.clr.includes(y) && blink) {
                    e.className = 'evo-gb-cell flash';
                } else {
                    const pName = vc[y][x] || 'i';
                    e.className = 'evo-gb-cell on piece-' + pName + ' cell-' + pName;
                }
            } else {
                e.className = 'evo-gb-cell';
            }
        }));

        // Next Piece Preview
        const nm = SHAPES[g.n];
        if (nm && nextCells && nextCells.length > 0) {
            nextCells.forEach((e, i) => {
                if (!e) return;
                const y = i >> 2, x = i & 3;
                if (nm[y] && nm[y][x]) {
                    const pName = PIECE_NAMES[g.n] || 'i';
                    e.className = 'evo-gb-cell on piece-' + pName + ' cell-' + pName;
                } else {
                    e.className = 'evo-gb-cell';
                }
            });
        }

        const lvEl = $('gb-lv'); if (lvEl) lvEl.textContent = g.lv;
        const liEl = $('gb-li'); if (liEl) liEl.textContent = g.l;
        const scEl = $('gb-sc'); if (scEl) scEl.textContent = g.s;
    }

    // Master game loop with fixed-timestep accumulator
    function loop(t) {
        if (!loopRunning) return;
        if (!lastTime) lastTime = t;
        acc += (t - lastTime) / 1000;
        lastTime = t;
        if (acc > 0.25) acc = 0.25;

        while (acc >= 1 / FPS) {
            tick();
            acc -= 1 / FPS;
        }

        if (g) draw();
        requestAnimationFrame(loop);
    }

    // Palette Switcher Handlers
    function setPalette(pal) {
        currentPalette = pal;
        localStorage.setItem('game_tetris_palette', pal);
        document.documentElement.setAttribute('data-palette', pal);
        const stage = $('gb-stage');
        if (stage) stage.setAttribute('data-palette', pal);

        document.querySelectorAll('.evo-gb-tool-btn[data-palette-btn]').forEach(b => {
            b.classList.toggle('is-active', b.dataset.paletteBtn === pal);
        });
        if (g) draw();
    }

    document.querySelectorAll('.evo-gb-tool-btn[data-palette-btn]').forEach(b => {
        b.addEventListener('click', () => setPalette(b.dataset.paletteBtn));
    });

    // Sound Toggle Handler
    const soundBtn = $('btn-toggle-sound');
    if (soundBtn) {
        soundBtn.addEventListener('click', () => {
            soundEnabled = !soundEnabled;
            localStorage.setItem('game_tetris_sound', soundEnabled ? '1' : '0');
            soundBtn.innerHTML = soundEnabled 
                ? '<i class="fa-solid fa-volume-high" aria-hidden="true"></i> Son : Activé'
                : '<i class="fa-solid fa-volume-xmark" aria-hidden="true"></i> Son : Muet';
        });
    }

    // Fullscreen Toggle Handler (Native API + CSS Full-Window Fallback)
    const fsBtn = $('btn-toggle-fullscreen');
    const stage = $('gb-stage');

    function toggleFullscreen() {
        if (!document.fullscreenElement && !document.webkitFullscreenElement) {
            const req = stage.requestFullscreen || stage.webkitRequestFullscreen || stage.mozRequestFullScreen || stage.msRequestFullscreen;
            if (req) {
                req.call(stage).catch(() => {
                    stage.classList.toggle('is-fullscreen');
                });
            } else {
                stage.classList.toggle('is-fullscreen');
            }
        } else {
            const exit = document.exitFullscreen || document.webkitExitFullscreen || document.mozCancelFullScreen || document.msExitFullscreen;
            if (exit) exit.call(document);
            stage.classList.remove('is-fullscreen');
        }
    }

    if (fsBtn) {
        fsBtn.addEventListener('click', toggleFullscreen);
    }

    const onFullscreenChange = () => {
        const isFs = !!(document.fullscreenElement || document.webkitFullscreenElement || (stage && stage.classList.contains('is-fullscreen')));
        if (stage) stage.classList.toggle('is-fullscreen', isFs);
        if (fsBtn) {
            fsBtn.innerHTML = isFs
                ? '<i class="fa-solid fa-compress" aria-hidden="true"></i> Quitter plein écran'
                : '<i class="fa-solid fa-expand" aria-hidden="true"></i> Plein écran';
        }
    };

    document.addEventListener('fullscreenchange', onFullscreenChange);
    document.addEventListener('webkitfullscreenchange', onFullscreenChange);

    // Mobile Touch & Swipe Gestures on Screen
    let touchStartX = 0, touchStartY = 0, touchStartTime = 0;
    const cabinet = document.querySelector('.evo-gb-display-cabinet');
    if (cabinet) {
        cabinet.addEventListener('touchstart', e => {
            if (e.touches.length === 1) {
                touchStartX = e.touches[0].clientX;
                touchStartY = e.touches[0].clientY;
                touchStartTime = Date.now();
            }
        }, { passive: true });

        cabinet.addEventListener('touchmove', e => {
            if (!touchStartX || !touchStartY || state !== 'play') return;
            const dx = e.touches[0].clientX - touchStartX;
            const dy = e.touches[0].clientY - touchStartY;

            // Horizontal Swipe (Move piece)
            if (Math.abs(dx) > 22 && Math.abs(dx) > Math.abs(dy)) {
                move(dx > 0 ? 1 : -1);
                if (navigator.vibrate) navigator.vibrate(10);
                touchStartX = e.touches[0].clientX;
                touchStartY = e.touches[0].clientY;
            }
            // Vertical Swipe Down (Soft Drop)
            else if (dy > 28 && Math.abs(dy) > Math.abs(dx)) {
                if (!hit(g.m, g.x, g.y + 1)) {
                    g.y++;
                    g.s++;
                    sound.drop();
                    if (navigator.vibrate) navigator.vibrate(8);
                }
                touchStartY = e.touches[0].clientY;
            }
        }, { passive: true });

        cabinet.addEventListener('touchend', e => {
            const dt = Date.now() - touchStartTime;
            if (dt < 250 && Math.abs(e.changedTouches[0].clientX - touchStartX) < 15 && Math.abs(e.changedTouches[0].clientY - touchStartY) < 15) {
                // Quick Tap: Rotate Clockwise
                turn(true);
                if (navigator.vibrate) navigator.vibrate(12);
            }
            touchStartX = 0;
            touchStartY = 0;
        }, { passive: true });
    }

    // Player Pseudo Edit Handler
    const editPseudoBtn = $('btn-edit-pseudo');
    if (editPseudoBtn) {
        editPseudoBtn.addEventListener('click', () => {
            const p = prompt('Entre ton pseudo arcade (max 12 car.) :', playerName);
            if (p !== null) {
                const clean = p.trim().toUpperCase().replace(/[^A-Z0-9_\-\s]/g, '').substring(0, 12);
                if (clean) {
                    playerName = clean;
                    localStorage.setItem('game_tetris_pseudo', playerName);
                    $('player-name-display').textContent = playerName;
                }
            }
        });
    }

    // Leaderboard Tabs Handler
    let currentTab = 'top';
    document.querySelectorAll('.evo-lead-tab').forEach(t => {
        t.addEventListener('click', () => {
            document.querySelectorAll('.evo-lead-tab').forEach(x => x.classList.remove('is-active'));
            t.classList.add('is-active');
            currentTab = t.dataset.tab;
            renderLeaderboard();
        });
    });

    let cachedScores = { top: [], today: [], player: [] };

    function renderLeaderboard() {
        const listEl = $('lead-list');
        if (!listEl) return;
        const items = cachedScores[currentTab] || [];

        if (items.length === 0) {
            listEl.innerHTML = '<li class="evo-lead-empty"><i class="fa-solid fa-trophy" style="font-size: 24px; opacity: 0.4; margin-bottom: 8px; display: block;"></i>Aucun score enregistré dans cette catégorie.</li>';
            return;
        }

        listEl.innerHTML = items.map((item, idx) => {
            const rankClass = idx === 0 ? 'top-1' : (idx === 1 ? 'top-2' : (idx === 2 ? 'top-3' : ''));
            return `<li class="evo-lead-item">
                <span class="evo-lead-rank ${rankClass}">#${idx + 1}</span>
                <span class="evo-lead-user">${item.name}</span>
                <div>
                    <span class="evo-lead-pts">${item.score.toLocaleString()}</span>
                    <span class="evo-lead-sub">Niv. ${item.level} • ${item.lines} lig.</span>
                </div>
            </li>`;
        }).join('');
    }

    function loadLeaderboards() {
        fetch('/game/api/scores?token=' + encodeURIComponent(playerToken))
            .then(r => r.json())
            .then(data => {
                if (data.ok) {
                    cachedScores = data;
                    renderLeaderboard();
                }
            })
            .catch(() => {});
    }

    // Initialize UI
    const pNameEl = $('player-name-display') || $('arcade-player-name');
    if (pNameEl) pNameEl.textContent = playerName;
    const pBestEl = $('player-best-score') || $('arcade-player-pb');
    if (pBestEl) pBestEl.textContent = personalBest;
    const pTotalEl = $('player-total-games') || $('arcade-player-total');
    if (pTotalEl) pTotalEl.textContent = totalGames;

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', () => {
            initBoard();
            setPalette(currentPalette);
        });
    } else {
        initBoard();
        setPalette(currentPalette);
    }

    let pauseCooldown = 0;

    return {
        init: function() {
            initBoard();
            setPalette(currentPalette);
            if (state === 'pause') {
                state = 'play';
                updateStatus('Partie reprise !');
            } else if (state !== 'play') {
                state = 'title';
                updateStatus('PRÊT ? APPUYEZ SUR ENTRÉE OU ▶ JOUER');
            }
        },
        start: start,
        stop: function() {
            if (state === 'play') {
                state = 'pause';
                updateStatus('⏸ JEU EN PAUSE — Appuyez sur P ou ENTRÉE pour reprendre');
            }
        },
        handleKey: function(key, isDown) {
            if (isDown) {
                if (key === 'Enter') {
                    if (state === 'pause') {
                        state = 'play';
                        updateStatus('Partie reprise !');
                    } else if (state !== 'play') {
                        start();
                    }
                } else if (key === 'p' || key === 'P') {
                    const now = Date.now();
                    if (now - pauseCooldown < 250) return;
                    pauseCooldown = now;

                    if (state === 'play') {
                        state = 'pause';
                        updateStatus('⏸ JEU EN PAUSE — Appuyez sur P ou ENTRÉE pour reprendre');
                    } else if (state === 'pause') {
                        state = 'play';
                        updateStatus('Partie reprise !');
                    }
                } else if (state === 'play') {
                    if (key === 'ArrowLeft' || key === 'q' || key === 'Q') {
                        keys['ArrowLeft'] = true;
                    } else if (key === 'ArrowRight' || key === 'd' || key === 'D') {
                        keys['ArrowRight'] = true;
                    } else if (key === 'ArrowDown' || key === 's' || key === 'S') {
                        keys['ArrowDown'] = true;
                    } else if (key === 'z' || key === 'Z' || key === 'a' || key === 'A') {
                        keys['z'] = true;
                        turn(false);
                    } else if (key === 'x' || key === 'X' || key === 'ArrowUp' || key === ' ' || key === 'w' || key === 'W') {
                        keys['x'] = true;
                        turn(true);
                    }
                }
            } else {
                if (key === 'ArrowLeft' || key === 'q' || key === 'Q') keys['ArrowLeft'] = false;
                if (key === 'ArrowRight' || key === 'd' || key === 'D') keys['ArrowRight'] = false;
                if (key === 'ArrowDown' || key === 's' || key === 'S') keys['ArrowDown'] = false;
                if (key === 'z' || key === 'Z' || key === 'a' || key === 'A') keys['z'] = false;
                if (key === 'x' || key === 'X' || key === 'ArrowUp' || key === ' ' || key === 'w' || key === 'W') keys['x'] = false;
            }
        },
        setPalette: setPalette
    };

})();
