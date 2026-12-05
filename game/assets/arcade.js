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
            msg: 'Mobile : Glisser ← → ↓ = Bouger · Tap / ↑ = Tourner · Double-tap = Pause',
            guide: 'Empile les tétrominos pour former des lignes complètes horizontales. Sur mobile : glisse le doigt pour déplacer ou descendre, tapote pour tourner !',
            hasPalette: true
        },
        dk: {
            title: 'DONKEY KONG • ARCADE 1981',
            fps: '60.00 Hz',
            msg: 'Mobile : Glisser ← → ↑ ↓ = Marcher / Échelles · Tap = Sauter · Double-tap = Pause',
            guide: 'Incarne Mario ! Glisse le doigt pour marcher ou monter aux échelles, et tapote l\'écran pour sauter par-dessus les tonneaux !',
            hasPalette: false
        },
        dkjr: {
            title: 'DONKEY KONG JR. • GAME & WATCH LCD',
            fps: 'LCD',
            msg: 'Mobile : Glisser ← → ↑ ↓ = Sauter / Grimper · Double-tap = Pause',
            guide: 'Tu es Junior 🐒 en bas à gauche. Glisse ↑ / ↓ pour grimper aux lianes et ← / → pour sauter d\'une liane à l\'autre jusqu\'à la clé 🔑 !',
            hasPalette: false
        },
        pacman: {
            title: 'PAC-MAN • ARCADE 1980',
            fps: '60.00 Hz',
            msg: 'Mobile : Glisser ← → ↑ ↓ = Diriger Pac-Man · Double-tap = Pause',
            guide: 'Mange toutes les pac-gommes en glissant le doigt dans la direction souhaitée ! Double-tap pour mettre en pause.',
            hasPalette: false
        },
        flappy: {
            title: 'FLAPPY BIRD • HD EDITION',
            fps: '60.00 Hz',
            msg: 'Tapotez l\'écran (ou Espace / ↑) pour battre des ailes !',
            guide: 'Tapotez n\'importe où sur l\'écran pour faire voler l\'oiseau entre les tuyaux sans toucher le sol.',
            hasPalette: false
        },
        bomberman: {
            title: 'BOMBERMAN • SOLO NIVEAUX',
            fps: '60.00 Hz',
            msg: 'Glisser ← → ↑ ↓ = Bouger · Tap = Poser bombe · Trouvez la porte cachée !',
            guide: 'Détruisez les briques, ramassez les bonus (🔥 Flamme, 💣 Bombe+, ⚡ Vitesse), éliminez tous les ennemis et prenez la porte cachée !',
            hasPalette: false
        }
    };

    function init() {
        const stage = $('gb-stage');
        if (!stage) return;

        const initialGame = stage.dataset.activeGame || 'tetris';
        setupTabs();
        setupPlayerCard();
        setupScoresModal();
        setupTouchPad();
        setupGlobalKeys();
        setupSound();
        setupPaletteCycle();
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

        // Menu tiroir de sélection de jeu (mobile & plein écran)
        const menuBtn = $('btn-arcade-game-menu');
        const drawer = $('arcade-game-drawer');
        if (menuBtn && drawer) {
            menuBtn.addEventListener('click', e => {
                e.stopPropagation();
                const willOpen = drawer.hasAttribute('hidden');
                if (willOpen) {
                    drawer.removeAttribute('hidden');
                    menuBtn.setAttribute('aria-expanded', 'true');
                } else {
                    drawer.setAttribute('hidden', '');
                    menuBtn.setAttribute('aria-expanded', 'false');
                }
            });

            drawer.querySelectorAll('.evo-arcade-drawer-item').forEach(item => {
                item.addEventListener('click', e => {
                    e.stopPropagation();
                    const game = item.dataset.game;
                    drawer.setAttribute('hidden', '');
                    menuBtn.setAttribute('aria-expanded', 'false');
                    if (game && game !== activeGame) {
                        switchGame(game, true);
                    }
                });
            });

            document.addEventListener('click', e => {
                if (!e.target.closest('.evo-arcade-menu-wrap')) {
                    drawer.setAttribute('hidden', '');
                    menuBtn.setAttribute('aria-expanded', 'false');
                }
            });
        }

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
        if (activeGame === 'flappy' && window.ArcadeFlappy) window.ArcadeFlappy.stop();
        if (activeGame === 'bomberman' && window.ArcadeBomberman) window.ArcadeBomberman.stop();

        activeGame = game;

        // 2. Update Tabs & Drawer Active State
        document.querySelectorAll('.evo-arcade-tab, .evo-arcade-drawer-item').forEach(b => {
            b.classList.toggle('is-active', b.dataset.game === game);
        });
        const menuLabels = { tetris: 'Tetris GBC', dk: 'Donkey Kong', dkjr: 'DK Jr. (LCD)', pacman: 'Pac-Man', flappy: 'Flappy Bird', bomberman: 'Bomberman' };
        const menuCurrent = $('arcade-menu-current');
        if (menuCurrent) menuCurrent.textContent = menuLabels[game] || 'Jeux';

        // 3. Update Cabinet Header & Viewport
        const meta = GAME_META[game];
        const shortTitles = { tetris: 'TETRIS', dk: 'DONKEY KONG', dkjr: 'DK JR.', pacman: 'PAC-MAN', flappy: 'FLAPPY BIRD', bomberman: 'BOMBERMAN' };
        const titleBadge = $('arcade-title-badge');
        if (titleBadge) titleBadge.textContent = shortTitles[game] || meta.title;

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
        const cyclePalBtn = $('btn-cycle-palette');
        if (cyclePalBtn) {
            cyclePalBtn.style.display = meta.hasPalette ? 'inline-flex' : 'none';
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
        } else if (game === 'flappy' && window.ArcadeFlappy) {
            window.ArcadeFlappy.init();
        } else if (game === 'bomberman' && window.ArcadeBomberman) {
            window.ArcadeBomberman.init();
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
        const modalEditBtn = $('btn-modal-edit-player');
        const promptRename = () => {
            const n = prompt('Votre pseudo de joueur (12 lettres max) :', playerName);
            if (n && n.trim() !== '') {
                playerName = n.trim().substring(0, 12).toUpperCase();
                localStorage.setItem('arcade_player_name', playerName);
                if (nameEl) nameEl.textContent = playerName;
                const mNameEl = $('modal-player-name');
                if (mNameEl) mNameEl.textContent = playerName;
            }
        };
        if (editBtn) editBtn.addEventListener('click', promptRename);
        if (modalEditBtn) modalEditBtn.addEventListener('click', promptRename);
    }

    function setupScoresModal() {
        const openBtn = $('btn-toggle-scores');
        const closeBtn = $('btn-close-scores');
        const modal = $('arcade-scores-modal');
        if (!openBtn || !modal) return;

        openBtn.addEventListener('click', e => {
            e.stopPropagation();
            const titles = { tetris: 'TETRIS', dk: 'DONKEY KONG', dkjr: 'DK JR.', pacman: 'PAC-MAN', flappy: 'FLAPPY BIRD', bomberman: 'BOMBERMAN' };
            const titleEl = $('modal-scores-game');
            if (titleEl) titleEl.textContent = titles[activeGame] || 'ARCADE';
            const mName = $('modal-player-name');
            if (mName) mName.textContent = playerName;
            fetchScores(activeGame);
            modal.removeAttribute('hidden');
        });

        if (closeBtn) {
            closeBtn.addEventListener('click', () => modal.setAttribute('hidden', ''));
        }
        modal.addEventListener('click', e => {
            if (e.target === modal) modal.setAttribute('hidden', '');
        });

        modal.querySelectorAll('[data-modal-tab]').forEach(btn => {
            btn.addEventListener('click', () => {
                modal.querySelectorAll('[data-modal-tab]').forEach(b => b.classList.remove('is-active'));
                btn.classList.add('is-active');
                const target = btn.dataset.modalTab;
                modal.querySelectorAll('.evo-gb-sub-panel').forEach(p => p.classList.remove('is-active'));
                const panel = $(target);
                if (panel) panel.classList.add('is-active');
            });
        });
    }

    function setupTouchPad() {
        const sendKey = (key, down) => {
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.handleKey(key, down);
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.handleKey(key, down);
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.handleKey(key, down);
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.handleKey(key, down);
            else if (activeGame === 'flappy' && window.ArcadeFlappy) window.ArcadeFlappy.handleKey(key, down);
            else if (activeGame === 'bomberman' && window.ArcadeBomberman) window.ArcadeBomberman.handleKey(key, down);
        };

        const startGame = () => {
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.start();
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.start();
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.start();
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.start();
            else if (activeGame === 'flappy' && window.ArcadeFlappy) window.ArcadeFlappy.start();
            else if (activeGame === 'bomberman' && window.ArcadeBomberman) window.ArcadeBomberman.start();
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

        // 1. Croix directionnelle tactile avec glissement du pouce (D-Pad)
        document.querySelectorAll('.arcade-dpad-cross').forEach(pad => {
            let currentKey = null;
            let activePointerId = null;

            const setActiveKey = nextKey => {
                if (nextKey === currentKey) return;
                if (currentKey) {
                    const prevBtn = pad.querySelector(`[data-key="${CSS.escape(currentKey)}"]`);
                    if (prevBtn) prevBtn.classList.remove('is-pressed');
                    sendKey(currentKey, false);
                }
                currentKey = nextKey;
                if (currentKey) {
                    const nextBtn = pad.querySelector(`[data-key="${CSS.escape(currentKey)}"]`);
                    if (nextBtn) nextBtn.classList.add('is-pressed');
                    if (navigator.vibrate) navigator.vibrate(10);
                    sendKey(currentKey, true);
                }
            };

            const keyAtPoint = (x, y) => {
                const el = document.elementFromPoint(x, y);
                const btn = el ? el.closest('.arcade-touch-btn') : null;
                return btn && pad.contains(btn) ? (btn.dataset.key || null) : null;
            };

            pad.addEventListener('pointerdown', e => {
                e.preventDefault();
                activePointerId = e.pointerId;
                if (pad.setPointerCapture) {
                    try { pad.setPointerCapture(e.pointerId); } catch (_) {}
                }
                setActiveKey(keyAtPoint(e.clientX, e.clientY));
            });

            pad.addEventListener('pointermove', e => {
                if (e.pointerId !== activePointerId) return;
                e.preventDefault();
                setActiveKey(keyAtPoint(e.clientX, e.clientY));
            });

            const releasePad = e => {
                if (e.pointerId !== activePointerId) return;
                activePointerId = null;
                setActiveKey(null);
            };
            pad.addEventListener('pointerup', releasePad);
            pad.addEventListener('pointercancel', releasePad);
        });

        // 2. Boutons d'action multi-touch (hors croix D-pad)
        document.querySelectorAll('.arcade-touch-bar .arcade-touch-btn:not(.dpad-up):not(.dpad-down):not(.dpad-left):not(.dpad-right), .evo-gb-play-trigger').forEach(b => {
            const k = b.dataset.key;
            if (!k || b.classList.contains('btn-start') || b.classList.contains('btn-pause') || b.classList.contains('evo-gb-play-trigger')) return;

            let pointerHandled = false;

            b.addEventListener('pointerdown', e => {
                e.preventDefault();
                pointerHandled = true;
                b.classList.add('is-pressed');
                if (navigator.vibrate) navigator.vibrate(12);
                sendKey(k, true);
            });
            const releaseBtn = e => {
                e.preventDefault();
                b.classList.remove('is-pressed');
                sendKey(k, false);
            };
            b.addEventListener('pointerup', releaseBtn);
            b.addEventListener('pointerleave', releaseBtn);
            b.addEventListener('pointercancel', releaseBtn);

            b.addEventListener('click', e => {
                e.preventDefault();
                if (!pointerHandled) {
                    sendKey(k, true);
                    setTimeout(() => sendKey(k, false), 80);
                }
                pointerHandled = false;
            });
        });

        // 3. Gestes directs au doigt sur l'écran de jeu (Swipe & Tap 100% tactile)
        const viewport = document.querySelector('.evo-arcade-screen-viewport');
        if (viewport) {
            let startX = 0, startY = 0, lastStepX = 0, lastStepY = 0, startTime = 0, lastTapTime = 0;
            let activeSwipeDir = null;
            let swipePointerId = null;
            let moved = false;

            const setSwipeDir = dir => {
                if (dir === activeSwipeDir) return;
                if (activeSwipeDir) sendKey(activeSwipeDir, false);
                activeSwipeDir = dir;
                if (activeSwipeDir) {
                    if (navigator.vibrate) navigator.vibrate(8);
                    sendKey(activeSwipeDir, true);
                }
            };

            viewport.addEventListener('pointerdown', e => {
                if (e.target.closest('button')) return;
                if (activeGame === 'flappy') {
                    e.preventDefault();
                    sendKey(' ', true);
                    if (navigator.vibrate) navigator.vibrate(10);
                    return;
                }
                // Multi-touch : si un doigt glisse déjà dans DK ou Bomberman et qu'un 2e doigt tapote -> SAUT / BOMBE immédiat !
                if (swipePointerId !== null && e.pointerId !== swipePointerId && (activeGame === 'dk' || activeGame === 'bomberman')) {
                    e.preventDefault();
                    sendKey(' ', true);
                    setTimeout(() => sendKey(' ', false), 110);
                    if (navigator.vibrate) navigator.vibrate(12);
                    return;
                }
                swipePointerId = e.pointerId;
                startX = lastStepX = e.clientX;
                startY = lastStepY = e.clientY;
                startTime = Date.now();
                moved = false;
                activeSwipeDir = null;
            });

            viewport.addEventListener('pointermove', e => {
                if (e.pointerId !== swipePointerId) return;
                const dx = e.clientX - lastStepX;
                const dy = e.clientY - lastStepY;
                if (Math.hypot(e.clientX - startX, e.clientY - startY) >= 12) moved = true;

                if (activeGame === 'tetris') {
                    if (Math.abs(dx) >= 22) {
                        const key = dx > 0 ? 'ArrowRight' : 'ArrowLeft';
                        sendKey(key, true);
                        setTimeout(() => sendKey(key, false), 35);
                        if (navigator.vibrate) navigator.vibrate(6);
                        lastStepX = e.clientX;
                    }
                    if (dy >= 24) {
                        sendKey('ArrowDown', true);
                        setTimeout(() => sendKey('ArrowDown', false), 45);
                        lastStepY = e.clientY;
                    } else if (e.clientY - lastStepY <= -36) {
                        sendKey('x', true);
                        setTimeout(() => sendKey('x', false), 45);
                        if (navigator.vibrate) navigator.vibrate(10);
                        lastStepY = e.clientY;
                    }
                } else {
                    const totalDx = e.clientX - startX;
                    const totalDy = e.clientY - startY;
                    if (Math.hypot(totalDx, totalDy) >= 18) {
                        if (Math.abs(totalDx) > Math.abs(totalDy)) {
                            setSwipeDir(totalDx > 0 ? 'ArrowRight' : 'ArrowLeft');
                        } else {
                            setSwipeDir(totalDy > 0 ? 'ArrowDown' : 'ArrowUp');
                        }
                    }
                }
            });

            const endSwipe = e => {
                if (e.pointerId !== swipePointerId) return;
                const elapsed = Date.now() - startTime;
                swipePointerId = null;

                if (activeSwipeDir) {
                    setSwipeDir(null);
                } else if (!moved && elapsed < 260) {
                    const now = Date.now();
                    if (now - lastTapTime < 280) {
                        // Double tap -> Pause / Reprendre
                        lastTapTime = 0;
                        togglePause();
                        if (navigator.vibrate) navigator.vibrate(15);
                        return;
                    }
                    lastTapTime = now;

                    // Simple tap -> Rotation (Tetris), Saut (DK), Bombe (Bomberman), ou Démarrer si en attente
                    if (activeGame === 'tetris') {
                        sendKey('x', true);
                        setTimeout(() => sendKey('x', false), 60);
                        if (navigator.vibrate) navigator.vibrate(10);
                    } else if (activeGame === 'dk' || activeGame === 'bomberman') {
                        sendKey(' ', true);
                        setTimeout(() => sendKey(' ', false), 110);
                        if (navigator.vibrate) navigator.vibrate(12);
                    } else {
                        sendKey('Enter', true);
                    }
                }
            };
            viewport.addEventListener('pointerup', endSwipe);
            viewport.addEventListener('pointercancel', endSwipe);
        }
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
            else if (activeGame === 'flappy' && window.ArcadeFlappy) window.ArcadeFlappy.handleKey(k, true);
            else if (activeGame === 'bomberman' && window.ArcadeBomberman) window.ArcadeBomberman.handleKey(k, true);
        });

        window.addEventListener('keyup', e => {
            const k = e.key;
            if (activeGame === 'tetris' && window.ArcadeTetris) window.ArcadeTetris.handleKey(k, false);
            else if (activeGame === 'dk' && window.ArcadeDK) window.ArcadeDK.handleKey(k, false);
            else if (activeGame === 'dkjr' && window.ArcadeDKJR) window.ArcadeDKJR.handleKey(k, false);
            else if (activeGame === 'pacman' && window.ArcadePacman) window.ArcadePacman.handleKey(k, false);
            else if (activeGame === 'flappy' && window.ArcadeFlappy) window.ArcadeFlappy.handleKey(k, false);
            else if (activeGame === 'bomberman' && window.ArcadeBomberman) window.ArcadeBomberman.handleKey(k, false);
        });
    }

    function setupPaletteCycle() {
        const cycleBtn = $('btn-cycle-palette');
        if (!cycleBtn) return;
        const order = ['gbc_color', 'gb_classic', 'gb_pocket'];
        cycleBtn.addEventListener('click', e => {
            e.stopPropagation();
            const stage = $('gb-stage');
            const current = (stage && stage.dataset.palette) || 'gbc_color';
            const next = order[(order.indexOf(current) + 1) % order.length];
            const targetBtn = document.querySelector(`[data-palette-btn="${next}"]`);
            if (targetBtn) {
                targetBtn.click();
            } else if (stage) {
                stage.dataset.palette = next;
                stage.setAttribute('data-palette', next);
            }
            if (navigator.vibrate) navigator.vibrate(8);
        });
    }

    function setupFullscreen() {
        const btn = $('btn-toggle-fullscreen');
        const stage = $('gb-stage');
        const icon = $('fs-btn-icon');
        const txt = $('fs-btn-text');
        if (!btn || !stage) return;

        const syncUi = active => {
            stage.classList.toggle('is-fullscreen', active);
            document.body.classList.toggle('arcade-immersive-body', active);
            document.documentElement.classList.toggle('arcade-immersive-html', active);
            if (icon) icon.className = active ? 'fa-solid fa-compress' : 'fa-solid fa-expand';
            if (txt) txt.textContent = active ? 'Quitter' : 'Plein écran';
        };

        const enterFullscreen = () => {
            syncUi(true);
            const reqFs = stage.requestFullscreen || stage.webkitRequestFullscreen;
            if (reqFs) {
                try {
                    const p = reqFs.call(stage, { navigationUI: 'hide' });
                    if (p && typeof p.then === 'function') {
                        p.then(() => {
                            if (screen.orientation && screen.orientation.lock) {
                                screen.orientation.lock('portrait').catch(() => {});
                            }
                        }).catch(() => {});
                    }
                } catch (_) {}
            }
        };

        const exitFullscreen = () => {
            syncUi(false);
            if (document.fullscreenElement || document.webkitFullscreenElement) {
                const exFs = document.exitFullscreen || document.webkitExitFullscreen;
                if (exFs) {
                    try { exFs.call(document).catch(() => {}); } catch (_) {}
                }
            }
            if (screen.orientation && screen.orientation.unlock) {
                try { screen.orientation.unlock(); } catch (_) {}
            }
        };

        btn.addEventListener('click', () => {
            if (stage.classList.contains('is-fullscreen') || document.fullscreenElement) {
                exitFullscreen();
            } else {
                enterFullscreen();
            }
        });

        document.addEventListener('fullscreenchange', () => {
            if (!document.fullscreenElement && stage.classList.contains('is-fullscreen')) {
                syncUi(false);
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
                renderLeaderboard(data.top || [], 'modal-top-scores');
                renderLeaderboard(data.today || [], 'modal-today-scores');
                renderLeaderboard(data.player || [], 'modal-player-scores');

                // Update Player Card Stats
                if (data.player && data.player.length > 0) {
                    const best = data.player[0].score;
                    const pbEl = $('arcade-player-pb');
                    if (pbEl) pbEl.textContent = best;
                    const mPbEl = $('modal-player-pb');
                    if (mPbEl) mPbEl.textContent = best;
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

