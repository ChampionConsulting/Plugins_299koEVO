<div class="evo-game-wrapper" id="gb-stage" data-active-game="{{ activeGame }}" data-palette="{{ defaultPalette }}">

    <!-- Arcade Navigation Bar : Switch between the 4 games -->
    <nav class="evo-arcade-bar" aria-label="Sélection du jeu rétro">
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'tetris' %}is-active{% ENDIF %}" data-game="tetris">
            <i class="fa-solid fa-shapes"></i> <span>Tetris GBC</span>
        </button>
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'dk' %}is-active{% ENDIF %}" data-game="dk">
            <i class="fa-solid fa-gamepad"></i> <span>Donkey Kong</span>
        </button>
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'dkjr' %}is-active{% ENDIF %}" data-game="dkjr">
            <i class="fa-solid fa-mobile-screen"></i> <span>DK Jr. (LCD)</span>
        </button>
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'pacman' %}is-active{% ENDIF %}" data-game="pacman">
            <i class="fa-solid fa-ghost"></i> <span>Pac-Man</span>
        </button>
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'flappy' %}is-active{% ENDIF %}" data-game="flappy">
            <i class="fa-solid fa-feather"></i> <span>Flappy Bird</span>
        </button>
        <button type="button" class="evo-arcade-tab {% IF activeGame == 'bomberman' %}is-active{% ENDIF %}" data-game="bomberman">
            <i class="fa-solid fa-bomb"></i> <span>Bomberman</span>
        </button>
    </nav>

    <!-- Main Screen & Controls Area ("Seulement l'écran visible") -->
    <div class="evo-gb-main-screen-area">
        <!-- Top Action Toolbar (Desktop) -->
        <div class="evo-gb-screen-toolbar">
            <div class="evo-gb-toolbar-left">
                <div class="evo-gb-mode-selector" id="arcade-palette-tools">
                    <button type="button" class="evo-gb-tool-btn is-active" data-palette-btn="gbc_color" title="Game Boy Color (Palette vibrante)">
                        <i class="fa-solid fa-palette"></i> <span>Color</span>
                    </button>
                    <button type="button" class="evo-gb-tool-btn" data-palette-btn="gb_classic" title="Game Boy Classic (DMG 1989)">
                        <i class="fa-solid fa-gamepad"></i> <span>DMG</span>
                    </button>
                    <button type="button" class="evo-gb-tool-btn" data-palette-btn="gb_pocket" title="Game Boy Pocket (Monochrome)">
                        <i class="fa-solid fa-circle-half-stroke"></i> <span>Pocket</span>
                    </button>
                </div>
            </div>
            <div class="evo-gb-audio-actions">
                <span class="evo-gb-fps-counter" id="arcade-fps">60 Hz</span>
            </div>
        </div>

        <!-- The Universal Display Cabinet -->
        <div class="evo-gb-display-cabinet">
            <!-- Screen Header Bar (All-in-One In-Screen Controls) -->
            <div class="evo-gb-display-header">
                <div class="evo-gb-led-indicator">
                    <span class="evo-gb-battery-led"></span>
                    <span class="evo-gb-led-text">POWER</span>
                </div>
                <div class="evo-arcade-menu-wrap">
                    <button type="button" class="evo-gb-title-badge evo-arcade-menu-btn" id="btn-arcade-game-menu" aria-expanded="false" aria-controls="arcade-game-drawer" title="Changer de jeu">
                        <span id="arcade-title-badge">TETRIS • GBC</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </button>
                    <div class="evo-arcade-drawer" id="arcade-game-drawer" role="menu" hidden>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'tetris' %}is-active{% ENDIF %}" data-game="tetris" role="menuitem">
                            <i class="fa-solid fa-shapes"></i> <span>Tetris GBC</span>
                        </button>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'dk' %}is-active{% ENDIF %}" data-game="dk" role="menuitem">
                            <i class="fa-solid fa-gamepad"></i> <span>Donkey Kong</span>
                        </button>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'dkjr' %}is-active{% ENDIF %}" data-game="dkjr" role="menuitem">
                            <i class="fa-solid fa-mobile-screen"></i> <span>DK Jr. (LCD)</span>
                        </button>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'pacman' %}is-active{% ENDIF %}" data-game="pacman" role="menuitem">
                            <i class="fa-solid fa-ghost"></i> <span>Pac-Man</span>
                        </button>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'flappy' %}is-active{% ENDIF %}" data-game="flappy" role="menuitem">
                            <i class="fa-solid fa-feather"></i> <span>Flappy Bird HD</span>
                        </button>
                        <button type="button" class="evo-arcade-drawer-item {% IF activeGame == 'bomberman' %}is-active{% ENDIF %}" data-game="bomberman" role="menuitem">
                            <i class="fa-solid fa-bomb"></i> <span>Bomberman Solo</span>
                        </button>
                        <a href="/" class="evo-arcade-drawer-item evo-arcade-drawer-exit" role="menuitem">
                            <i class="fa-solid fa-arrow-left"></i> <span>Retour au site</span>
                        </a>
                    </div>
                </div>
                <div class="evo-gb-screen-mini-actions">
                    <button type="button" class="evo-gb-mini-btn" id="btn-toggle-scores" title="Voir les scores">
                        <i class="fa-solid fa-trophy"></i>
                    </button>
                    <button type="button" class="evo-gb-mini-btn" id="btn-cycle-palette" title="Changer la palette">
                        <i class="fa-solid fa-palette"></i>
                    </button>
                    <button type="button" class="evo-gb-mini-btn" id="btn-toggle-sound" title="Son : Activer / Couper">
                        <i class="fa-solid fa-volume-high" id="sound-btn-icon"></i>
                    </button>
                    <button type="button" class="evo-gb-mini-btn evo-gb-fs-btn" id="btn-toggle-fullscreen" title="Mode Plein Écran">
                        <i class="fa-solid fa-expand" id="fs-btn-icon"></i>
                    </button>
                </div>
            </div>

            <!-- In-Screen Scores Modal (Mobile & Fullscreen) -->
            <div class="evo-arcade-scores-modal" id="arcade-scores-modal" hidden>
                <div class="evo-arcade-scores-sheet">
                    <div class="evo-arcade-scores-head">
                        <span><i class="fa-solid fa-trophy"></i> Classement — <strong id="modal-scores-game">TETRIS</strong></span>
                        <button type="button" class="evo-gb-mini-btn" id="btn-close-scores" aria-label="Fermer">
                            <i class="fa-solid fa-xmark"></i>
                        </button>
                    </div>
                    <div class="evo-arcade-scores-player">
                        <span>Joueur : <strong id="modal-player-name">JOUEUR1</strong> (<span id="modal-player-pb">0</span> pts)</span>
                        <button type="button" class="evo-player-edit-btn" id="btn-modal-edit-player">
                            <i class="fa-solid fa-pen-to-square"></i> Pseudo
                        </button>
                    </div>
                    <div class="evo-lead-tabs">
                        <button type="button" class="evo-gb-tab-btn is-active" data-modal-tab="modal-top-scores">🏆 Top 10</button>
                        <button type="button" class="evo-gb-tab-btn" data-modal-tab="modal-today-scores">📅 Aujourd'hui</button>
                        <button type="button" class="evo-gb-tab-btn" data-modal-tab="modal-player-scores">👤 Mes Scores</button>
                    </div>
                    <ul class="evo-lead-list evo-gb-sub-panel is-active" id="modal-top-scores"></ul>
                    <ul class="evo-lead-list evo-gb-sub-panel" id="modal-today-scores"></ul>
                    <ul class="evo-lead-list evo-gb-sub-panel" id="modal-player-scores"></ul>
                </div>
            </div>

            <!-- Viewports per Game -->
            <div class="evo-arcade-screen-viewport">

                <!-- 1. TETRIS VIEWPORT -->
                <div class="arcade-game-container" id="game-container-tetris" style="display: flex;">
                    <div class="evo-gb-board-frame">
                        <div class="evo-gb-board" id="gb-board"></div>
                    </div>
                    <div class="evo-gb-hud">
                        <div class="evo-gb-hud-box">
                            <span class="evo-gb-hud-label">SUIVANT</span>
                            <div class="evo-gb-next-grid" id="gb-next"></div>
                        </div>
                        <div class="evo-gb-hud-box">
                            <span class="evo-gb-hud-label">SCORE</span>
                            <span class="evo-gb-hud-val" id="gb-sc">0</span>
                        </div>
                        <div class="evo-gb-hud-box">
                            <span class="evo-gb-hud-label">LIGNES</span>
                            <span class="evo-gb-hud-val" id="gb-li">0</span>
                        </div>
                        <div class="evo-gb-hud-box">
                            <span class="evo-gb-hud-label">NIVEAU</span>
                            <span class="evo-gb-hud-val" id="gb-lv">0</span>
                        </div>
                        <button type="button" class="evo-gb-play-trigger arcade-touch-btn" data-key="Enter">
                            <i class="fa-solid fa-play"></i> JOUER
                        </button>
                    </div>
                </div>

                <!-- 2. DONKEY KONG VIEWPORT -->
                <div class="arcade-game-container" id="game-container-dk" style="display: none;">
                    <canvas id="dk-canvas" width="448" height="520" class="arcade-canvas"></canvas>
                </div>

                <!-- 3. DONKEY KONG JR. (GAME & WATCH LCD) VIEWPORT -->
                <div class="arcade-game-container" id="game-container-dkjr" style="display: none;">
                    <div id="dkjr-lcd">
                        <canvas id="dkjr-canvas" width="448" height="340" class="arcade-canvas"></canvas>
                    </div>
                </div>

                <!-- 4. PAC-MAN VIEWPORT -->
                <div class="arcade-game-container" id="game-container-pacman" style="display: none;">
                    <canvas id="pacman-canvas" width="448" height="560" class="arcade-canvas"></canvas>
                </div>

                <!-- 5. FLAPPY BIRD HD VIEWPORT -->
                <div class="arcade-game-container" id="game-container-flappy" style="display: none;">
                    <canvas id="flappy-canvas" width="448" height="560" class="arcade-canvas"></canvas>
                </div>

                <!-- 6. BOMBERMAN SOLO VIEWPORT -->
                <div class="arcade-game-container" id="game-container-bomberman" style="display: none;">
                    <canvas id="bomberman-canvas" width="480" height="460" class="arcade-canvas"></canvas>
                </div>

            </div>

            <!-- Bottom Instruction & Message Strip -->
            <div class="evo-gb-status-strip">
                <span id="arcade-msg">Chargement de la borne...</span>
            </div>
        </div>

        <!-- Adaptive Responsive Touch Pad (Handheld Cross D-Pad + Tactile Buttons) -->
        <div class="arcade-touch-bar">
            <!-- Tetris Controls -->
            <div class="arcade-touch-layout" id="pad-tetris" style="display: flex;">
                <div class="arcade-touch-dpad arcade-dpad-cross">
                    <button type="button" class="arcade-touch-btn dpad-up" data-key="ArrowUp" aria-label="Tourner">↻</button>
                    <button type="button" class="arcade-touch-btn dpad-left" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <span class="dpad-center" aria-hidden="true"></span>
                    <button type="button" class="arcade-touch-btn dpad-right" data-key="ArrowRight" aria-label="Droite">→</button>
                    <button type="button" class="arcade-touch-btn dpad-down" data-key="ArrowDown" aria-label="Bas">↓</button>
                </div>
                <div class="arcade-touch-center-pills">
                    <button type="button" class="arcade-touch-btn btn-pill btn-pause" data-key="p" aria-label="Pause">⏸</button>
                    <button type="button" class="arcade-touch-btn btn-pill btn-start" data-key="Enter" aria-label="Start">▶</button>
                </div>
                <div class="arcade-touch-actions arcade-ab-group">
                    <button type="button" class="arcade-touch-btn btn-round btn-b" data-key="z" aria-label="Rotation B">B</button>
                    <button type="button" class="arcade-touch-btn btn-round btn-a" data-key="x" aria-label="Rotation A">A</button>
                </div>
            </div>

            <!-- Donkey Kong Controls -->
            <div class="arcade-touch-layout" id="pad-dk" style="display: none;">
                <div class="arcade-touch-dpad arcade-dpad-cross">
                    <button type="button" class="arcade-touch-btn dpad-up" data-key="ArrowUp" aria-label="Monter">↑</button>
                    <button type="button" class="arcade-touch-btn dpad-left" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <span class="dpad-center" aria-hidden="true"></span>
                    <button type="button" class="arcade-touch-btn dpad-right" data-key="ArrowRight" aria-label="Droite">→</button>
                    <button type="button" class="arcade-touch-btn dpad-down" data-key="ArrowDown" aria-label="Descendre">↓</button>
                </div>
                <div class="arcade-touch-center-pills">
                    <button type="button" class="arcade-touch-btn btn-pill btn-pause" data-key="p" aria-label="Pause">⏸</button>
                    <button type="button" class="arcade-touch-btn btn-pill btn-start" data-key="Enter" aria-label="Start">▶</button>
                </div>
                <div class="arcade-touch-actions arcade-ab-group">
                    <button type="button" class="arcade-touch-btn btn-round btn-jump" data-key=" " aria-label="Sauter">SAUT</button>
                </div>
            </div>

            <!-- Donkey Kong Jr Controls -->
            <div class="arcade-touch-layout" id="pad-dkjr" style="display: none;">
                <div class="arcade-touch-dpad arcade-dpad-cross">
                    <button type="button" class="arcade-touch-btn dpad-up" data-key="ArrowUp" aria-label="Haut">↑</button>
                    <button type="button" class="arcade-touch-btn dpad-left" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <span class="dpad-center" aria-hidden="true"></span>
                    <button type="button" class="arcade-touch-btn dpad-right" data-key="ArrowRight" aria-label="Droite">→</button>
                    <button type="button" class="arcade-touch-btn dpad-down" data-key="ArrowDown" aria-label="Bas">↓</button>
                </div>
                <div class="arcade-touch-center-pills">
                    <button type="button" class="arcade-touch-btn btn-pill btn-pause" data-key="p" aria-label="Pause">⏸</button>
                    <button type="button" class="arcade-touch-btn btn-pill btn-start" data-key="Enter" aria-label="Start">▶ JOUER</button>
                </div>
            </div>

            <!-- Pac-Man Controls -->
            <div class="arcade-touch-layout" id="pad-pacman" style="display: none;">
                <div class="arcade-touch-dpad arcade-dpad-cross">
                    <button type="button" class="arcade-touch-btn dpad-up" data-key="ArrowUp" aria-label="Haut">↑</button>
                    <button type="button" class="arcade-touch-btn dpad-left" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <span class="dpad-center" aria-hidden="true"></span>
                    <button type="button" class="arcade-touch-btn dpad-right" data-key="ArrowRight" aria-label="Droite">→</button>
                    <button type="button" class="arcade-touch-btn dpad-down" data-key="ArrowDown" aria-label="Bas">↓</button>
                </div>
                <div class="arcade-touch-center-pills">
                    <button type="button" class="arcade-touch-btn btn-pill btn-pause" data-key="p" aria-label="Pause">⏸</button>
                    <button type="button" class="arcade-touch-btn btn-pill btn-start" data-key="Enter" aria-label="Start">▶ START</button>
                </div>
            </div>

            <!-- Flappy Bird Controls -->
            <div class="arcade-touch-layout" id="pad-flappy" style="display: none;">
                <div class="arcade-touch-center-pills">
                    <button type="button" class="arcade-touch-btn btn-pill btn-pause" data-key="p" aria-label="Pause">⏸</button>
                    <button type="button" class="arcade-touch-btn btn-pill btn-start" data-key="Enter" aria-label="Start">▶ START</button>
                </div>
                <div class="arcade-touch-actions arcade-ab-group">
                    <button type="button" class="arcade-touch-btn btn-round btn-jump" data-key=" " aria-label="Battre des ailes">VOLER</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Right Column: Player Profile, Leaderboard & Controls -->
    <div class="evo-game-sidebar">
        <!-- Player Nickname Card -->
        <div class="evo-player-card">
            <div class="evo-player-header">
                <div class="evo-player-name">
                    <i class="fa-solid fa-user-astronaut"></i>
                    <span id="arcade-player-name">JOUEUR1</span>
                </div>
                <button type="button" class="evo-player-edit-btn" id="btn-edit-player">
                    <i class="fa-solid fa-pen-to-square"></i> Modifier
                </button>
            </div>
            <div class="evo-player-stats">
                <div class="evo-player-stat-box">
                    <div class="evo-player-stat-val" id="arcade-player-pb">0</div>
                    <div class="evo-player-stat-lbl">Record Perso</div>
                </div>
                <div class="evo-player-stat-box">
                    <div class="evo-player-stat-val" id="arcade-player-total">0</div>
                    <div class="evo-player-stat-lbl">Parties Jouées</div>
                </div>
            </div>
        </div>

        <!-- Leaderboard Card with 3 Tabs -->
        <div class="evo-lead-card">
            <div class="evo-lead-tabs">
                <button type="button" class="evo-gb-tab-btn is-active" data-tab="top-scores-list">🏆 Top 10</button>
                <button type="button" class="evo-gb-tab-btn" data-tab="today-scores-list">📅 Aujourd'hui</button>
                <button type="button" class="evo-gb-tab-btn" data-tab="player-scores-list">👤 Mes Scores</button>
            </div>
            <ul class="evo-lead-list evo-gb-sub-panel is-active" id="top-scores-list">
                <li class="evo-lead-empty">Chargement des records...</li>
            </ul>
            <ul class="evo-lead-list evo-gb-sub-panel" id="today-scores-list">
                <li class="evo-lead-empty">Chargement...</li>
            </ul>
            <ul class="evo-lead-list evo-gb-sub-panel" id="player-scores-list">
                <li class="evo-lead-empty">Chargement...</li>
            </ul>
        </div>

        <!-- Instructions Card -->
        <div class="evo-guide-card">
            <p style="margin: 0 0 10px 0; font-weight: 700; color: var(--mu-color, #1e293b);">
                <i class="fa-solid fa-gamepad"></i> <span id="arcade-guide-title">Guide du Jeu</span>
            </p>
            <p id="arcade-guide-text" style="margin: 0 0 10px 0; font-size: 0.86rem; line-height: 1.45; color: var(--mu-color, #334155);"></p>
            <ul style="margin: 0; padding-left: 18px; display: flex; flex-direction: column; gap: 6px; font-size: 0.85rem; color: var(--mu-muted-color, #475569);">
                <li><span class="evo-guide-kbd">Flèches</span> ou <span class="evo-guide-kbd">ZQSD</span> : Déplacements</li>
                <li><span class="evo-guide-kbd">Espace</span> : Saut (Donkey Kong) / Rotation (Tetris)</li>
                <li><span class="evo-guide-kbd">P</span> : Mettre en pause</li>
                <li><span class="evo-guide-kbd">Entrée</span> : Démarrer / Rejouer</li>
            </ul>
        </div>
    </div>
</div>

<!-- Load Arcade Engines -->
<script src="/plugin/game/assets/sprites.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/tetris.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/dk.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/dkjr.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/pacman.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/flappy.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/bomberman.js?v=1.3.0" defer></script>
<script src="/plugin/game/assets/arcade.js?v=1.3.0" defer></script>
