/**
 * Bomberman Solo HD Edition for 299ko EVO Arcade Hub
 * Classic multi-level solo campaign: hidden exit door, power-ups (Fire, Bomb+, Speed),
 * smart enemies, corner-assist movement, shockwave particles & 100% swipe+tap mobile controls.
 */
(function () {
    'use strict';

    const COLS = 15;
    const ROWS = 13;
    const TILE = 32;
    const W = COLS * TILE; // 480
    const HUD_H = 44;
    const H = ROWS * TILE + HUD_H; // 460

    // Tile types: 0 = floor, 1 = hard wall, 2 = soft brick
    let canvas = null;
    let ctx = null;
    let animId = null;
    let isRunning = false;
    let last = 0;
    let acc = 0;

    let state = 'title'; // title | play | pause | levelclear | over
    let frame = 0;
    let level = 1;
    let score = 0;
    let lives = 3;
    let shake = 0;

    let grid = [];
    let door = { c: 0, r: 0, revealed: false };
    let powerup = { c: 0, r: 0, type: 'fire', revealed: false, collected: false };

    let player = null;
    let bombs = [];
    let flames = [];
    let enemies = [];
    let particles = [];
    let keys = {};
    let audioCtx = null;
    let lastPauseToggle = 0;

    function playTone(freq, dur, type = 'square', vol = 0.06) {
        if (window.ArcadeAudio && !window.ArcadeAudio.isEnabled()) return;
        try {
            if (!audioCtx) {
                const AC = window.AudioContext || window.webkitAudioContext;
                if (AC) audioCtx = new AC();
            }
            if (!audioCtx) return;
            if (audioCtx.state === 'suspended') audioCtx.resume();
            const osc = audioCtx.createOscillator();
            const gain = audioCtx.createGain();
            osc.type = type;
            osc.frequency.setValueAtTime(freq, audioCtx.currentTime);
            gain.gain.setValueAtTime(vol, audioCtx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + dur);
            osc.connect(gain);
            gain.connect(audioCtx.destination);
            osc.start();
            osc.stop(audioCtx.currentTime + dur);
        } catch (_) {}
    }

    function init() {
        canvas = document.getElementById('bomberman-canvas');
        if (!canvas) return;
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        canvas.width = W * dpr;
        canvas.height = H * dpr;
        ctx = canvas.getContext('2d');
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        if (!isRunning) {
            state = 'title';
            level = 1;
            score = 0;
            lives = 3;
            setupLevel(1, true);
            isRunning = true;
            last = performance.now();
            acc = 0;
            animId = requestAnimationFrame(loop);
        } else {
            draw();
        }
    }

    function start() {
        if (!canvas) init();
        level = 1;
        score = 0;
        lives = 3;
        setupLevel(1, true);
        state = 'play';
    }

    function stop() {
        isRunning = false;
        keys = {};
        if (animId) {
            cancelAnimationFrame(animId);
            animId = null;
        }
    }

    function setupLevel(lvl, resetStats) {
        grid = [];
        bombs = [];
        flames = [];
        particles = [];
        enemies = [];

        const prevRange = player && !resetStats ? player.range : 1;
        const prevMaxBombs = player && !resetStats ? player.maxBombs : 1;
        const prevSpeed = player && !resetStats ? player.speed : 2.1;

        player = {
            x: 1.5 * TILE,
            y: 1.5 * TILE,
            dir: [0, 1],
            range: prevRange,
            maxBombs: prevMaxBombs,
            speed: prevSpeed,
            invuln: 90,
            walkFrame: 0
        };

        const brickCells = [];
        const brickDensity = Math.min(0.55, 0.34 + lvl * 0.03);

        for (let r = 0; r < ROWS; r++) {
            const row = [];
            for (let c = 0; c < COLS; c++) {
                if (r === 0 || r === ROWS - 1 || c === 0 || c === COLS - 1 || (r % 2 === 0 && c % 2 === 0)) {
                    row.push(1);
                } else if ((r <= 2 && c <= 2)) {
                    row.push(0); // Safe spawn corner
                } else if (Math.random() < brickDensity) {
                    row.push(2);
                    brickCells.push({ c, r });
                } else {
                    row.push(0);
                }
            }
            grid.push(row);
        }

        // Garantir au moins quelques briques
        if (brickCells.length < 4) {
            grid[1][4] = 2; brickCells.push({ c: 4, r: 1 });
            grid[3][3] = 2; brickCells.push({ c: 3, r: 3 });
        }

        // Cacher la porte de sortie et le power-up sous des briques
        const shuffle = arr => arr.sort(() => Math.random() - 0.5);
        shuffle(brickCells);
        const dCell = brickCells[0];
        door = { c: dCell.c, r: dCell.r, revealed: false };

        const pCell = brickCells[Math.min(1, brickCells.length - 1)];
        const pTypes = ['fire', 'bomb', 'speed'];
        powerup = {
            c: pCell.c,
            r: pCell.r,
            type: pTypes[(lvl - 1) % pTypes.length],
            revealed: false,
            collected: false
        };

        // Générer les ennemis à distance sûre du spawn (1,1)
        const freeCells = [];
        for (let r = 1; r < ROWS - 1; r++) {
            for (let c = 1; c < COLS - 1; c++) {
                if (grid[r][c] === 0 && (c + r >= 8)) {
                    freeCells.push({ c, r });
                }
            }
        }
        shuffle(freeCells);

        const enemyCount = Math.min(8, 2 + lvl);
        for (let i = 0; i < Math.min(enemyCount, freeCells.length); i++) {
            const fc = freeCells[i];
            const kind = (lvl >= 3 && i === 0) ? 'minvo' : ((lvl >= 2 && i % 2 === 1) ? 'onil' : 'balloom');
            const spd = kind === 'minvo' ? 1.55 : (kind === 'onil' ? 1.25 : 0.95);
            enemies.push({
                x: (fc.c + 0.5) * TILE,
                y: (fc.r + 0.5) * TILE,
                dir: [[1, 0], [-1, 0], [0, 1], [0, -1]][i % 4],
                kind,
                speed: spd,
                pts: kind === 'minvo' ? 400 : (kind === 'onil' ? 200 : 100)
            });
        }
    }

    function isSolid(c, r, forPlayer = false) {
        if (r < 0 || r >= ROWS || c < 0 || c >= COLS) return true;
        if (grid[r][c] !== 0) return true;
        for (const b of bombs) {
            if (b.c === c && b.r === r) {
                if (forPlayer && b.passable) continue;
                return true;
            }
        }
        return false;
    }

    function canStandAt(px, py) {
        const half = 11;
        const corners = [
            [px - half, py - half],
            [px + half, py - half],
            [px - half, py + half],
            [px + half, py + half]
        ];
        for (const [cx, cy] of corners) {
            const c = Math.floor(cx / TILE);
            const r = Math.floor(cy / TILE);
            if (isSolid(c, r, true)) return false;
        }
        return true;
    }

    function updateBombPassability() {
        const half = 11;
        const pLeft = player.x - half, pRight = player.x + half;
        const pTop = player.y - half, pBot = player.y + half;
        for (const b of bombs) {
            if (!b.passable) continue;
            const bLeft = b.c * TILE, bRight = (b.c + 1) * TILE;
            const bTop = b.r * TILE, bBot = (b.r + 1) * TILE;
            const overlaps = pRight > bLeft && pLeft < bRight && pBot > bTop && pTop < bBot;
            if (!overlaps) {
                b.passable = false;
            }
        }
    }

    function placeBomb() {
        if (state === 'title') {
            start();
            return;
        }
        if (state === 'over') {
            start();
            return;
        }
        if (state !== 'play') return;
        const activeBombs = bombs.length;
        if (activeBombs >= player.maxBombs) return;
        const c = Math.floor(player.x / TILE);
        const r = Math.floor(player.y / TILE);
        if (bombs.some(b => b.c === c && b.r === r)) return;
        bombs.push({ c, r, x: (c + 0.5) * TILE, y: (r + 0.5) * TILE, vx: 0, vy: 0, timer: 135, passable: true });
        playTone(260, 0.08, 'triangle', 0.07);
    }

    function explodeBomb(b) {
        shake = 8;
        playTone(110, 0.28, 'sawtooth', 0.1);
        const addFlame = (c, r) => {
            flames.push({ c, r, timer: 24 });
            for (let i = 0; i < 4; i++) {
                particles.push({
                    x: (c + 0.5) * TILE,
                    y: (r + 0.5) * TILE,
                    vx: (Math.random() - 0.5) * 4,
                    vy: (Math.random() - 0.5) * 4,
                    life: 20,
                    col: i % 2 === 0 ? '#fde047' : '#f97316'
                });
            }
        };

        addFlame(b.c, b.r);
        const dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
        for (const [dx, dy] of dirs) {
            for (let step = 1; step <= player.range; step++) {
                const nc = b.c + dx * step;
                const nr = b.r + dy * step;
                if (nr < 0 || nr >= ROWS || nc < 0 || nc >= COLS) break;
                if (grid[nr][nc] === 1) break;
                if (grid[nr][nc] === 2) {
                    grid[nr][nc] = 0;
                    score += 10;
                    if (door.c === nc && door.r === nr) door.revealed = true;
                    if (powerup.c === nc && powerup.r === nr) powerup.revealed = true;
                    addFlame(nc, nr);
                    break;
                }
                // Déclencher en chaîne les autres bombes touchées
                const chainIdx = bombs.findIndex(ob => ob.c === nc && ob.r === nr);
                if (chainIdx !== -1) {
                    const ob = bombs.splice(chainIdx, 1)[0];
                    explodeBomb(ob);
                }
                addFlame(nc, nr);
            }
        }
    }

    function damagePlayer() {
        if (player.invuln > 0) return;
        lives--;
        playTone(150, 0.35, 'sawtooth', 0.1);
        if (lives <= 0) {
            state = 'over';
            if (score > 0 && window.ArcadeHub && typeof window.ArcadeHub.recordScore === 'function') {
                setTimeout(() => window.ArcadeHub.recordScore('bomberman', score, level), 350);
            }
        } else {
            player.x = 1.5 * TILE;
            player.y = 1.5 * TILE;
            player.invuln = 120;
        }
    }

    function step() {
        frame++;
        if (shake > 0) shake *= 0.85;

        particles = particles.filter(p => {
            p.x += p.vx;
            p.y += p.vy;
            p.life--;
            return p.life > 0;
        });

        if (state === 'levelclear') {
            if (frame % 90 === 0) {
                level++;
                setupLevel(level, false);
                state = 'play';
            }
            return;
        }
        if (state !== 'play') return;

        if (player.invuln > 0) player.invuln--;

        // Déplacement joueur avec assistance aux coins (corner slide)
        let dx = 0, dy = 0;
        if (keys.ArrowLeft || keys.q || keys.Q) dx = -1;
        else if (keys.ArrowRight || keys.d || keys.D) dx = 1;
        else if (keys.ArrowUp || keys.z || keys.Z) dy = -1;
        else if (keys.ArrowDown || keys.s || keys.S) dy = 1;

        if (dx !== 0 || dy !== 0) {
            player.dir = [dx, dy];
            player.walkFrame += 0.25;
            const nx = player.x + dx * player.speed;
            const ny = player.y + dy * player.speed;
            if (canStandAt(nx, ny)) {
                player.x = nx;
                player.y = ny;
            } else {
                // Pousser (Kick) une bombe solide devant soi
                const aheadC = Math.floor((player.x + dx * 15) / TILE);
                const aheadR = Math.floor((player.y + dy * 15) / TILE);
                const kickBomb = bombs.find(b => !b.passable && b.c === aheadC && b.r === aheadR && b.vx === 0 && b.vy === 0);
                if (kickBomb && !isSolid(kickBomb.c + dx, kickBomb.r + dy)) {
                    kickBomb.vx = dx * 4.5;
                    kickBomb.vy = dy * 4.5;
                    playTone(340, 0.06, 'triangle', 0.07);
                } else if (dx !== 0) {
                    const centerY = (Math.floor(player.y / TILE) + 0.5) * TILE;
                    const diff = centerY - player.y;
                    if (Math.abs(diff) > 1 && Math.abs(diff) < 15) {
                        const stepY = Math.sign(diff) * Math.min(player.speed, Math.abs(diff));
                        if (canStandAt(player.x, player.y + stepY)) player.y += stepY;
                    }
                } else if (dy !== 0) {
                    const centerX = (Math.floor(player.x / TILE) + 0.5) * TILE;
                    const diff = centerX - player.x;
                    if (Math.abs(diff) > 1 && Math.abs(diff) < 15) {
                        const stepX = Math.sign(diff) * Math.min(player.speed, Math.abs(diff));
                        if (canStandAt(player.x + stepX, player.y)) player.x += stepX;
                    }
                }
            }
        }

        const pc = Math.floor(player.x / TILE);
        const pr = Math.floor(player.y / TILE);
        updateBombPassability();

        // Ramassage Power-up
        if (powerup.revealed && !powerup.collected && pc === powerup.c && pr === powerup.r) {
            powerup.collected = true;
            score += 150;
            if (powerup.type === 'fire') player.range = Math.min(5, player.range + 1);
            else if (powerup.type === 'bomb') player.maxBombs = Math.min(5, player.maxBombs + 1);
            else if (powerup.type === 'speed') player.speed = Math.min(3.4, player.speed + 0.35);
            playTone(780, 0.14, 'sine', 0.08);
        }

        // Passage de la porte si tous les ennemis sont vaincus
        if (door.revealed && enemies.length === 0 && pc === door.c && pr === door.r) {
            score += 500 * level;
            playTone(980, 0.25, 'triangle', 0.09);
            state = 'levelclear';
            frame = 0;
            return;
        }

        // Bombes (glissement + compte à rebours)
        for (let i = bombs.length - 1; i >= 0; i--) {
            const b = bombs[i];
            if (b.vx !== 0 || b.vy !== 0) {
                const nx = b.x + b.vx;
                const ny = b.y + b.vy;
                const sdx = Math.sign(b.vx), sdy = Math.sign(b.vy);
                const leadC = Math.floor((nx + sdx * (TILE * 0.45)) / TILE);
                const leadR = Math.floor((ny + sdy * (TILE * 0.45)) / TILE);
                const hitOtherBomb = bombs.some(ob => ob !== b && ob.c === leadC && ob.r === leadR);
                const hitEnemy = enemies.some(en => Math.floor(en.x / TILE) === leadC && Math.floor(en.y / TILE) === leadR);
                if ((leadC !== b.c || leadR !== b.r) && (grid[leadR]?.[leadC] !== 0 || hitOtherBomb || hitEnemy)) {
                    b.x = (b.c + 0.5) * TILE;
                    b.y = (b.r + 0.5) * TILE;
                    b.vx = 0;
                    b.vy = 0;
                } else {
                    b.x = nx;
                    b.y = ny;
                    b.c = Math.floor(b.x / TILE);
                    b.r = Math.floor(b.y / TILE);
                }
            }
            b.timer--;
            if (b.timer <= 0) {
                const exp = bombs.splice(i, 1)[0];
                explodeBomb(exp);
            }
        }

        // Flammes
        for (let i = flames.length - 1; i >= 0; i--) {
            const f = flames[i];
            f.timer--;
            if (f.c === pc && f.r === pr) {
                damagePlayer();
            }
            for (let ei = enemies.length - 1; ei >= 0; ei--) {
                const ec = Math.floor(enemies[ei].x / TILE);
                const er = Math.floor(enemies[ei].y / TILE);
                if (ec === f.c && er === f.r) {
                    score += enemies[ei].pts;
                    playTone(620, 0.12, 'square', 0.07);
                    enemies.splice(ei, 1);
                }
            }
            if (f.timer <= 0) flames.splice(i, 1);
        }

        // Ennemis
        enemies.forEach(en => {
            const nx = en.x + en.dir[0] * en.speed;
            const ny = en.y + en.dir[1] * en.speed;
            const half = 11;
            const checks = [
                [nx - half, ny - half], [nx + half, ny - half],
                [nx - half, ny + half], [nx + half, ny + half]
            ];
            let blocked = false;
            for (const [cx, cy] of checks) {
                if (isSolid(Math.floor(cx / TILE), Math.floor(cy / TILE))) {
                    blocked = true;
                    break;
                }
            }
            if (!blocked) {
                en.x = nx;
                en.y = ny;
                // À une intersection, chance de changer de direction (Onil/Minvo chassent le joueur)
                if (Math.abs((en.x % TILE) - TILE / 2) < 1.5 && Math.abs((en.y % TILE) - TILE / 2) < 1.5 && Math.random() < 0.08) {
                    const dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
                    if (en.kind !== 'balloom') {
                        dirs.sort((a, b) => {
                            const da = Math.hypot((en.x + a[0] * TILE) - player.x, (en.y + a[1] * TILE) - player.y);
                            const db = Math.hypot((en.x + b[0] * TILE) - player.x, (en.y + b[1] * TILE) - player.y);
                            return da - db;
                        });
                    } else {
                        dirs.sort(() => Math.random() - 0.5);
                    }
                    for (const d of dirs) {
                        const tc = Math.floor(en.x / TILE) + d[0];
                        const tr = Math.floor(en.y / TILE) + d[1];
                        if (!isSolid(tc, tr)) {
                            en.dir = d;
                            break;
                        }
                    }
                }
            } else {
                const dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]].sort(() => Math.random() - 0.5);
                for (const d of dirs) {
                    const tc = Math.floor(en.x / TILE) + d[0];
                    const tr = Math.floor(en.y / TILE) + d[1];
                    if (!isSolid(tc, tr)) {
                        en.dir = d;
                        break;
                    }
                }
            }

            if (Math.hypot(en.x - player.x, en.y - player.y) < 20) {
                damagePlayer();
            }
        });
    }

    function draw() {
        if (!ctx) return;
        ctx.save();
        if (shake > 0.4) {
            ctx.translate((Math.random() - 0.5) * shake, (Math.random() - 0.5) * shake);
        }

        // HUD Bar
        ctx.fillStyle = '#0f172a';
        ctx.fillRect(0, 0, W, HUD_H);
        ctx.fillStyle = '#f8fafc';
        ctx.font = 'bold 14px system-ui, sans-serif';
        ctx.textAlign = 'left';
        ctx.fillText(`NIV ${level}   SCORE ${String(score).padStart(5, '0')}`, 12, 27);
        ctx.textAlign = 'right';
        ctx.fillText(`❤️ ${Math.max(0, lives)}   💣 ${player ? player.maxBombs : 1}   🔥 ${player ? player.range : 1}`, W - 12, 27);

        ctx.translate(0, HUD_H);

        // Sol herbe/dalles HD
        for (let r = 0; r < ROWS; r++) {
            for (let c = 0; c < COLS; c++) {
                ctx.fillStyle = (r + c) % 2 === 0 ? '#15803d' : '#166534';
                ctx.fillRect(c * TILE, r * TILE, TILE, TILE);
            }
        }

        // Porte de sortie révélée
        if (door.revealed) {
            const dx = door.c * TILE + 4, dy = door.r * TILE + 4;
            ctx.fillStyle = enemies.length === 0 ? '#38bdf8' : '#78350f';
            ctx.beginPath();
            ctx.roundRect(dx, dy, TILE - 8, TILE - 8, 6);
            ctx.fill();
            ctx.strokeStyle = '#fde047';
            ctx.lineWidth = 2;
            ctx.stroke();
        }

        // Power-up révélé
        if (powerup.revealed && !powerup.collected) {
            const px = (powerup.c + 0.5) * TILE, py = (powerup.r + 0.5) * TILE;
            ctx.save();
            ctx.shadowColor = '#facc15';
            ctx.shadowBlur = 10;
            ctx.fillStyle = '#1e293b';
            ctx.beginPath();
            ctx.roundRect(px - 11, py - 11, 22, 22, 6);
            ctx.fill();
            ctx.strokeStyle = '#facc15';
            ctx.lineWidth = 2;
            ctx.stroke();
            ctx.font = '14px sans-serif';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            const ico = powerup.type === 'fire' ? '🔥' : (powerup.type === 'bomb' ? '💣' : '⚡');
            ctx.fillText(ico, px, py + 1);
            ctx.restore();
        }

        // Murs et briques HD
        for (let r = 0; r < ROWS; r++) {
            for (let c = 0; c < COLS; c++) {
                const x = c * TILE, y = r * TILE;
                if (grid[r][c] === 1) {
                    const g = ctx.createLinearGradient(x, y, x + TILE, y + TILE);
                    g.addColorStop(0, '#64748b');
                    g.addColorStop(1, '#334155');
                    ctx.fillStyle = g;
                    ctx.fillRect(x + 1, y + 1, TILE - 2, TILE - 2);
                    ctx.strokeStyle = '#94a3b8';
                    ctx.lineWidth = 1.5;
                    ctx.strokeRect(x + 2, y + 2, TILE - 4, TILE - 4);
                } else if (grid[r][c] === 2) {
                    ctx.fillStyle = '#b45309';
                    ctx.beginPath();
                    ctx.roundRect(x + 1, y + 1, TILE - 2, TILE - 2, 4);
                    ctx.fill();
                    ctx.strokeStyle = '#78350f';
                    ctx.lineWidth = 1.5;
                    ctx.beginPath();
                    ctx.moveTo(x + 2, y + TILE / 2);
                    ctx.lineTo(x + TILE - 2, y + TILE / 2);
                    ctx.moveTo(x + TILE / 2, y + 2);
                    ctx.lineTo(x + TILE / 2, y + TILE / 2);
                    ctx.stroke();
                }
            }
        }

        // Bombes pulsantes
        bombs.forEach(b => {
            const bx = b.x || (b.c + 0.5) * TILE, by = b.y || (b.r + 0.5) * TILE;
            const pulse = 10 + Math.sin(frame * 0.35) * 1.8;
            const bg = ctx.createRadialGradient(bx - 3, by - 3, 2, bx, by, pulse);
            bg.addColorStop(0, '#475569');
            bg.addColorStop(1, '#020617');
            ctx.fillStyle = bg;
            ctx.beginPath();
            ctx.arc(bx, by + 1, pulse, 0, Math.PI * 2);
            ctx.fill();
            // Mèche étincelante
            ctx.fillStyle = (frame >> 2 & 1) ? '#fde047' : '#ef4444';
            ctx.beginPath();
            ctx.arc(bx + 5, by - 10, 3, 0, Math.PI * 2);
            ctx.fill();
        });

        // Flammes lumineuses
        ctx.save();
        ctx.globalCompositeOperation = 'lighter';
        flames.forEach(f => {
            const fx = (f.c + 0.5) * TILE, fy = (f.r + 0.5) * TILE;
            const fg = ctx.createRadialGradient(fx, fy, 2, fx, fy, 17);
            fg.addColorStop(0, '#fef9c3');
            fg.addColorStop(0.5, '#f97316');
            fg.addColorStop(1, 'rgba(220, 38, 38, 0)');
            ctx.fillStyle = fg;
            ctx.beginPath();
            ctx.arc(fx, fy, 17, 0, Math.PI * 2);
            ctx.fill();
        });
        ctx.restore();

        // Ennemis HD
        enemies.forEach(en => {
            ctx.save();
            ctx.translate(en.x, en.y);
            ctx.fillStyle = en.kind === 'minvo' ? '#ef4444' : (en.kind === 'onil' ? '#38bdf8' : '#fb923c');
            ctx.beginPath();
            ctx.arc(0, 0, 11.5, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = '#0f172a';
            ctx.lineWidth = 1.5;
            ctx.stroke();
            ctx.fillStyle = '#ffffff';
            ctx.beginPath();
            ctx.arc(-4, -3, 2.6, 0, Math.PI * 2);
            ctx.arc(4, -3, 2.6, 0, Math.PI * 2);
            ctx.fill();
            ctx.fillStyle = '#0f172a';
            ctx.beginPath();
            ctx.arc(-4, -3, 1.2, 0, Math.PI * 2);
            ctx.arc(4, -3, 1.2, 0, Math.PI * 2);
            ctx.fill();
            ctx.restore();
        });

        // Bomberman HD
        if (player && (player.invuln === 0 || (frame >> 2 & 1))) {
            ctx.save();
            ctx.translate(player.x, player.y);
            ctx.fillStyle = '#2563eb';
            ctx.beginPath();
            ctx.roundRect(-8, -2, 16, 12, 4);
            ctx.fill();
            ctx.fillStyle = '#f8fafc';
            ctx.beginPath();
            ctx.arc(0, -6, 9, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = '#1e293b';
            ctx.lineWidth = 1.5;
            ctx.stroke();
            ctx.fillStyle = '#38bdf8';
            ctx.fillRect(-5, -8, 10, 4);
            ctx.fillStyle = '#ec4899';
            ctx.beginPath();
            ctx.arc(0, -15, 3, 0, Math.PI * 2);
            ctx.fill();
            ctx.restore();
        }

        // Particules
        particles.forEach(p => {
            ctx.fillStyle = p.col;
            ctx.beginPath();
            ctx.arc(p.x, p.y, 2.5, 0, Math.PI * 2);
            ctx.fill();
        });

        ctx.restore();

        // Overlays d'état
        if (state === 'title' || state === 'pause' || state === 'over' || state === 'levelclear') {
            ctx.fillStyle = 'rgba(15, 23, 42, 0.72)';
            ctx.fillRect(0, HUD_H, W, H - HUD_H);
            ctx.textAlign = 'center';
            ctx.fillStyle = state === 'over' ? '#f87171' : '#fde047';
            ctx.font = '900 24px system-ui, sans-serif';
            const msg = state === 'title'
                ? 'BOMBERMAN SOLO'
                : (state === 'pause' ? 'PAUSE' : (state === 'levelclear' ? `NIVEAU ${level} TERMINÉ !` : 'GAME OVER'));
            ctx.fillText(msg, W / 2, H / 2 - 10);
            ctx.fillStyle = '#ffffff';
            ctx.font = '600 14px system-ui, sans-serif';
            const sub = state === 'levelclear'
                ? 'Préparation du niveau suivant...'
                : 'Glisser = Bouger · Tap = Poser bombe';
            ctx.fillText(sub, W / 2, H / 2 + 22);
        }
    }

    function loop(ts) {
        if (!isRunning) return;
        acc += Math.min(0.25, (ts - last) / 1000);
        last = ts;
        while (acc >= 1 / 60) {
            step();
            acc -= 1 / 60;
        }
        draw();
        animId = requestAnimationFrame(loop);
    }

    function handleKey(key, down) {
        keys[key] = down;
        if (!down) return;
        if (key === ' ' || key === 'Enter') {
            placeBomb();
        } else if (key === 'p' || key === 'P') {
            const now = Date.now();
            if (now - lastPauseToggle < 250) return;
            lastPauseToggle = now;
            if (state === 'play') state = 'pause';
            else if (state === 'pause') state = 'play';
        }
    }

    window.ArcadeBomberman = {
        init,
        start,
        stop,
        handleKey
    };
})();

