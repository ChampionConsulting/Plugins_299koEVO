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
    </nav>

    <!-- Main Screen & Controls Area ("Seulement l'écran visible") -->
    <div class="evo-gb-main-screen-area">
        <!-- Top Action Toolbar -->
        <div class="evo-gb-screen-toolbar">
            <div class="evo-gb-mode-selector" id="arcade-palette-tools">
                <button type="button" class="evo-gb-tool-btn is-active" data-palette-btn="gbc_color" title="Game Boy Color (Palette vibrante)">
                    <i class="fa-solid fa-palette"></i> Color
                </button>
                <button type="button" class="evo-gb-tool-btn" data-palette-btn="gb_classic" title="Game Boy Classic (DMG 1989)">
                    <i class="fa-solid fa-gamepad"></i> DMG
                </button>
                <button type="button" class="evo-gb-tool-btn" data-palette-btn="gb_pocket" title="Game Boy Pocket (Monochrome)">
                    <i class="fa-solid fa-circle-half-stroke"></i> Pocket
                </button>
            </div>
            <div class="evo-gb-audio-actions">
                <button type="button" class="evo-gb-tool-btn" id="btn-toggle-sound" title="Son : Activer / Couper">
                    <i class="fa-solid fa-volume-high" id="sound-btn-icon"></i> <span id="sound-btn-text">Son</span>
                </button>
                <button type="button" class="evo-gb-tool-btn" id="btn-toggle-fullscreen" title="Plein Écran">
                    <i class="fa-solid fa-expand"></i> Plein écran
                </button>
            </div>
        </div>

        <!-- The Universal Display Cabinet -->
        <div class="evo-gb-display-cabinet">
            <!-- Screen Header Bar -->
            <div class="evo-gb-display-header">
                <div class="evo-gb-led-indicator">
                    <span class="evo-gb-battery-led"></span>
                    <span class="evo-gb-led-text">POWER</span>
                </div>
                <div class="evo-gb-title-badge" id="arcade-title-badge">RETRO ARCADE</div>
                <div class="evo-gb-fps-counter" id="arcade-fps">60 Hz</div>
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

            </div>

            <!-- Bottom Instruction & Message Strip -->
            <div class="evo-gb-status-strip">
                <span id="arcade-msg">Chargement de la borne...</span>
            </div>
        </div>

        <!-- Adaptive Responsive Touch Pad (Zero Horizontal Overflow) -->
        <div class="arcade-touch-bar">
            <!-- Tetris Controls -->
            <div class="arcade-touch-layout" id="pad-tetris" style="display: flex;">
                <div class="arcade-touch-dpad">
                    <button type="button" class="arcade-touch-btn" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowDown" aria-label="Bas">↓</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowRight" aria-label="Droite">→</button>
                </div>
                <div class="arcade-touch-actions">
                    <button type="button" class="arcade-touch-btn btn-action" data-key="z" aria-label="Rotation B">↺ B</button>
                    <button type="button" class="arcade-touch-btn btn-action" data-key="x" aria-label="Rotation A">↻ A</button>
                    <button type="button" class="arcade-touch-btn btn-action btn-pause" data-key="p" aria-label="Pause">⏸ PAUSE</button>
                    <button type="button" class="arcade-touch-btn btn-start" data-key="Enter" aria-label="Start">▶ START</button>
                </div>
            </div>

            <!-- Donkey Kong Controls -->
            <div class="arcade-touch-layout" id="pad-dk" style="display: none;">
                <div class="arcade-touch-dpad">
                    <button type="button" class="arcade-touch-btn" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowUp" aria-label="Monter">↑</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowDown" aria-label="Descendre">↓</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowRight" aria-label="Droite">→</button>
                </div>
                <div class="arcade-touch-actions">
                    <button type="button" class="arcade-touch-btn btn-action btn-jump" data-key=" " aria-label="Sauter">SAUT ⬆</button>
                    <button type="button" class="arcade-touch-btn btn-action btn-pause" data-key="p" aria-label="Pause">⏸ PAUSE</button>
                    <button type="button" class="arcade-touch-btn btn-start" data-key="Enter" aria-label="Start">▶ START</button>
                </div>
            </div>

            <!-- Donkey Kong Jr Controls -->
            <div class="arcade-touch-layout" id="pad-dkjr" style="display: none;">
                <div class="arcade-touch-dpad">
                    <button type="button" class="arcade-touch-btn" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowUp" aria-label="Haut">↑</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowDown" aria-label="Bas">↓</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowRight" aria-label="Droite">→</button>
                </div>
                <div class="arcade-touch-actions">
                    <button type="button" class="arcade-touch-btn btn-action btn-pause" data-key="p" aria-label="Pause">⏸ PAUSE</button>
                    <button type="button" class="arcade-touch-btn btn-start" data-key="Enter" aria-label="Start">▶ JOUER</button>
                </div>
            </div>

            <!-- Pac-Man Controls -->
            <div class="arcade-touch-layout" id="pad-pacman" style="display: none;">
                <div class="arcade-touch-dpad">
                    <button type="button" class="arcade-touch-btn" data-key="ArrowLeft" aria-label="Gauche">←</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowUp" aria-label="Haut">↑</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowDown" aria-label="Bas">↓</button>
                    <button type="button" class="arcade-touch-btn" data-key="ArrowRight" aria-label="Droite">→</button>
                </div>
                <div class="arcade-touch-actions">
                    <button type="button" class="arcade-touch-btn btn-action" data-key="p" aria-label="Pause">⏸ PAUSE</button>
                    <button type="button" class="arcade-touch-btn btn-start" data-key="Enter" aria-label="Start">▶ START</button>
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
<script src="/plugin/game/assets/tetris.js?v=1.2.2" defer></script>
<script src="/plugin/game/assets/dk.js?v=1.2.2" defer></script>
<script src="/plugin/game/assets/dkjr.js?v=1.2.2" defer></script>
<script src="/plugin/game/assets/pacman.js?v=1.2.2" defer></script>
<script src="/plugin/game/assets/arcade.js?v=1.2.2" defer></script>
