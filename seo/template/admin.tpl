<section class="module-card">
    <header><i class="fa-solid fa-magnifying-glass-chart"></i> {{ Lang.seo.name }}</header>

    {% if pillarSuggestions and pillarSuggestions|length > 0 %}
    <div class="alert alert-warning" style="margin: 12px 16px;">
        <strong><i class="fa-solid fa-lightbulb"></i> Opportunités SEO détectées (Google Search Console) :</strong>
        <ul style="margin: 8px 0 0 18px; padding: 0;">
            {% for sug in pillarSuggestions|slice(0, 5) %}
            <li style="margin-bottom: 4px;">
                {{ sug.alert_message }}
                <small style="opacity: 0.8;">(pos. moy. {{ sug.avg_position }})</small>
            </li>
            {% endfor %}
        </ul>
    </div>
    {% endif %}

    <form method="post" action="{{ ROUTER.generate("seo-admin-save")}}" enctype="multipart/form-data">
        {{ SHOW.tokenField }}

        <div class="tabs-container" data-tab-key="seo">
            <ul class="tabs-header">
                <li class="default-tab" data-tab="general">
                    <i class="fa-solid fa-sliders"></i> {{ Lang.seo.tab.general }}
                </li>
                <li data-tab="pillars">
                    <i class="fa-solid fa-layer-group"></i> Pages Piliers &amp; GSC
                    {% if pillarSuggestions and pillarSuggestions|length > 0 %}
                    <span class="badge badge-warning">{{ pillarSuggestions|length }}</span>
                    {% endif %}
                </li>
                <li data-tab="social">
                    <i class="fa-solid fa-share-nodes"></i> {{ Lang.seo.tab.social }}
                </li>
                <li data-tab="redirects">
                    <i class="fa-solid fa-route"></i> {{ Lang.seo.tab.redirects }}
                </li>
                <li data-tab="help">
                    <i class="fa-solid fa-circle-question"></i> {{ Lang.seo.tab.help }}
                </li>
            </ul>

            <ul class="tabs">
                <!-- TAB GENERAL -->
                <li class="tab">
                    <section>
                        <header>{{ Lang.seo.display }}</header>
                        <p>
                            <label for="position">{{ Lang.seo.menu-position }}</label>
                            <select name="position" id="position">
                                <option value="menu_right" {% if position == "menu_right" or position == "menu" %}selected{% endif %}>{{ Lang.seo.nav-menu-right }}</option>
                                <option value="menu_left" {% if position == "menu_left" %}selected{% endif %}>{{ Lang.seo.nav-menu-left }}</option>
                                <option value="footer" {% if position == "footer" %}selected{% endif %}>{{ Lang.seo.top-footer-page }}</option>
                                <option value="endfooter" {% if position == "endfooter" %}selected{% endif %}>{{ Lang.seo.bottom-footer-page }}</option>
                                <option value="float" {% if position == "float" %}selected{% endif %}>{{ Lang.seo.float }}</option>
                            </select>
                        </p>
                    </section>
                    <section>
                        <header>{{ Lang.seo.google }}</header>
                        <p>
                            <label for="trackingId">{{ Lang.seo.analytics.id }}</label>
                            <input type="text" name="trackingId" id="trackingId" value="{{ runPlugin.getConfigVal("trackingId") }}" />
                        </p>
                        <p>
                            <label for="wt">{{ Lang.seo.analytics.meta }}</label>
                            <input type="text" name="wt" id="wt" value="{{ runPlugin.getConfigVal("wt") }}" />
                        </p>
                    </section>
                    <section>
                        <header>{{ Lang.seo.sitemap.title }}</header>
                        <p>{{ Lang.seo.sitemap.help }}</p>
                        <button type="submit" formaction="{{ ROUTER.generate("seo-admin-generate-sitemap") }}" class="button secondary">
                            <i class="fa-solid fa-sitemap"></i> {{ Lang.seo.sitemap.generate }}
                        </button>
                    </section>
                </li>

                <!-- TAB PAGES PILIERS & GSC -->
                <li class="tab">
                    <section>
                        <header><i class="fa-solid fa-radar"></i> Sujets piliers détectés (GSC 30 derniers jours)</header>
                        {% if popularMeta %}
                        <p><small>Dernier croisement GSC + LightStats : <strong>{{ popularMeta.generated_at }}</strong> — {{ popularMeta.counts.total|default(0) }} fiches populaires en cache (<code>popular_pois.json</code>).</small></p>
                        {% endif %}
                        {% if pillarSuggestions and pillarSuggestions|length > 0 %}
                        <div style="overflow-x: auto;">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Alerte détectée</th>
                                        <th>Slug suggéré</th>
                                        <th>Impressions / Clics</th>
                                        <th>Requêtes exemples</th>
                                        <th>Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {% for sug in pillarSuggestions %}
                                    <tr>
                                        <td><strong>{{ sug.alert_message }}</strong></td>
                                        <td><code>/{{ sug.suggested_slug }}</code></td>
                                        <td>{{ sug.impressions }} imp. / {{ sug.clicks }} clics (pos. {{ sug.avg_position }})</td>
                                        <td>
                                            {% for sq in sug.sample_queries|slice(0, 3) %}
                                            <span class="badge badge-secondary">{{ sq.query }} ({{ sq.impressions }})</span>
                                            {% endfor %}
                                        </td>
                                        <td>
                                            <button type="button" class="button primary outline" onclick="vbPrefillPillar('{{ sug.suggested_slug|e('js') }}', '{{ sug.label|e('js') }}', '{{ sug.topic|e('js') }}')">
                                                <i class="fa-solid fa-plus"></i> Créer
                                            </button>
                                        </td>
                                    </tr>
                                    {% endfor %}
                                </tbody>
                            </table>
                        </div>
                        {% else %}
                        <p>Aucune suggestion en attente pour le moment (exécutez le cron GSC + LightStats pour actualiser).</p>
                        {% endif %}
                    </section>

                    <section>
                        <header><i class="fa-solid fa-layer-group"></i> Créer / Modifier une Page Pilier dynamique (PoiData + tri LightStats)</header>
                        <div class="grid">
                            <p>
                                <label for="pillar_slug">Slug URL (ex: <code>boucheries-bourges</code>)</label>
                                <input type="text" name="pillar_slug" id="pillar_slug" placeholder="boucheries-bourges" />
                            </p>
                            <p>
                                <label for="pillar_label">Libellé court (menu / pilule)</label>
                                <input type="text" name="pillar_label" id="pillar_label" placeholder="Boucheries à Bourges" />
                            </p>
                        </div>
                        <div class="grid">
                            <p>
                                <label for="pillar_title">Titre H1</label>
                                <input type="text" name="pillar_title" id="pillar_title" placeholder="Les meilleures boucheries à Bourges" />
                            </p>
                            <p>
                                <label for="pillar_link_label">Lien retour sur fiches POI (ex: Voir toutes les boucheries à Bourges)</label>
                                <input type="text" name="pillar_link_label" id="pillar_link_label" placeholder="Voir toutes les boucheries à Bourges" />
                            </p>
                        </div>
                        <div class="grid">
                            <p>
                                <label for="pillar_category">Catégorie PoiData (optionnel)</label>
                                <input type="text" name="pillar_category" id="pillar_category" placeholder="ex: commerce" />
                            </p>
                            <p>
                                <label for="pillar_subcategory">Sous-catégorie PoiData (optionnel)</label>
                                <input type="text" name="pillar_subcategory" id="pillar_subcategory" placeholder="ex: boulangerie-patisserie" />
                            </p>
                            <p>
                                <label for="pillar_keyword">Mot-clé filtre (optionnel)</label>
                                <input type="text" name="pillar_keyword" id="pillar_keyword" placeholder="ex: boucherie" />
                            </p>
                            <p>
                                <label for="pillar_min_datascore">Datascore min.</label>
                                <input type="number" name="pillar_min_datascore" id="pillar_min_datascore" value="60" min="0" max="100" />
                            </p>
                        </div>
                        <div class="grid">
                            <p>
                                <label for="pillar_meta_title">Meta Title SEO</label>
                                <input type="text" name="pillar_meta_title" id="pillar_meta_title" />
                            </p>
                            <p>
                                <label for="pillar_meta_description">Meta Description SEO</label>
                                <input type="text" name="pillar_meta_description" id="pillar_meta_description" />
                            </p>
                        </div>
                        <p>
                            <label for="pillar_intro_html">Texte d'intro SEO éditable (HTML autorisé)</label>
                            <textarea name="pillar_intro_html" id="pillar_intro_html" rows="4" placeholder="<p>Découvrez notre sélection...</p>"></textarea>
                        </p>
                        <p>
                            <label><input type="checkbox" name="pillar_active" id="pillar_active" value="1" checked /> Page pilier active</label>
                        </p>
                        <button type="submit" formaction="{{ ROUTER.generate("seo-admin-save-pillar") }}" class="button primary">
                            <i class="fa-solid fa-save"></i> Enregistrer la page pilier
                        </button>
                    </section>

                    {% if pillarPages and pillarPages|length > 0 %}
                    <section>
                        <header><i class="fa-solid fa-list"></i> Pages Piliers configurées ({{ pillarPages|length }})</header>
                        <table>
                            <thead>
                                <tr>
                                    <th>URL</th>
                                    <th>Titre</th>
                                    <th>Filtre PoiData</th>
                                    <th>Statut</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                {% for pp in pillarPages %}
                                <tr>
                                    <td><a href="{{ SHOW.siteUrl }}/{{ pp.slug }}" target="_blank">/{{ pp.slug }}</a></td>
                                    <td>{{ pp.title }}</td>
                                    <td>
                                        {% if pp.category %}cat: <code>{{ pp.category }}</code> {% endif %}
                                        {% if pp.subcategory %}sub: <code>{{ pp.subcategory }}</code> {% endif %}
                                        {% if pp.keyword %}kw: <code>{{ pp.keyword }}</code>{% endif %}
                                    </td>
                                    <td>
                                        {% if pp.active %}
                                        <span class="badge badge-success">Active</span>
                                        {% else %}
                                        <span class="badge badge-secondary">Inactive</span>
                                        {% endif %}
                                    </td>
                                    <td style="display:flex;gap:6px;">
                                        <button type="button" class="button secondary outline" onclick='vbEditPillar({{ pp|json_encode|raw }})'>Éditer</button>
                                        <button type="submit" name="pillar_slug" value="{{ pp.slug }}" formaction="{{ ROUTER.generate("seo-admin-delete-pillar") }}" class="button error outline" onclick="return confirm('Supprimer /{{ pp.slug }} ?');">Supprimer</button>
                                    </td>
                                </tr>
                                {% endfor %}
                            </tbody>
                        </table>
                    </section>
                    {% endif %}
                </li>

                <!-- TAB SOCIAL -->
                <li class="tab">
                    <section>
                        <header>{{ Lang.seo.og.image.global }}</header>
                        <p>
                            <label for="defaultOgImage">{{ Lang.seo.og.image.label }}</label>
                            <input type="text" name="defaultOgImage" id="defaultOgImage" value="{{ runPlugin.getConfigVal("defaultOgImage") }}" placeholder="https://..." />
                            <small>{{ Lang.seo.og.image.help }}</small>
                        </p>
                    </section>

                    <section>
                        <header>{{ Lang.seo.socials-links }}</header>
                        {% set social = seoGetSocialVars() %}
                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1rem;">
                        {% for k, v in social %}
                        <p>
                            <label for="{{ v }}"><i class="fa-brands fa-{{ v }}"></i>&nbsp;{{ k }}</label>
                            <input placeholder="" type="text" name="{{ v }}" id="{{ v }}" value="{{ runPlugin.getConfigVal(v) }}" />
                        </p>
                        {% endfor %}
                        </div>
                    </section>

                    <section>
                        <header>{{ Lang.seo.share-settings }}</header>
                        <div class="seo-network" style="margin-bottom: 14px;">
                            <label><input type="checkbox" name="facebook_enabled" {% if socialConfig.facebook.enabled %}checked{% endif %}> Facebook</label>
                            <div class="seo-network-fields" style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 8px;">
                                <input type="text" name="facebook_appId" value="{{ socialConfig.facebook.appId }}" placeholder="App ID">
                                <input type="text" name="facebook_accessToken" value="{{ socialConfig.facebook.accessToken }}" placeholder="Access Token">
                            </div>
                        </div>
                        <div class="seo-network">
                            <label><input type="checkbox" name="x_enabled" {% if socialConfig.x.enabled %}checked{% endif %}> X (Twitter)</label>
                            <input type="text" name="x_bearerToken" value="{{ socialConfig.x.bearerToken }}" placeholder="Bearer Token" style="margin-top: 8px;">
                        </div>
                    </section>
                </li>

                <!-- TAB REDIRECTS -->
                <li class="tab">
                    <section>
                        <header>{{ Lang.seo.redirects.new }}</header>
                        <div style="display: flex; gap: 1rem; align-items: flex-end; flex-wrap: wrap;">
                            <p style="flex: 2; min-width: 200px;">
                                <label>{{ Lang.seo.redirects.from }}</label>
                                <input type="text" name="new_redirect_from" placeholder="/ancienne-page">
                            </p>
                            <p style="flex: 2; min-width: 200px;">
                                <label>{{ Lang.seo.redirects.to }}</label>
                                <input type="text" name="new_redirect_to" placeholder="/nouvelle-page">
                            </p>
                            <p style="flex: 1; min-width: 140px;">
                                <label>{{ Lang.seo.redirects.code }}</label>
                                <select name="new_redirect_code">
                                    <option value="301">301 (Permanent)</option>
                                    <option value="302">302 (Temporaire)</option>
                                </select>
                            </p>
                        </div>
                    </section>

                    <div class="table-responsive">
                        <table>
                            <thead>
                                <tr>
                                    <th>{{ Lang.seo.redirects.from }}</th>
                                    <th>{{ Lang.seo.redirects.to }}</th>
                                    <th>{{ Lang.seo.redirects.code }}</th>
                                    <th>{{ Lang.seo.redirects.hits }}</th>
                                    <th style="text-align: right;">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                {% for r in redirects %}
                                <tr>
                                    <td><code>{{ r.old_url }}</code></td>
                                    <td><code>{{ r.new_url }}</code></td>
                                    <td>{{ r.code }}</td>
                                    <td>{{ r.hits }} {% if r.last_hit %}<small>({{ r.last_hit }})</small>{% endif %}</td>
                                    <td style="text-align: right;">
                                        <button type="submit" formaction="{{ ROUTER.generate("seo-admin-delete-redirect", {"id": r.id}) }}" class="button alert small" onclick="return confirm('Supprimer cette redirection ?')">
                                            <i class="fa-solid fa-trash"></i>
                                        </button>
                                    </td>
                                </tr>
                                {% endfor %}
                            </tbody>
                        </table>
                    </div>
                </li>

                <!-- TAB HELP -->
                <li class="tab">
                    <section>
                        <header><i class="fa-brands fa-google"></i> {{ Lang.seo.google }}</header>
                        <p><strong>{{ Lang.seo.analytics.id }} :</strong> {{ Lang.seo.analytics.id.desc }}<br>
                        <small>Note technique : ce champ injecte le script historique Google Analytics (<code>analytics.js</code>). Si vous préférez une mesure locale sans traceur Google, laissez ce champ vide et utilisez <strong>LightStats</strong>.</small></p>
                        <p><strong>{{ Lang.seo.analytics.meta }} :</strong> {{ Lang.seo.analytics.meta.desc }} Permet à Google Search Console de vérifier que vous êtes propriétaire du site.</p>
                        <p><strong>{{ Lang.seo.sitemap.title }} :</strong> Génère le fichier <code>/sitemap.xml</code> à la racine du site afin d'aider les moteurs de recherche à indexer vos pages et articles publics.</p>
                    </section>

                    <section>
                        <header><i class="fa-solid fa-share-nodes"></i> OpenGraph, Liens &amp; Partage Social (Facebook / X)</header>
                        <p><strong>Image OpenGraph globale :</strong> Définit l'image affichée par défaut en aperçu lorsqu'une page du site est partagée sur Facebook, WhatsApp, Discord ou LinkedIn (si la page ou l'article n'a pas déjà d'image mise en avant).</p>
                        <p><strong>Liens sur les réseaux sociaux :</strong> Affiche les icônes vers vos profils officiels dans la zone choisie (<em>Menu</em>, <em>Pied de page</em> ou <em>Flottant</em>).</p>
                        <p><strong>Partage automatique (App ID Facebook / Access Token / Bearer Token X) :</strong> Lorsqu'un réseau est coché et configuré, le plugin tente de publier automatiquement un lien sur votre Page Facebook ou compte X à chaque enregistrement d'un nouvel article de blog (via l'API Graph Facebook avec votre <em>Page Access Token</em> issu de votre App Facebook, ou l'API X avec votre <em>Bearer Token</em>).</p>
                    </section>

                    <section>
                        <header><i class="fa-solid fa-route"></i> Fonctionnement des Redirections (301 / 302)</header>
                        <p>Avant d'afficher une page ou une erreur 404, le site vérifie si l'URL demandée correspond à une règle enregistrée :</p>
                        <ul>
                            <li><strong>301 (Permanent) :</strong> à utiliser quand une ancienne page a changé d'adresse définitivement (transfère le référencement vers la nouvelle URL).</li>
                            <li><strong>302 (Temporaire) :</strong> à utiliser pour une redirection ponctuelle sans modifier l'indexation définitive.</li>
                        </ul>
                        <p>La colonne <strong>{{ Lang.seo.redirects.hits }}</strong> indique combien de fois chaque redirection a été déclenchée côté visiteurs.</p>
                    </section>
                </li>
            </ul>
        </div>

        <div style="margin-top: 16px;">
            <button type="submit" class="button success">
                <i class="fa-solid fa-check"></i> {{ Lang.submit }}
            </button>
        </div>
    </form>
</section>
<script>
function vbPrefillPillar(slug, label, topic) {
    document.getElementById('pillar_slug').value = slug;
    document.getElementById('pillar_label').value = label + ' à Bourges';
    document.getElementById('pillar_title').value = label + ' à Bourges : adresses, horaires et avis';
    document.getElementById('pillar_link_label').value = 'Voir : ' + label + ' à Bourges';
    document.getElementById('pillar_keyword').value = topic;
    document.getElementById('pillar_meta_title').value = label + ' à Bourges — Annuaire & Horaires | Vivre Bourges';
    document.getElementById('pillar_meta_description').value = 'Retrouvez les meilleures adresses pour ' + label.toLowerCase() + ' à Bourges : horaires, coordonnées et établissements populaires.';
    document.getElementById('pillar_active').checked = true;
    document.getElementById('pillar_slug').scrollIntoView({behavior: 'smooth', block: 'center'});
}
function vbEditPillar(pp) {
    document.getElementById('pillar_slug').value = pp.slug || '';
    document.getElementById('pillar_label').value = pp.label || '';
    document.getElementById('pillar_title').value = pp.title || '';
    document.getElementById('pillar_link_label').value = pp.link_label || '';
    document.getElementById('pillar_category').value = pp.category || '';
    document.getElementById('pillar_subcategory').value = pp.subcategory || '';
    document.getElementById('pillar_keyword').value = pp.keyword || '';
    document.getElementById('pillar_min_datascore').value = pp.min_datascore !== undefined ? pp.min_datascore : 60;
    document.getElementById('pillar_meta_title').value = pp.meta_title || '';
    document.getElementById('pillar_meta_description').value = pp.meta_description || '';
    document.getElementById('pillar_intro_html').value = pp.intro_html || '';
    document.getElementById('pillar_active').checked = !!pp.active;
    document.getElementById('pillar_slug').scrollIntoView({behavior: 'smooth', block: 'center'});
}
</script>
