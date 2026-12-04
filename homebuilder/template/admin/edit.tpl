<style>
#content.homebuilder-admin { max-width: none; padding-left: 18px; padding-right: 18px; }
.hb-edit-topbar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
    margin-bottom: 14px;
}
.hb-edit-topbar-actions {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
}
.hb-live-pill {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 4px 10px;
    border-radius: 999px;
    font-size: 0.78rem;
    font-weight: 600;
    background: var(--section-bg, var(--mu-card-background-color));
    border: 1px solid var(--mu-border-color);
    color: var(--mu-muted-color);
}
.hb-live-pill .hb-live-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: var(--mu-success, #10b981);
}
.hb-live-pill.is-syncing .hb-live-dot {
    background: var(--mu-warning, #f59e0b);
}
.hb-edit-studio {
    display: grid;
    grid-template-columns: minmax(380px, 500px) minmax(0, 1fr);
    gap: 18px;
    align-items: start;
}
.hb-edit-form-col {
    min-width: 0;
}
.hb-edit-preview-col {
    position: sticky;
    top: 14px;
    background: var(--mu-card-background-color);
    border: 1px solid var(--mu-border-color);
    border-radius: 12px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    height: calc(100vh - 110px);
    min-height: 540px;
}
.hb-edit-preview-toolbar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    padding: 10px 14px;
    border-bottom: 1px solid var(--mu-border-color);
    background: var(--section-bg, var(--mu-card-background-color));
}
.hb-edit-preview-title {
    font-size: 0.86rem;
    font-weight: 700;
    color: var(--heading-color, var(--mu-color));
    display: inline-flex;
    align-items: center;
    gap: 6px;
}
.hb-edit-device-group {
    display: inline-flex;
    align-items: center;
    gap: 4px;
}
.hb-edit-device-btn {
    padding: 5px 9px;
    border-radius: 7px;
    border: 1px solid var(--mu-border-color);
    background: var(--mu-card-background-color);
    color: var(--mu-color);
    font-size: 0.8rem;
    cursor: pointer;
    line-height: 1;
}
.hb-edit-device-btn.is-active {
    background: var(--mu-primary);
    border-color: var(--mu-primary);
    color: var(--mu-primary-inverse, #fff);
}
.hb-edit-drag-bar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    padding: 7px 14px;
    border-bottom: 1px solid var(--mu-border-color);
    background: var(--mu-card-background-color);
    font-size: 0.78rem;
    color: var(--mu-muted-color);
}
.hb-edit-drag-tools {
    display: inline-flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 4px;
}
.hb-edit-coords {
    font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
    font-size: 0.74rem;
    padding: 2px 7px;
    border-radius: 6px;
    background: var(--section-bg, var(--mu-background-color));
    border: 1px solid var(--mu-border-color);
    color: var(--mu-color);
}
.hb-edit-frame-wrap {
    position: relative;
    flex: 1 1 auto;
    overflow: hidden;
    background: var(--mu-background-color);
    display: flex;
    justify-content: center;
    align-items: flex-start;
}
.hb-edit-frame {
    border: 0;
    background: var(--mu-background-color);
    transform-origin: top left;
    display: block;
}
.hb-edit-sticky-save {
    position: sticky;
    bottom: 12px;
    z-index: 5;
    display: flex;
    gap: 10px;
    align-items: center;
    padding: 12px 16px;
    margin-top: 16px;
    border-radius: 10px;
    background: var(--mu-card-background-color);
    border: 1px solid var(--mu-border-color);
    box-shadow: 0 8px 24px rgba(15, 23, 42, 0.14);
}
@media (max-width: 1120px) {
    .hb-edit-studio {
        grid-template-columns: 1fr;
    }
    .hb-edit-preview-col {
        position: static;
        height: 540px;
    }
}
</style>
<section class="overflow-auto">
    <header><i class="fa-solid fa-layer-group"></i> Modifier la section</header>

    <div class="hb-edit-topbar">
        <div class="hb-edit-topbar-actions">
            <a href="{{ back_link }}" class="button secondary">
                <i class="fa-solid fa-arrow-left"></i> Retour à la liste
            </a>
            {% IF styles_link %}
            <a href="{{ styles_link }}" class="button secondary">
                <i class="fa-solid fa-palette"></i> Styles avancés
            </a>
            {% ENDIF %}
        </div>
        <span class="hb-live-pill" id="hbLiveStatus">
            <span class="hb-live-dot"></span>
            <span id="hbLiveStatusText">Aperçu temps réel actif</span>
        </span>
    </div>

    <div class="hb-edit-studio">
        <div class="hb-edit-form-col">
    <form method="POST" action="{{ edit_send_link }}" id="hbEditForm">
    {{SHOW.tokenField}}
    <input type="hidden" name="block_id" id="hb_block_id" value="{{ block_id }}">
    <input type="hidden" name="target" id="hb_target" value="{{ currentTarget }}">
    <input type="hidden" name="buttons_json" id="hb_buttons_json" value="{{ buttons_json|escape }}">

        <!-- Navigation par 3 onglets simples pour novice -->
        <div class="hb-edit-tabs-bar" role="tablist">
            <button type="button" class="hb-edit-tab-btn is-active" data-hb-tab="content" role="tab" aria-selected="true">
                <i class="fa-solid fa-pen-to-square"></i> <span>Contenu</span>
            </button>
            <button type="button" class="hb-edit-tab-btn" data-hb-tab="buttons" role="tab" aria-selected="false">
                <i class="fa-solid fa-computer-mouse"></i> <span>Boutons</span>
                <span class="hb-tab-count" id="hbButtonsCountBadge">0</span>
            </button>
            <button type="button" class="hb-edit-tab-btn" data-hb-tab="layout" role="tab" aria-selected="false">
                <i class="fa-solid fa-swatchbook"></i> <span>Mise en page</span>
            </button>
        </div>

        <!-- ONGLET 2 : BOUTONS DYNAMIQUES (0..N) -->
        <div class="hb-edit-tab-pane" data-hb-pane="buttons">
            <div class="hb-edit-card">
                <div style="display:flex; justify-content:space-between; align-items:center; gap:10px; flex-wrap:wrap; margin-bottom:12px;">
                    <div>
                        <h3 style="margin:0;">Boutons d'action de la section</h3>
                        <p style="margin:4px 0 0; font-size:0.8rem; color:var(--mu-muted-color);">Ajoutez 0, 1, 2, 3 boutons ou plus. Pour les placer sur la grille 3 × 3, utilisez le Studio Styles.</p>
                    </div>
                    <button type="button" id="hbBtnAddButton" class="button primary small">
                        <i class="fa-solid fa-plus"></i> Ajouter un bouton
                    </button>
                </div>
                <div id="hbButtonsBuilderList" style="display:flex; flex-direction:column; gap:10px;"></div>
                {% IF styles_link %}
                <div style="margin-top:14px; padding-top:12px; border-top:1px solid var(--mu-border-color); display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap;">
                    <span style="font-size:0.8rem; color:var(--mu-muted-color);">Envie de positionner chaque bouton sur la grille (Haut/Milieu/Bas × Gauche/Centre/Droite) ?</span>
                    <a href="{{ styles_link }}" class="button secondary small">
                        <i class="fa-solid fa-table-cells"></i> Ouvrir la grille 3 × 3
                    </a>
                </div>
                {% ENDIF %}
            </div>
        </div>

        <!-- ONGLET 3 : MISE EN PAGE VISUELLE (MINI-ILLUSTRATIONS SVG) -->
        <div class="hb-edit-tab-pane" data-hb-pane="layout">
            <div class="hb-edit-card">
                <h3 style="margin-top:0;"><i class="fa-solid fa-swatchbook" style="color:var(--mu-primary);"></i> Gabarit visuel de la section</h3>
                <select id="block_variant" name="block_variant" class="hb-sr-select">
                    <option value="default" {% IF block_variant == 'default' %}selected{% ENDIF %}>Standard</option>
                    <option value="editorial-left" {% IF block_variant == 'editorial-left' %}selected{% ENDIF %}>Éditorial gauche</option>
                    <option value="compact" {% IF block_variant == 'compact' %}selected{% ENDIF %}>Compact</option>
                    <option value="glass" {% IF block_variant == 'glass' %}selected{% ENDIF %}>Verre</option>
                    <option value="elevated" {% IF block_variant == 'elevated' %}selected{% ENDIF %}>Carte élevée</option>
                    <option value="minimal" {% IF block_variant == 'minimal' %}selected{% ENDIF %}>Minimal</option>
                    <option value="accent-top" {% IF block_variant == 'accent-top' %}selected{% ENDIF %}>Accent haut</option>
                </select>
                <div class="hb-svg-choice-grid" data-sync-select="block_variant">
                    <button type="button" class="hb-svg-card" data-val="default" title="Rendu équilibré standard du thème">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="4" y="4" width="72" height="38" rx="5" fill="none" stroke="currentColor" opacity=".35"/><rect x="20" y="13" width="40" height="5" rx="2" fill="currentColor" opacity=".6"/><rect x="14" y="23" width="52" height="4" rx="2" fill="currentColor" opacity=".25"/><rect x="28" y="31" width="24" height="6" rx="3" fill="currentColor" opacity=".7"/></svg>
                        <span>Standard</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="editorial-left" title="Titres et textes alignés à gauche façon magazine">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="4" y="4" width="72" height="38" rx="5" fill="none" stroke="currentColor" opacity=".35"/><rect x="10" y="12" width="38" height="5" rx="2" fill="currentColor" opacity=".65"/><rect x="10" y="22" width="54" height="4" rx="2" fill="currentColor" opacity=".25"/><rect x="10" y="31" width="22" height="6" rx="3" fill="currentColor" opacity=".7"/></svg>
                        <span>Éditorial gauche</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="compact" title="Bandeau plus fin, idéal pour les annonces">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="4" y="11" width="72" height="24" rx="5" fill="currentColor" opacity=".12" stroke="currentColor" stroke-opacity=".35"/><rect x="16" y="19" width="32" height="4" rx="2" fill="currentColor" opacity=".65"/><rect x="52" y="17" width="18" height="8" rx="4" fill="currentColor" opacity=".7"/></svg>
                        <span>Compact</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="glass" title="Effet verre translucide léger">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="4" y="4" width="72" height="38" rx="6" fill="currentColor" opacity=".14" stroke="currentColor" stroke-dasharray="3 2" opacity=".6"/><rect x="18" y="16" width="44" height="5" rx="2" fill="currentColor" opacity=".6"/><rect x="24" y="26" width="32" height="4" rx="2" fill="currentColor" opacity=".3"/></svg>
                        <span>Verre</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="elevated" title="Carte avec ombre douce surélevée">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="9" y="8" width="64" height="34" rx="6" fill="currentColor" opacity=".14"/><rect x="6" y="4" width="64" height="34" rx="6" fill="none" stroke="currentColor" stroke-width="1.6" opacity=".55"/><rect x="18" y="15" width="40" height="5" rx="2" fill="currentColor" opacity=".6"/></svg>
                        <span>Carte élevée</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="minimal" title="Épuré sans bordure ni fond">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="18" y="14" width="44" height="5" rx="2" fill="currentColor" opacity=".65"/><rect x="12" y="25" width="56" height="4" rx="2" fill="currentColor" opacity=".25"/></svg>
                        <span>Minimal</span>
                    </button>
                    <button type="button" class="hb-svg-card" data-val="accent-top" title="Ligne colorée d'accent en haut du bloc">
                        <svg viewBox="0 0 80 46" aria-hidden="true"><rect x="4" y="5" width="72" height="37" rx="5" fill="none" stroke="currentColor" opacity=".3"/><rect x="4" y="5" width="72" height="4" rx="2" fill="currentColor" opacity=".9"/><rect x="18" y="18" width="44" height="5" rx="2" fill="currentColor" opacity=".55"/></svg>
                        <span>Accent haut</span>
                    </button>
                </div>

                <h4 style="margin:18px 0 8px;">Largeur &amp; Fond</h4>
                <div style="display:flex; flex-wrap:wrap; gap:16px;">
                    <input type="hidden" name="block_seamless_present" value="1">
                    <label style="display:inline-flex; align-items:center; gap:8px; cursor:pointer; margin:0;">
                        <input type="checkbox" name="block_full_width" value="1" {% IF block_full_width %}checked{% ENDIF %}>
                        Pleine largeur bord-à-bord
                    </label>
                    <label style="display:inline-flex; align-items:center; gap:8px; cursor:pointer; margin:0;">
                        <input type="checkbox" name="block_seamless" value="1" {% IF block_seamless %}checked{% ENDIF %}>
                        Fond transparent (Seamless)
                    </label>
                </div>

                <h4 style="margin:18px 0 8px;">Animation à l'apparition (au scroll)</h4>
                <select id="block_animation" name="block_animation" class="hb-sr-select">
                    <option value="none" {% IF block_animation == 'none' %}selected{% ENDIF %}>Aucune</option>
                    <option value="fade-in-up" {% IF block_animation == 'fade-in-up' %}selected{% ENDIF %}>Fondu montant</option>
                    <option value="fade-in-down" {% IF block_animation == 'fade-in-down' %}selected{% ENDIF %}>Fondu descendant</option>
                    <option value="fade-in-left" {% IF block_animation == 'fade-in-left' %}selected{% ENDIF %}>Depuis la gauche</option>
                    <option value="fade-in-right" {% IF block_animation == 'fade-in-right' %}selected{% ENDIF %}>Depuis la droite</option>
                    <option value="zoom-in" {% IF block_animation == 'zoom-in' %}selected{% ENDIF %}>Zoom doux</option>
                    <option value="flip-up" {% IF block_animation == 'flip-up' %}selected{% ENDIF %}>Révélation 3D</option>
                </select>
                <div class="hb-svg-choice-grid hb-anim-grid" data-sync-select="block_animation">
                    <button type="button" class="hb-svg-card" data-val="none"><i class="fa-solid fa-ban"></i><span>Aucune</span></button>
                    <button type="button" class="hb-svg-card" data-val="fade-in-up"><i class="fa-solid fa-arrow-up"></i><span>Montant</span></button>
                    <button type="button" class="hb-svg-card" data-val="fade-in-down"><i class="fa-solid fa-arrow-down"></i><span>Descendant</span></button>
                    <button type="button" class="hb-svg-card" data-val="fade-in-left"><i class="fa-solid fa-arrow-right"></i><span>Gauche</span></button>
                    <button type="button" class="hb-svg-card" data-val="fade-in-right"><i class="fa-solid fa-arrow-left"></i><span>Droite</span></button>
                    <button type="button" class="hb-svg-card" data-val="zoom-in"><i class="fa-solid fa-magnifying-glass-plus"></i><span>Zoom</span></button>
                    <button type="button" class="hb-svg-card" data-val="flip-up"><i class="fa-solid fa-cube"></i><span>3D</span></button>
                </div>
            </div>
        </div>

        <!-- ONGLET 1 : CONTENU DE LA SECTION -->
        <div class="hb-edit-tab-pane is-active" data-hb-pane="content">
        <div style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Configuration principale</h3>

            <label for="title">Titre de la section *</label>
            <input type="text" id="title" name="title" value="{{ title }}" required>

            <label for="type">Type de section *</label>
            <select id="type" name="type" required>
                {% FOR key, label IN blockTypes %}
                    <option value="{{ key }}" {% IF key == type %}selected{% ENDIF %}>{{ label }}</option>
                {% ENDFOR %}
            </select>

            <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 12px; margin-bottom: 4px;">
                <label for="content" style="margin: 0; font-weight: 600;">Contenu ou description</label>
                <button type="button" id="btn-toggle-editor" class="button secondary" style="padding: 2px 8px; font-size: 0.78rem; cursor: pointer;">
                    <i class="fa-solid fa-code"></i> Mode Code HTML
                </button>
            </div>
            <textarea id="content" name="content" rows="7" class="editor">{{ content }}</textarea>

            <label style="margin-top: 12px; display: inline-flex; align-items: center; gap: 8px;">
                <input type="checkbox" name="active" {% IF active %}checked{% ENDIF %}>
                Section active (visible sur la page)
            </label>
        </div>

        {% IF provider_form_html %}
        <div id="provider-options" style="background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-puzzle-piece" style="color:var(--mu-primary, #0ea5e9);"></i> Paramètres du module</h3>
            {{ provider_form_html|raw }}
        </div>
        {% ENDIF %}

        <!-- Options CONTENEUR / GRILLE LIBRE (Blocs imbriqués : Agenda + Météo + Carte + ...) -->
        <div id="container-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-grip" style="color:var(--mu-primary, #0ea5e9);"></i> Grille / Conteneur Libre (Blocs imbriqués)</h3>
            <p style="color: var(--adm-text-muted); margin-top: 0;">Assemblez librement plusieurs blocs côte à côte (ex : Agenda à gauche + Météo ou Carte à droite, ou 3 colonnes égales).</p>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 12px; margin-bottom: 14px;">
                <div>
                    <label for="container_columns">Disposition en colonnes</label>
                    <select id="container_columns" name="container_columns">
                        <option value="2" {% IF container_columns == '2' %}selected{% ENDIF %}>2 colonnes égales (50 / 50)</option>
                        <option value="55-45" {% IF container_columns == '55-45' %}selected{% ENDIF %}>2 colonnes (55% / 45%)</option>
                        <option value="60-40" {% IF container_columns == '60-40' %}selected{% ENDIF %}>2 colonnes (60% / 40%)</option>
                        <option value="40-60" {% IF container_columns == '40-60' %}selected{% ENDIF %}>2 colonnes (40% / 60%)</option>
                        <option value="3" {% IF container_columns == '3' %}selected{% ENDIF %}>3 colonnes égales (33 / 33 / 33)</option>
                        <option value="1" {% IF container_columns == '1' %}selected{% ENDIF %}>1 colonne empilée</option>
                    </select>
                </div>
                <div>
                    <label for="container_gap">Espacement (gap)</label>
                    <input type="text" id="container_gap" name="container_gap" value="{{ container_gap }}" placeholder="24px">
                </div>
                <div>
                    <label for="container_max_width">Largeur max</label>
                    <input type="text" id="container_max_width" name="container_max_width" value="{{ container_max_width }}" placeholder="1220px">
                </div>
            </div>

            <label style="display: inline-flex; align-items: center; gap: 8px; margin-bottom: 16px;">
                <input type="checkbox" name="container_show_title" value="1" {% IF container_show_title %}checked{% ENDIF %}>
                Afficher le titre du conteneur au-dessus de la grille
            </label>

            <div style="border-top: 1px solid var(--adm-border); padding-top: 14px;">
                <h4 style="margin: 0 0 10px;">Blocs dans cette grille</h4>
                <div style="display: flex; gap: 10px; flex-wrap: wrap; align-items: center; margin-bottom: 14px;">
                    <select id="hb-add-child-type" style="flex: 1; min-width: 220px; margin: 0;"></select>
                    <button type="button" id="hb-add-child-btn" class="button primary" style="margin: 0;">
                        <i class="fa-solid fa-plus"></i> Ajouter ce bloc dans la grille
                    </button>
                </div>
                <div id="hb-children-list" style="display: flex; flex-direction: column; gap: 10px;"></div>
                <input type="hidden" id="children_json" name="children_json" value="{{ children_json|escape }}">
            </div>
        </div>

        <!-- Options HERO -->
        <div id="hero-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-star" style="color:var(--mu-primary, #0ea5e9);"></i> Bannière Hero d'accueil</h3>
            <p style="color: var(--adm-text-muted);">Configurez le badge, le sous-titre percutant, l'image de fond et les boutons d'appel à l'action.</p>
            
            <label for="hero_badge">Badge ou sur-titre (optionnel)</label>
            <input type="text" id="hero_badge" name="hero_badge" value="{{ hero_badge }}" placeholder="Ex: Bienvenue sur notre site · Solutions et services pour votre activité">

            <label for="hero_subtitle" style="margin-top: 10px;">Sous-titre ou accroche</label>
            <input type="text" id="hero_subtitle" name="hero_subtitle" value="{{ hero_subtitle }}" placeholder="Une phrase d'accroche pour présenter votre activité">

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-top: 10px;">
                <div>
                    <label for="hero_btn1_text">Bouton principal (Texte)</label>
                    <input type="text" id="hero_btn1_text" name="hero_btn1_text" value="{{ hero_btn1_text }}" placeholder="Découvrir nos services">
                </div>
                <div>
                    <label for="hero_btn1_url">Bouton principal (Lien / URL)</label>
                    <input type="text" id="hero_btn1_url" name="hero_btn1_url" value="{{ hero_btn1_url }}" placeholder="/services ou #">
                </div>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-top: 10px;">
                <div>
                    <label for="hero_btn2_text">Bouton secondaire (Texte)</label>
                    <input type="text" id="hero_btn2_text" name="hero_btn2_text" value="{{ hero_btn2_text }}" placeholder="Nous contacter">
                </div>
                <div>
                    <label for="hero_btn2_url">Bouton secondaire (Lien / URL)</label>
                    <input type="text" id="hero_btn2_url" name="hero_btn2_url" value="{{ hero_btn2_url }}" placeholder="/contact">
                </div>
            </div>

            <label for="hero_image" style="margin-top: 10px;">Image de fond (optionnelle)</label>
            <div style="display: flex; gap: 10px; align-items: center;">
                <img id="thumb_hero_image" src="{{ hero_image }}" alt="Aperçu" style="width: 44px; height: 44px; object-fit: cover; border-radius: 8px; border: 1px solid var(--cb-border, #cbd5e1); display: {% IF hero_image %}block{% ELSE %}none{% ENDIF %};" />
                <input type="text" id="hero_image" name="hero_image" value="{{ hero_image }}" placeholder="/data/media/mon-image.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_hero_image')" onchange="updateThumb(this, 'thumb_hero_image')">
                {{ filemanagerDisplayManagerButton("hero_image", "Médiathèque") }}
            </div>

            <div style="margin-top: 12px; padding: 10px 14px; background: var(--cb-bg-alt, #f8fafc); border: 1px solid var(--cb-border, #e2e8f0); border-radius: 8px;">
                <label style="display: inline-flex; align-items: center; gap: 8px; cursor: pointer; font-weight: 600; margin: 0; font-size: 0.88rem;">
                    <input type="checkbox" id="hero_parallax" name="hero_parallax" value="1" {% IF hero_parallax %}checked{% ENDIF %}>
                    <i class="fa-solid fa-water" style="color: #0284c7;"></i> Effet Parallaxe au défilement (l'image de fond glisse à vitesse fluide)
                </label>
            </div>
        </div>

        <!-- Options COLONNES / AVANTAGES -->
        <div id="columns-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-table-columns" style="color:var(--mu-primary, #0ea5e9);"></i> Colonnes / Grille de services ou cartes</h3>
            <p style="color: var(--adm-text-muted);">Personnalisez chaque colonne avec une image de fond (cartes photographiques), une icône FontAwesome, un titre, un texte descriptif et un bouton d'action.</p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 16px;">
                <!-- Col 1 -->
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--mu-background-color, #f8fafc);">
                    <h4 style="margin: 0 0 10px; color: var(--adm-text);">Colonne 1</h4>
                    <label for="col_1_title">Titre</label>
                    <input type="text" id="col_1_title" name="col_1_title" value="{{ col_1_title }}" placeholder="Service ou Prestation 1">
                    
                    <label for="col_1_text" style="margin-top: 8px;">Texte descriptif</label>
                    <textarea id="col_1_text" name="col_1_text" rows="3" placeholder="Description courte...">{{ col_1_text }}</textarea>

                    <label for="col_1_image" style="margin-top: 8px;">Image de fond (carte photo)</label>
                    <div style="display: flex; gap: 8px; align-items: center;">
                        <img id="thumb_col_1_image" src="{{ col_1_image }}" alt="Aperçu" style="width: 36px; height: 36px; object-fit: cover; border-radius: 6px; border: 1px solid var(--adm-border); display: {% IF col_1_image %}block{% ELSE %}none{% ENDIF %};" />
                        <input type="text" id="col_1_image" name="col_1_image" value="{{ col_1_image }}" placeholder="/data/media/service-1.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_col_1_image')" onchange="updateThumb(this, 'thumb_col_1_image')">
                        {{ filemanagerDisplayManagerButton("col_1_image", "Médiathèque") }}
                    </div>

                    <label for="col_1_icon" style="margin-top: 8px;">Ou Icône FontAwesome (si pas d'image)</label>
                    <input type="text" id="col_1_icon" name="col_1_icon" value="{{ col_1_icon }}" placeholder="fa-solid fa-star">

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 8px;">
                        <div>
                            <label for="col_1_btn_text">Bouton (Texte)</label>
                            <input type="text" id="col_1_btn_text" name="col_1_btn_text" value="{{ col_1_btn_text }}" placeholder="En savoir plus">
                        </div>
                        <div>
                            <label for="col_1_btn_url">Bouton (Lien)</label>
                            <input type="text" id="col_1_btn_url" name="col_1_btn_url" value="{{ col_1_btn_url }}" placeholder="/service-1">
                        </div>
                    </div>
                </div>

                <!-- Col 2 -->
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--mu-background-color, #f8fafc);">
                    <h4 style="margin: 0 0 10px; color: var(--adm-text);">Colonne 2</h4>
                    <label for="col_2_title">Titre</label>
                    <input type="text" id="col_2_title" name="col_2_title" value="{{ col_2_title }}" placeholder="Service ou Prestation 2">
                    
                    <label for="col_2_text" style="margin-top: 8px;">Texte descriptif</label>
                    <textarea id="col_2_text" name="col_2_text" rows="3" placeholder="Description courte...">{{ col_2_text }}</textarea>

                    <label for="col_2_image" style="margin-top: 8px;">Image de fond (carte photo)</label>
                    <div style="display: flex; gap: 8px; align-items: center;">
                        <img id="thumb_col_2_image" src="{{ col_2_image }}" alt="Aperçu" style="width: 36px; height: 36px; object-fit: cover; border-radius: 6px; border: 1px solid var(--adm-border); display: {% IF col_2_image %}block{% ELSE %}none{% ENDIF %};" />
                        <input type="text" id="col_2_image" name="col_2_image" value="{{ col_2_image }}" placeholder="/data/media/service-2.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_col_2_image')" onchange="updateThumb(this, 'thumb_col_2_image')">
                        {{ filemanagerDisplayManagerButton("col_2_image", "Médiathèque") }}
                    </div>

                    <label for="col_2_icon" style="margin-top: 8px;">Ou Icône FontAwesome (si pas d'image)</label>
                    <input type="text" id="col_2_icon" name="col_2_icon" value="{{ col_2_icon }}" placeholder="fa-solid fa-star">

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 8px;">
                        <div>
                            <label for="col_2_btn_text">Bouton (Texte)</label>
                            <input type="text" id="col_2_btn_text" name="col_2_btn_text" value="{{ col_2_btn_text }}" placeholder="En savoir plus">
                        </div>
                        <div>
                            <label for="col_2_btn_url">Bouton (Lien)</label>
                            <input type="text" id="col_2_btn_url" name="col_2_btn_url" value="{{ col_2_btn_url }}" placeholder="/service-2">
                        </div>
                    </div>
                </div>

                <!-- Col 3 -->
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--mu-background-color, #f8fafc);">
                    <h4 style="margin: 0 0 10px; color: var(--adm-text);">Colonne 3</h4>
                    <label for="col_3_title">Titre</label>
                    <input type="text" id="col_3_title" name="col_3_title" value="{{ col_3_title }}" placeholder="Service ou Prestation 3">
                    
                    <label for="col_3_text" style="margin-top: 8px;">Texte descriptif</label>
                    <textarea id="col_3_text" name="col_3_text" rows="3" placeholder="Description courte...">{{ col_3_text }}</textarea>

                    <label for="col_3_image" style="margin-top: 8px;">Image de fond (carte photo)</label>
                    <div style="display: flex; gap: 8px; align-items: center;">
                        <img id="thumb_col_3_image" src="{{ col_3_image }}" alt="Aperçu" style="width: 36px; height: 36px; object-fit: cover; border-radius: 6px; border: 1px solid var(--adm-border); display: {% IF col_3_image %}block{% ELSE %}none{% ENDIF %};" />
                        <input type="text" id="col_3_image" name="col_3_image" value="{{ col_3_image }}" placeholder="/data/media/service-3.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_col_3_image')" onchange="updateThumb(this, 'thumb_col_3_image')">
                        {{ filemanagerDisplayManagerButton("col_3_image", "Médiathèque") }}
                    </div>

                    <label for="col_3_icon" style="margin-top: 8px;">Ou Icône FontAwesome (si pas d'image)</label>
                    <input type="text" id="col_3_icon" name="col_3_icon" value="{{ col_3_icon }}" placeholder="fa-solid fa-star">

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 8px;">
                        <div>
                            <label for="col_3_btn_text">Bouton (Texte)</label>
                            <input type="text" id="col_3_btn_text" name="col_3_btn_text" value="{{ col_3_btn_text }}" placeholder="En savoir plus">
                        </div>
                        <div>
                            <label for="col_3_btn_url">Bouton (Lien)</label>
                            <input type="text" id="col_3_btn_url" name="col_3_btn_url" value="{{ col_3_btn_url }}" placeholder="/service-3">
                        </div>
                    </div>
                </div>

                <!-- Col 4 -->
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--mu-background-color, #f8fafc);">
                    <h4 style="margin: 0 0 10px; color: var(--adm-text);">Colonne 4 (Optionnelle)</h4>
                    <label for="col_4_title">Titre</label>
                    <input type="text" id="col_4_title" name="col_4_title" value="{{ col_4_title }}" placeholder="Service ou Prestation 4">
                    
                    <label for="col_4_text" style="margin-top: 8px;">Texte descriptif</label>
                    <textarea id="col_4_text" name="col_4_text" rows="3" placeholder="Description courte...">{{ col_4_text }}</textarea>

                    <label for="col_4_image" style="margin-top: 8px;">Image de fond (carte photo)</label>
                    <div style="display: flex; gap: 8px; align-items: center;">
                        <img id="thumb_col_4_image" src="{{ col_4_image }}" alt="Aperçu" style="width: 36px; height: 36px; object-fit: cover; border-radius: 6px; border: 1px solid var(--adm-border); display: {% IF col_4_image %}block{% ELSE %}none{% ENDIF %};" />
                        <input type="text" id="col_4_image" name="col_4_image" value="{{ col_4_image }}" placeholder="/data/media/service-4.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_col_4_image')" onchange="updateThumb(this, 'thumb_col_4_image')">
                        {{ filemanagerDisplayManagerButton("col_4_image", "Médiathèque") }}
                    </div>

                    <label for="col_4_icon" style="margin-top: 8px;">Ou Icône FontAwesome (si pas d'image)</label>
                    <input type="text" id="col_4_icon" name="col_4_icon" value="{{ col_4_icon }}" placeholder="fa-solid fa-star">

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 8px;">
                        <div>
                            <label for="col_4_btn_text">Bouton (Texte)</label>
                            <input type="text" id="col_4_btn_text" name="col_4_btn_text" value="{{ col_4_btn_text }}" placeholder="En savoir plus">
                        </div>
                        <div>
                            <label for="col_4_btn_url">Bouton (Lien)</label>
                            <input type="text" id="col_4_btn_url" name="col_4_btn_url" value="{{ col_4_btn_url }}" placeholder="#">
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Options SEARCHMAPS -->
        <div id="searchmaps-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-map-location-dot" style="color:var(--mu-primary, #0ea5e9);"></i> Carte interactive SearchMaps</h3>
            <p style="color: var(--adm-text-muted);">Affiche un bloc connecté au plugin SearchMaps pour inviter vos visiteurs à explorer les commerces locaux.</p>
            <label for="searchmaps_height">Hauteur du bloc</label>
            <input type="text" id="searchmaps_height" name="searchmaps_height" value="{{ searchmaps_height }}" placeholder="400px">
        </div>

        <!-- Options PRORDV -->
        <div id="prordv-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-calendar-check" style="color:var(--mu-primary, #0ea5e9);"></i> Prise de RDV ProRdv</h3>
            <p style="color: var(--adm-text-muted);">Affiche un appel à l'action incitant vos visiteurs à réserver un créneau en ligne.</p>
            <label for="prordv_button_text">Texte du bouton</label>
            <input type="text" id="prordv_button_text" name="prordv_button_text" value="{{ prordv_button_text }}" placeholder="Prendre rendez-vous en ligne">
            <label for="prordv_url">Lien du bouton</label>
            <input type="text" id="prordv_url" name="prordv_url" value="{{ prordv_url }}" placeholder="/rendez-vous">
        </div>

        <!-- Options bouton -->
        <div id="button-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Options du bouton</h3>
            <p style="color: var(--adm-text-muted);">Créez un bouton cliquable avec un lien vers une URL spécifique.</p>
            <label for="button_url">URL du bouton</label>
            <input type="url" id="button_url" name="button_url" value="{{ button_url }}">
            <label for="button_text">Texte du bouton</label>
            <input type="text" id="button_text" name="button_text" value="{{ button_text }}">
            <div style="display: flex; gap: 16px;">
                <div style="flex: 1;">
                    <label for="button_color">Couleur</label>
                    <select id="button_color" name="button_color">
                        {% FOR key, label IN colors %}
                            <option value="{{ key }}" {% IF key == button_color %}selected{% ENDIF %}>{{ label }}</option>
                        {% ENDFOR %}
                    </select>
                </div>
                <div style="flex: 1;">
                    <label for="button_size">Taille</label>
                    <select id="button_size" name="button_size">
                        {% FOR key, label IN sizes %}
                            <option value="{{ key }}" {% IF key == button_size %}selected{% ENDIF %}>{{ label }}</option>
                        {% ENDFOR %}
                    </select>
                </div>
            </div>
        </div>

        <!-- Options tableau -->
        <div id="table-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Options du tableau</h3>
            <p style="color: var(--adm-text-muted);">Affichez des données structurées dans un tableau.</p>
            <label for="table_headers">En-têtes (séparés par des virgules)</label>
            <input type="text" id="table_headers" name="table_headers" value="{{ table_headers }}" placeholder="Nom, Email, Téléphone">
            <label for="table_rows">Lignes (JSON)</label>
            <textarea id="table_rows" name="table_rows" rows="5" placeholder="[['John', 'john@example.com', '0123456789']]">{{ table_rows }}</textarea>
        </div>

        <!-- Options formulaire -->
        <div id="form-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Options du formulaire</h3>
            <label for="form_action">Action du formulaire</label>
            <input type="url" id="form_action" name="form_action" value="{{ form_action }}">
            <label for="form_method">Méthode</label>
            <select id="form_method" name="form_method">
                <option value="POST" {% IF is_post %}selected{% ENDIF %}>POST</option>
                <option value="GET" {% IF is_get %}selected{% ENDIF %}>GET</option>
            </select>
            <label for="form_fields">Champs (JSON)</label>
            <textarea id="form_fields" name="form_fields" rows="5">{{ form_fields }}</textarea>
        </div>

        <!-- Options image -->
        <div id="image-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Options de l'image</h3>
            <label for="image_src">Image</label>
            <div style="display: flex; gap: 10px; align-items: center;">
                <img id="thumb_image_src" src="{{ image_src }}" alt="Aperçu" style="width: 44px; height: 44px; object-fit: cover; border-radius: 8px; border: 1px solid var(--cb-border, #cbd5e1); display: {% IF image_src %}block{% ELSE %}none{% ENDIF %};" />
                <input type="text" id="image_src" name="image_src" value="{{ image_src }}" placeholder="/data/media/mon-image.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_image_src')" onchange="updateThumb(this, 'thumb_image_src')">
                {{ filemanagerDisplayManagerButton("image_src", "Médiathèque") }}
            </div>
            <label for="image_alt">Texte alternatif</label>
            <input type="text" id="image_alt" name="image_alt" value="{{ image_alt }}">
            <div style="display: flex; gap: 16px;">
                <div style="flex: 1;">
                    <label for="image_width">Largeur (px)</label>
                    <input type="number" id="image_width" name="image_width" value="{{ image_width }}">
                </div>
                <div style="flex: 1;">
                    <label for="image_height">Hauteur (px)</label>
                    <input type="number" id="image_height" name="image_height" value="{{ image_height }}">
                </div>
            </div>
        </div>

        <!-- Options derniers articles -->
        <div id="latest-articles-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Derniers articles</h3>
            <p style="color: var(--adm-text-muted);">Affiche automatiquement les derniers articles du plugin Blog.</p>
            <label for="latest_articles_count">Nombre d'articles à afficher</label>
            <input type="number" min="1" max="6" id="latest_articles_count" name="latest_articles_count" value="{{ latest_articles_count }}">
        </div>

        <!-- Options sondages -->
        <div id="latest-sondages-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Sondages</h3>
            <p style="color: var(--adm-text-muted);">Liste les sondages actifs si le plugin est installé.</p>
            <label for="latest_sondages_count">Nombre de sondages</label>
            <input type="number" min="1" max="4" id="latest_sondages_count" name="latest_sondages_count" value="{{ latest_sondages_count }}">
        </div>

        <!-- Options livre d'or -->
        <div id="guestbook-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Livre d'or</h3>
            <label for="guestbook_button_text">Texte du bouton</label>
            <input type="text" id="guestbook_button_text" name="guestbook_button_text" value="{{ guestbook_button_text }}">
        </div>

        <!-- Options À propos / Split -->
        <div id="split-about-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-id-card" style="color: #7c3aed;"></i> Présentation / À propos</h3>
            <label for="split_badge">Badge ou sous-titre (ex: À PROPOS)</label>
            <input type="text" id="split_badge" name="split_badge" value="{{ split_badge }}">
            <label for="split_image">Image illustrative (URL ou Médiathèque)</label>
            <div style="display: flex; gap: 10px; align-items: center;">
                <img id="thumb_split_image" src="{{ split_image }}" alt="Aperçu" style="width: 44px; height: 44px; object-fit: cover; border-radius: 8px; border: 1px solid var(--cb-border, #cbd5e1); display: {% IF split_image %}block{% ELSE %}none{% ENDIF %};" />
                <input type="text" id="split_image" name="split_image" value="{{ split_image }}" placeholder="/data/media/portrait.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_split_image')" onchange="updateThumb(this, 'thumb_split_image')">
                {{ filemanagerDisplayManagerButton("split_image", "Médiathèque") }}
            </div>
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-top: 10px;">
                <div>
                    <label for="split_btn_text">Texte du bouton</label>
                    <input type="text" id="split_btn_text" name="split_btn_text" value="{{ split_btn_text }}" placeholder="En savoir plus">
                </div>
                <div>
                    <label for="split_btn_url">Lien du bouton</label>
                    <input type="text" id="split_btn_url" name="split_btn_url" value="{{ split_btn_url }}" placeholder="/contact">
                </div>
            </div>

            <div style="margin-top: 12px; padding: 10px 14px; background: var(--cb-bg-alt, #f8fafc); border: 1px solid var(--cb-border, #e2e8f0); border-radius: 8px;">
                <label style="display: inline-flex; align-items: center; gap: 8px; cursor: pointer; font-weight: 600; margin: 0; font-size: 0.88rem;">
                    <input type="checkbox" id="split_reversed" name="split_reversed" value="1" {% IF split_reversed %}checked{% ENDIF %}>
                    <i class="fa-solid fa-arrows-left-right" style="color: #7c3aed;"></i> Inverser la disposition (Texte à gauche, image à droite)
                </label>
            </div>
        </div>

        <!-- Options Appel à l'action (Bannière CTA) -->
        <div id="cta-banner-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-paper-plane" style="color: #dc2626;"></i> Bannière d'appel à l'action</h3>
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-top: 10px;">
                <div>
                    <label for="cta_btn_text">Texte du bouton</label>
                    <input type="text" id="cta_btn_text" name="cta_btn_text" value="{{ cta_btn_text }}" placeholder="Prendre contact">
                </div>
                <div>
                    <label for="cta_btn_url">Lien du bouton</label>
                    <input type="text" id="cta_btn_url" name="cta_btn_url" value="{{ cta_btn_url }}" placeholder="/contact">
                </div>
            </div>

            <label for="cta_image" style="margin-top: 12px;">Image de fond (optionnelle)</label>
            <div style="display: flex; gap: 10px; align-items: center;">
                <img id="thumb_cta_image" src="{{ cta_image }}" alt="Aperçu" style="width: 44px; height: 44px; object-fit: cover; border-radius: 8px; border: 1px solid var(--cb-border, #cbd5e1); display: {% IF cta_image %}block{% ELSE %}none{% ENDIF %};" />
                <input type="text" id="cta_image" name="cta_image" value="{{ cta_image }}" placeholder="/data/media/cta-bg.jpg" style="flex: 1;" oninput="updateThumb(this, 'thumb_cta_image')" onchange="updateThumb(this, 'thumb_cta_image')">
                {{ filemanagerDisplayManagerButton("cta_image", "Médiathèque") }}
            </div>

            <div style="margin-top: 12px; padding: 10px 14px; background: var(--cb-bg-alt, #f8fafc); border: 1px solid var(--cb-border, #e2e8f0); border-radius: 8px;">
                <label style="display: inline-flex; align-items: center; gap: 8px; cursor: pointer; font-weight: 600; margin: 0; font-size: 0.88rem;">
                    <input type="checkbox" id="cta_parallax" name="cta_parallax" value="1" {% IF cta_parallax %}checked{% ENDIF %}>
                    <i class="fa-solid fa-water" style="color: #0284c7;"></i> Effet Parallaxe au défilement
                </label>
            </div>
        </div>

        <!-- Options Éléments structurés (Stats, Steps, Tarifs, Témoignages, FAQ, Contact) -->
        <div id="items-options" class="form-section-panel" style="display: none; background: var(--mu-card-background-color, #fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-cubes-stacked" style="color: #2563eb;"></i> Éléments de la section (JSON structuré)</h3>
            <p style="color: var(--adm-text-muted); font-size: 0.85rem;">Personnalisez les éléments (chiffres, étapes, cartes de tarifs, témoignages, questions/réponses ou coordonnées) :</p>
            <textarea id="items_json" name="items_json" rows="8" style="font-family: monospace; font-size: 0.85rem;">{{ items_json }}</textarea>
        </div>

        </div><!-- /.hb-edit-tab-pane (content) -->

        <div class="hb-edit-sticky-save">
            <button type="submit" class="button primary">
                <i class="fa-regular fa-floppy-disk"></i> Enregistrer les modifications
            </button>
            <a href="{{ back_link }}" class="button secondary">Annuler</a>
        </div>
    </form>
        </div><!-- /.hb-edit-form-col -->

        <aside class="hb-edit-preview-col" aria-label="Aperçu temps réel de la section">
            <div class="hb-edit-preview-toolbar">
                <span class="hb-edit-preview-title">
                    <i class="fa-solid fa-eye" style="color: var(--mu-primary);"></i> Aperçu de la page en direct
                </span>
                <div class="hb-edit-device-group">
                    <button type="button" class="hb-edit-device-btn is-active" data-hb-device="desktop" title="Bureau (1280px)"><i class="fa-solid fa-desktop"></i></button>
                    <button type="button" class="hb-edit-device-btn" data-hb-device="tablet" title="Tablette (768px)"><i class="fa-solid fa-tablet-screen-button"></i></button>
                    <button type="button" class="hb-edit-device-btn" data-hb-device="mobile" title="Mobile (390px)"><i class="fa-solid fa-mobile-screen"></i></button>
                    <button type="button" class="hb-edit-device-btn" id="hbEditPreviewRefresh" title="Actualiser l'aperçu"><i class="fa-solid fa-rotate"></i></button>
                    <a href="{{ siteHomeUrl }}" target="_blank" rel="noopener" class="hb-edit-device-btn" title="Ouvrir dans un nouvel onglet"><i class="fa-solid fa-arrow-up-right-from-square"></i></a>
                </div>
            </div>
            <div class="hb-edit-frame-wrap" id="hbEditPreviewWrap" data-device="desktop">
                <iframe id="hbEditPreviewFrame" class="hb-edit-frame" src="{{ previewUrl }}" title="Aperçu en temps réel"></iframe>
            </div>
        </aside>
    </div><!-- /.hb-edit-studio -->
</section>

<script>
document.addEventListener('DOMContentLoaded', function() {
    function updateOptions() {
        var type = document.getElementById('type').value;
        document.querySelectorAll('.form-section-panel').forEach(function(el) { el.style.display = 'none'; });
        var panels = {
            'hero': 'hero-options',
            'columns': 'columns-options',
            'searchmaps_map': 'searchmaps-options',
            'prordv_cta': 'prordv-options',
            'button': 'button-options',
            'table': 'table-options',
            'form': 'form-options',
            'image': 'image-options',
            'latest_articles': 'latest-articles-options',
            'latest_sondages': 'latest-sondages-options',
            'guestbook_cta': 'guestbook-options',
            'split_about': 'split-about-options',
            'cta_banner': 'cta-banner-options',
            'stats': 'items-options',
            'steps': 'items-options',
            'testimonials': 'items-options',
            'pricing': 'items-options',
            'faq': 'items-options',
            'contact_info': 'items-options',
            'container': 'container-options'
        };
        if (panels[type]) {
            var el = document.getElementById(panels[type]);
            if (el) el.style.display = 'block';
        }
    }
    document.getElementById('type').addEventListener('change', updateOptions);
    updateOptions();

    // --- Constructeur visuel de blocs enfants pour Grille / Conteneur Libre ---
    (function initContainerChildrenBuilder() {
        var listEl = document.getElementById('hb-children-list');
        var hiddenEl = document.getElementById('children_json');
        var selectEl = document.getElementById('hb-add-child-type');
        var addBtn = document.getElementById('hb-add-child-btn');
        if (!listEl || !hiddenEl || !selectEl || !addBtn) return;

        var childTypes = {};
        try { childTypes = {{ childBlockTypesJson|raw }}; } catch (e) { childTypes = {}; }
        Object.keys(childTypes).forEach(function(k) {
            var opt = document.createElement('option');
            opt.value = k;
            opt.textContent = childTypes[k] + ' (' + k + ')';
            selectEl.appendChild(opt);
        });

        var children = [];
        try { children = JSON.parse(hiddenEl.value || '[]'); } catch (e) { children = []; }
        if (!Array.isArray(children)) children = [];

        function syncHidden() {
            hiddenEl.value = JSON.stringify(children);
        }

        function esc(s) {
            return String(s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
        }

        function renderChildren() {
            listEl.innerHTML = '';
            if (!children.length) {
                listEl.innerHTML = '<div style="padding:14px;border:1px dashed var(--adm-border);border-radius:8px;color:var(--adm-text-muted);text-align:center;">Aucun bloc dans cette grille. Sélectionnez un bloc ci-dessus (ex : Agenda, Météo, Carte Interactive…) puis cliquez sur « Ajouter ».</div>';
                syncHidden();
                return;
            }
            children.forEach(function(ch, idx) {
                var card = document.createElement('div');
                card.style.cssText = 'border:1px solid var(--adm-border);border-radius:8px;padding:12px;background:var(--mu-background-color, #f8fafc);';
                var typeLabel = childTypes[ch.type] || ch.type;
                var animType = (ch.styles && ch.styles.animation && ch.styles.animation.type) ? ch.styles.animation.type : 'none';
                var optCount = (ch.options && ch.options.count !== undefined) ? ch.options.count : '';
                var optFilter = (ch.options && ch.options.filter_query !== undefined) ? ch.options.filter_query : '';
                card.innerHTML =
                    '<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:8px;">' +
                        '<strong>Colonne ' + (idx + 1) + ' — ' + esc(typeLabel) + '</strong>' +
                        '<div style="display:flex;gap:6px;">' +
                            '<button type="button" class="button secondary" data-act="up" data-idx="' + idx + '" style="padding:3px 8px;font-size:0.8rem;" title="Monter"><i class="fa-solid fa-arrow-up"></i></button>' +
                            '<button type="button" class="button secondary" data-act="down" data-idx="' + idx + '" style="padding:3px 8px;font-size:0.8rem;" title="Descendre"><i class="fa-solid fa-arrow-down"></i></button>' +
                            '<button type="button" class="button secondary" data-act="del" data-idx="' + idx + '" style="padding:3px 8px;font-size:0.8rem;color:#dc2626;" title="Retirer"><i class="fa-solid fa-trash"></i></button>' +
                        '</div>' +
                    '</div>' +
                    '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:8px;">' +
                        '<div><label style="font-size:0.8rem;">Titre du bloc</label><input type="text" data-field="title" data-idx="' + idx + '" value="' + esc(ch.title) + '" style="margin:0;"></div>' +
                        '<div><label style="font-size:0.8rem;">Animation</label><select data-field="anim" data-idx="' + idx + '" style="margin:0;">' +
                            '<option value="none"' + (animType === 'none' ? ' selected' : '') + '>Aucune</option>' +
                            '<option value="fade-in-up"' + (animType === 'fade-in-up' ? ' selected' : '') + '>Fade In Up</option>' +
                            '<option value="fade-in-left"' + (animType === 'fade-in-left' ? ' selected' : '') + '>Slide Left</option>' +
                            '<option value="fade-in-right"' + (animType === 'fade-in-right' ? ' selected' : '') + '>Slide Right</option>' +
                            '<option value="zoom-in"' + (animType === 'zoom-in' ? ' selected' : '') + '>Zoom In</option>' +
                            '<option value="flip-up"' + (animType === 'flip-up' ? ' selected' : '') + '>Flip Up</option>' +
                        '</select></div>' +
                        '<div><label style="font-size:0.8rem;">Nb éléments (optionnel)</label><input type="number" min="1" max="50" data-field="count" data-idx="' + idx + '" value="' + esc(optCount) + '" placeholder="ex: 4" style="margin:0;"></div>' +
                        '<div><label style="font-size:0.8rem;">Filtre / Mot-clé (carte/flux)</label><input type="text" data-field="filter_query" data-idx="' + idx + '" value="' + esc(optFilter) + '" placeholder="ex: pharmacie" style="margin:0;"></div>' +
                    '</div>';
                listEl.appendChild(card);
            });
            syncHidden();
        }

        listEl.addEventListener('click', function(e) {
            var btn = e.target.closest('button[data-act]');
            if (!btn) return;
            var idx = parseInt(btn.getAttribute('data-idx'), 10);
            var act = btn.getAttribute('data-act');
            if (act === 'del') {
                children.splice(idx, 1);
            } else if (act === 'up' && idx > 0) {
                var tmp = children[idx - 1]; children[idx - 1] = children[idx]; children[idx] = tmp;
            } else if (act === 'down' && idx < children.length - 1) {
                var tmp2 = children[idx + 1]; children[idx + 1] = children[idx]; children[idx] = tmp2;
            }
            renderChildren();
        });

        function handleFieldChange(e) {
            var inp = e.target;
            var idx = parseInt(inp.getAttribute('data-idx'), 10);
            var field = inp.getAttribute('data-field');
            if (isNaN(idx) || !children[idx]) return;
            if (field === 'title') {
                children[idx].title = inp.value;
                children[idx].options = children[idx].options || {};
                children[idx].options.title = inp.value;
            } else if (field === 'anim') {
                children[idx].styles = children[idx].styles || { surface: 'seamless' };
                children[idx].styles.animation = { type: inp.value, delay: (idx * 0.15) + 's', duration: '0.7s' };
            } else if (field === 'count') {
                children[idx].options = children[idx].options || {};
                if (inp.value !== '') children[idx].options.count = parseInt(inp.value, 10);
                else delete children[idx].options.count;
            } else if (field === 'filter_query') {
                children[idx].options = children[idx].options || {};
                children[idx].options.filter_query = inp.value;
            }
            syncHidden();
        }
        listEl.addEventListener('input', handleFieldChange);
        listEl.addEventListener('change', handleFieldChange);

        addBtn.addEventListener('click', function() {
            var t = selectEl.value;
            if (!t) return;
            children.push({
                id: 'child_' + Date.now() + '_' + Math.floor(Math.random() * 1000),
                type: t,
                title: childTypes[t] || t,
                content: '',
                order: children.length + 1,
                active: true,
                styles: { surface: 'seamless', animation: { type: 'fade-in-up', delay: '0s', duration: '0.7s' } },
                options: { title: childTypes[t] || t }
            });
            renderChildren();
        });

        renderChildren();
    })();

    window.updateThumb = function(input, thumbId) {
        var thumb = document.getElementById(thumbId);
        if (!thumb) return;
        var val = input.value.trim();
        if (val) {
            thumb.src = val;
            thumb.style.display = 'block';
        } else {
            thumb.style.display = 'none';
        }
    };

    // TinyMCE Form Sync and Toggle
    var form = document.querySelector('form');
    if (form) {
        form.addEventListener('submit', function() {
            if (typeof tinymce !== 'undefined') {
                tinymce.triggerSave();
            }
        });
    }

    var toggleEditorBtn = document.getElementById('btn-toggle-editor');
    if (toggleEditorBtn) {
        toggleEditorBtn.addEventListener('click', function(e) {
            e.preventDefault();
            if (typeof tinymce !== 'undefined') {
                var ed = tinymce.get('content');
                if (ed) {
                    ed.save();
                    ed.remove();
                    toggleEditorBtn.innerHTML = '<i class="fa-solid fa-pen-nib"></i> Activer Éditeur Visuel';
                } else {
                    tinymce.init({
                        selector: '#content',
                        license_key: 'gpl',
                        language: 'fr_FR',
                        plugins: 'autoresize link image media lists code table',
                        toolbar: 'blocks | bold italic underline | bullist numlist | link image | code'
                    });
                    toggleEditorBtn.innerHTML = '<i class="fa-solid fa-code"></i> Mode Code HTML';
                }
            }
        });
    }

    // =========================================================================
    // APERÇU TEMPS RÉEL PERMANENT + GLISSER-DÉPOSER DES BOUTONS & ÉLÉMENTS
    // =========================================================================
    (function initLivePreviewAndDragDrop() {
        var previewFrame = document.getElementById('hbEditPreviewFrame');
        var previewWrap = document.getElementById('hbEditPreviewWrap');
        var editForm = document.getElementById('hbEditForm');
        var statusPill = document.getElementById('hbLiveStatus');
        var statusText = document.getElementById('hbLiveStatusText');
        var coordsBadge = document.getElementById('hbBtnCoordsBadge');
        var previewBlockUrl = '{{ previewBlockUrl }}';
        if (!previewFrame || !previewWrap || !editForm) return;

        var inpBlockId = document.getElementById('hb_block_id');
        var inpAlign = document.getElementById('hb_btn_align');
        var inpOrder = document.getElementById('hb_btn_order');
        var inpOffX = document.getElementById('hb_btn_offset_x');
        var inpOffY = document.getElementById('hb_btn_offset_y');
        var inpElOrder = document.getElementById('hb_elements_order');

        var currentDevice = 'desktop';
        var debounceTimer = null;
        var hasScrolledOnce = false;
        var activeController = null;

        function setStatus(syncing, text) {
            if (statusPill) statusPill.classList.toggle('is-syncing', !!syncing);
            if (statusText) statusText.textContent = text;
        }

        function updateCoordsBadge() {
            if (!coordsBadge) return;
            var x = parseInt(inpOffX ? inpOffX.value : '0', 10) || 0;
            var y = parseInt(inpOffY ? inpOffY.value : '0', 10) || 0;
            coordsBadge.textContent = 'x: ' + x + 'px · y: ' + y + 'px';
            document.querySelectorAll('[data-hb-align]').forEach(function(b) {
                b.classList.toggle('is-active', inpAlign && b.getAttribute('data-hb-align') === inpAlign.value);
            });
        }
        updateCoordsBadge();

        function updatePreviewScale() {
            var wrapW = previewWrap.clientWidth || 700;
            var wrapH = previewWrap.clientHeight || 600;
            var targetW = currentDevice === 'mobile' ? 390 : (currentDevice === 'tablet' ? 768 : 1280);
            var scale = Math.min(1, wrapW / targetW);
            previewFrame.style.width = targetW + 'px';
            previewFrame.style.height = Math.round(wrapH / scale) + 'px';
            previewFrame.style.transform = 'scale(' + scale + ')';
            previewFrame.style.marginLeft = scale < 1 ? '0px' : Math.max(0, Math.floor((wrapW - targetW) / 2)) + 'px';
        }
        window.addEventListener('resize', updatePreviewScale);
        updatePreviewScale();

        document.querySelectorAll('[data-hb-device]').forEach(function(btn) {
            btn.addEventListener('click', function() {
                currentDevice = btn.getAttribute('data-hb-device') || 'desktop';
                document.querySelectorAll('[data-hb-device]').forEach(function(b) {
                    b.classList.toggle('is-active', b === btn);
                });
                updatePreviewScale();
            });
        });

        var refreshBtn = document.getElementById('hbEditPreviewRefresh');
        if (refreshBtn) {
            refreshBtn.addEventListener('click', function() {
                requestLiveRender(true);
            });
        }

        document.querySelectorAll('[data-hb-align]').forEach(function(btn) {
            btn.addEventListener('click', function() {
                if (!inpAlign) return;
                var val = btn.getAttribute('data-hb-align') || '';
                inpAlign.value = (inpAlign.value === val) ? '' : val;
                updateCoordsBadge();
                requestLiveRender(true);
            });
        });

        var swapBtn = document.getElementById('hbBtnSwapOrder');
        if (swapBtn) {
            swapBtn.addEventListener('click', function() {
                if (!inpOrder) return;
                inpOrder.value = (inpOrder.value === '2,1') ? '1,2' : '2,1';
                requestLiveRender(true);
            });
        }

        var resetBtn = document.getElementById('hbBtnResetPos');
        if (resetBtn) {
            resetBtn.addEventListener('click', function() {
                if (inpAlign) inpAlign.value = '';
                if (inpOrder) inpOrder.value = '1,2';
                if (inpOffX) inpOffX.value = '0';
                if (inpOffY) inpOffY.value = '0';
                if (inpElOrder) inpElOrder.value = '';
                updateCoordsBadge();
                requestLiveRender(true);
            });
        }

        function getTargetBlockEl(doc) {
            var id = inpBlockId ? inpBlockId.value.trim() : '';
            if (id) {
                var el = doc.getElementById('block-' + id);
                if (el) return el;
            }
            return doc.getElementById('block-preview_new');
        }

        function injectCanvasStyles(doc) {
            if (doc.getElementById('hb-edit-canvas-css')) return;
            var st = doc.createElement('style');
            st.id = 'hb-edit-canvas-css';
            st.textContent =
                '.hb-editing-focus{outline:2px dashed #0ea5e9;outline-offset:4px;position:relative;}' +
                '.hb-editing-focus [data-hb-draggable="button"]{cursor:grab;position:relative;user-select:none;transition:box-shadow .15s;}' +
                '.hb-editing-focus [data-hb-draggable="button"]:hover{box-shadow:0 0 0 3px rgba(14,165,233,.45);}' +
                '.hb-editing-focus [data-hb-draggable="button"].hb-is-dragging{cursor:grabbing;box-shadow:0 10px 24px rgba(14,165,233,.4);}' +
                '.hb-editing-focus [data-hb-el]{position:relative;}' +
                '.hb-el-handle{position:absolute;top:-10px;right:4px;z-index:20;display:inline-flex;gap:2px;opacity:0;transition:opacity .15s;background:rgba(15,23,42,.86);color:#fff;border-radius:6px;padding:2px 4px;font-size:11px;line-height:1;}' +
                '.hb-editing-focus [data-hb-el]:hover > .hb-el-handle{opacity:1;}' +
                '.hb-el-handle button{background:transparent;border:0;color:#fff;cursor:pointer;padding:2px 5px;font-size:11px;border-radius:4px;}' +
                '.hb-el-handle button:hover{background:rgba(14,165,233,.5);}' +
                '.hb-drag-ghost-tip{position:fixed;z-index:9999;pointer-events:none;background:#0f172a;color:#fff;font-size:11px;font-family:monospace;padding:3px 7px;border-radius:6px;box-shadow:0 4px 12px rgba(0,0,0,.3);}';
            doc.head.appendChild(st);
        }

        function bindInteractiveCanvas() {
            var doc;
            try { doc = previewFrame.contentDocument || previewFrame.contentWindow.document; } catch (e) { return; }
            if (!doc || !doc.body) return;
            injectCanvasStyles(doc);

            var blockEl = getTargetBlockEl(doc);
            if (!blockEl) return;

            doc.querySelectorAll('.hb-editing-focus').forEach(function(el) { el.classList.remove('hb-editing-focus'); });
            blockEl.classList.add('hb-editing-focus');

            if (!hasScrolledOnce) {
                hasScrolledOnce = true;
                try { blockEl.scrollIntoView({ behavior: 'smooth', block: 'center' }); } catch (e) {}
            }

            // Neutraliser les clics sur liens dans l'aperçu
            blockEl.querySelectorAll('a').forEach(function(a) {
                if (a.dataset.hbLinkBound) return;
                a.dataset.hbLinkBound = '1';
                a.addEventListener('click', function(e) { e.preventDefault(); });
            });

            // 1. Poignées ↑ / ↓ sur chaque élément interne ([data-hb-el]) pour réordonner (ex: boutons au-dessus du texte)
            var elNodes = Array.prototype.slice.call(blockEl.querySelectorAll('[data-hb-el]'));
            if (elNodes.length > 1) {
                elNodes.forEach(function(el) {
                    if (el.querySelector(':scope > .hb-el-handle')) return;
                    var handle = doc.createElement('span');
                    handle.className = 'hb-el-handle';
                    var upBtn = doc.createElement('button');
                    upBtn.type = 'button';
                    upBtn.title = 'Monter cet élément';
                    upBtn.textContent = '↑';
                    var downBtn = doc.createElement('button');
                    downBtn.type = 'button';
                    downBtn.title = 'Descendre cet élément';
                    downBtn.textContent = '↓';

                    function moveEl(dir) {
                        var parent = el.parentNode;
                        if (!parent) return;
                        var siblings = Array.prototype.slice.call(parent.children).filter(function(c) { return c.hasAttribute('data-hb-el'); });
                        var idx = siblings.indexOf(el);
                        var targetIdx = idx + dir;
                        if (targetIdx < 0 || targetIdx >= siblings.length) return;
                        if (dir < 0) parent.insertBefore(el, siblings[targetIdx]);
                        else parent.insertBefore(siblings[targetIdx], el);
                        var newOrder = Array.prototype.slice.call(parent.children)
                            .filter(function(c) { return c.hasAttribute('data-hb-el'); })
                            .map(function(c) { return c.getAttribute('data-hb-el'); });
                        if (inpElOrder) inpElOrder.value = newOrder.join(',');
                        setStatus(false, 'Ordre des éléments mis à jour');
                    }

                    upBtn.addEventListener('click', function(e) { e.preventDefault(); e.stopPropagation(); moveEl(-1); });
                    downBtn.addEventListener('click', function(e) { e.preventDefault(); e.stopPropagation(); moveEl(1); });
                    handle.appendChild(upBtn);
                    handle.appendChild(downBtn);
                    el.appendChild(handle);
                });
            }

            // 2. Glisser-déposer direct des boutons à la souris (placement X/Y libre + swap bouton 1 ↔ 2)
            var btnGroup = blockEl.querySelector('[data-hb-btn-group="1"]');
            var buttons = blockEl.querySelectorAll('[data-hb-draggable="button"]');
            if (btnGroup && buttons.length > 0 && !btnGroup.dataset.hbDragBound) {
                btnGroup.dataset.hbDragBound = '1';
                buttons.forEach(function(btn) {
                    btn.addEventListener('mousedown', function(e) {
                        if (e.button !== 0) return;
                        e.preventDefault();
                        e.stopPropagation();

                        var startX = e.clientX;
                        var startY = e.clientY;
                        var origX = parseInt(inpOffX ? inpOffX.value : '0', 10) || 0;
                        var origY = parseInt(inpOffY ? inpOffY.value : '0', 10) || 0;
                        var moved = false;

                        btn.classList.add('hb-is-dragging');
                        var tip = doc.createElement('div');
                        tip.className = 'hb-drag-ghost-tip';
                        tip.textContent = 'x: ' + origX + 'px · y: ' + origY + 'px';
                        doc.body.appendChild(tip);

                        function onMove(ev) {
                            var dx = Math.round(ev.clientX - startX);
                            var dy = Math.round(ev.clientY - startY);
                            if (Math.abs(dx) > 2 || Math.abs(dy) > 2) moved = true;
                            var nx = Math.max(-320, Math.min(320, origX + dx));
                            var ny = Math.max(-120, Math.min(120, origY + dy));
                            // Aimantation douce à 0px
                            if (Math.abs(nx) <= 8) nx = 0;
                            if (Math.abs(ny) <= 8) ny = 0;

                            btnGroup.classList.add('hb-btn-positioned');
                            btnGroup.style.setProperty('--hb-btn-x', nx + 'px');
                            btnGroup.style.setProperty('--hb-btn-y', ny + 'px');
                            if (inpOffX) inpOffX.value = String(nx);
                            if (inpOffY) inpOffY.value = String(ny);
                            updateCoordsBadge();

                            tip.textContent = 'x: ' + nx + 'px · y: ' + ny + 'px';
                            tip.style.left = (ev.clientX + 14) + 'px';
                            tip.style.top = (ev.clientY - 26) + 'px';
                        }

                        function onUp(ev) {
                            doc.removeEventListener('mousemove', onMove);
                            doc.removeEventListener('mouseup', onUp);
                            btn.classList.remove('hb-is-dragging');
                            if (tip && tip.parentNode) tip.parentNode.removeChild(tip);

                            // Vérifier si relâché sur un autre bouton → inversion bouton 1 ↔ 2
                            var siblings = Array.prototype.slice.call(btnGroup.querySelectorAll('[data-hb-draggable="button"]'));
                            if (moved && siblings.length === 2) {
                                var other = siblings[0] === btn ? siblings[1] : siblings[0];
                                var rect = other.getBoundingClientRect();
                                if (ev.clientX >= rect.left && ev.clientX <= rect.right && ev.clientY >= rect.top && ev.clientY <= rect.bottom) {
                                    if (inpOrder) inpOrder.value = (inpOrder.value === '2,1') ? '1,2' : '2,1';
                                    if (inpOffX) inpOffX.value = String(origX);
                                    if (inpOffY) inpOffY.value = String(origY);
                                    updateCoordsBadge();
                                    requestLiveRender(true);
                                    return;
                                }
                            }
                            if (moved) {
                                setStatus(false, 'Position du bouton ajustée (pensez à enregistrer)');
                            }
                        }

                        doc.addEventListener('mousemove', onMove);
                        doc.addEventListener('mouseup', onUp);
                    });
                });
            }
        }

        function requestLiveRender(immediate) {
            clearTimeout(debounceTimer);
            debounceTimer = setTimeout(function() {
                if (typeof tinymce !== 'undefined') {
                    try { tinymce.triggerSave(); } catch (e) {}
                }
                if (activeController && typeof activeController.abort === 'function') {
                    activeController.abort();
                }
                activeController = typeof AbortController !== 'undefined' ? new AbortController() : null;

                setStatus(true, 'Mise à jour…');
                var fd = new FormData(editForm);

                fetch(previewBlockUrl, {
                    method: 'POST',
                    body: fd,
                    signal: activeController ? activeController.signal : undefined,
                    headers: { 'X-Requested-With': 'XMLHttpRequest' }
                })
                .then(function(r) { return r.json(); })
                .then(function(res) {
                    if (!res || !res.success || !res.html) {
                        setStatus(false, 'Aperçu indisponible');
                        return;
                    }
                    var doc;
                    try { doc = previewFrame.contentDocument || previewFrame.contentWindow.document; } catch (e) { return; }
                    if (!doc || !doc.body) return;

                    var tmp = doc.createElement('div');
                    tmp.innerHTML = res.html;
                    var newBlock = tmp.querySelector('.homepage-block');
                    var newStyle = tmp.querySelector('style');
                    if (!newBlock) return;

                    var existing = getTargetBlockEl(doc);
                    if (existing) {
                        var prev = existing.previousElementSibling;
                        if (prev && prev.tagName === 'STYLE' && prev.textContent.indexOf('#' + existing.id) !== -1) {
                            prev.remove();
                        }
                        if (newStyle) existing.parentNode.insertBefore(newStyle, existing);
                        existing.parentNode.replaceChild(newBlock, existing);
                    } else {
                        var host = doc.querySelector('.homebuilder-stack, main, #main, body');
                        if (host) {
                            if (newStyle) host.appendChild(newStyle);
                            host.appendChild(newBlock);
                        }
                    }

                    if (newBlock.hasAttribute('data-hb-anim')) {
                        requestAnimationFrame(function() {
                            setTimeout(function() { newBlock.classList.add('hb-in-view'); }, 25);
                        });
                    }
                    bindInteractiveCanvas();
                    setStatus(false, 'Aperçu synchronisé');
                })
                .catch(function(err) {
                    if (err && err.name === 'AbortError') return;
                    setStatus(false, 'Aperçu temps réel actif');
                });
            }, immediate ? 20 : 220);
        }

        previewFrame.addEventListener('load', function() {
            updatePreviewScale();
            bindInteractiveCanvas();
            if (!inpBlockId || !inpBlockId.value.trim()) {
                requestLiveRender(true);
            }
        });

        editForm.addEventListener('input', function() { requestLiveRender(false); });
        editForm.addEventListener('change', function() { requestLiveRender(false); });

        // Brancher aussi TinyMCE dès qu'il est initialisé
        var tinyPoll = 0;
        var tinyInterval = setInterval(function() {
            tinyPoll++;
            if (typeof tinymce !== 'undefined' && tinymce.get('content')) {
                var ed = tinymce.get('content');
                ed.on('input change keyup undo redo', function() { requestLiveRender(false); });
                clearInterval(tinyInterval);
            }
            if (tinyPoll > 25) clearInterval(tinyInterval);
        }, 300);
    })();
});
</script>
<style>
.hb-edit-tabs-bar { display: flex; gap: 6px; padding: 6px; margin-bottom: 14px; border-radius: 10px; background: var(--section-bg, var(--mu-card-background-color)); border: 1px solid var(--mu-border-color); }
.hb-edit-tab-btn { flex: 1 1 0; display: inline-flex; align-items: center; justify-content: center; gap: 7px; padding: 9px 10px; border-radius: 8px; border: 0; background: transparent; color: var(--mu-muted-color); font-size: 0.86rem; font-weight: 600; cursor: pointer; transition: background .15s, color .15s; }
.hb-edit-tab-btn.is-active { background: var(--mu-primary); color: var(--mu-primary-inverse, #fff); }
.hb-tab-count { display: inline-flex; align-items: center; justify-content: center; min-width: 20px; height: 20px; padding: 0 5px; border-radius: 999px; font-size: 0.72rem; background: rgba(255,255,255,0.22); }
.hb-edit-tab-pane { display: none; }
.hb-edit-tab-pane.is-active { display: block; }
.hb-edit-card { background: var(--mu-card-background-color); border: 1px solid var(--mu-border-color); border-radius: 10px; padding: 18px; margin-bottom: 16px; }
.hb-sr-select { position: absolute; width: 1px; height: 1px; opacity: 0; pointer-events: none; }
.hb-svg-choice-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(112px, 1fr)); gap: 8px; margin-top: 8px; }
.hb-svg-card { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 10px 8px; border-radius: 10px; border: 2px solid var(--mu-border-color); background: var(--mu-background-color); color: var(--mu-color); cursor: pointer; font-size: 0.76rem; font-weight: 600; text-align: center; transition: border-color .15s, transform .15s; }
.hb-svg-card svg { width: 68px; height: 40px; color: var(--mu-primary); }
.hb-svg-card i { font-size: 1.15rem; color: var(--mu-primary); }
.hb-svg-card:hover { border-color: var(--mu-primary); transform: translateY(-2px); }
.hb-svg-card.is-selected { border-color: var(--mu-primary); background: color-mix(in srgb, var(--mu-primary) 12%, var(--mu-card-background-color)); }
.hb-btn-empty-state { text-align: center; padding: 20px; border: 1px dashed var(--mu-border-color); border-radius: 10px; color: var(--mu-muted-color); font-size: 0.84rem; }
.hb-btn-builder-card { padding: 12px; border-radius: 10px; border: 1px solid var(--mu-border-color); background: var(--section-bg, var(--mu-background-color)); }
.hb-btn-builder-head { display: flex; align-items: center; gap: 8px; margin-bottom: 10px; }
.hb-btn-builder-num { font-weight: 700; font-size: 0.84rem; }
.hb-btn-pos-tag { font-size: 0.7rem; padding: 2px 7px; border-radius: 999px; background: var(--mu-card-background-color); border: 1px solid var(--mu-border-color); color: var(--mu-muted-color); }
.hb-btn-builder-actions { margin-left: auto; display: inline-flex; gap: 4px; }
.hb-mini-icon-btn { width: 26px; height: 26px; display: inline-flex; align-items: center; justify-content: center; border-radius: 6px; border: 1px solid var(--mu-border-color); background: var(--mu-card-background-color); color: var(--mu-color); cursor: pointer; font-size: 0.72rem; padding: 0; }
.hb-mini-icon-btn.is-danger { color: var(--mu-error, #dc2626); }
.hb-btn-builder-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; }
.hb-btn-builder-grid label { display: block; font-size: 0.74rem; font-weight: 600; margin-bottom: 3px; color: var(--mu-muted-color); }
.hb-btn-builder-grid input, .hb-btn-builder-grid select { margin: 0; font-size: 0.82rem; padding: 6px 8px; }
.hb-btn-blank-check { display: inline-flex; align-items: center; gap: 6px; margin-top: 8px; font-size: 0.78rem; cursor: pointer; }
/* === STUDIO PLEIN ÉCRAN À BARRE HORIZONTALE SUPÉRIEURE === */
body.evo-studio-fullscreen-active #header.adm-topbar,
body.evo-studio-fullscreen-active .adm-page-header,
body.evo-studio-fullscreen-active #alert-msg,
body.evo-studio-fullscreen-active #container > :not(#body),
body:has(section.hb-fullscreen-studio) #header.adm-topbar,
body:has(section.hb-fullscreen-studio) .adm-page-header { display: none; }
section.hb-fullscreen-studio {
    --mu-background-color: #f1f5f9;
    --mu-card-background-color: #ffffff;
    --mu-section-bg: #f8fafc;
    --mu-border-color: #e2e8f0;
    --mu-color: #0f172a;
    --mu-muted-color: #64748b;
    --mu-primary: var(--primary-color, #2563eb);
    --mu-primary-inverse: #ffffff;
    position: fixed; inset: 0; z-index: 1070; margin: 0; padding: 0; background: #f1f5f9; color: #0f172a; display: flex; flex-direction: column; overflow: hidden; border: 0; border-radius: 0;
}
section.hb-fullscreen-studio > header { display: none; }
section.hb-fullscreen-studio .hb-edit-topbar { height: 56px; flex: 0 0 56px; margin: 0; padding: 0 16px; background: #ffffff; border-bottom: 1px solid #e2e8f0; display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: nowrap; z-index: 30; }
section.hb-fullscreen-studio .hb-edit-topbar-actions { display: inline-flex; align-items: center; gap: 8px; flex-wrap: nowrap; white-space: nowrap; }
section.hb-fullscreen-studio .hb-top-horiz-menu { margin: 0; padding: 4px; border-radius: 9px; background: #f1f5f9; border: 1px solid #e2e8f0; flex: 0 1 auto; }
section.hb-fullscreen-studio .hb-top-horiz-menu .hb-edit-tab-btn { flex: 0 0 auto; padding: 6px 14px; font-size: 0.82rem; white-space: nowrap; }
section.hb-fullscreen-studio .hb-topbar-right-group { display: inline-flex; align-items: center; gap: 8px; white-space: nowrap; }
section.hb-fullscreen-studio .hb-edit-studio { position: relative; flex: 1 1 auto; display: block; height: calc(100vh - 56px); overflow: hidden; }
section.hb-fullscreen-studio .hb-edit-preview-col { position: absolute; inset: 0; height: 100%; min-height: 0; border: 0; border-radius: 0; background: #e2e8f0; z-index: 1; }
section.hb-fullscreen-studio .hb-edit-form-col { position: absolute; top: 12px; left: 12px; bottom: 12px; width: min(430px, calc(100vw - 24px)); z-index: 15; background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1; border-radius: 14px; box-shadow: 0 20px 48px rgba(15, 23, 42, 0.24); padding: 16px; overflow-y: auto; transition: transform .22s cubic-bezier(.16,1,.3,1), opacity .18s; }
section.hb-fullscreen-studio .hb-edit-card { background: #ffffff; border: 1px solid #e2e8f0; }
section.hb-fullscreen-studio .hb-svg-card { background: #f8fafc; border-color: #e2e8f0; color: #0f172a; }
section.hb-fullscreen-studio .hb-svg-card.is-selected { background: #eff6ff; border-color: #2563eb; color: #1d4ed8; }
section.hb-fullscreen-studio .hb-edit-sticky-save { background: #ffffff; border-color: #cbd5e1; }
section.hb-fullscreen-studio.is-drawer-hidden .hb-edit-form-col { transform: translateX(-110%); opacity: 0; pointer-events: none; }
.hb-drawer-mini-head { display: flex; align-items: center; justify-content: space-between; padding-bottom: 10px; margin-bottom: 12px; border-bottom: 1px solid #e2e8f0; background: #ffffff; color: #0f172a; font-weight: 700; font-size: 0.86rem; }
.hb-drawer-close-btn { width: 28px; height: 28px; border-radius: 7px; border: 1px solid #cbd5e1; background: #f8fafc; color: #0f172a; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; padding: 0; }
</style>
<script src="/plugin/homebuilder/template/admin/edit-studio.js?v=20261202c" defer></script>
