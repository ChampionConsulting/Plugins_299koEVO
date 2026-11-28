<style>#content.homebuilder-admin { max-width: none; padding-left: 20px; padding-right: 20px; }</style>
<section class="overflow-auto">
    <header><i class="fa-solid fa-layer-group"></i> Modifier la section</header>

    <div style="margin-bottom: 16px;">
        <a href="{{ ROUTER.generate('admin-homebuilder') }}" class="button secondary">
            <i class="fa-solid fa-arrow-left"></i> Retour à la liste
        </a>
    </div>

    <form method="POST" action="{{ edit_send_link }}">
    {{SHOW.tokenField}}
        <div style="background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
            <textarea id="content" name="content" rows="10" class="editor">{{ content }}</textarea>

            <label style="margin-top: 12px; display: inline-flex; align-items: center; gap: 8px;">
                <input type="checkbox" name="active" {% IF active %}checked{% ENDIF %}>
                Section active (visible sur la page d'accueil)
            </label>
        </div>

        <!-- Options HERO -->
        <div id="hero-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-star" style="color:var(--evo-primary,#0ea5e9);"></i> Bannière Hero d'accueil</h3>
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
        <div id="columns-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-table-columns" style="color:var(--evo-primary,#0ea5e9);"></i> Colonnes / Grille de services ou cartes</h3>
            <p style="color: var(--adm-text-muted);">Personnalisez chaque colonne avec une image de fond (cartes photographiques), une icône FontAwesome, un titre, un texte descriptif et un bouton d'action.</p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 16px;">
                <!-- Col 1 -->
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--evo-surface-alt, #f8fafc);">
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
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--evo-surface-alt, #f8fafc);">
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
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--evo-surface-alt, #f8fafc);">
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
                <div style="border: 1px solid var(--adm-border); border-radius: 8px; padding: 14px; background: var(--evo-surface-alt, #f8fafc);">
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
        <div id="searchmaps-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-map-location-dot" style="color:var(--evo-primary,#0ea5e9);"></i> Carte interactive SearchMaps</h3>
            <p style="color: var(--adm-text-muted);">Affiche un bloc connecté au plugin SearchMaps pour inviter vos visiteurs à explorer les commerces locaux.</p>
            <label for="searchmaps_height">Hauteur du bloc</label>
            <input type="text" id="searchmaps_height" name="searchmaps_height" value="{{ searchmaps_height }}" placeholder="400px">
        </div>

        <!-- Options PRORDV -->
        <div id="prordv-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-calendar-check" style="color:var(--evo-primary,#0ea5e9);"></i> Prise de RDV ProRdv</h3>
            <p style="color: var(--adm-text-muted);">Affiche un appel à l'action incitant vos visiteurs à réserver un créneau en ligne.</p>
            <label for="prordv_button_text">Texte du bouton</label>
            <input type="text" id="prordv_button_text" name="prordv_button_text" value="{{ prordv_button_text }}" placeholder="Prendre rendez-vous en ligne">
            <label for="prordv_url">Lien du bouton</label>
            <input type="text" id="prordv_url" name="prordv_url" value="{{ prordv_url }}" placeholder="/rendez-vous">
        </div>

        <!-- Options bouton -->
        <div id="button-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
        <div id="table-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Options du tableau</h3>
            <p style="color: var(--adm-text-muted);">Affichez des données structurées dans un tableau.</p>
            <label for="table_headers">En-têtes (séparés par des virgules)</label>
            <input type="text" id="table_headers" name="table_headers" value="{{ table_headers }}" placeholder="Nom, Email, Téléphone">
            <label for="table_rows">Lignes (JSON)</label>
            <textarea id="table_rows" name="table_rows" rows="5" placeholder="[['John', 'john@example.com', '0123456789']]">{{ table_rows }}</textarea>
        </div>

        <!-- Options formulaire -->
        <div id="form-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
        <div id="image-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
        <div id="latest-articles-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Derniers articles</h3>
            <p style="color: var(--adm-text-muted);">Affiche automatiquement les derniers articles du plugin Blog.</p>
            <label for="latest_articles_count">Nombre d'articles à afficher</label>
            <input type="number" min="1" max="6" id="latest_articles_count" name="latest_articles_count" value="{{ latest_articles_count }}">
        </div>

        <!-- Options sondages -->
        <div id="latest-sondages-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Sondages</h3>
            <p style="color: var(--adm-text-muted);">Liste les sondages actifs si le plugin est installé.</p>
            <label for="latest_sondages_count">Nombre de sondages</label>
            <input type="number" min="1" max="4" id="latest_sondages_count" name="latest_sondages_count" value="{{ latest_sondages_count }}">
        </div>

        <!-- Options livre d'or -->
        <div id="guestbook-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;">Livre d'or</h3>
            <label for="guestbook_button_text">Texte du bouton</label>
            <input type="text" id="guestbook_button_text" name="guestbook_button_text" value="{{ guestbook_button_text }}">
        </div>

        <!-- Options À propos / Split -->
        <div id="split-about-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
        <div id="cta-banner-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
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
        <div id="items-options" class="form-section-panel" style="display: none; background: var(--evo-card-bg,#fff); border: 1px solid var(--adm-border); border-radius: 10px; padding: 20px; margin-bottom: 16px;">
            <h3 style="margin-top: 0;"><i class="fa-solid fa-cubes-stacked" style="color: #2563eb;"></i> Éléments de la section (JSON structuré)</h3>
            <p style="color: var(--adm-text-muted); font-size: 0.85rem;">Personnalisez les éléments (chiffres, étapes, cartes de tarifs, témoignages, questions/réponses ou coordonnées) :</p>
            <textarea id="items_json" name="items_json" rows="8" style="font-family: monospace; font-size: 0.85rem;">{{ items_json }}</textarea>
        </div>

        <div style="display: flex; gap: 10px; margin-top: 20px;">
            <button type="submit" class="button">
                <i class="fa-regular fa-floppy-disk"></i> Enregistrer les modifications
            </button>
            <a href="{{ ROUTER.generate('admin-homebuilder') }}" class="button secondary">Annuler</a>
        </div>
    </form>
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
            'contact_info': 'items-options'
        };
        if (panels[type]) {
            var el = document.getElementById(panels[type]);
            if (el) el.style.display = 'block';
        }
    }
    document.getElementById('type').addEventListener('change', updateOptions);
    updateOptions();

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
});
</script>
