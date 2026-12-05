/**
 * Flappy Bird HD Edition for 299ko EVO Arcade Hub
 * Pure HiDPI Canvas 2D with 60 FPS physics, parallax scenery, WebAudio & touch-first tap controls.
 */
(function () {
    'use strict';

    const W = 448;
    const H = 560;
    const GROUND_H = 74;
    const PLAY_H = H - GROUND_H;
    const BIRD_X = 118;
    const BIRD_R = 14;
    const GRAVITY = 0.42;
    const FLAP_VY = -7.6;
    const PIPE_W = 62;
    const PIPE_GAP = 146;
    const PIPE_SPEED = 2.65;
    const PIPE_SPAWN_FRAMES = 96;

    let canvas = null;
    let ctx = null;
    let animId = null;
    let isRunning = false;
    let last = 0;
    let acc = 0;

    let state = 'title'; // title | play | pause | over
    let bird = { y: PLAY_H / 2, vy: 0, rot: 0, wing: 0 };
    let pipes = [];
    let particles = [];
    let clouds = [];
    let frame = 0;
    let groundX = 0;
    let score = 0;
    let bestLocal = parseInt(localStorage.getItem('arcade_flappy_best') || '0', 10) || 0;
    let audioCtx = null;
    let shake = 0;
    const bgImg = new Image();
    let bgReady = false;
    bgImg.onload = () => { bgReady = true; };
    bgImg.src = '/plugin/game/assets/img/bg_flappy.jpg';

    function playTone(freq, dur, type = 'sine', vol = 0.08) {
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

    function initClouds() {
        clouds = [
            { x: 50, y: 80, s: 1.0, v: 0.25 },
            { x: 190, y: 125, s: 0.75, v: 0.18 },
            { x: 340, y: 65, s: 1.15, v: 0.3 }
        ];
    }

    function resetGame() {
        bird = { y: PLAY_H * 0.46, vy: 0, rot: 0, wing: 0 };
        pipes = [];
        particles = [];
        frame = 0;
        score = 0;
    }

    function init() {
        canvas = document.getElementById('flappy-canvas');
        if (!canvas) return;
        const dpr = Math.min(window.devicePixelRatio || 2, 3);
        canvas.width = W * dpr;
        canvas.height = H * dpr;
        ctx = canvas.getContext('2d');
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        if (clouds.length === 0) initClouds();
        if (!isRunning) {
            state = 'title';
            resetGame();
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
        resetGame();
        state = 'play';
        flap();
    }

    function stop() {
        isRunning = false;
        if (animId) {
            cancelAnimationFrame(animId);
            animId = null;
        }
    }

    function flap() {
        if (state === 'title' || state === 'over') {
            resetGame();
            state = 'play';
        }
        if (state !== 'play') return;
        bird.vy = FLAP_VY;
        bird.wing = 10;
        for (let i = 0; i < 4; i++) {
            particles.push({
                x: BIRD_X - 8,
                y: bird.y + 4,
                vx: -1.5 - Math.random() * 1.5,
                vy: 0.5 + Math.random() * 1.8,
                life: 16,
                r: 2 + Math.random() * 2
            });
        }
        playTone(520, 0.08, 'triangle', 0.07);
    }

    function spawnPipe() {
        const minTop = 58;
        const maxTop = PLAY_H - PIPE_GAP - 58;
        const topH = minTop + Math.random() * (maxTop - minTop);
        pipes.push({ x: W + 10, topH, passed: false });
    }

    function gameOver() {
        if (state === 'over') return;
        state = 'over';
        shake = 10;
        playTone(170, 0.25, 'sawtooth', 0.09);
        if (score > bestLocal) {
            bestLocal = score;
            localStorage.setItem('arcade_flappy_best', String(bestLocal));
        }
        if (score > 0 && window.ArcadeHub && typeof window.ArcadeHub.recordScore === 'function') {
            setTimeout(() => {
                window.ArcadeHub.recordScore('flappy', score, 1);
            }, 350);
        }
    }

    function step() {
        frame++;
        clouds.forEach(c => {
            c.x -= c.v;
            if (c.x < -90) c.x = W + 70;
        });

        particles = particles.filter(p => {
            p.x += p.vx;
            p.y += p.vy;
            p.life--;
            return p.life > 0;
        });

        if (state === 'title') {
            groundX = (groundX - PIPE_SPEED * 0.6) % 24;
            bird.y = PLAY_H * 0.46 + Math.sin(frame * 0.09) * 8;
            bird.rot = 0;
            return;
        }

        if (state !== 'play') return;

        groundX = (groundX - PIPE_SPEED) % 24;
        bird.vy = Math.min(10.5, bird.vy + GRAVITY);
        bird.y += bird.vy;
        bird.rot = Math.max(-0.48, Math.min(1.25, bird.vy * 0.09));
        if (bird.wing > 0) bird.wing--;

        if (frame % PIPE_SPAWN_FRAMES === 0) {
            spawnPipe();
        }

        for (let i = pipes.length - 1; i >= 0; i--) {
            const p = pipes[i];
            p.x -= PIPE_SPEED;

            if (!p.passed && p.x + PIPE_W < BIRD_X) {
                p.passed = true;
                score++;
                playTone(880, 0.09, 'sine', 0.07);
            }

            // Collision tuyau haut / bas
            const hitX = BIRD_X + BIRD_R - 3 > p.x && BIRD_X - BIRD_R + 3 < p.x + PIPE_W;
            if (hitX && (bird.y - BIRD_R + 3 < p.topH || bird.y + BIRD_R - 3 > p.topH + PIPE_GAP)) {
                gameOver();
            }

            if (p.x + PIPE_W < -20) {
                pipes.splice(i, 1);
            }
        }

        if (bird.y + BIRD_R >= PLAY_H) {
            bird.y = PLAY_H - BIRD_R;
            gameOver();
        } else if (bird.y - BIRD_R < 0) {
            bird.y = BIRD_R;
            bird.vy = 0;
        }
    }

    function drawCloud(c) {
        ctx.save();
        ctx.translate(c.x, c.y);
        ctx.scale(c.s, c.s);
        ctx.fillStyle = 'rgba(255, 255, 255, 0.82)';
        ctx.beginPath();
        ctx.arc(0, 0, 18, 0, Math.PI * 2);
        ctx.arc(18, -6, 22, 0, Math.PI * 2);
        ctx.arc(38, 0, 16, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
    }

    function drawPipe(p) {
        const drawSeg = (x, y, w, h, capY) => {
            const grad = ctx.createLinearGradient(x, 0, x + w, 0);
            grad.addColorStop(0, '#15803d');
            grad.addColorStop(0.28, '#4ade80');
            grad.addColorStop(0.65, '#22c55e');
            grad.addColorStop(1, '#14532d');
            ctx.fillStyle = grad;
            ctx.fillRect(x, y, w, h);
            ctx.strokeStyle = '#052e16';
            ctx.lineWidth = 2;
            ctx.strokeRect(x, y, w, h);

            // Rebord 3D
            const capX = x - 4, capW = w + 8, capH = 22;
            ctx.fillStyle = grad;
            ctx.fillRect(capX, capY, capW, capH);
            ctx.strokeRect(capX, capY, capW, capH);
        };

        drawSeg(p.x, -2, PIPE_W, p.topH + 2, p.topH - 22);
        const botY = p.topH + PIPE_GAP;
        drawSeg(p.x, botY, PIPE_W, PLAY_H - botY + 2, botY);
    }

    function drawBird() {
        ctx.save();
        ctx.translate(BIRD_X, bird.y);
        ctx.rotate(bird.rot);

        // Corps dégradé HD
        const bodyGrad = ctx.createRadialGradient(-3, -4, 2, 0, 0, BIRD_R + 2);
        bodyGrad.addColorStop(0, '#fef08a');
        bodyGrad.addColorStop(0.55, '#facc15');
        bodyGrad.addColorStop(1, '#ca8a04');
        ctx.fillStyle = bodyGrad;
        ctx.beginPath();
        ctx.ellipse(0, 0, BIRD_R + 2, BIRD_R - 1, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = '#713f12';
        ctx.lineWidth = 2;
        ctx.stroke();

        // Aile animée
        const wingOffset = bird.wing > 0 ? -4 : Math.sin(frame * 0.25) * 2;
        ctx.fillStyle = '#fef9c3';
        ctx.beginPath();
        ctx.ellipse(-4, 2 + wingOffset, 7.5, 5, -0.25, 0, Math.PI * 2);
        ctx.fill();
        ctx.stroke();

        // Oeil
        ctx.fillStyle = '#ffffff';
        ctx.beginPath();
        ctx.arc(6, -4, 5.5, 0, Math.PI * 2);
        ctx.fill();
        ctx.stroke();
        ctx.fillStyle = '#0f172a';
        ctx.beginPath();
        ctx.arc(8, -4, 2.2, 0, Math.PI * 2);
        ctx.fill();

        // Bec orange
        ctx.fillStyle = '#f97316';
        ctx.beginPath();
        ctx.moveTo(11, -1);
        ctx.lineTo(21, 2.5);
        ctx.lineTo(11, 6);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();

        ctx.restore();
    }

    function draw() {
        if (!ctx) return;
        ctx.save();
        if (shake > 0.4) {
            shake *= 0.85;
            ctx.translate((Math.random() - 0.5) * shake, (Math.random() - 0.5) * shake);
        }

        // Ciel HD + décor pré-rendu
        const sky = ctx.createLinearGradient(0, 0, 0, PLAY_H);
        sky.addColorStop(0, '#0284c7');
        sky.addColorStop(0.65, '#38bdf8');
        sky.addColorStop(1, '#bae6fd');
        ctx.fillStyle = sky;
        ctx.fillRect(0, 0, W, PLAY_H);

        if (bgReady) {
            ctx.drawImage(bgImg, 0, 0, W, PLAY_H);
        } else {
            clouds.forEach(drawCloud);
            ctx.fillStyle = 'rgba(14, 116, 144, 0.22)';
            for (let x = 0; x < W; x += 38) {
                const bh = 28 + ((x * 17) % 44);
                ctx.fillRect(x, PLAY_H - bh, 32, bh);
            }
        }

        pipes.forEach(drawPipe);

        // Particules plumes
        particles.forEach(p => {
            ctx.fillStyle = `rgba(254, 249, 195, ${p.life / 16})`;
            ctx.beginPath();
            ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
            ctx.fill();
        });

        drawBird();

        // Sol défilant
        ctx.fillStyle = '#65a30d';
        ctx.fillRect(0, PLAY_H, W, 14);
        ctx.fillStyle = '#d97706';
        ctx.fillRect(0, PLAY_H + 14, W, GROUND_H - 14);
        ctx.fillStyle = '#84cc16';
        for (let gx = groundX - 24; gx < W + 24; gx += 24) {
            ctx.beginPath();
            ctx.moveTo(gx, PLAY_H);
            ctx.lineTo(gx + 12, PLAY_H);
            ctx.lineTo(gx + 6, PLAY_H + 14);
            ctx.lineTo(gx - 6, PLAY_H + 14);
            ctx.closePath();
            ctx.fill();
        }
        ctx.strokeStyle = '#365314';
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(0, PLAY_H);
        ctx.lineTo(W, PLAY_H);
        ctx.stroke();

        // Score HD
        ctx.save();
        ctx.textAlign = 'center';
        ctx.font = '900 42px system-ui, -apple-system, sans-serif';
        ctx.lineWidth = 6;
        ctx.strokeStyle = 'rgba(15, 23, 42, 0.75)';
        ctx.strokeText(String(score), W / 2, 64);
        ctx.fillStyle = '#ffffff';
        ctx.fillText(String(score), W / 2, 64);
        ctx.restore();

        if (state === 'title') {
            ctx.fillStyle = 'rgba(15, 23, 42, 0.52)';
            ctx.beginPath();
            ctx.roundRect(W / 2 - 145, PLAY_H * 0.62, 290, 68, 14);
            ctx.fill();
            ctx.fillStyle = '#ffffff';
            ctx.font = 'bold 17px system-ui, sans-serif';
            ctx.textAlign = 'center';
            ctx.fillText('TAPOTEZ POUR VOLER !', W / 2, PLAY_H * 0.62 + 30);
            ctx.font = '13px system-ui, sans-serif';
            ctx.fillStyle = '#fde047';
            ctx.fillText('Record local : ' + bestLocal + ' pts', W / 2, PLAY_H * 0.62 + 52);
        } else if (state === 'pause') {
            ctx.fillStyle = 'rgba(15, 23, 42, 0.65)';
            ctx.fillRect(0, 0, W, H);
            ctx.fillStyle = '#fde047';
            ctx.font = 'bold 28px system-ui, sans-serif';
            ctx.textAlign = 'center';
            ctx.fillText('PAUSE', W / 2, H / 2);
        } else if (state === 'over') {
            ctx.fillStyle = 'rgba(15, 23, 42, 0.68)';
            ctx.beginPath();
            ctx.roundRect(W / 2 - 145, H * 0.34, 290, 124, 16);
            ctx.fill();
            ctx.textAlign = 'center';
            ctx.fillStyle = '#f87171';
            ctx.font = '900 26px system-ui, sans-serif';
            ctx.fillText('GAME OVER', W / 2, H * 0.34 + 38);
            ctx.fillStyle = '#ffffff';
            ctx.font = 'bold 16px system-ui, sans-serif';
            ctx.fillText('Score : ' + score + '  •  Record : ' + bestLocal, W / 2, H * 0.34 + 70);
            ctx.fillStyle = '#fde047';
            ctx.font = '600 13px system-ui, sans-serif';
            ctx.fillText('Tapotez l\'écran pour rejouer', W / 2, H * 0.34 + 100);
        }
        ctx.restore();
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

    let lastPauseToggle = 0;

    function handleKey(key, down) {
        if (!down) return;
        if (key === ' ' || key === 'ArrowUp' || key === 'z' || key === 'Z' || key === 'Enter') {
            flap();
        } else if (key === 'p' || key === 'P') {
            const now = Date.now();
            if (now - lastPauseToggle < 250) return;
            lastPauseToggle = now;
            if (state === 'play') state = 'pause';
            else if (state === 'pause') state = 'play';
        }
    }

    window.ArcadeFlappy = {
        init,
        start,
        stop,
        handleKey
    };
})();

