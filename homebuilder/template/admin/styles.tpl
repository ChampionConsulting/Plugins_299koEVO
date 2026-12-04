<style>
html body #container #body #content_mask #content:has(.hb-studio-header),
html body #container #body #content_mask #content.homebuilder-admin {
    max-width: 100%;
    width: 100%;
    padding: 12px 20px;
    box-sizing: border-box;
    margin: 0;
}
html body #container #body:has(.hb-studio-header),
html body #container #body #content_mask:has(.hb-studio-header) {
    max-width: 100%;
    width: 100%;
}
</style>
<section class="overflow-auto">
    <header class="hb-studio-header">
        <div class="hb-header-title">
            <i class="fa-solid fa-wand-magic-sparkles"></i>
            <div>
                <h2>Studio de Design : {{ block_title }}</h2>
                <span class="hb-badge-type">Section {{ block_type }} • #block-{{ block_id }}</span>
            </div>
        </div>
        <div class="hb-header-actions">
            <a href="{{ back_link }}" class="button secondary">
                <i class="fa-solid fa-arrow-left"></i> Retour au HomeBuilder
            </a>
            <a href="{{ edit_block_link }}" class="button secondary">
                <i class="fa-solid fa-pen"></i> Modifier le contenu
            </a>
            <button type="submit" form="styles-form" class="button primary">
                <i class="fa-solid fa-floppy-disk"></i> Enregistrer les styles
            </button>
        </div>
    </header>

    <div class="hb-studio-layout">
        <!-- Colonne GAUCHE : Contrôles de style -->
        <div class="hb-studio-controls">
            <form id="styles-form" method="POST" action="{{ edit_link }}" data-block-id="{{ block_id }}" data-preview-url="{{ previewBlockUrl }}">
    {{SHOW.tokenField}}
    <input type="hidden" name="target" value="{{ currentTarget }}">
    <input type="hidden" name="buttons_json" id="hbStylesButtonsJson" value="{{ buttons_json|escape }}">

                <!-- PANNEAU 0 : PLACEMENT DES BOUTONS SUR GRILLE 3x3 -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-table-cells"></i> Placement des boutons (Grille 3 × 3)
                    </div>
                    <div class="hb-panel-body">
                        <p class="hb-grid-help">Glissez chaque bouton indépendamment dans l'une des 9 cases (Haut / Milieu / Bas × Gauche / Centre / Droite). L'alignement reste 100% responsive sur mobile.</p>
                        <div id="hbBtnGrid3x3"></div>
                        <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; margin-top:10px;">
                            <button type="button" id="hbResetBtnGrid" class="button secondary small">
                                <i class="fa-solid fa-rotate-left"></i> Réinitialiser
                            </button>
                            <a href="{{ edit_block_link }}#tab-buttons" class="button secondary small">
                                <i class="fa-solid fa-plus"></i> Gérer les boutons
                            </a>
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 1 : ARRIÈRE-PLAN -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-palette"></i> Arrière-plan
                    </div>
                    <div class="hb-panel-body">
                        <div class="hb-form-group">
                            <label for="container_backgroundType">Ambiance & Arrière-plan</label>
                            <select id="container_backgroundType" name="container_backgroundType" class="hb-select">
                                <option value="theme-default" {% IF isThemeDefault %}selected{% ENDIF %}>✨ Hérité du Thème (100% harmonieux & dark mode natif)</option>
                                <option value="card" {% IF isCard %}selected{% ENDIF %}>🗂️ Carte surélevée (.card avec bordure & ombre)</option>
                                <option value="bg-alt" {% IF isBgAlt %}selected{% ENDIF %}>🌗 Section contrastée (.bg-alt alternée)</option>
                                <option value="primary" {% IF isPrimary %}selected{% ENDIF %}>🎯 Accent de Marque (--mu-primary)</option>
                                <option value="solid" {% IF isSolid %}selected{% ENDIF %}>🎨 Couleur unie personnalisée</option>
                                <option value="gradient" {% IF isGradient %}selected{% ENDIF %}>🌈 Dégradé moderne</option>
                            </select>
                        </div>

                        <!-- Fond uni -->
                        <div id="solid-controls" class="hb-form-group" style="{% IF not isSolid %}display:none;{% ENDIF %}">
                            <label for="container_backgroundColor">Couleur de fond (Mode clair)</label>
                            <div class="hb-color-picker-wrap">
                                <input type="color" id="container_backgroundColor" name="container_backgroundColor" value="{{ styles.container.backgroundColor }}" class="hb-color-input">
                                <input type="text" id="container_backgroundColor_hex" value="{{ styles.container.backgroundColor }}" class="hb-hex-input" placeholder="#ffffff">
                            </div>
                            <label for="container_backgroundColorDark" style="margin-top: 10px; display: block; font-size: 0.85rem; opacity: 0.9;">Alternative Mode Sombre (Optionnel)</label>
                            <div class="hb-color-picker-wrap">
                                <input type="color" id="container_backgroundColorDark" name="container_backgroundColorDark" value="{{ styles.container.backgroundColorDark }}" class="hb-color-input">
                                <input type="text" id="container_backgroundColorDark_hex" value="{{ styles.container.backgroundColorDark }}" class="hb-hex-input" placeholder="#1e293b">
                            </div>
                        </div>

                        <!-- Fond dégradé -->
                        <div id="gradient-controls" class="hb-gradient-grid" style="{% IF not isGradient %}display:none;{% ENDIF %}">
                            <div class="hb-form-group">
                                <label for="container_gradientStart">Couleur départ</label>
                                <div class="hb-color-picker-wrap">
                                    <input type="color" id="container_gradientStart" name="container_gradientStart" value="{{ styles.container.gradientStart }}" class="hb-color-input">
                                    <input type="text" id="container_gradientStart_hex" value="{{ styles.container.gradientStart }}" class="hb-hex-input" placeholder="#ffffff">
                                </div>
                            </div>
                            <div class="hb-form-group">
                                <label for="container_gradientEnd">Couleur arrivée</label>
                                <div class="hb-color-picker-wrap">
                                    <input type="color" id="container_gradientEnd" name="container_gradientEnd" value="{{ styles.container.gradientEnd }}" class="hb-color-input">
                                    <input type="text" id="container_gradientEnd_hex" value="{{ styles.container.gradientEnd }}" class="hb-hex-input" placeholder="#f0f0f0">
                                </div>
                            </div>
                            <div class="hb-form-group" style="grid-column: 1 / -1;">
                                <label for="container_gradientDirection">Direction</label>
                                <select id="container_gradientDirection" name="container_gradientDirection" class="hb-select">
                                    <option value="to bottom" {% IF gradToBottom %}selected{% ENDIF %}>Vers le bas ↓</option>
                                    <option value="to right" {% IF gradToRight %}selected{% ENDIF %}>Vers la droite →</option>
                                    <option value="to top" {% IF gradToTop %}selected{% ENDIF %}>Vers le haut ↑</option>
                                    <option value="to left" {% IF gradToLeft %}selected{% ENDIF %}>Vers la gauche ←</option>
                                    <option value="45deg" {% IF grad45deg %}selected{% ENDIF %}>Diagonale 45° ↗</option>
                                    <option value="135deg" {% IF grad135deg %}selected{% ENDIF %}>Diagonale 135° ↘</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 2 : ESPACEMENTS & GÉOMÉTRIE -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-maximize"></i> Espacements & Forme
                    </div>
                    <div class="hb-panel-body">
                        <div class="hb-form-group">
                            <div class="hb-label-with-presets">
                                <label for="container_padding">Padding intérieur</label>
                                <div class="hb-preset-chips">
                                    <button type="button" class="hb-chip" data-set-input="container_padding" data-val="15px">15px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_padding" data-val="30px 20px">30px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_padding" data-val="50px 24px">50px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_padding" data-val="80px 30px">80px</button>
                                </div>
                            </div>
                            <input type="text" id="container_padding" name="container_padding" value="{{ styles.container.padding }}" placeholder="30px 20px" class="hb-text-input">
                        </div>

                        <div class="hb-form-group">
                            <div class="hb-label-with-presets">
                                <label for="container_borderRadius">Rayon d'arrondi (coins)</label>
                                <div class="hb-preset-chips">
                                    <button type="button" class="hb-chip" data-set-input="container_borderRadius" data-val="0px">0</button>
                                    <button type="button" class="hb-chip" data-set-input="container_borderRadius" data-val="8px">8px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_borderRadius" data-val="16px">16px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_borderRadius" data-val="28px">28px</button>
                                </div>
                            </div>
                            <input type="text" id="container_borderRadius" name="container_borderRadius" value="{{ styles.container.borderRadius }}" placeholder="12px" class="hb-text-input">
                        </div>

                        <div class="hb-form-group">
                            <div class="hb-label-with-presets">
                                <label for="container_margin">Marge extérieure</label>
                                <div class="hb-preset-chips">
                                    <button type="button" class="hb-chip" data-set-input="container_margin" data-val="0px">0</button>
                                    <button type="button" class="hb-chip" data-set-input="container_margin" data-val="20px 0">20px</button>
                                    <button type="button" class="hb-chip" data-set-input="container_margin" data-val="40px 0">40px</button>
                                </div>
                            </div>
                            <input type="text" id="container_margin" name="container_margin" value="{{ styles.container.margin }}" placeholder="20px 0" class="hb-text-input">
                        </div>

                        <div class="hb-form-group">
                            <div class="hb-label-with-presets">
                                <label for="container_border">Bordure</label>
                                <div class="hb-preset-chips">
                                    <button type="button" class="hb-chip" data-set-input="container_border" data-val="none">Aucune</button>
                                    <button type="button" class="hb-chip" data-set-input="container_border" data-val="1px solid rgba(0,0,0,0.08)">Fine</button>
                                    <button type="button" class="hb-chip" data-set-input="container_border" data-val="2px solid var(--mu-primary, #0ea5e9)">Accent</button>
                                </div>
                            </div>
                            <input type="text" id="container_border" name="container_border" value="{{ styles.container.border }}" placeholder="1px solid rgba(0,0,0,0.08)" class="hb-text-input">
                        </div>

                        <div class="hb-form-group">
                            <div class="hb-label-with-presets">
                                <label for="container_boxShadow">Ombre portée</label>
                                <div class="hb-preset-chips">
                                    <button type="button" class="hb-chip" data-set-input="container_boxShadow" data-val="none">Aucune</button>
                                    <button type="button" class="hb-chip" data-set-input="container_boxShadow" data-val="0 4px 15px rgba(0,0,0,0.05)">Douce</button>
                                    <button type="button" class="hb-chip" data-set-input="container_boxShadow" data-val="0 10px 30px rgba(0,0,0,0.12)">Prononcée</button>
                                </div>
                            </div>
                            <input type="text" id="container_boxShadow" name="container_boxShadow" value="{{ styles.container.boxShadow }}" placeholder="0 4px 15px rgba(0,0,0,0.05)" class="hb-text-input">
                        </div>

                        <div class="hb-form-group">
                            <label for="container_maxWidth">Largeur maximale</label>
                            <input type="text" id="container_maxWidth" name="container_maxWidth" value="{{ styles.container.maxWidth }}" placeholder="100% ou 1200px" class="hb-text-input">
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 3 : TYPOGRAPHIE -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-font"></i> Typographie
                    </div>
                    <div class="hb-panel-body">
                        <!-- Titre -->
                        <div class="hb-subgroup-title">Titres (H1, H2, H3)</div>
                        <div class="hb-form-group">
                            <label for="title_color">Couleur du titre</label>
                            <div class="hb-color-picker-wrap">
                                <input type="color" id="title_color" name="title_color" value="{{ styles.title.color }}" class="hb-color-input">
                                <input type="text" id="title_color_hex" value="{{ styles.title.color }}" class="hb-hex-input" placeholder="#333333">
                            </div>
                        </div>

                        <div class="hb-field-pair">
                            <div class="hb-form-group">
                                <label for="title_fontSize">Taille</label>
                                <input type="text" id="title_fontSize" name="title_fontSize" value="{{ styles.title.fontSize }}" placeholder="28px" class="hb-text-input">
                            </div>
                            <div class="hb-form-group">
                                <label for="title_fontWeight">Graisse</label>
                                <select id="title_fontWeight" name="title_fontWeight" class="hb-select">
                                    <option value="normal" {% IF titleFontWeightNormal %}selected{% ENDIF %}>Normal (400)</option>
                                    <option value="bold" {% IF titleFontWeightBold %}selected{% ENDIF %}>Gras (700)</option>
                                    <option value="lighter" {% IF titleFontWeightLighter %}selected{% ENDIF %}>Fin (300)</option>
                                </select>
                            </div>
                        </div>

                        <div class="hb-field-pair">
                            <div class="hb-form-group">
                                <label for="title_textAlign">Alignement</label>
                                <select id="title_textAlign" name="title_textAlign" class="hb-select">
                                    <option value="left" {% IF titleTextAlignLeft %}selected{% ENDIF %}>Gauche</option>
                                    <option value="center" {% IF titleTextAlignCenter %}selected{% ENDIF %}>Centré</option>
                                    <option value="right" {% IF titleTextAlignRight %}selected{% ENDIF %}>Droite</option>
                                </select>
                            </div>
                            <div class="hb-form-group">
                                <label for="title_marginBottom">Marge basse</label>
                                <input type="text" id="title_marginBottom" name="title_marginBottom" value="{{ styles.title.marginBottom }}" placeholder="16px" class="hb-text-input">
                            </div>
                        </div>

                        <!-- Contenu texte -->
                        <div class="hb-subgroup-title" style="margin-top: 16px;">Texte et paragraphes</div>
                        <div class="hb-form-group">
                            <label for="content_color">Couleur du texte</label>
                            <div class="hb-color-picker-wrap">
                                <input type="color" id="content_color" name="content_color" value="{{ styles.content.color }}" class="hb-color-input">
                                <input type="text" id="content_color_hex" value="{{ styles.content.color }}" class="hb-hex-input" placeholder="#666666">
                            </div>
                        </div>

                        <div class="hb-field-pair">
                            <div class="hb-form-group">
                                <label for="content_fontSize">Taille texte</label>
                                <input type="text" id="content_fontSize" name="content_fontSize" value="{{ styles.content.fontSize }}" placeholder="16px" class="hb-text-input">
                            </div>
                            <div class="hb-form-group">
                                <label for="content_lineHeight">Hauteur de ligne</label>
                                <input type="text" id="content_lineHeight" name="content_lineHeight" value="{{ styles.content.lineHeight }}" placeholder="1.6" class="hb-text-input">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 4 : BOUTONS & LIENS -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-square-arrow-up-right"></i> Boutons & Liens
                    </div>
                    <div class="hb-panel-body">
                        <div class="hb-field-pair">
                            <div class="hb-form-group">
                                <label for="button_backgroundColor">Fond bouton</label>
                                <div class="hb-color-picker-wrap">
                                    <input type="color" id="button_backgroundColor" name="button_backgroundColor" value="{{ styles.button.backgroundColor }}" class="hb-color-input">
                                    <input type="text" id="button_backgroundColor_hex" value="{{ styles.button.backgroundColor }}" class="hb-hex-input" placeholder="#0ea5e9">
                                </div>
                            </div>
                            <div class="hb-form-group">
                                <label for="button_color">Texte bouton</label>
                                <div class="hb-color-picker-wrap">
                                    <input type="color" id="button_color" name="button_color" value="{{ styles.button.color }}" class="hb-color-input">
                                    <input type="text" id="button_color_hex" value="{{ styles.button.color }}" class="hb-hex-input" placeholder="#ffffff">
                                </div>
                            </div>
                        </div>

                        <div class="hb-field-pair">
                            <div class="hb-form-group">
                                <label for="button_borderRadius">Arrondi bouton</label>
                                <input type="text" id="button_borderRadius" name="button_borderRadius" value="{{ styles.button.borderRadius }}" placeholder="8px" class="hb-text-input">
                            </div>
                            <div class="hb-form-group">
                                <label for="button_padding">Padding bouton</label>
                                <input type="text" id="button_padding" name="button_padding" value="{{ styles.button.padding }}" placeholder="10px 20px" class="hb-text-input">
                            </div>
                        </div>

                        <div class="hb-form-group">
                            <label for="links_color">Couleur des liens</label>
                            <div class="hb-color-picker-wrap">
                                <input type="color" id="links_color" name="links_color" value="{{ styles.links.color }}" class="hb-color-input">
                                <input type="text" id="links_color_hex" value="{{ styles.links.color }}" class="hb-hex-input" placeholder="#0ea5e9">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 5 : PRESETS EN 1 CLIC -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-sparkles"></i> Thèmes pré-configurés (1 clic)
                    </div>
                    <div class="hb-panel-body">
                        <div class="hb-presets-grid">
                            <button type="button" class="hb-preset-card" data-preset="clean-white">
                                <span class="hb-preset-badge" style="background:#f8fafc; border:1px solid #cbd5e1;"></span>
                                <div><strong>Clair Épuré</strong><small>Fond blanc, texte sombre, ombre douce</small></div>
                            </button>
                            <button type="button" class="hb-preset-card" data-preset="dark-navy">
                                <span class="hb-preset-badge" style="background:#0f172a;"></span>
                                <div><strong>Dark Nuit</strong><small>Bleu profond, texte blanc, contrasté</small></div>
                            </button>
                            <button type="button" class="hb-preset-card" data-preset="gradient-sunset">
                                <span class="hb-preset-badge" style="background:linear-gradient(135deg, #4f46e5, #ec4899);"></span>
                                <div><strong>Vibrant Sunset</strong><small>Dégradé violet-rose moderne</small></div>
                            </button>
                            <button type="button" class="hb-preset-card" data-preset="gradient-ocean">
                                <span class="hb-preset-badge" style="background:linear-gradient(135deg, #0284c7, #0d9488);"></span>
                                <div><strong>Océan & Émeraude</strong><small>Dégradé bleu azur vers vert d'eau</small></div>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- PANNEAU 6 : ANIMATIONS AU SCROLL (STYLE SALIENT) -->
                <div class="hb-control-panel">
                    <div class="hb-panel-title">
                        <i class="fa-solid fa-play"></i> Animation d'apparition (au défilement)
                    </div>
                    <div class="hb-panel-body">
                        <div class="hb-form-group">
                            <label for="animation_type">Effet d'apparition</label>
                            <select id="animation_type" name="animation_type" class="hb-select">
                                <option value="none" {% IF animNone %}selected{% ENDIF %}>Aucune animation (fixe)</option>
                                <option value="fade-in-up" {% IF animFadeInUp %}selected{% ENDIF %}>Fondu montant doux (Fade In Up)</option>
                                <option value="fade-in-down" {% IF animFadeInDown %}selected{% ENDIF %}>Fondu descendant (Fade In Down)</option>
                                <option value="fade-in-left" {% IF animFadeInLeft %}selected{% ENDIF %}>Glissement depuis la gauche (Slide Left)</option>
                                <option value="fade-in-right" {% IF animFadeInRight %}selected{% ENDIF %}>Glissement depuis la droite (Slide Right)</option>
                                <option value="zoom-in" {% IF animZoomIn %}selected{% ENDIF %}>Zoom doux d'apparition (Zoom In)</option>
                                <option value="flip-up" {% IF animFlipUp %}selected{% ENDIF %}>Révélation 3D élégante (Flip Up)</option>
                            </select>
                        </div>

                        <div class="hb-field-pair" id="anim-timing-controls">
                            <div class="hb-form-group">
                                <label for="animation_delay">Délai d'attente</label>
                                <select id="animation_delay" name="animation_delay" class="hb-select">
                                    <option value="0s" {% IF styles.animation.delay == '0s' %}selected{% ENDIF %}>Immédiat (0s)</option>
                                    <option value="0.15s" {% IF styles.animation.delay == '0.15s' %}selected{% ENDIF %}>Court (0.15s)</option>
                                    <option value="0.3s" {% IF styles.animation.delay == '0.3s' %}selected{% ENDIF %}>Moyen (0.3s)</option>
                                    <option value="0.5s" {% IF styles.animation.delay == '0.5s' %}selected{% ENDIF %}>Long (0.5s)</option>
                                </select>
                            </div>
                            <div class="hb-form-group">
                                <label for="animation_duration">Vitesse de l'effet</label>
                                <select id="animation_duration" name="animation_duration" class="hb-select">
                                    <option value="0.4s" {% IF styles.animation.duration == '0.4s' %}selected{% ENDIF %}>Rapide (0.4s)</option>
                                    <option value="0.7s" {% IF styles.animation.duration == '0.7s' || !styles.animation.duration %}selected{% ENDIF %}>Fluide & Naturel (0.7s)</option>
                                    <option value="1s" {% IF styles.animation.duration == '1s' %}selected{% ENDIF %}>Doux & Posé (1.0s)</option>
                                </select>
                            </div>
                        </div>

                        <div style="margin-top: 10px;">
                            <button type="button" id="btn-replay-animation" class="button secondary small" style="width: 100%; justify-content: center;">
                                <i class="fa-solid fa-rotate-right"></i> Rejouer l'animation en direct
                            </button>
                        </div>
                    </div>
                </div>

                <div class="hb-submit-box">
                    <button type="submit" class="button" style="width: 100%; justify-content: center; padding: 12px;">
                        <i class="fa-solid fa-floppy-disk"></i> Enregistrer les styles
                    </button>
                </div>
            </form>
        </div>

        <!-- Colonne DROITE : Double Prévisualisation Simultanée (Bloc isolé + Page en cours de construction) -->
        <div class="hb-studio-preview-col hb-double-preview-stack" id="hbDoublePreviewCol">
            <!-- A. Aperçu isolé de la section -->
            <div class="hb-preview-card" id="hbIsoPreviewCard">
                <div class="hb-preview-toolbar">
                    <div class="hb-preview-title">
                        <span class="hb-live-dot"></span> 1. Aperçu isolé de la section
                    </div>
                    <div class="hb-device-switcher">
                        <button type="button" class="hb-device-btn active" data-width="100%" title="Ordinateur">
                            <i class="fa-solid fa-desktop"></i>
                        </button>
                        <button type="button" class="hb-device-btn" data-width="768px" title="Tablette">
                            <i class="fa-solid fa-tablet-screen-button"></i>
                        </button>
                        <button type="button" class="hb-device-btn" data-width="375px" title="Mobile">
                            <i class="fa-solid fa-mobile-screen"></i>
                        </button>
                        <button type="button" class="hb-device-btn" id="hbIsoMaxBtn" title="Agrandir / réduire cet aperçu">
                            <i class="fa-solid fa-up-right-and-down-left-from-center"></i>
                        </button>
                    </div>
                </div>

                <div class="hb-preview-viewport hb-preview-viewport-compact">
                    <div id="hb-device-canvas" style="width: 100%; transition: width 0.3s ease; margin: 0 auto;">
                        <div id="hb-rendered-block-container">
                            {{ block_html | raw }}
                        </div>
                    </div>
                </div>
            </div>

            <!-- Séparateur redimensionnable à la souris -->
            <div class="hb-split-resizer" id="hbDoubleResizer" title="Glisser vers le haut ou le bas pour ajuster la hauteur des deux aperçus">
                <span class="hb-split-grip"></span>
            </div>

            <!-- B. Aperçu temps réel de la page complète en cours de construction -->
            <div class="hb-preview-card hb-page-context-card" id="hbPageContextCard">
                <div class="hb-preview-toolbar">
                    <div class="hb-preview-title">
                        <i class="fa-solid fa-globe" style="color: var(--mu-primary);"></i> 2. Rendu dans la page en cours de construction
                    </div>
                    <div class="hb-device-switcher">
                        <button type="button" id="hbStylesReloadPage" class="hb-device-btn" title="Recharger la page">
                            <i class="fa-solid fa-rotate"></i>
                        </button>
                        <button type="button" id="hbPageMaxBtn" class="hb-device-btn" title="Agrandir / réduire la page complète">
                            <i class="fa-solid fa-up-right-and-down-left-from-center"></i>
                        </button>
                        <a href="{{ siteHomeUrl }}" target="_blank" rel="noopener" class="hb-device-btn" title="Ouvrir dans un nouvel onglet">
                            <i class="fa-solid fa-arrow-up-right-from-square"></i>
                        </a>
                    </div>
                </div>
                <div class="hb-styles-page-wrap" id="hbStylesPageWrap">
                    <iframe id="hbStylesPageFrame" class="hb-styles-page-frame" src="{{ previewUrl }}" title="Aperçu de la page complète"></iframe>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Balise CSS dynamique pour la mise à jour en direct -->
