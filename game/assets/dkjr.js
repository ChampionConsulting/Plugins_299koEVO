/**
 * Donkey Kong Jr. Authentic Game & Watch LCD Widescreen Engine
 * Recreates the iconic 1982 Nintendo Game & Watch experience:
 * Horizontal jungle layout, hanging vines, snapjaw crocodiles, swinging key, and Papa Kong's cage!
 */
window.ArcadeDKJR = (function () {
    'use strict';

    const W = 448, H = 340;
    const VINES_X = [120, 180, 240, 300]; // 4 vertical climbing vines
    const VINE_TOP = 80, VINE_BOT = 270;
    const CAGE_X = 350, CAGE_Y = 50, CAGE_W = 80, CAGE_H = 70;

    let canvas, X;
    let animId = null, lastTime = 0, isRunning = false;

    // Game state
    let state = 'title'; // 'title', 'play', 'over', 'win'
    let score = 0, lives = 3, level = 1;
    let hold = 0, frame = 0;

    // Junior state
    // mode: 'branch' (ground), 'vine', 'leap', 'cage'
    let jr = {
        x: 40, y: 275,
        mode: 'branch',
        vineIdx: -1,
        leapDir: 0,
        leapTargetX: 0,
        hasKey: false,
        animFrame: 0
    };

    // Crocodiles (Snapjaws)
    let crocs = [];

    // Key status
    let keyActive = true;
    let keySwing = 0;

    const bgImg = new Image();
    let bgReady = false;
    bgImg.onload = () => { bgReady = true; };
    bgImg.src = '/plugin/game/assets/img/bg_dkjr.jpg';

    function init() {
        canvas = document.getElementById('dkjr-canvas');
        if (!canvas) return;
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        canvas.width = W * dpr;
        canvas.height = H * dpr;
        X = canvas.getContext('2d');
        X.setTransform(dpr, 0, 0, dpr, 0, 0);
        if (!isRunning) {
            start();
        } else {
            draw();
        }
    }

    function start() {
        score = 0;
        lives = 3;
        level = 1;
        state = 'play';
        isRunning = true;
        hold = 0;
        frame = 0;
        resetRound(true);
        updateMsg('Grimpe aux lianes, évite les crocodiles et apporte la clé 🔑 à la cage de Papa Kong 🦍 !');
        lastTime = performance.now();
        if (!animId) requestAnimationFrame(loop);
    }

    function stop() {
        isRunning = false;
        if (animId) {
            cancelAnimationFrame(animId);
            animId = null;
        }
    }

    function resetRound(fullReset) {
        jr.mode = 'branch';
        jr.x = 45;
        jr.y = 275;
        jr.vineIdx = -1;
        jr.hasKey = false;
        jr.leapDir = 0;
        keyActive = true;
        if (fullReset) {
            crocs = [];
        }
    }

    function updateMsg(txt) {
        const el = document.getElementById('arcade-msg');
        if (el) el.textContent = txt;
    }

    function die() {
        lives--;
        hold = 45;
        if (lives <= 0) {
            over();
        } else {
            updateMsg('Aïe ! Croqué par un crocodile ! Vies restantes : ' + lives);
            resetRound(false);
        }
    }

    function over() {
        state = 'over';
        updateMsg('GAME OVER — Score : ' + score + ' pts. Cliquez sur JOUER ou Entrée pour relancer');
        if (score > 0 && window.ArcadeHub) {
            window.ArcadeHub.recordScore('dkjr', score, level);
        }
    }

    function stageClear() {
        state = 'win';
        score += 250 * level;
        updateMsg('🎉 BRAVO ! Papa Kong est délivré ! Prépare-toi pour le niveau suivant...');
        setTimeout(() => {
            level++;
            state = 'play';
            resetRound(true);
            updateMsg('NIVEAU ' + level + ' : Les crocodiles sont plus rapides et plus nombreux !');
        }, 1800);
    }

    // Game loop step
    function step() {
        frame++;
        if (state !== 'play') return;
        if (hold > 0) {
            hold--;
            return;
        }

        // Key swinging animation
        keySwing = Math.sin(frame * 0.08) * 6;

        // Animate leaping Junior
        if (jr.mode === 'leap') {
            jr.x += jr.leapDir * 5;
            if ((jr.leapDir > 0 && jr.x >= jr.leapTargetX) || (jr.leapDir < 0 && jr.x <= jr.leapTargetX)) {
                jr.x = jr.leapTargetX;
                jr.mode = 'vine';
            }
        }

        // Check if Junior reaches the Key (near top of vine 3)
        if (keyActive && !jr.hasKey && jr.mode === 'vine' && jr.vineIdx === 3 && jr.y <= VINE_TOP + 20) {
            keyActive = false;
            jr.hasKey = true;
            score += 50;
            updateMsg('Clé attrapée 🔑 ! Saute vers la cage à droite pour libérer Papa Kong !');
        }

        // Check if Junior reaches the Cage with the key
        if (jr.hasKey && jr.mode === 'cage') {
            stageClear();
            return;
        }

        // Spawn Crocodiles based on level
        const maxCrocs = Math.min(6, 2 + level);
        const spawnInterval = Math.max(70, 160 - level * 15);
        if (crocs.length < maxCrocs && frame % spawnInterval === 0 && Math.random() < 0.8) {
            const vine = Math.floor(Math.random() * 4);
            crocs.push({
                vineIdx: vine,
                x: VINES_X[vine],
                y: VINE_TOP,
                speed: 1.0 + level * 0.25 + Math.random() * 0.4,
                dir: 1
            });
        }

        // Move Crocodiles
        for (let i = crocs.length - 1; i >= 0; i--) {
            const c = crocs[i];
            c.y += c.speed;

            // Collision with Junior
            if (jr.mode === 'vine' && jr.vineIdx === c.vineIdx) {
                if (Math.abs(jr.y - c.y) < 18) {
                    die();
                    return;
                }
            } else if (jr.mode === 'leap') {
                if (Math.abs(jr.x - c.x) < 16 && Math.abs(jr.y - c.y) < 16) {
                    die();
                    return;
                }
            }

            // Remove croc when reaching water at the bottom
            if (c.y >= VINE_BOT + 15) {
                crocs.splice(i, 1);
            }
        }
    }

    // Input Handling
    function goLeft() {
        if (state !== 'play' || hold > 0) return;
        if (jr.mode === 'branch') {
            jr.x = Math.max(25, jr.x - 10);
        } else if (jr.mode === 'vine') {
            if (jr.vineIdx > 0) {
                jr.mode = 'leap';
                jr.leapDir = -1;
                jr.vineIdx--;
                jr.leapTargetX = VINES_X[jr.vineIdx];
            } else {
                // Drop back to left branch
                jr.mode = 'branch';
                jr.x = 75;
                jr.y = 275;
                jr.vineIdx = -1;
            }
        } else if (jr.mode === 'cage') {
            // Jump back to vine 3
            jr.mode = 'leap';
            jr.leapDir = -1;
            jr.vineIdx = 3;
            jr.leapTargetX = VINES_X[3];
            jr.y = VINE_TOP + 10;
        }
    }

    function goRight() {
        if (state !== 'play' || hold > 0) return;
        if (jr.mode === 'branch') {
            // Leap from left branch to vine 0
            if (jr.x >= 50) {
                jr.mode = 'leap';
                jr.leapDir = 1;
                jr.vineIdx = 0;
                jr.leapTargetX = VINES_X[0];
                jr.y = 250;
            } else {
                jr.x += 12;
            }
        } else if (jr.mode === 'vine') {
            if (jr.vineIdx < 3) {
                jr.mode = 'leap';
                jr.leapDir = 1;
                jr.vineIdx++;
                jr.leapTargetX = VINES_X[jr.vineIdx];
            } else if (jr.hasKey && jr.y <= VINE_TOP + 40) {
                // Jump to the Cage!
                jr.mode = 'cage';
                jr.x = CAGE_X - 10;
                jr.y = CAGE_Y + 30;
            }
        }
    }

    function goUp() {
        if (state !== 'play' || hold > 0) return;
        if (jr.mode === 'branch') {
            goRight();
        } else if (jr.mode === 'vine') {
            jr.y = Math.max(VINE_TOP - 5, jr.y - 12);
            score += 1;
        }
    }

    function goDown() {
        if (state !== 'play' || hold > 0) return;
        if (jr.mode === 'vine') {
            jr.y = Math.min(VINE_BOT, jr.y + 12);
            if (jr.y >= VINE_BOT && jr.vineIdx === 0) {
                jr.mode = 'branch';
                jr.x = 70;
                jr.y = 275;
                jr.vineIdx = -1;
            }
        }
    }

    // LCD Drawing Routines (Authentic Liquid Crystal Styling)
    function draw() {
        if (!X) return;

        // 1. Fond HD Dégradé Jungle / LCD + décor pré-rendu
        const lcdBg = X.createLinearGradient(0, 0, 0, H);
        lcdBg.addColorStop(0, '#c8d6b2');
        lcdBg.addColorStop(1, '#a4b68c');
        X.fillStyle = lcdBg;
        X.fillRect(0, 0, W, H);
        if (bgReady) {
            X.save();
            X.globalAlpha = 0.45;
            X.drawImage(bgImg, 0, 0, W, H);
            X.restore();
        }

        // 2. Décor Jungle HD
        drawScenery();

        // 3. Éléments de jeu
        drawCage();
        drawKey();
        drawVines();
        drawCrocodiles();
        drawJunior();
        drawHUD();
    }

    function drawScenery() {
        // Water / Bottom Swamp
        X.strokeStyle = 'rgba(28, 40, 20, 0.4)';
        X.lineWidth = 2;
        for (let x = 10; x < W - 10; x += 16) {
            X.beginPath();
            X.arc(x + 8, 320, 6, Math.PI, 0);
            X.stroke();
        }

        // Left Starting Tree Trunk & Branch
        X.fillStyle = '#1c2814';
        X.beginPath();
        X.fillRect(10, 160, 24, 150); // Trunk
        X.fillRect(20, 290, 75, 14);  // Lower branch
        // Branch leaves
        X.beginPath();
        X.arc(95, 295, 6, 0, Math.PI * 2);
        X.fill();

        // Top Canopy Branch
        X.fillRect(100, 68, 230, 8);
    }

    function drawVines() {
        // 4 Vertical Hanging Vines
        VINES_X.forEach(vx => {
            X.strokeStyle = '#1c2814';
            X.lineWidth = 4;
            X.beginPath();
            X.moveTo(vx, VINE_TOP);
            X.lineTo(vx, VINE_BOT);
            X.stroke();

            // Vine knots / rings (Game & Watch segmented feel)
            X.fillStyle = '#1c2814';
            for (let y = VINE_TOP + 20; y <= VINE_BOT; y += 30) {
                X.fillRect(vx - 4, y - 2, 8, 4);
            }
        });
    }

    function drawCage() {
        // Platform under the cage
        X.fillStyle = '#1c2814';
        X.fillRect(CAGE_X - 15, CAGE_Y + CAGE_H, CAGE_W + 30, 12);

        // Cage Bars
        X.strokeStyle = '#1c2814';
        X.lineWidth = 3;
        X.strokeRect(CAGE_X, CAGE_Y, CAGE_W, CAGE_H);
        for (let bx = CAGE_X + 16; bx < CAGE_X + CAGE_W; bx += 16) {
            X.beginPath();
            X.moveTo(bx, CAGE_Y);
            X.lineTo(bx, CAGE_Y + CAGE_H);
            X.stroke();
        }

        // Papa Kong 🦍 inside cage
        X.font = '34px serif';
        X.textAlign = 'center';
        X.textBaseline = 'middle';
        X.fillText('🦍', CAGE_X + CAGE_W / 2, CAGE_Y + CAGE_H / 2);

        // Lock icon on the left of cage
        if (!jr.hasKey) {
            X.font = '16px serif';
            X.fillText('🔒', CAGE_X - 6, CAGE_Y + 36);
        } else {
            X.font = '16px serif';
            X.fillText('🔓', CAGE_X - 6, CAGE_Y + 36);
        }
    }

    function drawKey() {
        if (!keyActive) return;
        const kx = VINES_X[3];
        const ky = VINE_TOP - 20 + keySwing;

        // Fil de maintien
        X.strokeStyle = '#1c2814';
        X.lineWidth = 2;
        X.beginPath();
        X.moveTo(kx, VINE_TOP - 30);
        X.lineTo(kx, ky);
        X.stroke();

        // Clé dorée HD vectorielle
        X.save();
        X.shadowColor = '#f59e0b';
        X.shadowBlur = 6;
        X.strokeStyle = '#92400e';
        X.fillStyle = '#fbbf24';
        X.lineWidth = 2;
        X.beginPath();
        X.arc(kx, ky + 6, 7, 0, Math.PI * 2);
        X.fill();
        X.stroke();
        X.fillRect(kx - 2, ky + 12, 4, 12);
        X.fillRect(kx + 2, ky + 18, 5, 3);
        X.fillRect(kx + 2, ky + 22, 4, 2);
        X.restore();
    }

    function drawCrocodiles() {
        crocs.forEach(c => {
            X.save();
            X.translate(c.x, c.y);
            // Corps crocodile HD
            X.fillStyle = '#15803d';
            X.beginPath();
            X.ellipse(0, 2, 13, 7, 0, 0, Math.PI * 2);
            X.fill();
            X.strokeStyle = '#14532d';
            X.lineWidth = 1.5;
            X.stroke();
            // Mâchoire + dents
            X.fillStyle = '#fef08a';
            X.fillRect(-10, -2, 3, 3);
            X.fillRect(-5, -2, 3, 3);
            // Oeil
            X.fillStyle = '#ffffff';
            X.beginPath();
            X.arc(5, -4, 3, 0, Math.PI * 2);
            X.fill();
            X.fillStyle = '#0f172a';
            X.beginPath();
            X.arc(5, -4, 1.4, 0, Math.PI * 2);
            X.fill();
            X.restore();
        });
    }

    function drawJunior() {
        X.save();
        X.translate(jr.x, jr.y);
        // Corps + débardeur blanc/rouge
        X.fillStyle = '#78350f';
        X.beginPath();
        X.roundRect(-9, -4, 18, 16, 6);
        X.fill();
        X.fillStyle = '#fef2f2';
        X.beginPath();
        X.roundRect(-7, -2, 14, 11, 3);
        X.fill();
        X.fillStyle = '#dc2626';
        X.fillRect(-7, 2, 14, 3);
        // Tête
        X.fillStyle = '#92400e';
        X.beginPath();
        X.arc(0, -10, 9, 0, Math.PI * 2);
        X.fill();
        X.fillStyle = '#fde68a';
        X.beginPath();
        X.ellipse(0, -9, 6, 4.5, 0, 0, Math.PI * 2);
        X.fill();
        // Yeux
        X.fillStyle = '#111827';
        X.beginPath();
        X.arc(-3, -11, 1.5, 0, Math.PI * 2);
        X.arc(3, -11, 1.5, 0, Math.PI * 2);
        X.fill();
        X.restore();

        // Clé au-dessus de la tête
        if (jr.hasKey) {
            X.fillStyle = '#fbbf24';
            X.strokeStyle = '#92400e';
            X.lineWidth = 1.5;
            X.beginPath();
            X.arc(jr.x, jr.y - 26, 4.5, 0, Math.PI * 2);
            X.fill();
            X.stroke();
        }
    }

    function drawHUD() {
        X.fillStyle = '#141e0e';
        X.font = 'bold 15px "Courier New", monospace';
        X.textAlign = 'left';
        X.textBaseline = 'top';

        // Score
        X.fillText('SCORE ' + String(score).padStart(4, '0'), 15, 12);

        // Stage
        X.textAlign = 'center';
        X.fillText('NIV ' + level, W / 2, 12);

        // Lives
        X.textAlign = 'right';
        X.fillText('VIES ' + '♥'.repeat(Math.max(0, lives)), W - 15, 12);

        if (state === 'title') {
            X.textAlign = 'center';
            X.font = 'bold 16px "Courier New", monospace';
            X.fillText('APPUYEZ SUR ENTRÉE OU ▶ JOUER', W / 2, H / 2);
        } else if (state === 'over') {
            X.textAlign = 'center';
            X.fillStyle = '#8b1e0f';
            X.font = 'bold 20px "Courier New", monospace';
            X.fillText('GAME OVER', W / 2, H / 2);
        } else if (state === 'win') {
            X.textAlign = 'center';
            X.fillStyle = '#141e0e';
            X.font = 'bold 18px "Courier New", monospace';
            X.fillText('BRAVO ! PAPA KONG EST LIBRE !', W / 2, H / 2);
        } else if (state === 'pause') {
            X.textAlign = 'center';
            X.fillStyle = '#141e0e';
            X.font = 'bold 22px "Courier New", monospace';
            X.fillText('PAUSE', W / 2, H / 2 - 10);
            X.font = 'bold 13px "Courier New", monospace';
            X.fillText('Appuyez sur P ou ENTRÉE pour reprendre', W / 2, H / 2 + 16);
        }
    }

    let pauseCooldown = 0;
    function handleKey(key, down) {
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

        if (key === 'Enter') {
            if (state === 'pause') {
                state = 'play';
                updateMsg('Reprise du jeu !');
            } else {
                start();
            }
            return;
        }

        if (state === 'pause') return;

        if (state !== 'play') {
            start();
        }

        if (key === 'ArrowLeft' || key === 'q' || key === 'Q' || key === 'a' || key === 'A') {
            goLeft();
        } else if (key === 'ArrowRight' || key === 'd' || key === 'D') {
            goRight();
        } else if (key === 'ArrowUp' || key === 'z' || key === 'Z' || key === 'w' || key === 'W' || key === ' ') {
            goUp();
        } else if (key === 'ArrowDown' || key === 's' || key === 'S') {
            goDown();
        }
    }

    function loop(t) {
        if (!isRunning) return;
        step();
        draw();
        animId = requestAnimationFrame(loop);
    }

    return {
        init: init,
        start: start,
        stop: stop,
        handleKey: handleKey
    };
})();
