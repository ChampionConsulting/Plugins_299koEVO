<section class="homebuilder-dashboard">
    <!-- En-tête Studio Pleine Largeur -->
    <header class="hb-topbar">
        <div class="hb-title-group">
            <a href="/admin" class="button secondary small" title="Retour à l'administration"><i class="fa-solid fa-arrow-left"></i></a>
            <h2>
                <i class="fa-solid fa-wand-magic-sparkles" style="color: var(--mu-primary, #2563eb);"></i>
                HomeBuilder
            </h2>
            <div class="hb-target-bar">
                <select id="hbTargetSelect" aria-label="Page en cours d'édition" onchange="window.location.href='{{ ROUTER.generate('admin-homebuilder') }}?target=' + encodeURIComponent(this.value);" class="hb-target-dropdown">
                    {% FOR t IN availableTargets %}
                        <option value="{{ t.key }}" {% IF t.key == currentTarget %}selected{% ENDIF %}>{{ t.label }}</option>
                    {% ENDFOR %}
                </select>
                <button type="button" id="hbToggleNewPageBtn" class="button secondary small" title="Créer une nouvelle page">
                    <i class="fa-solid fa-file-circle-plus"></i> + Page
                </button>
                <form method="post" action="{{ createPageUrl }}" class="hb-newpage-inline-form">
                    <input type="hidden" name="_csrf" value="{{ _csrfToken }}" />
                    <input type="text" name="page_name" maxlength="120" required placeholder="Nom de la nouvelle page..." class="hb-newpage-input" />
                    <button type="submit" class="button primary small hb-btn-create"><i class="fa-solid fa-check"></i> Créer</button>
                </form>
            </div>
        </div>
        <div class="hb-actions-group">
            {% IF hasBlocks %}
            <span class="hb-stats-pill">
                <i class="fa-solid fa-circle-check" style="color: #10b981;"></i>
                <span id="hbActiveCount">{{ activeCount }}</span>/{{ totalBlocks }}
            </span>
            {% ENDIF %}
            <button type="button" id="hbOpenPresetsTopBtn" class="button secondary small" title="Modèles de sections prêts à l'emploi">
                <i class="fa-solid fa-wand-magic"></i> Modèles prêts ({{ sectionPresets.length }})
            </button>
            <a href="{{ siteHomeUrl }}" target="_blank" rel="noopener" class="button secondary small hb-btn-preview" title="Ouvrir la page dans un nouvel onglet">
                <i class="fa-regular fa-eye"></i> Voir le site
            </a>
            <button type="button" id="hbOpenCatalogBtn" class="button primary small hb-btn-add">
                <i class="fa-solid fa-plus"></i> Ajouter une section
            </button>
        </div>
    </header>

    <!-- Disposition 100% Pleine Largeur : 1/3 Sidebar d'organisation - 2/3 Prévisualisation Temps Réel -->
    <div class="hb-builder-layout">
        <!-- Sidebar Gauche : Structure des sections & Bibliothèque prête à l'emploi -->
        <div class="hb-builder-sidebar">
            <!-- Onglets de commutation : Sections actives vs Bibliothèque de modèles -->
            <div class="hb-sidebar-tabs">
                <button type="button" class="hb-tab-btn is-active" id="hbTabSections" onclick="hbSwitchTab('sections')">
                    <i class="fa-solid fa-layer-group"></i> Sections sur la page (<span id="hbTabCount">{{ totalBlocks }}</span>)
                </button>
                <button type="button" class="hb-tab-btn" id="hbTabLibrary" onclick="hbSwitchTab('library')">
                    <i class="fa-solid fa-plus"></i> Modèles prêts ({{ sectionPresets.length }})
                </button>
            </div>

            <!-- PANNEAU 1 : Liste des sections réordonnables (Drag & Drop) -->
            <div id="hbPaneSections" class="hb-tab-pane is-active">
                {% IF hasBlocks %}
                <div class="hb-pane-header">
                    <span class="hb-pane-hint"><i class="fa-solid fa-arrows-up-down"></i> Glissez les poignées pour réordonner instantanément :</span>
                </div>
                <div id="sortable-blocks" class="hb-canvas-stack">
                    {% FOR block IN blocks %}
                    <div class="hb-section-card {% IF !block.isActive %}is-disabled{% ENDIF %}" data-id="{{ block.id }}" id="block-card-{{ block.id }}">
                        <!-- Poignée de déplacement et numéro d'ordre -->
                        <div class="hb-card-handle" title="Glisser pour changer l'ordre">
                            <i class="fa-solid fa-grip-vertical"></i>
                            <span class="hb-order-badge">#<span class="order-num">{{ block.order }}</span></span>
                        </div>

                        <!-- Icône thématique du bloc -->
                        <div class="hb-card-icon" style="background: {{ block.typeColor }}18; color: {{ block.typeColor }}; border-color: {{ block.typeColor }}35;">
                            <i class="{{ block.typeIcon }}"></i>
                        </div>

                        <!-- Informations principales et aperçu -->
                        <div class="hb-card-content">
                            <div class="hb-card-meta">
                                <span class="hb-type-tag" style="background: {{ block.typeColor }}20; color: {{ block.typeColor }};">
                                    {{ block.typeLabel }}
                                </span>
                            </div>
                            <h3 class="hb-card-title" title="{{ block.title }}">{{ block.title }}</h3>
                            <p class="hb-card-preview" title="{{ block.contentPreview }}">{{ block.contentPreview }}</p>
                        </div>

                        <!-- Interrupteur d'activation rapide On/Off -->
                        <div class="hb-card-toggle">
                            <label class="hb-toggle-switch" title="Afficher ou masquer cette section">
                                <input type="checkbox" class="hb-toggle-checkbox" data-url="{{ block.toggleUrl }}" data-id="{{ block.id }}" {% IF block.isActive %}checked{% ENDIF %}>
                                <span class="hb-toggle-slider"></span>
                            </label>
                        </div>

                        <!-- Actions du bloc -->
                        <div class="hb-card-actions">
                            <a href="{{ block.editUrl }}" class="hb-mini-btn" title="Modifier les contenus">
                                <i class="fa-solid fa-pen"></i>
                            </a>
                            <a href="{{ block.stylesUrl }}" class="hb-mini-btn hb-mini-design" title="Styles & Design (Grille boutons)">
                                <i class="fa-solid fa-palette"></i>
                            </a>
                            <form method="POST" action="{{ block.duplicateUrl }}" style="display: inline; margin: 0;">
                                <input type="hidden" name="_csrf" value="{{ _csrfToken }}" />
                                <button type="submit" class="hb-mini-btn" title="Dupliquer cette section">
                                    <i class="fa-regular fa-copy"></i>
                                </button>
                            </form>
                            <form method="POST" action="{{ block.deleteUrl }}" style="display: inline; margin: 0;">
                                <input type="hidden" name="_csrf" value="{{ _csrfToken }}" />
                                <button type="submit" class="hb-mini-btn hb-mini-del" onclick="return confirm('Supprimer définitivement cette section ?')" title="Supprimer">
                                    <i class="fa-regular fa-trash-can"></i>
                                </button>
                            </form>
                        </div>
                    </div>
                    {% ENDFOR %}
                </div>
                {% ELSE %}
                <div class="hb-empty-state">
                    <div class="hb-empty-icon">
                        <i class="fa-solid fa-layer-group"></i>
                    </div>
                    <h4>Cette page n'a pas encore de section</h4>
                    <p>Sélectionnez un modèle prêt à l'emploi dans la bibliothèque pour composer votre page en un clic.</p>
                    <button type="button" class="button primary small" onclick="hbSwitchTab('library')">
                        <i class="fa-solid fa-plus"></i> Explorer les modèles
                    </button>
                </div>
                {% ENDIF %}
            </div>

            <!-- PANNEAU 2 : Bibliothèque de Sections Prêtes à l'Emploi -->
            <div id="hbPaneLibrary" class="hb-tab-pane">
                <div class="hb-filter-bar">
                    <button type="button" class="hb-filter-pill is-active" data-cat="all" onclick="hbFilterLibrary('all', this)">Tous</button>
                    <button type="button" class="hb-filter-pill" data-cat="En-tête" onclick="hbFilterLibrary('En-tête', this)">En-têtes</button>
                    <button type="button" class="hb-filter-pill" data-cat="Présentation" onclick="hbFilterLibrary('Présentation', this)">Présentation</button>
                    <button type="button" class="hb-filter-pill" data-cat="Services" onclick="hbFilterLibrary('Services', this)">Services</button>
                    <button type="button" class="hb-filter-pill" data-cat="Preuve sociale" onclick="hbFilterLibrary('Preuve sociale', this)">Avis &amp; Chiffres</button>
                    <button type="button" class="hb-filter-pill" data-cat="Offres" onclick="hbFilterLibrary('Offres', this)">Tarifs &amp; FAQ</button>
                    <button type="button" class="hb-filter-pill" data-cat="Contact" onclick="hbFilterLibrary('Contact', this)">Contact</button>
                    <button type="button" class="hb-filter-pill" data-cat="Modules" onclick="hbFilterLibrary('Modules', this)">Modules</button>
                </div>

                <div class="hb-presets-list">
                    {% FOR preset IN sectionPresets %}
                    <form method="post" action="{{ insertPresetUrl }}" class="hb-preset-form-item" data-category="{{ preset.category }}">
                        <input type="hidden" name="_csrf" value="{{ _csrfToken }}" />
                        <input type="hidden" name="target" value="{{ currentTarget }}" />
                        <input type="hidden" name="preset_id" value="{{ preset.id }}" />
                        <button type="submit" class="hb-preset-btn">
                            <div class="hb-preset-icon-wrap" style="background: {{ preset.color }}18; color: {{ preset.color }};">
                                <i class="{{ preset.icon }}"></i>
                            </div>
                            <div class="hb-preset-info">
                                <div class="hb-preset-head">
                                    <span class="hb-preset-title">{{ preset.label }}</span>
                                    <span class="hb-preset-cat-tag">{{ preset.category }}</span>
                                </div>
                                <span class="hb-preset-desc">{{ preset.description }}</span>
                            </div>
                            <div class="hb-preset-add-indicator" title="Ajouter à la page">
                                <i class="fa-solid fa-plus"></i>
                            </div>
                        </button>
                    </form>
                    {% ENDFOR %}
                </div>
            </div>
        </div>

        <!-- Zone Droite : Prévisualisation Interactive Grand Écran (Simulation Desktop & Responsive Réelle) -->
        <aside class="hb-preview-panel" aria-label="Prévisualisation en direct">
            <div class="hb-preview-toolbar">
                <span class="hb-preview-title">
                    <i class="fa-solid fa-eye" style="color: #2563eb;"></i>
                    Aperçu interactif
                    <small style="font-weight: 500; opacity: .75; margin-left: 6px;">(Glissez ou éditez les blocs directement)</small>
                </span>
                <div class="hb-device-pills">
                    <button type="button" class="hb-device-btn is-active" data-device="desktop" title="Vue Ordinateur (résolution desktop 1280px)"><i class="fa-solid fa-desktop"></i></button>
                    <button type="button" class="hb-device-btn" data-device="tablet" title="Vue Tablette (768px)"><i class="fa-solid fa-tablet-screen-button"></i></button>
                    <button type="button" class="hb-device-btn" data-device="mobile" title="Vue Mobile (390px)"><i class="fa-solid fa-mobile-screen"></i></button>
                    <button type="button" class="hb-device-btn" id="hbPreviewRefresh" title="Actualiser l'aperçu"><i class="fa-solid fa-rotate"></i></button>
                    <a class="hb-device-btn" href="{{ siteHomeUrl }}" target="_blank" rel="noopener" title="Ouvrir dans un nouvel onglet externe"><i class="fa-solid fa-arrow-up-right-from-square"></i></a>
                </div>
            </div>
            <div class="hb-preview-frame-wrap" id="hbPreviewWrap" data-device="desktop">
                <iframe id="hbPreviewFrame" class="hb-preview-frame" src="{{ previewUrl }}" title="Aperçu en direct" loading="lazy"></iframe>
            </div>
        </aside>
    </div>

    <!-- Modale Bibliothèque Avancée (Catalogue Visuel Complet) -->
    <div id="hbCatalogModal" class="hb-modal-overlay" style="display: none;">
        <div class="hb-modal-dialog">
            <div class="hb-modal-header">
                <div class="hb-modal-title">
                    <i class="fa-solid fa-cubes" style="color: var(--mu-primary, #2563eb);"></i>
                    <h3>Bibliothèque de sections — Ajouter un bloc</h3>
                </div>
                <button type="button" id="hbCloseCatalogBtn" class="hb-modal-close" aria-label="Fermer">
                    <i class="fa-solid fa-xmark"></i>
                </button>
            </div>
            <div class="hb-modal-body">
                <p class="hb-modal-desc">Sélectionnez le type de section souhaité pour personnaliser chaque champ dans le formulaire avancé :</p>
                <div class="hb-catalog-grid">
                    {% FOR key, meta IN blockMeta %}
                    <a href="{{ ROUTER.generate('admin-homebuilder-add') }}?type={{ key }}&amp;target={{ currentTarget }}" class="hb-catalog-card">
                        <div class="hb-cat-icon" style="background: {{ meta.color }}18; color: {{ meta.color }}; border-color: {{ meta.color }}35;">
                            <i class="{{ meta.icon }}"></i>
                        </div>
                        <div class="hb-cat-info">
                            <div class="hb-cat-badge-wrap">
                                <span class="hb-cat-badge" style="background: {{ meta.color }}20; color: {{ meta.color }};">{{ meta.category }}</span>
                            </div>
                            <h4 class="hb-cat-title">{{ meta.label }}</h4>
                            <p class="hb-cat-desc">{{ meta.desc }}</p>
                        </div>
                        <div class="hb-cat-arrow">
                            <i class="fa-solid fa-chevron-right"></i>
                        </div>
                    </a>
                    {% ENDFOR %}
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Styles Haute Spécificité 100% Largeur - Zéro !important -->
<style>
/* 1. Élargissement 100% Pleine Largeur HomeBuilder - Zéro !important */
html body #container #body #content_mask #content:has(.homebuilder-dashboard),
html body #container #body #content_mask #content.homebuilder-admin,
html body #container #body #content_mask #content:has(.hb-studio-header) {
    max-width: 100%;
    width: 100%;
    padding: 12px 20px;
    box-sizing: border-box;
    margin: 0;
}