<style id="hb-dynamic-live-css"></style>

<style>
.hb-studio-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 16px;
    margin-bottom: 24px;
}
.hb-header-title {
    display: flex;
    align-items: center;
    gap: 14px;
}
.hb-header-title i {
    font-size: 1.8rem;
    color: var(--mu-primary, #0ea5e9);
}
.hb-header-title h2 {
    margin: 0;
    font-size: 1.4rem;
}
.hb-badge-type {
    display: inline-block;
    font-size: 0.75rem;
    font-weight: 600;
    padding: 2px 8px;
    border-radius: 999px;
    background: var(--mu-background-color, #f1f5f9);
    color: var(--mu-muted-color, #64748b);
    margin-top: 4px;
}
.hb-header-actions {
    display: flex;
    gap: 10px;
    align-items: center;
}

/* Grille Studio */
.hb-studio-layout {
    display: grid;
    grid-template-columns: 460px 1fr;
    gap: 24px;
    align-items: start;
}
@media (max-width: 1080px) {
    .hb-studio-layout {
        grid-template-columns: 1fr;
    }
}

/* Panneaux de contrôle */
.hb-control-panel {
    background: var(--mu-card-background-color, #ffffff);
    border: 1px solid var(--mu-border-color, #e2e8f0);
    border-radius: 12px;
    margin-bottom: 16px;
    overflow: hidden;
    box-shadow: 0 1px 3px rgba(0,0,0,0.03);
}
.hb-panel-title {
    padding: 12px 18px;
    background: var(--mu-background-color, #f8fafc);
    border-bottom: 1px solid var(--mu-border-color, #e2e8f0);
    font-weight: 600;
    font-size: 0.95rem;
    display: flex;
    align-items: center;
    gap: 8px;
    color: var(--mu-color, #1e293b);
}
.hb-panel-title i {
    color: var(--mu-primary, #0ea5e9);
}
.hb-panel-body {
    padding: 18px;
}
.hb-subgroup-title {
    font-size: 0.82rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    color: var(--mu-muted-color, #64748b);
    margin-bottom: 12px;
    padding-bottom: 4px;
    border-bottom: 1px dashed var(--mu-border-color, #e2e8f0);
}
.hb-form-group {
    margin-bottom: 14px;
}
.hb-form-group:last-child {
    margin-bottom: 0;
}
.hb-form-group label {
    display: block;
    font-size: 0.85rem;
    font-weight: 500;
    margin-bottom: 6px;
    color: var(--mu-color, #334155);
}
.hb-field-pair {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
}
.hb-gradient-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
}

/* Inputs & Sélecteurs */
.hb-select, .hb-text-input {
    width: 100%;
    padding: 8px 12px;
    border-radius: 8px;
    border: 1px solid var(--mu-border-color, #cbd5e1);
    background: var(--mu-card-background-color, #ffffff);
    color: var(--mu-color, #1e293b);
    font-size: 0.9rem;
    box-sizing: border-box;
}
.hb-select:focus, .hb-text-input:focus {
    outline: none;
    border-color: var(--mu-primary, #0ea5e9);
    box-shadow: 0 0 0 3px rgba(14, 165, 233, 0.15);
}

/* Color Picker */
.hb-color-picker-wrap {
    display: flex;
    align-items: center;
    gap: 8px;
}
.hb-color-input {
    width: 38px;
    height: 38px;
    padding: 0;
    border: 1px solid var(--mu-border-color, #cbd5e1);
    border-radius: 8px;
    cursor: pointer;
    background: transparent;
}
.hb-hex-input {
    flex: 1;
    padding: 8px 12px;
    border-radius: 8px;
    border: 1px solid var(--mu-border-color, #cbd5e1);
    font-family: monospace;
    font-size: 0.9rem;
    color: var(--mu-color, #1e293b);
    background: var(--mu-card-background-color, #ffffff);
}

/* Presets Chips */
.hb-label-with-presets {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 6px;
}
.hb-label-with-presets label {
    margin-bottom: 0;
}
.hb-preset-chips {
    display: flex;
    gap: 4px;
}
.hb-chip {
    background: var(--mu-background-color, #f1f5f9);
    border: 1px solid var(--mu-border-color, #cbd5e1);
    border-radius: 4px;
    padding: 2px 6px;
    font-size: 0.72rem;
    cursor: pointer;
    color: var(--mu-muted-color, #475569);
    transition: all 0.15s;
}
.hb-chip:hover {
    background: rgba(14, 165, 233, 0.1);
    color: var(--mu-primary, #0284c7);
    border-color: var(--mu-primary, #0ea5e9);
}

/* Presets 1 clic */
.hb-presets-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 10px;
}
.hb-preset-card {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 10px;
    background: var(--mu-background-color, #f8fafc);
    border: 1px solid var(--mu-border-color, #e2e8f0);
    border-radius: 8px;
    text-align: left;
    cursor: pointer;
    transition: all 0.2s;
}
.hb-preset-card:hover {
    border-color: var(--mu-primary, #0ea5e9);
    transform: translateY(-1px);
    box-shadow: 0 3px 8px rgba(0,0,0,0.05);
}
.hb-preset-badge {
    width: 28px;
    height: 28px;
    border-radius: 6px;
    flex-shrink: 0;
}
.hb-preset-card strong {
    display: block;
    font-size: 0.85rem;
    color: var(--mu-color, #1e293b);
}
.hb-preset-card small {
    display: block;
    font-size: 0.72rem;
    color: var(--mu-muted-color, #64748b);
    line-height: 1.2;
}

/* Bouton submit bas */
.hb-submit-box {
    margin-top: 16px;
    position: sticky;
    bottom: 20px;
    z-index: 10;
}

/* Colonne Sticky Preview */
.hb-studio-preview-col {
    position: sticky;
    top: 20px;
}
.hb-preview-card {
    background: var(--mu-card-background-color, #ffffff);
    border: 1px solid var(--mu-border-color, #e2e8f0);
    border-radius: 12px;
    overflow: hidden;
    box-shadow: 0 4px 20px rgba(0,0,0,0.06);
}
.hb-preview-toolbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 12px 18px;
    background: var(--mu-background-color, #f8fafc);
    border-bottom: 1px solid var(--mu-border-color, #e2e8f0);
}
.hb-preview-title {
    font-weight: 600;
    font-size: 0.9rem;
    display: flex;
    align-items: center;
    gap: 8px;
}
.hb-live-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #10b981;
    box-shadow: 0 0 0 2px rgba(16, 185, 129, 0.2);
    animation: pulse 2s infinite;
}
@keyframes pulse {
    0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(16, 185, 129, 0.7); }
    70% { transform: scale(1); box-shadow: 0 0 0 6px rgba(16, 185, 129, 0); }
    100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(16, 185, 129, 0); }
}
.hb-device-switcher {
    display: flex;
    gap: 4px;
    background: var(--mu-card-background-color, #ffffff);
    padding: 2px;
    border-radius: 6px;
    border: 1px solid var(--mu-border-color, #cbd5e1);
}
.hb-device-btn {
    border: none;
    background: transparent;
    padding: 6px 10px;
    border-radius: 4px;
    cursor: pointer;
    color: var(--mu-muted-color, #64748b);
    transition: all 0.15s;
}
.hb-device-btn.active, .hb-device-btn:hover {
    background: rgba(14, 165, 233, 0.1);
    color: var(--mu-primary, #0284c7);
}
.hb-preview-viewport {
    padding: 24px;
    background: repeating-conic-gradient(rgba(0,0,0,0.02) 0% 25%, transparent 0% 50%) 50% / 20px 20px, var(--mu-background-color, #f8fafc);
    min-height: 380px;
    max-height: calc(100vh - 240px);
    overflow-y: auto;
    display: flex;
    justify-content: center;
}
.hb-preview-footer {
    padding: 8px 16px;
    background: var(--mu-background-color, #f8fafc);
    border-top: 1px solid var(--mu-border-color, #e2e8f0);
    color: var(--mu-muted-color, #64748b);
    font-size: 0.8rem;
}
</style>

<script>
document.addEventListener('DOMContentLoaded', function() {
    var blockId = '{{ block_id }}';
    var selector = '#block-' + blockId;
    var styleTag = document.getElementById('hb-dynamic-live-css');

    // Synchronisation color picker <-> hex text input
    function syncColor(pickerId, hexId) {
        var picker = document.getElementById(pickerId);
        var hex = document.getElementById(hexId);
        if (!picker || !hex) return;
        picker.addEventListener('input', function() {
            hex.value = picker.value;
            updateLivePreview();
        });
        hex.addEventListener('input', function() {
            if (/^#[0-9A-Fa-f]{6}$/.test(hex.value)) {
                picker.value = hex.value;
            }
            updateLivePreview();
        });
    }

    syncColor('container_backgroundColor', 'container_backgroundColor_hex');
    syncColor('container_gradientStart', 'container_gradientStart_hex');
    syncColor('container_gradientEnd', 'container_gradientEnd_hex');
    syncColor('title_color', 'title_color_hex');
    syncColor('content_color', 'content_color_hex');
    syncColor('button_backgroundColor', 'button_backgroundColor_hex');
    syncColor('button_color', 'button_color_hex');
    syncColor('links_color', 'links_color_hex');

    // Basculement Type de fond (Solid vs Gradient)
    var bgTypeSelect = document.getElementById('container_backgroundType');
    var solidControls = document.getElementById('solid-controls');
    var gradientControls = document.getElementById('gradient-controls');

    bgTypeSelect.addEventListener('change', function() {
        if (this.value === 'gradient') {
            solidControls.style.display = 'none';
            gradientControls.style.display = 'grid';
        } else if (this.value === 'solid') {
            solidControls.style.display = 'block';
            gradientControls.style.display = 'none';
        } else {
            solidControls.style.display = 'none';
            gradientControls.style.display = 'none';
        }
        updateLivePreview();
    });

    // Chips boutons de presets (padding, border-radius, etc.)
    document.querySelectorAll('[data-set-input]').forEach(function(chip) {
        chip.addEventListener('click', function() {
            var inputId = this.getAttribute('data-set-input');
            var val = this.getAttribute('data-val');
            var targetInput = document.getElementById(inputId);
            if (targetInput) {
                targetInput.value = val;
                updateLivePreview();
            }
        });
    });

    // Sélecteur d'appareil (Desktop, Tablet, Mobile)
    var canvas = document.getElementById('hb-device-canvas');
    document.querySelectorAll('.hb-device-btn').forEach(function(btn) {
        btn.addEventListener('click', function() {
            document.querySelectorAll('.hb-device-btn').forEach(function(b) { b.classList.remove('active'); });
            this.classList.add('active');
            var width = this.getAttribute('data-width');
            canvas.style.maxWidth = width;
        });
    });

    // Moteur de rendu en direct (CSS Live Generator fidèle à Block::generateCustomCSS)
    function updateLivePreview() {
        var bgType = bgTypeSelect.value;
        var css = '';

        var containerRules = [];
        if (bgType === 'theme-default') {
            // Hérite 100% du thème actif
        } else if (bgType === 'card') {
            containerRules.push('background-color: var(--mu-card-background-color, #ffffff)');
            containerRules.push('border: 1px solid var(--mu-card-border-color, var(--mu-border-color, #e2e8f0))');
            containerRules.push('box-shadow: var(--mu-card-box-shadow, 0 4px 16px rgba(0,0,0,0.06))');
            containerRules.push('border-radius: var(--mu-border-radius, 16px)');
        } else if (bgType === 'bg-alt') {
            containerRules.push('background-color: var(--section-bg, var(--mu-background-color, #f8fafc))');
            containerRules.push('border: 1px solid var(--mu-border-color, #e2e8f0)');
            containerRules.push('border-radius: var(--mu-border-radius, 16px)');
        } else if (bgType === 'primary') {
            containerRules.push('background-color: var(--mu-primary, #0ea5e9)');
            containerRules.push('color: var(--mu-primary-inverse, #ffffff)');
            containerRules.push('border-radius: var(--mu-border-radius, 16px)');
            css += selector + ' h1, ' + selector + ' h2, ' + selector + ' h3, ' + selector + ' p, ' + selector + ' .hero-title, ' + selector + ' .section-title { color: var(--mu-primary-inverse, #ffffff); }\n';
        } else if (bgType === 'gradient') {
            var start = document.getElementById('container_gradientStart').value;
            var end = document.getElementById('container_gradientEnd').value;
            var dir = document.getElementById('container_gradientDirection').value;
            containerRules.push('background: linear-gradient(' + dir + ', ' + start + ', ' + end + ')');
        } else if (bgType === 'solid') {
            var bgCol = document.getElementById('container_backgroundColor_hex').value.trim() || document.getElementById('container_backgroundColor').value;
            if (bgCol) containerRules.push('background: ' + bgCol);
            var bgDark = document.getElementById('container_backgroundColorDark_hex') ? document.getElementById('container_backgroundColorDark_hex').value.trim() : '';
            if (bgDark) {
                css += ':root[data-theme="dark"] ' + selector + ', html[data-theme="dark"] ' + selector + ' { background-color: ' + bgDark + '; }\n';
            }
        }

        var padding = document.getElementById('container_padding').value.trim();
        if (padding) containerRules.push('padding: ' + padding);

        var margin = document.getElementById('container_margin').value.trim();
        if (margin) containerRules.push('margin: ' + margin);

        var radius = document.getElementById('container_borderRadius').value.trim();
        if (radius) containerRules.push('border-radius: ' + radius);

        var border = document.getElementById('container_border').value.trim();
        if (border) containerRules.push('border: ' + border);

        var shadow = document.getElementById('container_boxShadow').value.trim();
        if (shadow) containerRules.push('box-shadow: ' + shadow);

        var maxWidth = document.getElementById('container_maxWidth').value.trim();
        if (maxWidth) containerRules.push('max-width: ' + maxWidth);

        if (containerRules.length) {
            css += selector + ' { ' + containerRules.join('; ') + ' }\n';
        }

        // Titres (couleurs appliquées uniquement si non-héritées ou si modifiées)
        var titleRules = [];
        var titleColHex = document.getElementById('title_color_hex').value.trim();
        if (bgType !== 'theme-default' && bgType !== 'primary' && titleColHex) titleRules.push('color: ' + titleColHex);
        var titleSize = document.getElementById('title_fontSize').value.trim();
        if (titleSize) titleRules.push('font-size: ' + titleSize);
        var titleWeight = document.getElementById('title_fontWeight').value;
        if (titleWeight) titleRules.push('font-weight: ' + titleWeight);
        var titleAlign = document.getElementById('title_textAlign').value;
        if (titleAlign) titleRules.push('text-align: ' + titleAlign);
        var titleMb = document.getElementById('title_marginBottom').value.trim();
        if (titleMb) titleRules.push('margin-bottom: ' + titleMb);

        if (titleRules.length) {
            css += selector + ' h1, ' + selector + ' h2, ' + selector + ' h3, ' + selector + ' .hero-title, ' + selector + ' .section-title { ' + titleRules.join('; ') + ' }\n';
        }

        // Contenu
        var contentRules = [];
        var contentColHex = document.getElementById('content_color_hex').value.trim();
        if (bgType !== 'theme-default' && bgType !== 'primary' && contentColHex) contentRules.push('color: ' + contentColHex);
        var contentSize = document.getElementById('content_fontSize').value.trim();
        if (contentSize) contentRules.push('font-size: ' + contentSize);
        var contentLh = document.getElementById('content_lineHeight').value.trim();
        if (contentLh) contentRules.push('line-height: ' + contentLh);

        if (contentRules.length) {
            css += selector + ' .content, ' + selector + ' .hero-subtitle, ' + selector + ' .section-desc, ' + selector + ' p, ' + selector + ' li { ' + contentRules.join('; ') + ' }\n';
        }

        // Boutons (cible .button µCSS également)
        var btnRules = [];
        var btnBgHex = document.getElementById('button_backgroundColor_hex').value.trim();
        var btnColHex = document.getElementById('button_color_hex').value.trim();
        if (bgType !== 'theme-default' && btnBgHex) btnRules.push('background: ' + btnBgHex);
        if (bgType !== 'theme-default' && btnColHex) btnRules.push('color: ' + btnColHex);
        var btnRadius = document.getElementById('button_borderRadius').value.trim();
        if (btnRadius) btnRules.push('border-radius: ' + btnRadius);
        var btnPad = document.getElementById('button_padding').value.trim();
        if (btnPad) btnRules.push('padding: ' + btnPad);

        if (btnRules.length) {
            css += selector + ' .button, ' + selector + ' .btn, ' + selector + ' button, ' + selector + ' .hero-btn, ' + selector + ' .cta-btn { ' + btnRules.join('; ') + ' }\n';
        }

        // Liens (sans toucher aux .button)
        var linkColHex = document.getElementById('links_color_hex').value.trim();
        if (bgType !== 'theme-default' && linkColHex) {
            css += selector + ' a:not(.button) { color: ' + linkColHex + '; }\n';
        }

        styleTag.textContent = css;
    }

    // Écoute de tous les champs de saisie pour live update instantané
    document.querySelectorAll('#styles-form input, #styles-form select').forEach(function(el) {
        el.addEventListener('input', updateLivePreview);
        el.addEventListener('change', updateLivePreview);
    });

    // Thèmes pré-configurés en 1 clic
    document.querySelectorAll('.hb-preset-card').forEach(function(card) {
        card.addEventListener('click', function() {
            var preset = this.getAttribute('data-preset');
            if (preset === 'clean-white') {
                bgTypeSelect.value = 'solid';
                document.getElementById('container_backgroundColor').value = '#ffffff';
                document.getElementById('container_backgroundColor_hex').value = '#ffffff';
                document.getElementById('container_borderRadius').value = '16px';
                document.getElementById('container_border').value = '1px solid rgba(0,0,0,0.06)';
                document.getElementById('container_boxShadow').value = '0 4px 20px rgba(0,0,0,0.04)';
                document.getElementById('title_color').value = '#0f172a';
                document.getElementById('title_color_hex').value = '#0f172a';
                document.getElementById('content_color').value = '#475569';
                document.getElementById('content_color_hex').value = '#475569';
                document.getElementById('button_backgroundColor').value = '#0ea5e9';
                document.getElementById('button_backgroundColor_hex').value = '#0ea5e9';
                document.getElementById('button_color').value = '#ffffff';
                document.getElementById('button_color_hex').value = '#ffffff';
            } else if (preset === 'dark-navy') {
                bgTypeSelect.value = 'solid';
                document.getElementById('container_backgroundColor').value = '#0f172a';
                document.getElementById('container_backgroundColor_hex').value = '#0f172a';
                document.getElementById('container_borderRadius').value = '16px';
                document.getElementById('container_border').value = '1px solid rgba(255,255,255,0.1)';
                document.getElementById('container_boxShadow').value = '0 10px 30px rgba(0,0,0,0.25)';
                document.getElementById('title_color').value = '#ffffff';
                document.getElementById('title_color_hex').value = '#ffffff';
                document.getElementById('content_color').value = '#94a3b8';
                document.getElementById('content_color_hex').value = '#94a3b8';
                document.getElementById('button_backgroundColor').value = '#38bdf8';
                document.getElementById('button_backgroundColor_hex').value = '#38bdf8';
                document.getElementById('button_color').value = '#0f172a';
                document.getElementById('button_color_hex').value = '#0f172a';
            } else if (preset === 'gradient-sunset') {
                bgTypeSelect.value = 'gradient';
                document.getElementById('container_gradientStart').value = '#4f46e5';
                document.getElementById('container_gradientStart_hex').value = '#4f46e5';
                document.getElementById('container_gradientEnd').value = '#ec4899';
                document.getElementById('container_gradientEnd_hex').value = '#ec4899';
                document.getElementById('container_gradientDirection').value = '135deg';
                document.getElementById('container_borderRadius').value = '20px';
                document.getElementById('container_border').value = 'none';
                document.getElementById('container_boxShadow').value = '0 12px 35px rgba(79, 70, 229, 0.25)';
                document.getElementById('title_color').value = '#ffffff';
                document.getElementById('title_color_hex').value = '#ffffff';
                document.getElementById('content_color').value = '#fdf2f8';
                document.getElementById('content_color_hex').value = '#fdf2f8';
                document.getElementById('button_backgroundColor').value = '#ffffff';
                document.getElementById('button_backgroundColor_hex').value = '#ffffff';
                document.getElementById('button_color').value = '#4f46e5';
                document.getElementById('button_color_hex').value = '#4f46e5';
            } else if (preset === 'gradient-ocean') {
                bgTypeSelect.value = 'gradient';
                document.getElementById('container_gradientStart').value = '#0284c7';
                document.getElementById('container_gradientStart_hex').value = '#0284c7';
                document.getElementById('container_gradientEnd').value = '#0d9488';
                document.getElementById('container_gradientEnd_hex').value = '#0d9488';
                document.getElementById('container_gradientDirection').value = '135deg';
                document.getElementById('container_borderRadius').value = '20px';
                document.getElementById('container_border').value = 'none';
                document.getElementById('container_boxShadow').value = '0 12px 35px rgba(2, 132, 199, 0.25)';
                document.getElementById('title_color').value = '#ffffff';
                document.getElementById('title_color_hex').value = '#ffffff';
                document.getElementById('content_color').value = '#f0fdfa';
                document.getElementById('content_color_hex').value = '#f0fdfa';
                document.getElementById('button_backgroundColor').value = '#ffffff';
                document.getElementById('button_backgroundColor_hex').value = '#ffffff';
                document.getElementById('button_color').value = '#0284c7';
                document.getElementById('button_color_hex').value = '#0284c7';
            }
            bgTypeSelect.dispatchEvent(new Event('change'));
            updateLivePreview();
        });
    });

    // Initialisation
    updateLivePreview();

    // Test de l'animation en direct
    function triggerAnimationPreview() {
        var animType = document.getElementById('animation_type').value;
        var animDelay = document.getElementById('animation_delay').value;
        var animDuration = document.getElementById('animation_duration').value;
        var targetBlock = document.querySelector(selector);
        if (!targetBlock) return;

        if (animType === 'none') {
            targetBlock.style.transition = 'none';
            targetBlock.style.opacity = '1';
            targetBlock.style.transform = 'none';
            return;
        }

        targetBlock.style.transition = 'none';
        targetBlock.style.opacity = '0';
        if (animType === 'fade-in-up') targetBlock.style.transform = 'translateY(40px)';
        else if (animType === 'fade-in-down') targetBlock.style.transform = 'translateY(-40px)';
        else if (animType === 'fade-in-left') targetBlock.style.transform = 'translateX(-50px)';
        else if (animType === 'fade-in-right') targetBlock.style.transform = 'translateX(50px)';
        else if (animType === 'zoom-in') targetBlock.style.transform = 'scale(0.92)';
        else if (animType === 'flip-up') targetBlock.style.transform = 'perspective(800px) rotateX(20deg) translateY(30px)';

        requestAnimationFrame(function() {
            setTimeout(function() {
                targetBlock.style.transition = 'opacity ' + animDuration + ' cubic-bezier(0.16, 1, 0.3, 1), transform ' + animDuration + ' cubic-bezier(0.16, 1, 0.3, 1)';
                targetBlock.style.transitionDelay = animDelay;
                targetBlock.style.opacity = '1';
                targetBlock.style.transform = 'none';
            }, 30);
        });
    }

    var replayBtn = document.getElementById('btn-replay-animation');
    if (replayBtn) {
        replayBtn.addEventListener('click', triggerAnimationPreview);
    }
    var animSelect = document.getElementById('animation_type');
    if (animSelect) {
        animSelect.addEventListener('change', triggerAnimationPreview);
    }
});
</script>
<style>
.hb-double-preview-stack { display: flex; flex-direction: column; gap: 16px; }
.hb-preview-viewport-compact { min-height: 210px; max-height: 360px; overflow: auto; }
.hb-styles-page-wrap { position: relative; height: 420px; overflow: hidden; background: var(--mu-background-color); display: flex; justify-content: center; align-items: flex-start; }
.hb-styles-page-frame { border: 0; transform-origin: top left; display: block; background: var(--mu-background-color); }
.hb-acc-panel .hb-panel-title { cursor: pointer; display: flex; align-items: center; gap: 8px; user-select: none; }
.hb-acc-chev { margin-left: auto; font-size: 0.78rem; opacity: 0.65; transition: transform .2s; }
.hb-acc-panel.is-collapsed .hb-acc-chev { transform: rotate(-90deg); }
.hb-acc-panel.is-collapsed .hb-panel-body { display: none; }
.hb-grid-help { margin: 0 0 10px; font-size: 0.8rem; color: var(--mu-muted-color); line-height: 1.4; }
.hb-grid-empty { padding: 12px; border-radius: 8px; border: 1px dashed var(--mu-border-color); font-size: 0.82rem; color: var(--mu-muted-color); text-align: center; }
.hb-grid-3x3-matrix { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px; }
.hb-grid-cell { min-height: 66px; padding: 6px; border-radius: 8px; border: 1.5px dashed #cbd5e1; background: #f8fafc; display: flex; flex-direction: column; gap: 5px; cursor: pointer; transition: border-color .15s, background .15s; }
.hb-grid-cell:hover { border-color: #2563eb; background: #eff6ff; }
.hb-grid-3x3-matrix.is-dragging-any .hb-grid-cell { border-color: #60a5fa; }
.hb-grid-cell.is-over { border-style: solid; border-color: #2563eb; background: #dbeafe; }
.hb-grid-cell-label { font-size: 0.65rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.03em; color: #64748b; pointer-events: none; }
.hb-grid-btn-pill { display: inline-flex; align-items: center; gap: 5px; padding: 5px 8px; border-radius: 6px; font-size: 0.74rem; font-weight: 700; cursor: grab; user-select: none; background: #2563eb; color: #ffffff; box-shadow: 0 2px 6px rgba(37, 99, 235, 0.28); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.hb-grid-btn-pill.is-secondary { background: #475569; color: #ffffff; }
.hb-grid-btn-pill.is-outline { background: #ffffff; color: #2563eb; border: 1.5px solid #2563eb; }
.hb-grid-btn-pill.is-selected { outline: 2px solid #f59e0b; outline-offset: 2px; }
.hb-grid-btn-pill.is-dragging { opacity: 0.45; }
/* === STUDIO PLEIN ÉCRAN À BARRE HORIZONTALE SUPÉRIEURE === */
body.evo-studio-fullscreen-active #header.adm-topbar,
body.evo-studio-fullscreen-active .adm-page-header,
body.evo-studio-fullscreen-active #alert-msg,
body.evo-studio-fullscreen-active #container > :not(#body),
body:has(section.hb-styles-fullscreen) #header.adm-topbar,
body:has(section.hb-styles-fullscreen) .adm-page-header { display: none; }
section.hb-styles-fullscreen {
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
section.hb-styles-fullscreen .hb-studio-header { height: 56px; flex: 0 0 56px; margin: 0; padding: 0 14px; background: #ffffff; border-bottom: 1px solid #e2e8f0; color: #0f172a; display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: nowrap; z-index: 30; }
section.hb-styles-fullscreen .hb-header-actions { display: inline-flex; align-items: center; gap: 6px; flex-wrap: nowrap; white-space: nowrap; }
section.hb-styles-fullscreen .hb-header-actions .button { white-space: nowrap; padding: 6px 11px; font-size: 0.8rem; }
section.hb-styles-fullscreen .hb-header-title h2 { font-size: 0.92rem; white-space: nowrap; color: #0f172a; }
section.hb-styles-fullscreen .hb-badge-type { display: none; }
section.hb-styles-fullscreen .hb-header-title i { font-size: 1.1rem; color: #2563eb; }
.hb-styles-top-menu { display: inline-flex; align-items: center; gap: 3px; padding: 4px; border-radius: 9px; background: #f1f5f9; border: 1px solid #e2e8f0; overflow-x: auto; scrollbar-width: none; }
.hb-styles-top-menu::-webkit-scrollbar { display: none; }
.hb-top-menu-pill { display: inline-flex; align-items: center; gap: 5px; padding: 6px 10px; border-radius: 7px; border: 0; background: transparent; color: #475569; font-size: 0.77rem; font-weight: 600; cursor: pointer; white-space: nowrap; }
.hb-top-menu-pill.is-active { background: #2563eb; color: #ffffff; }
.hb-view-mode-pills { display: inline-flex; gap: 3px; padding: 3px; border-radius: 8px; background: #f1f5f9; border: 1px solid #e2e8f0; }
.hb-view-pill { padding: 5px 9px; border-radius: 6px; border: 0; background: transparent; color: #475569; font-size: 0.74rem; font-weight: 600; cursor: pointer; white-space: nowrap; }
.hb-view-pill.is-active { background: #ffffff; color: #0f172a; box-shadow: 0 1px 4px rgba(0,0,0,0.1); }
section.hb-styles-fullscreen .hb-studio-layout { position: relative; flex: 1 1 auto; display: block; height: calc(100vh - 56px); overflow: hidden; }
section.hb-styles-fullscreen .hb-studio-preview-col { position: absolute; inset: 0; padding: 12px; box-sizing: border-box; height: 100%; overflow: hidden; display: grid; grid-template-rows: var(--hb-top-pane-h, 34%) 10px minmax(160px, 1fr); gap: 0; z-index: 1; }
section.hb-styles-fullscreen .hb-studio-preview-col > .hb-preview-card:first-child { display: flex; flex-direction: column; min-height: 110px; overflow: hidden; }
section.hb-styles-fullscreen .hb-preview-viewport-compact { flex: 1 1 auto; min-height: 0; max-height: none; overflow: auto; }
.hb-split-resizer { height: 10px; display: flex; align-items: center; justify-content: center; cursor: row-resize; user-select: none; }
.hb-split-grip { width: 52px; height: 4px; border-radius: 999px; background: #cbd5e1; transition: background .15s, width .15s; }
.hb-split-resizer:hover .hb-split-grip, .hb-split-resizer.is-dragging .hb-split-grip { background: #2563eb; width: 76px; }
section.hb-styles-fullscreen[data-view-mode="page"] .hb-studio-preview-col { grid-template-rows: 1fr; }
section.hb-styles-fullscreen[data-view-mode="page"] .hb-studio-preview-col > .hb-preview-card:first-child,
section.hb-styles-fullscreen[data-view-mode="page"] .hb-split-resizer { display: none; }
section.hb-styles-fullscreen[data-view-mode="block"] .hb-studio-preview-col { grid-template-rows: 1fr; }
section.hb-styles-fullscreen[data-view-mode="block"] .hb-page-context-card,
section.hb-styles-fullscreen[data-view-mode="block"] .hb-split-resizer { display: none; }
section.hb-styles-fullscreen .hb-page-context-card { display: flex; flex-direction: column; min-height: 0; }
section.hb-styles-fullscreen .hb-styles-page-wrap { flex: 1 1 auto; height: auto; min-height: 260px; }
section.hb-styles-fullscreen .hb-studio-controls { position: absolute; top: 12px; left: 12px; max-height: calc(100% - 24px); width: min(390px, calc(100vw - 24px)); z-index: 15; background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1; border-radius: 14px; box-shadow: 0 20px 48px rgba(15, 23, 42, 0.25); padding: 16px; overflow-y: auto; transition: transform .22s cubic-bezier(.16,1,.3,1), opacity .18s; }
section.hb-styles-fullscreen.is-drawer-hidden .hb-studio-controls { transform: translateX(-110%); opacity: 0; pointer-events: none; }
section.hb-styles-fullscreen .hb-control-panel { background: #ffffff; border: 0; box-shadow: none; padding: 0; margin: 0; }
section.hb-styles-fullscreen .hb-control-panel > .hb-panel-title { display: none; }
.hb-drawer-mini-head { display: flex; align-items: center; justify-content: space-between; padding-bottom: 10px; margin-bottom: 12px; border-bottom: 1px solid #e2e8f0; background: #ffffff; color: #0f172a; font-weight: 700; font-size: 0.86rem; }
.hb-drawer-close-btn { width: 28px; height: 28px; border-radius: 7px; border: 1px solid #cbd5e1; background: #f8fafc; color: #0f172a; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; padding: 0; }
</style>
<script src="/plugin/homebuilder/template/admin/styles-studio.js?v=20261202c" defer></script>
