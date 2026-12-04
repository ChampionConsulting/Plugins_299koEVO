<div class="evo-admin-header" style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 20px;">
    <div class="evo-admin-header-title">
        <h1 style="font-size: 1.4rem; margin: 0 0 4px 0;"><i class="fa-solid fa-gamepad" style="color: var(--mu-primary, #2563eb);"></i> {{ runPlugin.getMainTitle() }}</h1>
        <p style="margin: 0; color: var(--mu-muted-color, #64748b); font-size: 0.88rem;">Gestion de la Salle d'Arcade 4-en-1 (Tetris, Donkey Kong, DK Jr., Pac-Man), leaderboards et réglages.</p>
    </div>
    <div class="evo-admin-header-actions" style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap;">
        <!-- Filtre par jeu -->
        <label for="adminGameFilter" style="font-size: 0.85rem; font-weight: 600; color: var(--mu-color, #334155);">Jeu :</label>
        <select id="adminGameFilter" onchange="window.location.href='/admin/game?game=' + encodeURIComponent(this.value);" style="padding: 6px 12px; border-radius: 6px; border: 1px solid var(--mu-border-color, #cbd5e1); font-size: 0.85rem;">
            <option value="all" {% IF selectedGame == 'all' %}selected{% ENDIF %}>Tous les jeux</option>
            <option value="tetris" {% IF selectedGame == 'tetris' %}selected{% ENDIF %}>Tetris (Game Boy)</option>
            <option value="dk" {% IF selectedGame == 'dk' %}selected{% ENDIF %}>Donkey Kong (Arcade)</option>
            <option value="dkjr" {% IF selectedGame == 'dkjr' %}selected{% ENDIF %}>Donkey Kong Jr. (LCD)</option>
            <option value="pacman" {% IF selectedGame == 'pacman' %}selected{% ENDIF %}>Pac-Man (Arcade)</option>
        </select>
        <a href="/game{% IF selectedGame != 'all' %}?game={{ selectedGame }}{% ENDIF %}" target="_blank" rel="noopener" class="button">
            <i class="fa-solid fa-play"></i> Tester en direct
        </a>
    </div>
</div>

<!-- Stats Row Responsive -->
<div class="evo-arcade-stats-grid" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 24px;">
    <div class="evo-stat-card" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: 10px; padding: 18px; text-align: center;">
        <span style="font-size: 0.8rem; color: var(--mu-muted-color, #64748b); text-transform: uppercase; font-weight: 600;">Parties Jouées</span>
        <div style="font-size: 1.8rem; font-weight: 800; color: var(--mu-primary, #2563eb); margin-top: 6px;">{{ totalGames }}</div>
    </div>
    <div class="evo-stat-card" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: 10px; padding: 18px; text-align: center;">
        <span style="font-size: 0.8rem; color: var(--mu-muted-color, #64748b); text-transform: uppercase; font-weight: 600;">High Score</span>
        <div style="font-size: 1.8rem; font-weight: 800; color: #16a34a; margin-top: 6px;">{{ highScore }}</div>
    </div>
    <div class="evo-stat-card" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: 10px; padding: 18px; text-align: center;">
        <span style="font-size: 0.8rem; color: var(--mu-muted-color, #64748b); text-transform: uppercase; font-weight: 600;">Joueurs Uniques</span>
        <div style="font-size: 1.8rem; font-weight: 800; color: var(--mu-primary, #2563eb); margin-top: 6px;">{{ uniquePlayers }}</div>
    </div>
</div>