html body #container #body:has(.homebuilder-dashboard),
html body #container #body #content_mask:has(.homebuilder-dashboard) {
    max-width: 100%;
    width: 100%;
}

body:has(.homebuilder-dashboard) #adminNav.adm-nav,
body:has(#content.homebuilder-admin) #adminNav.adm-nav {
    max-width: 100%;
    padding-left: 20px;
    padding-right: 20px;
}

.homebuilder-dashboard {
    width: 100%;
    max-width: 100%;
    margin: 0;
    padding-bottom: 24px;
}

/* 2. Topbar */
.hb-topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 16px;
    padding: 16px 20px;
    background: var(--cb-card-bg, #ffffff);
    border: 1px solid var(--cb-border, #e2e8f0);
    border-radius: 12px;
    margin-bottom: 16px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.03);
}

.hb-title-group h2 {
    margin: 0 0 4px;
    font-size: 1.3rem;
    font-weight: 700;
    color: var(--cb-text, #0f172a);
    display: flex;
    align-items: center;
    gap: 8px;
}

.hb-subtitle {
    margin: 0;
    font-size: 0.86rem;
    color: var(--cb-text-muted, #64748b);
}

.hb-target-bar {
    margin-top: 10px;
    display: flex;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
}

.hb-target-bar label {
    font-weight: 600;
    font-size: 0.86rem;
    color: var(--cb-text, #334155);
}

.hb-target-dropdown {
    max-width: 280px;
    padding: 6px 12px;
    border-radius: 8px;
    border: 1px solid var(--cb-border, #cbd5e1);
    background: var(--cb-bg-alt, #f8fafc);
    font-size: 0.86rem;
    color: inherit;
}

.hb-newpage-inline-form {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    margin: 0;
}

.hb-newpage-input {
    min-width: 200px;
    padding: 6px 10px;
    border-radius: 8px;
    border: 1px solid var(--cb-border, #cbd5e1);
    background: var(--cb-bg-alt, #ffffff);
    font-size: 0.84rem;
}

.hb-actions-group {
    display: flex;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
}

.hb-stats-pill {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: var(--cb-bg-alt, #f8fafc);
    border: 1px solid var(--cb-border, #e2e8f0);
    padding: 6px 12px;
    border-radius: 20px;
    font-size: 0.82rem;
    font-weight: 600;
}

/* 3. Layout Grid : Sidebar lisible 360px / Espace maximal pour l'aperçu */
.hb-builder-layout {
    display: grid;
    grid-template-columns: 360px minmax(0, 1fr);
    gap: 16px;
    align-items: start;
    width: 100%;
}

.hb-builder-sidebar {
    min-width: 0;
    background: var(--cb-card-bg, #ffffff);
    border: 1px solid var(--cb-border, #e2e8f0);
    border-radius: 14px;
    padding: 14px;
    position: sticky;
    top: 80px;
    max-height: calc(100vh - 110px);
    overflow-y: auto;
    display: flex;
    flex-direction: column;
    gap: 12px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.02);
}

/* Commutateur Onglets Sidebar */
.hb-sidebar-tabs {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 6px;
    background: var(--cb-bg-alt, #f1f5f9);
    padding: 4px;
    border-radius: 10px;
}

.hb-tab-btn {
    all: unset;
    box-sizing: border-box;
    text-align: center;
    padding: 8px 10px;
    font-size: 0.82rem;
    font-weight: 600;
    border-radius: 7px;
    cursor: pointer;
    color: var(--cb-text-muted, #64748b);
    transition: background 0.15s ease, color 0.15s ease;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.hb-tab-btn.is-active {
    background: var(--cb-card-bg, #ffffff);
    color: var(--cb-text, #0f172a);
    box-shadow: 0 1px 4px rgba(0,0,0,0.08);
}

.hb-tab-pane {
    display: none;
    flex-direction: column;
    gap: 10px;
}

.hb-tab-pane.is-active {
    display: flex;
}

.hb-pane-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 0.8rem;
    color: var(--cb-text-muted, #64748b);
    padding: 0 2px;
}

/* Cartes des sections (Sidebar Gauche) */
.hb-canvas-stack {
    display: flex;
    flex-direction: column;
    gap: 8px;
}

.hb-section-card {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
    padding: 10px 11px;
    background: var(--cb-bg-alt, #f8fafc);
    border: 1px solid var(--cb-border, #e2e8f0);
    border-radius: 10px;
    transition: transform 0.15s, box-shadow 0.15s, border-color 0.15s;
    user-select: none;
}

.hb-section-card:hover {
    border-color: #2563eb;
    background: var(--cb-card-bg, #ffffff);
    box-shadow: 0 2px 8px rgba(0,0,0,0.05);
}

.hb-section-card.is-disabled {
    opacity: 0.55;
    background: var(--cb-bg-alt, #f1f5f9);
}

.hb-card-handle {
    cursor: grab;
    display: flex;
    flex-direction: column;
    align-items: center;
    color: #94a3b8;
    padding: 4px;
    font-size: 0.85rem;
}

.hb-card-handle:active {
    cursor: grabbing;
}

.hb-order-badge {
    font-size: 0.68rem;
    font-weight: 700;
    color: #64748b;
}

.hb-card-icon {
    width: 32px;
    height: 32px;
    border-radius: 7px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 0.95rem;
    flex-shrink: 0;
}

.hb-card-content {
    flex: 1;
    min-width: 0;
}

.hb-card-meta {
    margin-bottom: 2px;
}

.hb-type-tag {
    font-size: 0.65rem;
    font-weight: 700;
    padding: 1px 5px;
    border-radius: 4px;
    text-transform: uppercase;
}

.hb-card-title {
    margin: 0;
    font-size: 0.85rem;
    font-weight: 600;
    color: var(--cb-text, #0f172a);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.hb-card-preview {
    margin: 0;
    font-size: 0.75rem;
    color: var(--cb-text-muted, #64748b);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.hb-card-toggle {
    display: flex;
    align-items: center;
}

.hb-toggle-switch {
    position: relative;
    display: inline-block;
    width: 34px;
    height: 18px;
    cursor: pointer;
}

.hb-toggle-switch input {
    opacity: 0;
    width: 0;
    height: 0;
}

.hb-toggle-slider {
    position: absolute;
    cursor: pointer;
    inset: 0;
    background-color: #cbd5e1;
    transition: 0.2s;
    border-radius: 18px;
}

.hb-toggle-slider:before {
    position: absolute;
    content: "";
    height: 14px;
    width: 14px;
    left: 2px;
    bottom: 2px;
    background-color: white;
    transition: 0.2s;
    border-radius: 50%;
    box-shadow: 0 1px 2px rgba(0,0,0,0.2);
}

.hb-toggle-switch input:checked + .hb-toggle-slider {
    background-color: #10b981;
}

.hb-toggle-switch input:checked + .hb-toggle-slider:before {
    transform: translateX(16px);
}

.hb-card-actions {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 6px;
    flex: 1 0 100%;
    padding-top: 6px;
    margin-top: 2px;
    border-top: 1px dashed var(--cb-border, #e2e8f0);
}

.hb-mini-btn {
    all: unset;
    box-sizing: border-box;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 26px;
    height: 26px;
    border-radius: 6px;
    border: 1px solid var(--cb-border, #cbd5e1);
    background: var(--cb-card-bg, #ffffff);
    color: var(--cb-text, #334155);
    cursor: pointer;
    font-size: 0.72rem;
    transition: background 0.15s, border-color 0.15s;
}

.hb-mini-btn:hover {
    background: #e0e7ff;
    border-color: #6366f1;
    color: #4338ca;
}

.hb-mini-design:hover {
    background: #fdf2f8;
    border-color: #ec4899;
    color: #db2777;
}

.hb-mini-del:hover {
    background: #fee2e2;
    border-color: #ef4444;
    color: #dc2626;
}

/* Bibliothèque de Presets */
.hb-filter-bar {
    display: flex;
    flex-wrap: wrap;
    gap: 4px;
    margin-bottom: 6px;
}

.hb-filter-pill {
    all: unset;
    box-sizing: border-box;
    padding: 3px 8px;
    border-radius: 12px;
    font-size: 0.72rem;
    font-weight: 600;
    background: var(--cb-bg-alt, #f1f5f9);
    color: var(--cb-text-muted, #64748b);
    cursor: pointer;
    transition: background 0.15s, color 0.15s;
}

.hb-filter-pill.is-active, .hb-filter-pill:hover {
    background: #2563eb;
    color: #ffffff;
}

.hb-presets-list {
    display: flex;
    flex-direction: column;
    gap: 7px;
}

.hb-preset-btn {
    all: unset;
    box-sizing: border-box;
    width: 100%;
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 8px 10px;
    border-radius: 9px;
    border: 1px solid var(--cb-border, #e2e8f0);
    background: var(--cb-bg-alt, #f8fafc);
    cursor: pointer;
    transition: transform 0.12s, border-color 0.15s, background 0.15s;
    text-align: left;
}

.hb-preset-btn:hover {
    background: var(--cb-card-bg, #ffffff);
    border-color: #3b82f6;
    box-shadow: 0 2px 8px rgba(37,99,235,0.08);
}

.hb-preset-icon-wrap {
    width: 32px;
    height: 32px;
    border-radius: 7px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 0.95rem;
    flex-shrink: 0;
}

.hb-preset-info {
    flex: 1;
    min-width: 0;
}

.hb-preset-head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 6px;
}

.hb-preset-title {
    font-size: 0.83rem;
    font-weight: 600;
    color: var(--cb-text, #0f172a);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.hb-preset-cat-tag {
    font-size: 0.65rem;
    font-weight: 500;
    color: #64748b;
    background: rgba(100,116,139,0.1);
    padding: 1px 5px;
    border-radius: 4px;
}

.hb-preset-desc {
    display: block;
    font-size: 0.72rem;
    color: var(--cb-text-muted, #64748b);
    line-height: 1.3;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.hb-preset-add-indicator {
    width: 22px;
    height: 22px;
    border-radius: 50%;
    background: rgba(37,99,235,0.1);
    color: #2563eb;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 0.75rem;
    flex-shrink: 0;
    transition: background 0.15s, color 0.15s;
}

.hb-preset-btn:hover .hb-preset-add-indicator {
    background: #2563eb;
    color: #ffffff;
}

/* 4. Panneau de Prévisualisation Responsive Scaling */
.hb-preview-panel {
    position: sticky;
    top: 80px;
    background: var(--cb-card-bg, #ffffff);
    border: 1px solid var(--cb-border, #e2e8f0);
    border-radius: 14px;
    padding: 12px;
    display: flex;
    flex-direction: column;
    gap: 10px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.02);
}

.hb-preview-toolbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
}

.hb-preview-title {
    font-weight: 700;
    font-size: 0.88rem;
    display: flex;
    align-items: center;
    gap: 6px;
}

.hb-device-pills {
    display: inline-flex;
    gap: 4px;
}

.hb-device-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 32px;
    height: 30px;
    border-radius: 7px;
    border: 1px solid var(--cb-border, #cbd5e1);
    background: var(--cb-bg-alt, #f8fafc);
    color: var(--cb-text, #334155);
    cursor: pointer;
    text-decoration: none;
    font-size: 0.85rem;
    transition: background 0.15s, color 0.15s;
}

.hb-device-btn.is-active {
    background: #2563eb;
    border-color: #2563eb;
    color: #ffffff;
}

.hb-preview-frame-wrap {
    background: var(--cb-bg-alt, #e2e8f0);
    border-radius: 10px;
    padding: 8px;
    height: calc(100vh - 170px);
    min-height: 580px;
    position: relative;
    overflow: hidden;
    display: flex;
    justify-content: flex-start;
    align-items: flex-start;
}

.hb-preview-frame {
    border: 0;
    border-radius: 8px;
    background: #ffffff;
    box-shadow: 0 4px 18px rgba(0,0,0,0.08);
    transition: width 0.2s ease, transform 0.2s ease;
}

/* Modale & État vide */
.hb-empty-state {
    text-align: center;
    padding: 30px 16px;
    border: 2px dashed var(--cb-border, #cbd5e1);
    border-radius: 12px;
    background: var(--cb-bg-alt, #f8fafc);
}

.hb-empty-icon {
    font-size: 2rem;
    color: #94a3b8;
    margin-bottom: 8px;
}

.hb-empty-state h4 {
    margin: 0 0 4px;
    font-size: 0.95rem;
}

.hb-empty-state p {
    margin: 0 0 12px;
    font-size: 0.8rem;
    color: var(--cb-text-muted, #64748b);
}

.hb-modal-overlay {
    position: fixed;
    inset: 0;
    background: rgba(15, 23, 42, 0.65);
    backdrop-filter: blur(4px);
    z-index: 99999;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 20px;
}

.hb-modal-dialog {
    background: var(--cb-card-bg, #ffffff);
    border-radius: 16px;
    width: 100%;
    max-width: 860px;
    max-height: 85vh;
    display: flex;
    flex-direction: column;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.25);
}

.hb-modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 16px 20px;
    border-bottom: 1px solid var(--cb-border, #e2e8f0);
}

.hb-modal-title {
    display: flex;
    align-items: center;
    gap: 10px;
}

.hb-modal-title h3 {
    margin: 0;
    font-size: 1.15rem;
}

.hb-modal-close {
    all: unset;
    cursor: pointer;
    padding: 6px 10px;
    border-radius: 8px;
    color: var(--cb-text-muted, #64748b);
    font-size: 1.1rem;
}

.hb-modal-close:hover {
    background: #f1f5f9;
    color: #0f172a;
}

.hb-modal-body {
    padding: 18px 20px;
    overflow-y: auto;
}

.hb-modal-desc {
    margin: 0 0 14px;
    font-size: 0.88rem;
    color: var(--cb-text-muted, #64748b);
}

.hb-catalog-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
    gap: 12px;
}

.hb-catalog-card {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px 14px;
    border-radius: 10px;
    border: 1px solid var(--cb-border, #e2e8f0);
    background: var(--cb-bg-alt, #f8fafc);
    text-decoration: none;
    color: inherit;
    transition: transform 0.15s, border-color 0.15s, background 0.15s;
}

.hb-catalog-card:hover {
    background: #ffffff;
    border-color: #2563eb;
    box-shadow: 0 4px 14px rgba(37,99,235,0.08);
}

.hb-cat-icon {
    width: 40px;
    height: 40px;
    border-radius: 9px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.15rem;
    flex-shrink: 0;
}

.hb-cat-info {
    flex: 1;
    min-width: 0;
}

.hb-cat-badge {
    font-size: 0.65rem;
    font-weight: 700;
    padding: 1px 6px;
    border-radius: 4px;
    text-transform: uppercase;
}

.hb-cat-title {
    margin: 3px 0 2px;
    font-size: 0.9rem;
    font-weight: 600;
}

.hb-cat-desc {
    margin: 0;
    font-size: 0.74rem;
    color: var(--cb-text-muted, #64748b);
}

.hb-cat-arrow {
    color: #94a3b8;
    font-size: 0.85rem;
}


@media (max-width: 1080px) {
    .hb-builder-layout {
        grid-template-columns: 1fr;
    }
    .hb-builder-sidebar, .hb-preview-panel {
        position: static;
        max-height: none;
    }
}
</style>

<!-- Scripts d'interaction : SortableJS & Toggle AJAX Instantané & Responsive Scaler -->
<script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
<script>
// Commutateur d'onglets de la sidebar
function hbSwitchTab(tabId) {
    const btnSec = document.getElementById('hbTabSections');
    const btnLib = document.getElementById('hbTabLibrary');
    const paneSec = document.getElementById('hbPaneSections');
    const paneLib = document.getElementById('hbPaneLibrary');
    if (!btnSec || !btnLib || !paneSec || !paneLib) return;

    if (tabId === 'sections') {
        btnSec.classList.add('is-active');
        btnLib.classList.remove('is-active');
        paneSec.classList.add('is-active');
        paneLib.classList.remove('is-active');
    } else {
        btnLib.classList.add('is-active');
        btnSec.classList.remove('is-active');
        paneLib.classList.add('is-active');
        paneSec.classList.remove('is-active');
    }
}

// Filtre des presets par catégorie
function hbFilterLibrary(category, pillEl) {
    document.querySelectorAll('.hb-filter-pill').forEach(p => p.classList.remove('is-active'));
    if (pillEl) pillEl.classList.add('is-active');
    document.querySelectorAll('.hb-preset-form-item').forEach(item => {
        if (category === 'all' || item.dataset.category === category) {
            item.style.display = 'block';
        } else {
            item.style.display = 'none';
        }
    });
}

document.addEventListener('DOMContentLoaded', function() {
    const frame = document.getElementById('hbPreviewFrame');
    const wrap = document.getElementById('hbPreviewWrap');
    const SORTABLE_SRC = 'https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js';
    const reorderUrl = '{{ reorderUrl }}';
    const currentTarget = '{{ currentTarget }}';
    const csrfToken = '{{ _csrfToken }}' || (document.querySelector('meta[name="csrf-token"]') ? document.querySelector('meta[name="csrf-token"]').getAttribute('content') : '') || (document.querySelector('input[name="_csrf"]') ? document.querySelector('input[name="_csrf"]').value : '');
    let pendingScroll = 0;

    // Toast de notification instantanée
    function notifyOrderSave(msg, isErr) {
        let toast = document.getElementById('hbOrderToast');
        if (!toast) {
            toast = document.createElement('div');
            toast.id = 'hbOrderToast';
            toast.style.cssText = 'position:fixed;bottom:24px;right:24px;z-index:999999;padding:10px 18px;border-radius:10px;font-size:0.86rem;font-weight:600;box-shadow:0 4px 16px rgba(0,0,0,0.18);transition:opacity 0.25s,transform 0.25s;transform:translateY(10px);opacity:0;';
            document.body.appendChild(toast);
        }
        toast.style.background = isErr ? '#dc2626' : '#10b981';
        toast.style.color = '#ffffff';
        toast.innerHTML = (isErr ? '<i class="fa-solid fa-triangle-exclamation"></i> ' : '<i class="fa-solid fa-circle-check"></i> ') + msg;
        toast.style.opacity = '1';
        toast.style.transform = 'translateY(0)';
        setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transform = 'translateY(10px)';
        }, 2200);
    }

    // Calcul dynamique de mise à l'échelle (Responsive Scaling)
    // En mode "Desktop", l'iframe est forcée à 1280px (pour activer les vraies media-queries desktop et supprimer le burger menu)
    function updatePreviewScale() {
        if (!frame || !wrap) return;
        const device = wrap.dataset.device || 'desktop';
        const availW = wrap.clientWidth - 16;
        const availH = wrap.clientHeight - 16;

        if (device === 'desktop') {
            if (availW >= 1200) {
                // Grand écran : plein format fluide 100% sans mise à l'échelle
                frame.style.width = availW + 'px';
                frame.style.height = availH + 'px';
                frame.style.transform = 'none';
                frame.style.margin = '0';
            } else {
                // Écran plus étroit : maintient le viewport desktop réel de 1200px pour éviter le hamburger menu
                const targetW = 1200;
                const scale = availW / targetW;
                frame.style.width = targetW + 'px';
                frame.style.height = Math.round(availH / scale) + 'px';
                frame.style.transform = 'scale(' + scale + ')';
                frame.style.transformOrigin = 'top left';
                frame.style.margin = '0';
            }
        } else if (device === 'tablet') {
            const targetW = 768;
            const scale = Math.min(1, availW / targetW);
            frame.style.width = targetW + 'px';
            frame.style.height = Math.round(availH / scale) + 'px';
            frame.style.transform = 'scale(' + scale + ')';
            frame.style.transformOrigin = 'top center';
            frame.style.margin = '0 auto';
        } else if (device === 'mobile') {
            const targetW = 390;
            frame.style.width = targetW + 'px';
            frame.style.height = availH + 'px';
            frame.style.transform = 'none';
            frame.style.transformOrigin = 'top center';
            frame.style.margin = '0 auto';
        }
    }

    window.addEventListener('resize', updatePreviewScale);
    updatePreviewScale();

    // Actualisation fluide de l'aperçu
    window.hbRefreshPreview = function() {
        if (!frame) return;
        try { pendingScroll = frame.contentWindow.scrollY || 0; } catch (e) { pendingScroll = 0; }
        try { frame.contentWindow.location.reload(); } catch (e) { frame.src = frame.src; }
    };

    const refreshBtn = document.getElementById('hbPreviewRefresh');
    if (refreshBtn) refreshBtn.addEventListener('click', window.hbRefreshPreview);

    // Switcher de device
    document.querySelectorAll('.hb-device-btn[data-device]').forEach(function(btn) {
        btn.addEventListener('click', function() {
            document.querySelectorAll('.hb-device-btn[data-device]').forEach(b => b.classList.remove('is-active'));
            btn.classList.add('is-active');
            wrap.dataset.device = btn.dataset.device;
            updatePreviewScale();
        });
    });

    // Envoi de l'ordre sauvegardé en AJAX avec CSRF
    function sendReorder(orderedList) {
        fetch(reorderUrl, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': csrfToken
            },
            body: JSON.stringify({
                _csrf: csrfToken,
                blocks: orderedList,
                target: currentTarget
            })
        })
        .then(r => r.json())
        .then(data => {
            if (data.success) {
                notifyOrderSave('Position enregistrée instantanément !', false);
                if (window.hbRefreshPreview) window.hbRefreshPreview();
            } else {
                notifyOrderSave('Erreur : ' + (data.error || 'impossible d\'enregistrer'), true);
            }
        })
        .catch(err => {
            console.error('Erreur réordonnancement:', err);
            notifyOrderSave('Erreur réseau lors de l\'enregistrement', true);
        });
    }

    // 1. Sortable sur la liste de gauche
    const container = document.getElementById('sortable-blocks');
    if (container) {
        new Sortable(container, {
            animation: 160,
            handle: '.hb-card-handle',
            ghostClass: 'hb-sortable-ghost',
            onEnd: function() {
                const blocks = [];
                const cards = container.querySelectorAll('.hb-section-card');
                cards.forEach(function(card, index) {
                    const newOrder = index + 1;
                    const numEl = card.querySelector('.order-num');
                    if (numEl) numEl.textContent = newOrder;
                    blocks.push({ id: card.dataset.id, order: newOrder });
                });
                sendReorder(blocks);
            }
        });
    }

    // 2. Synchronisation et drag-and-drop DIRECT dans l'aperçu
    function leftCard(id) { return document.getElementById('block-card-' + id); }

    function syncLeftOrder(ids) {
        const list = document.getElementById('sortable-blocks');
        if (!list) return;
        ids.forEach(function(id, idx) {
            const card = leftCard(id);
            if (!card) return;
            list.appendChild(card);
            const n = card.querySelector('.order-num');
            if (n) n.textContent = idx + 1;
        });
    }

    function saveOrderFromPreview(stack) {
        const ids = Array.from(stack.children)
            .filter(function(el) { return el.classList.contains('homepage-block') && el.id; })
            .map(function(el) { return el.id.replace(/^block-/, ''); });
        syncLeftOrder(ids);
        sendReorder(ids.map(function(id, i) { return { id: id, order: i + 1 }; }));
    }

    function bindPreview() {
        let doc;
        try { doc = frame.contentDocument; } catch (e) { return; }
        if (!doc || !doc.body) return;
        updatePreviewScale();

        const stack = doc.querySelector('.homebuilder-sections-stack, .homepage-container');
        if (!stack) return;

        if (pendingScroll) {
            try { frame.contentWindow.scrollTo(0, pendingScroll); } catch (e) {}
            pendingScroll = 0;
        }

        if (!doc.getElementById('hb-ov-style')) {
            const st = doc.createElement('style');
            st.id = 'hb-ov-style';
            st.textContent = [
                '.homepage-block{position:relative;outline:2px dashed transparent;outline-offset:-2px;transition:outline-color .15s ease,opacity .15s ease}',
                '.homepage-block:hover{outline-color:rgba(37,99,235,.85)}',
                '.homepage-block.hb-ov-selected{outline:3px solid #2563eb}',
                '.homepage-block.hb-preview-inactive{opacity:.35}',
                '.hb-ov-bar{position:absolute;top:8px;right:8px;z-index:2147483000;display:none;gap:4px;background:#0f172a;border-radius:9px;padding:4px 6px;box-shadow:0 4px 14px rgba(0,0,0,.35);font:600 12px/1 system-ui,sans-serif}',
                '.homepage-block:hover>.hb-ov-bar,.homepage-block.hb-ov-selected>.hb-ov-bar{display:flex}',
                '.hb-ov-bar button{all:unset;box-sizing:border-box;cursor:pointer;color:#f8fafc;padding:5px 8px;border-radius:6px;white-space:nowrap;font-size:11px;}',
                '.hb-ov-bar button:hover{background:#2563eb}',
                '.hb-ov-bar button.hb-ov-danger:hover{background:#dc2626}',
                '.hb-ov-bar .hb-ov-drag{cursor:grab}',
                '.hb-ov-ghost{opacity:.3}'
            ].join('');
            doc.head.appendChild(st);
        }

        const blocks = Array.from(stack.children).filter(function(el) { return el.classList.contains('homepage-block') && el.id; });
        blocks.forEach(function(el) {
            if (el.querySelector(':scope > .hb-ov-bar')) return;
            const id = el.id.replace(/^block-/, '');
            const card = leftCard(id);
            if (!card) return;
            const editLink = card.querySelector('a[href*="/edit/"]');
            const styleLink = card.querySelector('a[href*="/styles/"]');
            const toggle = card.querySelector('.hb-toggle-checkbox');
            const delBtn = card.querySelector('.hb-mini-del');

            const bar = doc.createElement('div');
            bar.className = 'hb-ov-bar';
            bar.contentEditable = 'false';
            const mk = function(label, title, cls, fn) {
                const b = doc.createElement('button');
                b.type = 'button'; b.textContent = label; b.title = title;
                if (cls) b.className = cls;
                if (fn) b.addEventListener('click', function(ev) { ev.preventDefault(); ev.stopPropagation(); fn(); });
                bar.appendChild(b);
                return b;
            };
            mk('⠿', 'Glisser pour déplacer', 'hb-ov-drag', null);
            mk('↑', 'Monter', '', function() {
                const prev = el.previousElementSibling && el.previousElementSibling.classList.contains('homepage-block') ? el.previousElementSibling : null;
                if (prev) { stack.insertBefore(el, prev); saveOrderFromPreview(stack); }
            });
            mk('↓', 'Descendre', '', function() {
                const next = el.nextElementSibling && el.nextElementSibling.classList.contains('homepage-block') ? el.nextElementSibling : null;
                if (next) { stack.insertBefore(next, el); saveOrderFromPreview(stack); }
            });
            if (editLink) mk('Éditer', 'Modifier le contenu', '', function() { window.location.href = editLink.href; });
            if (styleLink) mk('Design', 'Couleurs et styles de la section', '', function() { window.location.href = styleLink.href; });
            if (toggle) mk(el.classList.contains('hb-preview-inactive') ? 'Afficher' : 'Masquer', 'Afficher / masquer sur le site', '', function() { toggle.click(); });
            if (delBtn) mk('✕', 'Supprimer la section', 'hb-ov-danger', function() {
                if (!window.confirm('Supprimer cette section ?')) return;
                const f = delBtn.closest('form'); if (f) f.submit();
            });
            el.appendChild(bar);

            el.addEventListener('click', function(ev) {
                if (ev.target.closest('.hb-ov-bar')) return;
                if (ev.target.closest('a,button,input,select,textarea')) { ev.preventDefault(); }
                blocks.forEach(function(b) { b.classList.toggle('hb-ov-selected', b === el); });
                hbSwitchTab('sections');
                card.scrollIntoView({ behavior: 'smooth', block: 'center' });
                card.style.borderColor = '#2563eb';
                card.style.boxShadow = '0 0 0 3px rgba(37,99,235,0.3)';
                setTimeout(function() { card.style.borderColor = ''; card.style.boxShadow = ''; }, 1400);
            }, true);
        });

        // Neutralise les clics sur les liens du site dans la preview
        doc.querySelectorAll('a[href]').forEach(function(a) {
            if (a.closest('.hb-ov-bar')) return;
            a.addEventListener('click', function(ev) { ev.preventDefault(); });
        });

        const startSortable = function() {
            if (!frame.contentWindow.Sortable || stack.__hbSortable) return;
            stack.__hbSortable = true;
            new frame.contentWindow.Sortable(stack, {
                draggable: '.homepage-block',
                handle: '.hb-ov-drag',
                animation: 160,
                ghostClass: 'hb-ov-ghost',
                onEnd: function() { saveOrderFromPreview(stack); }
            });
        };
        if (frame.contentWindow.Sortable) { startSortable(); }
        else if (!doc.getElementById('hb-ov-sortable')) {
            const sc = doc.createElement('script');
            sc.id = 'hb-ov-sortable';
            sc.src = SORTABLE_SRC;
            sc.onload = startSortable;
            doc.head.appendChild(sc);
        }
    }

    if (frame) {
        frame.addEventListener('load', bindPreview);
    }

    // 3. Bascule On/Off Directe en AJAX avec token CSRF
    document.querySelectorAll('.hb-toggle-checkbox').forEach(function(checkbox) {
        checkbox.addEventListener('change', function() {
            const url = this.dataset.url;
            const blockId = this.dataset.id;
            const card = document.getElementById('block-card-' + blockId) || this.closest('.hb-section-card');
            const activeCounter = document.getElementById('hbActiveCount');

            fetch(url, {
                method: 'POST',
                headers: {
                    'X-Requested-With': 'XMLHttpRequest',
                    'X-CSRF-Token': csrfToken
                }
            })
            .then(r => r.json())
            .then(data => {
                if (data.success) {
                    if (data.active) {
                        card.classList.remove('is-disabled');
                    } else {
                        card.classList.add('is-disabled');
                    }
                    if (window.hbRefreshPreview) window.hbRefreshPreview();
                    if (activeCounter) {
                        const count = document.querySelectorAll('.hb-section-card:not(.is-disabled)').length;
                        activeCounter.textContent = count;
                    }
                    notifyOrderSave(data.active ? 'Section activée (visible)' : 'Section masquée (invisible)', false);
                } else {
                    notifyOrderSave('Erreur: ' + (data.error || 'Impossible de changer l\'état'), true);
                    checkbox.checked = !checkbox.checked;
                }
            })
            .catch(err => {
                console.error(err);
                checkbox.checked = !checkbox.checked;
                notifyOrderSave('Erreur réseau', true);
            });
        });
    });

    // 4. Modale Catalogue Avancé
    const openBtn = document.getElementById('hbOpenCatalogBtn');
    const closeBtn = document.getElementById('hbCloseCatalogBtn');
    const modal = document.getElementById('hbCatalogModal');

    if (openBtn && modal) {
        openBtn.addEventListener('click', () => { modal.style.display = 'flex'; });
    }
    if (closeBtn && modal) {
        closeBtn.addEventListener('click', () => { modal.style.display = 'none'; });
    }
    if (modal) {
        modal.addEventListener('click', (e) => { if (e.target === modal) modal.style.display = 'none'; });
    }
});
</script>
<style>
/* === HOMEBUILDER LISTE : STUDIO PLEIN ÉCRAN + BIBLIOTHÈQUE VISUELLE === */
body.evo-studio-fullscreen-active #header.adm-topbar,
body.evo-studio-fullscreen-active .adm-page-header,
body.evo-studio-fullscreen-active #alert-msg,
body.evo-studio-fullscreen-active #container > :not(#body),
body:has(section.hb-index-fullscreen) #header.adm-topbar,
body:has(section.hb-index-fullscreen) .adm-page-header { display: none; }

section.hb-index-fullscreen {
    position: fixed; inset: 0; z-index: 1070; margin: 0; padding: 0;
    background: #f1f5f9; color: #0f172a;
    display: flex; flex-direction: column; overflow: hidden;
}
section.hb-index-fullscreen .hb-topbar {
    height: 56px; flex: 0 0 56px; margin: 0; padding: 0 14px;
    background: #ffffff; border-bottom: 1px solid #e2e8f0;
    display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: nowrap; z-index: 30;
}
section.hb-index-fullscreen .hb-title-group { display: inline-flex; align-items: center; gap: 10px; flex-wrap: nowrap; min-width: 0; }
section.hb-index-fullscreen .hb-title-group h2 { margin: 0; font-size: 0.96rem; white-space: nowrap; }
section.hb-index-fullscreen .hb-target-bar { display: inline-flex; align-items: center; gap: 6px; margin: 0; position: relative; }
section.hb-index-fullscreen .hb-target-dropdown { max-width: 240px; padding: 5px 8px; font-size: 0.8rem; margin: 0; }
section.hb-index-fullscreen .hb-newpage-inline-form { display: none; position: absolute; top: calc(100% + 8px); left: 0; z-index: 50; background: #ffffff; border: 1px solid #cbd5e1; border-radius: 10px; padding: 10px; box-shadow: 0 12px 28px rgba(15,23,42,0.18); gap: 6px; }
section.hb-index-fullscreen .hb-newpage-inline-form.is-open { display: flex; align-items: center; }
section.hb-index-fullscreen .hb-actions-group { display: inline-flex; align-items: center; gap: 6px; flex-wrap: nowrap; white-space: nowrap; }
section.hb-index-fullscreen .hb-builder-layout { position: relative; flex: 1 1 auto; display: block; height: calc(100vh - 56px); overflow: hidden; }
section.hb-index-fullscreen .hb-preview-panel { position: absolute; inset: 0; top: 0; height: 100%; border: 0; border-radius: 0; z-index: 1; }
section.hb-index-fullscreen .hb-builder-sidebar {
    position: absolute; top: 12px; left: 12px; bottom: 12px; max-height: none; width: min(390px, calc(100vw - 24px));
    z-index: 15; background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1; border-radius: 14px;
    box-shadow: 0 20px 48px rgba(15, 23, 42, 0.24); padding: 14px; overflow-y: auto;
    transition: transform .22s cubic-bezier(.16,1,.3,1), opacity .18s;
}
section.hb-index-fullscreen.is-drawer-hidden .hb-builder-sidebar { transform: translateX(-110%); opacity: 0; pointer-events: none; }
.hb-drawer-mini-head { display: flex; align-items: center; justify-content: space-between; padding-bottom: 10px; margin-bottom: 8px; border-bottom: 1px solid #e2e8f0; font-weight: 700; font-size: 0.86rem; }
.hb-drawer-close-btn { width: 28px; height: 28px; border-radius: 7px; border: 1px solid #cbd5e1; background: #f8fafc; color: #0f172a; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; padding: 0; }
.hb-section-card.is-selected-preview { border-color: #2563eb; background: #eff6ff; box-shadow: 0 0 0 2px rgba(37,99,235,0.22); }
.hb-modal-cats-bar { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 14px; }
.hb-cat-svg-thumb { width: 78px; height: 46px; flex-shrink: 0; border-radius: 7px; background: #f1f5f9; color: #2563eb; display: flex; align-items: center; justify-content: center; padding: 3px; }
.hb-cat-svg-thumb svg { width: 100%; height: 100%; }
</style>
<script src="/plugin/homebuilder/template/admin/index-studio.js?v=20261203a" defer></script>
