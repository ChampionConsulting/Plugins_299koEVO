/**
 * HomeBuilder Edit Studio — Full-Viewport Fixed Preview + Top Horizontal Menu Bar
 * + Floating Collapsible Tool Drawer + Dynamic 0..N Buttons + Visual Items Builder
 */
(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var form = document.getElementById('hbEditForm');
        var studioRoot = document.querySelector('section.overflow-auto') || (form && form.closest('section'));
        if (!form || !studioRoot) return;

        studioRoot.classList.add('hb-fullscreen-studio');
        document.body.classList.add('evo-studio-fullscreen-active');

        // 1. MENU HORIZONTAL EN HAUT + TIROIR FLOTTANT RÉTRACTABLE (100% de la page sert à l'aperçu)
        var topbar = studioRoot.querySelector('.hb-edit-topbar');
        var tabsBar = form.querySelector('.hb-edit-tabs-bar');
        var formCol = studioRoot.querySelector('.hb-edit-form-col');
        var tabBtns = form.querySelectorAll('.hb-edit-tab-btn');
        var tabPanels = form.querySelectorAll('.hb-edit-tab-pane');

        if (topbar && tabsBar) {
            // Déplacer le menu d'onglets directement dans la barre horizontale supérieure !
            topbar.insertBefore(tabsBar, topbar.children[1] || null);
            tabsBar.classList.add('hb-top-horiz-menu');

            // Ajouter bouton Enregistrer directement dans la barre supérieure
            var actionsRight = document.createElement('div');
            actionsRight.className = 'hb-topbar-right-group';
            var toggleDrawerBtn = document.createElement('button');
            toggleDrawerBtn.type = 'button';
            toggleDrawerBtn.className = 'button secondary small';
            toggleDrawerBtn.id = 'hbToggleDrawerBtn';
            toggleDrawerBtn.title = 'Masquer / afficher le panneau pour voir 100% de l\'aperçu (Échap)';
            toggleDrawerBtn.innerHTML = '<i class="fa-solid fa-eye"></i> Plein aperçu';

            var topSaveBtn = document.createElement('button');
            topSaveBtn.type = 'submit';
            topSaveBtn.setAttribute('form', 'hbEditForm');
            topSaveBtn.className = 'button primary small';
            topSaveBtn.innerHTML = '<i class="fa-solid fa-floppy-disk"></i> Enregistrer';

            var livePill = document.getElementById('hbLiveStatus');
            if (livePill && livePill.parentNode === topbar) {
                actionsRight.appendChild(livePill);
            }
            actionsRight.appendChild(toggleDrawerBtn);
            actionsRight.appendChild(topSaveBtn);
            topbar.appendChild(actionsRight);
        }

        // Bouton fermer (✕) en haut du tiroir flottant
        if (formCol) {
            var drawerHeader = document.createElement('div');
            drawerHeader.className = 'hb-drawer-mini-head';
            drawerHeader.innerHTML = '<span id="hbDrawerActiveTitle"><i class="fa-solid fa-sliders"></i> Réglages de la section</span>' +
                '<button type="button" class="hb-drawer-close-btn" title="Masquer ce panneau (Échap)"><i class="fa-solid fa-xmark"></i></button>';
            formCol.insertBefore(drawerHeader, formCol.firstChild);
            drawerHeader.querySelector('.hb-drawer-close-btn').addEventListener('click', function () {
                setDrawerOpen(false);
            });
        }

        function setDrawerOpen(open) {
            studioRoot.classList.toggle('is-drawer-hidden', !open);
            var tBtn = document.getElementById('hbToggleDrawerBtn');
            if (tBtn) {
                tBtn.innerHTML = open
                    ? '<i class="fa-solid fa-eye"></i> Plein aperçu'
                    : '<i class="fa-solid fa-sliders"></i> Afficher réglages';
            }
            setTimeout(function () { window.dispatchEvent(new Event('resize')); }, 40);
        }

        var toggleBtnEl = document.getElementById('hbToggleDrawerBtn');
        if (toggleBtnEl) {
            toggleBtnEl.addEventListener('click', function () {
                setDrawerOpen(studioRoot.classList.contains('is-drawer-hidden'));
            });
        }

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape' && !studioRoot.classList.contains('is-drawer-hidden')) {
                setDrawerOpen(false);
            }
        });

        function activateTab(tabName) {
            var wasHidden = studioRoot.classList.contains('is-drawer-hidden');
            var alreadyActive = false;
            tabBtns.forEach(function (b) {
                if (b.getAttribute('data-hb-tab') === tabName && b.classList.contains('is-active')) {
                    alreadyActive = true;
                }
            });
            // Re-cliquer sur l'onglet actif replie le tiroir pour voir l'aperçu à 100% !
            if (alreadyActive && !wasHidden) {
                setDrawerOpen(false);
                return;
            }
            setDrawerOpen(true);
            tabBtns.forEach(function (b) {
                var active = b.getAttribute('data-hb-tab') === tabName;
                b.classList.toggle('is-active', active);
                b.setAttribute('aria-selected', active ? 'true' : 'false');
            });
            tabPanels.forEach(function (p) {
                p.classList.toggle('is-active', p.getAttribute('data-hb-pane') === tabName);
            });
        }

        tabBtns.forEach(function (btn) {
            btn.addEventListener('click', function () {
                activateTab(btn.getAttribute('data-hb-tab'));
            });
        });

        if (window.location.hash === '#tab-buttons') {
            setDrawerOpen(false);
            activateTab('buttons');
        } else if (window.location.hash === '#tab-layout') {
            setDrawerOpen(false);
            activateTab('layout');
        }

        // 2. CONSTRUCTEUR DYNAMIQUE DE BOUTONS (0..N)
        var buttonsInput = document.getElementById('hb_buttons_json');
        var listEl = document.getElementById('hbButtonsBuilderList');
        var addBtn = document.getElementById('hbBtnAddButton');
        var countBadge = document.getElementById('hbButtonsCountBadge');

        var buttons = [];
        try {
            var parsed = JSON.parse(buttonsInput ? (buttonsInput.value || '[]') : '[]');
            if (Array.isArray(parsed)) buttons = parsed;
        } catch (e) {}

        function syncButtons() {
            if (buttonsInput) {
                buttonsInput.value = JSON.stringify(buttons);
                buttonsInput.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (countBadge) countBadge.textContent = String(buttons.length);
        }

        function escAttr(v) {
            return String(v || '').replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');
        }

        function renderButtonsBuilder() {
            if (!listEl) return;
            listEl.innerHTML = '';
            if (!buttons.length) {
                listEl.innerHTML = '<div class="hb-btn-empty-state"><i class="fa-regular fa-hand-pointer"></i><p>Aucun bouton. Cliquez sur <strong>+ Ajouter un bouton</strong> pour en créer autant que souhaité.</p></div>';
                if (countBadge) countBadge.textContent = '0';
                return;
            }
            buttons.forEach(function (btn, idx) {
                var card = document.createElement('div');
                card.className = 'hb-btn-builder-card';
                card.innerHTML =
                    '<div class="hb-btn-builder-head">' +
                        '<span class="hb-btn-builder-num">Bouton ' + (idx + 1) + '</span>' +
                        '<span class="hb-btn-pos-tag">' + escAttr((btn.zone || 'bottom') + ' · ' + (btn.col || 'center')) + '</span>' +
                        '<div class="hb-btn-builder-actions">' +
                            '<button type="button" class="hb-mini-icon-btn" data-act="up" title="Monter" ' + (idx === 0 ? 'disabled' : '') + '><i class="fa-solid fa-arrow-up"></i></button>' +
                            '<button type="button" class="hb-mini-icon-btn" data-act="down" title="Descendre" ' + (idx === buttons.length - 1 ? 'disabled' : '') + '><i class="fa-solid fa-arrow-down"></i></button>' +
                            '<button type="button" class="hb-mini-icon-btn is-danger" data-act="del" title="Supprimer"><i class="fa-solid fa-trash"></i></button>' +
                        '</div>' +
                    '</div>' +
                    '<div class="hb-btn-builder-grid">' +
                        '<div><label>Texte</label><input type="text" data-f="text" value="' + escAttr(btn.text) + '" placeholder="Découvrir" /></div>' +
                        '<div><label>Lien / URL</label><input type="text" data-f="url" value="' + escAttr(btn.url) + '" placeholder="/contact" /></div>' +
                        '<div><label>Style</label><select data-f="style">' +
                            '<option value="primary"' + (btn.style === 'primary' ? ' selected' : '') + '>Principal</option>' +
                            '<option value="secondary"' + (btn.style === 'secondary' ? ' selected' : '') + '>Secondaire</option>' +
                            '<option value="outline"' + (btn.style === 'outline' ? ' selected' : '') + '>Contour</option>' +
                        '</select></div>' +
                        '<div><label>Icône</label><input type="text" data-f="icon" value="' + escAttr(btn.icon) + '" placeholder="fa-solid fa-arrow-right" /></div>' +
                    '</div>' +
                    '<label class="hb-btn-blank-check"><input type="checkbox" data-f="target"' + (btn.target === '_blank' ? ' checked' : '') + ' /> Ouvrir dans un nouvel onglet</label>';

                card.querySelectorAll('[data-f]').forEach(function (inp) {
                    var field = inp.getAttribute('data-f');
                    var evName = (inp.tagName === 'SELECT' || inp.type === 'checkbox') ? 'change' : 'input';
                    inp.addEventListener(evName, function () {
                        if (field === 'target') btn.target = inp.checked ? '_blank' : '_self';
                        else btn[field] = inp.value;
                        syncButtons();
                    });
                });

                card.querySelectorAll('[data-act]').forEach(function (actBtn) {
                    actBtn.addEventListener('click', function () {
                        var act = actBtn.getAttribute('data-act');
                        if (act === 'del') buttons.splice(idx, 1);
                        else if (act === 'up' && idx > 0) { var t1 = buttons[idx - 1]; buttons[idx - 1] = buttons[idx]; buttons[idx] = t1; }
                        else if (act === 'down' && idx < buttons.length - 1) { var t2 = buttons[idx + 1]; buttons[idx + 1] = buttons[idx]; buttons[idx] = t2; }
                        renderButtonsBuilder();
                        syncButtons();
                    });
                });
                listEl.appendChild(card);
            });
            if (countBadge) countBadge.textContent = String(buttons.length);
        }

        if (addBtn) {
            addBtn.addEventListener('click', function () {
                buttons.push({
                    id: 'btn_' + Date.now() + '_' + (buttons.length + 1),
                    text: buttons.length === 0 ? 'Découvrir' : ('Action ' + (buttons.length + 1)),
                    url: '/contact',
                    style: buttons.length === 0 ? 'primary' : 'secondary',
                    target: '_self',
                    icon: '',
                    zone: 'bottom',
                    col: 'center'
                });
                renderButtonsBuilder();
                syncButtons();
            });
        }
        renderButtonsBuilder();

        // 3. CARTES VISUELLES SVG (Variante & Animation)
        function syncSvgCards() {
            form.querySelectorAll('.hb-svg-choice-grid').forEach(function (group) {
                var sel = document.getElementById(group.getAttribute('data-sync-select'));
                if (!sel) return;
                group.querySelectorAll('.hb-svg-card').forEach(function (c) {
                    var active = c.getAttribute('data-val') === sel.value;
                    c.classList.toggle('is-selected', active);
                    c.setAttribute('aria-pressed', active ? 'true' : 'false');
                });
            });
        }
        form.querySelectorAll('.hb-svg-card').forEach(function (card) {
            card.addEventListener('click', function () {
                var group = card.closest('.hb-svg-choice-grid');
                if (!group) return;
                var sel = document.getElementById(group.getAttribute('data-sync-select'));
                if (!sel) return;
                sel.value = card.getAttribute('data-val');
                sel.dispatchEvent(new Event('change', { bubbles: true }));
                syncSvgCards();
            });
        });
        syncSvgCards();

        // 4. ÉDITEUR VISUEL POUR LES LISTES D'ÉLÉMENTS (#items_json : FAQ, Stats, Étapes, Témoignages, Tarifs)
        var itemsTextarea = document.getElementById('items_json');
        var typeSelect = document.getElementById('type');
        if (itemsTextarea && typeSelect) {
            itemsTextarea.style.display = 'none';
            var visualItemsWrap = document.createElement('div');
            visualItemsWrap.id = 'hbVisualItemsBuilder';
            itemsTextarea.parentNode.insertBefore(visualItemsWrap, itemsTextarea);

            var schemas = {
                faq: [{ k: 'question', l: 'Question' }, { k: 'answer', l: 'Réponse' }],
                stats: [{ k: 'value', l: 'Chiffre (ex: 98%)' }, { k: 'label', l: 'Libellé' }],
                steps: [{ k: 'title', l: 'Titre de l\'étape' }, { k: 'text', l: 'Description' }],
                testimonials: [{ k: 'quote', l: 'Citation' }, { k: 'author', l: 'Auteur' }, { k: 'role', l: 'Rôle / Ville' }],
                pricing: [{ k: 'name', l: 'Formule' }, { k: 'price', l: 'Prix' }, { k: 'desc', l: 'Détails' }],
                contact_info: [{ k: 'label', l: 'Libellé (ex: Téléphone)' }, { k: 'value', l: 'Valeur' }]
            };

            function renderVisualItems() {
                var bType = typeSelect.value;
                var fields = schemas[bType];
                if (!fields) {
                    visualItemsWrap.innerHTML = '';
                    itemsTextarea.style.display = 'block';
                    return;
                }
                itemsTextarea.style.display = 'none';
                var arr = [];
                try { arr = JSON.parse(itemsTextarea.value || '[]'); if (!Array.isArray(arr)) arr = []; } catch (e) { arr = []; }

                visualItemsWrap.innerHTML = '';
                arr.forEach(function (row, rIdx) {
                    var box = document.createElement('div');
                    box.className = 'hb-btn-builder-card';
                    box.style.marginBottom = '8px';
                    var head = '<div class="hb-btn-builder-head"><span class="hb-btn-builder-num">Élément ' + (rIdx + 1) + '</span>' +
                        '<div class="hb-btn-builder-actions"><button type="button" class="hb-mini-icon-btn is-danger" data-rm="' + rIdx + '"><i class="fa-solid fa-trash"></i></button></div></div>';
                    var inputs = fields.map(function (fd) {
                        return '<div style="margin-bottom:6px;"><label style="font-size:0.75rem;font-weight:600;">' + fd.l + '</label>' +
                            '<input type="text" data-k="' + fd.k + '" value="' + escAttr(row[fd.k] || '') + '" style="margin:0;padding:6px 8px;font-size:0.82rem;" /></div>';
                    }).join('');
                    box.innerHTML = head + inputs;
                    box.querySelectorAll('[data-k]').forEach(function (inp) {
                        inp.addEventListener('input', function () {
                            row[inp.getAttribute('data-k')] = inp.value;
                            itemsTextarea.value = JSON.stringify(arr, null, 2);
                            itemsTextarea.dispatchEvent(new Event('input', { bubbles: true }));
                        });
                    });
                    box.querySelector('[data-rm]').addEventListener('click', function () {
                        arr.splice(rIdx, 1);
                        itemsTextarea.value = JSON.stringify(arr, null, 2);
                        renderVisualItems();
                        itemsTextarea.dispatchEvent(new Event('change', { bubbles: true }));
                    });
                    visualItemsWrap.appendChild(box);
                });

                var addItemBtn = document.createElement('button');
                addItemBtn.type = 'button';
                addItemBtn.className = 'button secondary small';
                addItemBtn.innerHTML = '<i class="fa-solid fa-plus"></i> Ajouter un élément';
                addItemBtn.addEventListener('click', function () {
                    var blank = {};
                    fields.forEach(function (f) { blank[f.k] = ''; });
                    arr.push(blank);
                    itemsTextarea.value = JSON.stringify(arr, null, 2);
                    renderVisualItems();
                    itemsTextarea.dispatchEvent(new Event('change', { bubbles: true }));
                });
                visualItemsWrap.appendChild(addItemBtn);
            }
            typeSelect.addEventListener('change', renderVisualItems);
            renderVisualItems();
        }

        // 5. DÉSACTIVATION DES ANCIENS CHAMPS BOUTONS FIXES
        ['hero_btn1_text', 'hero_btn1_url', 'hero_btn2_text', 'hero_btn2_url', 'split_btn_text', 'split_btn_url', 'cta_btn_text', 'cta_btn_url', 'button_text', 'button_url'].forEach(function (id) {
            var el = document.getElementById(id);
            if (!el) return;
            el.disabled = true;
            var lbl = form.querySelector('label[for="' + id + '"]');
            if (lbl) lbl.style.display = 'none';
            el.style.display = 'none';
            var wrap = el.closest('div') || el.parentNode;
            if (wrap && wrap.children.length <= 3) wrap.style.display = 'none';
        });
    });
})();