<!-- Main 2-column layout (Stacking vertically on mobile) -->
<div class="evo-arcade-admin-layout" >
    <!-- Leaderboard Table -->
    <div class="card" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: 10px; padding: 20px;">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; flex-wrap: wrap; gap: 10px;">
            <h2 style="font-size: 1.15rem; margin: 0;"><i class="fa-solid fa-trophy" style="color: #eab308;"></i> Meilleurs Scores Enregistrés</h2>
            {% IF scores %}
            <a href="/admin/game/reset/{{ csrfToken }}" class="button danger small" onclick="return confirm('Êtes-vous sûr de vouloir réinitialiser les scores sélectionnés ?');">
                <i class="fa-solid fa-trash"></i> Vider les scores
            </a>
            {% ENDIF %}
        </div>

        {% IF scores %}
        <div style="overflow-x: auto; width: 100%;">
            <table class="table" style="width: 100%; border-collapse: collapse; min-width: 500px;">
                <thead>
                    <tr style="border-bottom: 1px solid var(--mu-border-color, #e2e8f0); text-align: left; background: var(--mu-background-color, #f8fafc);">
                        <th style="padding: 10px 8px;">#</th>
                        <th style="padding: 10px 8px;">Jeu</th>
                        <th style="padding: 10px 8px;">Joueur</th>
                        <th style="padding: 10px 8px;">Score</th>
                        <th style="padding: 10px 8px;">Niveau</th>
                        <th style="padding: 10px 8px;">Date</th>
                        <th style="padding: 10px 8px; text-align: right;">Action</th>
                    </tr>
                </thead>
                <tbody>
                    {% FOR score IN scores %}
                    <tr style="border-bottom: 1px solid var(--mu-border-color, #e2e8f0);">
                        <td style="padding: 10px 8px; font-weight: 700;">{{ score.index + 1 }}</td>
                        <td style="padding: 10px 8px;">
                            <span style="display: inline-block; padding: 2px 6px; border-radius: 4px; font-size: 0.75rem; font-weight: 700; background: #e0f2fe; color: #0284c7; text-transform: uppercase;">
                                {{ score.getGame() }}
                            </span>
                        </td>
                        <td style="padding: 10px 8px; font-weight: 600;">{{ score.getPlayerName() }}</td>
                        <td style="padding: 10px 8px; font-family: monospace; font-size: 1.05rem; font-weight: 700; color: var(--mu-primary, #2563eb);">
                            {{ score.getScore() }}
                        </td>
                        <td style="padding: 10px 8px;">{{ score.getLevel() }}</td>
                        <td style="padding: 10px 8px; font-size: 0.82rem; color: var(--mu-muted-color, #64748b);">
                            {{ score.getCreatedAt() }}
                        </td>
                        <td style="padding: 10px 8px; text-align: right;">
                            <a href="/admin/game/delete/{{ score.getId() }}/{{ csrfToken }}" class="button small danger" onclick="return confirm('Supprimer ce score ?');" title="Supprimer">
                                <i class="fa-solid fa-trash"></i>
                            </a>
                        </td>
                    </tr>
                    {% ENDFOR %}
                </tbody>
            </table>
        </div>
        {% ELSE %}
        <p style="text-align: center; padding: 40px; color: var(--mu-muted-color, #64748b); margin: 0;">
            Aucun score enregistré pour l'instant. Les scores apparaîtront dès la première partie jouée !
        </p>
        {% ENDIF %}
    </div>

    <!-- Settings Form -->
    <div class="card" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: 10px; padding: 20px;">
        <h2 style="font-size: 1.15rem; margin-top: 0; margin-bottom: 16px;"><i class="fa-solid fa-sliders"></i> Paramètres de l'Arcade</h2>
        <form method="post" action="/admin/game/config">
            <input type="hidden" name="_csrf" value="{{ csrfToken }}">

            <p style="margin-bottom: 14px;">
                <label for="nav_label" style="display: block; font-weight: 600; margin-bottom: 6px; font-size: 0.88rem;">Libellé dans le menu :</label>
                <input type="text" id="nav_label" name="nav_label" value="{{ config.nav_label }}" style="width: 100%; box-sizing: border-box; padding: 8px 10px; border-radius: 6px; border: 1px solid var(--mu-border-color, #cbd5e1);" required>
            </p>

            <p style="margin-bottom: 14px;">
                <label for="default_palette" style="display: block; font-weight: 600; margin-bottom: 6px; font-size: 0.88rem;">Palette par défaut (Tetris) :</label>
                <select id="default_palette" name="default_palette" style="width: 100%; box-sizing: border-box; padding: 8px 10px; border-radius: 6px; border: 1px solid var(--mu-border-color, #cbd5e1);">
                    <option value="gbc_color" {% IF config.default_palette == 'gbc_color' %}selected{% ENDIF %}>Game Boy Color (Arcade)</option>
                    <option value="gb_classic" {% IF config.default_palette == 'gb_classic' %}selected{% ENDIF %}>Game Boy Original DMG (Vert)</option>
                    <option value="gb_pocket" {% IF config.default_palette == 'gb_pocket' %}selected{% ENDIF %}>Game Boy Pocket (Monochrome Gris)</option>
                </select>
            </p>

            <p style="margin-bottom: 18px;">
                <label style="display: flex; align-items: center; gap: 8px; font-weight: 600; font-size: 0.88rem; cursor: pointer;">
                    <input type="checkbox" name="sound_enabled" value="1" {% IF config.sound_enabled %}checked{% ENDIF %}>
                    <span>Effets sonores 8-bit activés par défaut</span>
                </label>
            </p>

            <button type="submit" class="button" style="width: 100%;">
                <i class="fa-solid fa-floppy-disk"></i> Enregistrer les paramètres
            </button>
        </form>
    </div>
</div>

<style>
.evo-arcade-admin-layout {
    display: grid;
    grid-template-columns: minmax(0, 2fr) minmax(280px, 1fr);
    gap: 24px;
    align-items: start;
}
@media (max-width: 860px) {
    .evo-arcade-admin-layout {
        grid-template-columns: 1fr;
    }
}
</style>
