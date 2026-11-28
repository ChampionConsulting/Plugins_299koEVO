/**
 * Arcade Hub Master Orchestrator for 299ko EVO
 * Manages game switching, responsive touch pad routing, and multi-game leaderboards.
 */
(function () {
    'use strict';

    const $ = id => document.getElementById(id);
    let activeGame = 'tetris';
    let playerToken = localStorage.getItem('arcade_player_token') || '';
    let playerName = localStorage.getItem('arcade_player_name') || 'JOUEUR1';

    if (!playerToken) {
        playerToken = 'p_' + Math.random().toString(36).substring(2, 12);
        localStorage.setItem('arcade_player_token', playerToken);
    }

    const GAME_META = {
        tetris: {
            title: 'TETRIS • GAME BOY COLOR',
            fps: '59.73 Hz',
            msg: 'Flèches = Déplacer · ↑ / Espace = Tourner · ↓ = Descente · Entrée / JOUER = Démarrer',
            guide: 'Empile les tétrominos pour former des lignes complètes horizontales. Les lignes s\'effacent et rapportent des points ! Plus le niveau augmente, plus la chute s\'accélère.',
            hasPalette: true
        },
        dk: {
            title: 'DONKEY KONG • ARCADE 1981',
            fps: '60.00 Hz',
            msg: '← → = Marcher · ↑ ↓ = Échelles · Espace / SAUT = Sauter · Entrée = Jouer',
            guide: 'Incarne Mario ! Grimpe de poutre en poutre, monte aux échelles et saute par-dessus les tonneaux que Donkey Kong te lance pour secourir Pauline tout en haut.',
            hasPalette: false
        },
        dkjr: {
            title: 'DONKEY KONG JR. • GAME & WATCH LCD',
            fps: 'LCD',
            msg: '🐒 Junior (bas gauche) ➔ Grimpe aux lianes, esquive les crocodiles 🐊 et attrape la clé 🔑 !',
            guide: 'Tu es Junior 🐒 en bas à gauche. Utilise ↑ / ↓ pour monter et descendre sur la liane, et ← / → pour sauter d\'une liane à l\'autre. Évite les crocodiles 🐊 et attrape la clé 🔑 en haut à droite pour délivrer Papa Kong 🦍 !',
            hasPalette: false
        },
        pacman: {
            title: 'PAC-MAN • ARCADE 1980',
            fps: '60.00 Hz',
            msg: 'Flèches ou ZQSD = Déplacer · Les tunnels sur les côtés te téléportent en face · P = Pause · Entrée = Jouer',
            guide: 'Mange toutes les pac-gommes du labyrinthe en évitant les fantômes ! Emprunte les tunnels latéraux au milieu pour ressortir de l\'autre côté de l\'écran. Mange les grosses super-gommes pour faire fuir les fantômes et les croquer !',
            hasPalette: false
        }
    };

    function init() {
        const stage = $('gb-stage');
        if (!stage) return;

        const initialGame = stage.dataset.activeGame || 'tetris';
        setupTabs();
        setupPlayerCard();
        setupTouchPad();
        setupGlobalKeys();
        setupSound();
        setupFullscreen();

        switchGame(initialGame, false);
    }

    function setupTabs() {
        document.querySelectorAll('.evo-arcade-tab').forEach(btn => {
            btn.addEventListener('click', () => {
                const game = btn.dataset.game;
                if (game && game !== activeGame) {
                    switchGame(game, true);
                }
            });
        });

        // Sub-tabs Leaderboard (Hall of Fame, Aujourd'hui, Mes Records)
        document.querySelectorAll('.evo-gb-tab-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                document.querySelectorAll('.evo-gb-tab-btn').forEach(b => b.classList.remove('is-active'));
                btn.classList.add('is-active');
                const target = btn.dataset.tab;
                document.querySelectorAll('.evo-gb-sub-panel').forEach(p => p.classList.remove('is-active'));
                const p = $(target);
                if (p) p.classList.add('is-active');
            });
        });
    }

    function switchGame(game, pushState) {
        if (!GAME_META[game]) game = 'tetris';

        // 1. Stop current game engine
        if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.stop();
        if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.stop();
        if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.stop();
        if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.stop();

        activeGame = game;

        // 2. Update Tabs Active State
        document.querySelectorAll('.evo-arcade-tab').forEach(b => {
            b.classList.toggle('is-active', b.dataset.game === game);
        });

        // 3. Update Cabinet Header & Viewport
        const meta = GAME_META[game];
        const titleBadge = $('arcade-title-badge');
        if (titleBadge) titleBadge.textContent = meta.title;

        const fpsBadge = $('arcade-fps');
        if (fpsBadge) fpsBadge.textContent = meta.fps;

        const msgEl = $('arcade-msg');
        if (msgEl) msgEl.textContent = meta.msg;

        const guideTitle = $('arcade-guide-title');
        if (guideTitle) guideTitle.textContent = meta.title;

        const guideText = $('arcade-guide-text');
        if (guideText) guideText.textContent = meta.guide;

        const palSelector = $('arcade-palette-tools');
        if (palSelector) {
            palSelector.style.display = meta.hasPalette ? 'flex' : 'none';
        }

        // Toggle Game Viewport Containers
        document.querySelectorAll('.arcade-game-container').forEach(c => {
            c.style.display = 'none';
        });
        const activeContainer = $('game-container-' + game);
        if (activeContainer) {
            activeContainer.style.display = 'flex';
        }

        // Toggle adaptive touch buttons
        document.querySelectorAll('.arcade-touch-layout').forEach(p => {
            p.style.display = 'none';
        });
        const activePad = $('pad-' + game);
        if (activePad) {
            activePad.style.display = 'flex';
        }

        // 4. Initialize and start new game
        if (game === 'tetris' && window.ArcadeTetris) {
            window.ArcadeTetris.init();
        } else if (game === 'dk' && window.ArcadeDK) {
            window.ArcadeDK.init();
        } else if (game === 'dkjr' && window.ArcadeDKJR) {
            window.ArcadeDKJR.init();
        } else if (game === 'pacman' && window.ArcadePacman) {
            window.ArcadePacman.init();
        }

        // 5. Fetch updated scores for active game
        fetchScores(game);

        if (pushState && window.history && window.history.replaceState) {
            const url = new URL(window.location);
            url.searchParams.set('game', game);
            window.history.replaceState({}, '', url);
        }
    }

    function setupPlayerCard() {
        const nameEl = $('arcade-player-name');
        if (nameEl) nameEl.textContent = playerName;

        const editBtn = $('btn-edit-player');
        if (editBtn) {
            editBtn.addEventListener('click', () => {
                const n = prompt('Votre pseudo de joueur (12 lettres max) :', playerName);
                if (n && n.trim() !== '') {
                    playerName = n.trim().substring(0, 12).toUpperCase();
                    localStorage.setItem('arcade_player_name', playerName);
                    if (nameEl) nameEl.textContent = playerName;
                }
            });
        }
    }

    function setupTouchPad() {
        const sendKey = (key, down) => {
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.handleKey(key, down);
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.handleKey(key, down);
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.handleKey(key, down);
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.handleKey(key, down);
        };

        const startGame = () => {
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.start();
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.start();
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.start();
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.start();
        };

        const togglePause = () => {
            sendKey('p', true);
            setTimeout(() => sendKey('p', false), 80);
        };

        // Explicit Start / Play triggers (HUD button + Touch start buttons)
        document.querySelectorAll('.evo-gb-play-trigger, .btn-start').forEach(btn => {
            btn.addEventListener('click', e => {
                e.preventDefault();
                startGame();
            });
        });

        // Explicit Pause triggers
        document.querySelectorAll('.btn-pause').forEach(btn => {
            btn.addEventListener('click', e => {
                e.preventDefault();
                togglePause();
            });
        });

        // Directional and action buttons
        document.querySelectorAll('.arcade-touch-btn').forEach(b => {
            const k = b.dataset.key;
            if (!k) return;

            let pointerHandled = false;

            b.addEventListener('pointerdown', e => {
                e.preventDefault();
                pointerHandled = true;
                if (navigator.vibrate) navigator.vibrate(10);
                sendKey(k, true);
            });
            b.addEventListener('pointerup', e => {
                e.preventDefault();
                sendKey(k, false);
            });
            b.addEventListener('pointerleave', e => {
                sendKey(k, false);
            });
            b.addEventListener('pointercancel', e => {
                sendKey(k, false);
            });

            // Fallback click for desktop browsers that don't trigger game loop on pointer
            b.addEventListener('click', e => {
                e.preventDefault();
                if (!pointerHandled) {
                    sendKey(k, true);
                    setTimeout(() => sendKey(k, false), 80);
                }
                pointerHandled = false;
            });
        });
    }

    let soundEnabled = localStorage.getItem('arcade_sound_enabled') !== '0';

    function updateSoundBtn() {
        const btn = $('btn-toggle-sound');
        const icon = $('sound-btn-icon');
        const txt = $('sound-btn-text');
        if (!btn) return;
        if (icon) {
            icon.className = soundEnabled ? 'fa-solid fa-volume-high' : 'fa-solid fa-volume-xmark';
        }
        if (txt) {
            txt.textContent = soundEnabled ? 'Son' : 'Muet';
        }
        btn.classList.toggle('is-muted', !soundEnabled);
    }

    function setupSound() {
        updateSoundBtn();
        const btn = $('btn-toggle-sound');
        if (btn) {
            btn.addEventListener('click', e => {
                e.preventDefault();
                soundEnabled = !soundEnabled;
                localStorage.setItem('arcade_sound_enabled', soundEnabled ? '1' : '0');
                localStorage.setItem('game_tetris_sound', soundEnabled ? '1' : '0');
                updateSoundBtn();
            });
        }
    }

    window.ArcadeAudio = {
        isEnabled: () => soundEnabled,
        toggle: () => {
            soundEnabled = !soundEnabled;
            localStorage.setItem('arcade_sound_enabled', soundEnabled ? '1' : '0');
            localStorage.setItem('game_tetris_sound', soundEnabled ? '1' : '0');
            updateSoundBtn();
            return soundEnabled;
        }
    };

    function setupGlobalKeys() {
        window.addEventListener('keydown', e => {
            const k = e.key;
            if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', ' '].includes(k)) {
                e.preventDefault();
            }

            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.handleKey(k, true);
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.handleKey(k, true);
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.handleKey(k, true);
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.handleKey(k, true);
        });

        window.addEventListener('keyup', e => {
            const k = e.key;
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.handleKey(k, false);
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.handleKey(k, false);
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.handleKey(k, false);
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.handleKey(k, false);
        });
    }

    function setupFullscreen() {
        const btn = $('btn-toggle-fullscreen');
        const stage = $('gb-stage');
        if (!btn || !stage) return;

        btn.addEventListener('click', () => {
            if (!document.fullscreenElement) {
                stage.requestFullscreen().catch(() => {});
            } else {
                document.exitFullscreen().catch(() => {});
            }
        });
    }

    function fetchScores(game) {
        fetch('/game/api/scores?game=' + encodeURIComponent(game) + '&player_token=' + encodeURIComponent(playerToken))
            .then(r => r.json())
            .then(data => {
                if (!data || !data.ok) return;
                renderLeaderboard(data.top || [], 'top-scores-list');
                renderLeaderboard(data.today || [], 'today-scores-list');
                renderLeaderboard(data.player || [], 'player-scores-list');

                // Update Player Card Stats
                if (data.player && data.player.length > 0) {
                    const best = data.player[0].score;
                    const pbEl = $('arcade-player-pb');
                    if (pbEl) pbEl.textContent = best;
                }
            })
            .catch(() => {});
    }

    function renderLeaderboard(list, containerId) {
        const el = $(containerId);
        if (!el) return;

        if (!list || list.length === 0) {
            el.innerHTML = '<li class="evo-gb-score-empty">Aucun score pour le moment. Soyez le premier !</li>';
            return;
        }

        let html = '';
        list.forEach((item, idx) => {
            const rankClass = idx === 0 ? 'is-first' : (idx === 1 ? 'is-second' : (idx === 2 ? 'is-third' : ''));
            html += `<li class="evo-gb-score-row ${rankClass}">
                <span class="evo-gb-score-rank">#${idx + 1}</span>
                <span class="evo-gb-score-player">${escapeHtml(item.name || 'ANON')}</span>
                <span class="evo-gb-score-val">${Number(item.score || 0).toLocaleString()}</span>
                <span class="evo-gb-score-date">${escapeHtml(item.date || '')}</span>
            </li>`;
        });
        el.innerHTML = html;
    }

    function recordScore(game, score, level) {
        let n = prompt(`Félicitations ! Score : ${score} pts.\nVotre pseudo pour le classement :`, playerName);
        if (n && n.trim() !== '') {
            playerName = n.trim().substring(0, 12).toUpperCase();
            localStorage.setItem('arcade_player_name', playerName);
            const nameEl = $('arcade-player-name');
            if (nameEl) nameEl.textContent = playerName;
        } else {
            n = playerName || 'ANON';
        }

        fetch('/game/api/score', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                game: game,
                name: playerName,
                score: score,
                level: level,
                token: playerToken,
                player_token: playerToken
            })
        })
        .then(r => r.json())
        .then(res => {
            if (res && res.ok) {
                fetchScores(game);
            }
        })
        .catch(() => {});
    }

    function escapeHtml(str) {
        return String(str).replace(/[&<>"']/g, m => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' })[m]);
    }

    // Public API for Hub
    window.ArcadeHub = {
        init: init,
        switchGame: switchGame,
        recordScore: recordScore,
        getActiveGame: () => activeGame
    };

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();

