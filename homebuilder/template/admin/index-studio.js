/**
 * HomeBuilder Main List Studio — Fullscreen Fixed Preview + Top Bar
 * + Collapsible Floating Drawer + Visual Categorized Block Library (SVG Thumbnails)
 * + Click-to-Select Section in Live Preview
 */
(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var root = document.querySelector('section.homebuilder-dashboard');
        if (!root) return;

        root.classList.add('hb-index-fullscreen');
        document.body.classList.add('evo-studio-fullscreen-active');

        var topbar = root.querySelector('.hb-topbar');
        var sidebar = root.querySelector('.hb-builder-sidebar');
        var actionsGroup = root.querySelector('.hb-actions-group');

        // 1. TIROIR FLOTTANT RÉTRACTABLE + BOUTON PLEIN APERÇU
        function setDrawerOpen(open) {
            root.classList.toggle('is-drawer-hidden', !open);
            var btn = document.getElementById('hbIndexToggleDrawer');
            if (btn) {
                btn.innerHTML = open
                    ? '<i class="fa-solid fa-eye"></i> Plein aperçu'
                    : '<i class="fa-solid fa-layer-group"></i> Sections';
            }
            setTimeout(function () { window.dispatchEvent(new Event('resize')); }, 40);
        }

        if (actionsGroup) {
            var toggleBtn = document.createElement('button');
            toggleBtn.type = 'button';
            toggleBtn.id = 'hbIndexToggleDrawer';
            toggleBtn.className = 'button secondary small';
            toggleBtn.title = 'Masquer / afficher la liste des sections (Échap)';
            toggleBtn.innerHTML = '<i class="fa-solid fa-eye"></i> Plein aperçu';
            toggleBtn.addEventListener('click', function () {
                setDrawerOpen(root.classList.contains('is-drawer-hidden'));
            });
            actionsGroup.insertBefore(toggleBtn, actionsGroup.firstChild);
        }

        if (sidebar && !sidebar.querySelector('.hb-drawer-mini-head')) {
            var dh = document.createElement('div');
            dh.className = 'hb-drawer-mini-head';
            dh.innerHTML = '<span><i class="fa-solid fa-layer-group"></i> Structure de la page</span>' +
                '<button type="button" class="hb-drawer-close-btn" title="Masquer le panneau (Échap)"><i class="fa-solid fa-xmark"></i></button>';
            sidebar.insertBefore(dh, sidebar.firstChild);
            dh.querySelector('.hb-drawer-close-btn').addEventListener('click', function () {
                setDrawerOpen(false);
            });
        }

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                var modal = document.getElementById('hbCatalogModal');
                if (modal && modal.style.display !== 'none' && modal.style.display !== '') {
                    modal.style.display = 'none';
                    return;
                }
                if (!root.classList.contains('is-drawer-hidden')) {
                    setDrawerOpen(false);
                }
            }
        });

        // Bouton rapide "+ Modèles (20)" dans la barre supérieure
        var presetsBtn = document.getElementById('hbOpenPresetsTopBtn');
        if (presetsBtn) {
            presetsBtn.addEventListener('click', function () {
                setDrawerOpen(true);
                if (typeof window.hbSwitchTab === 'function') {
                    window.hbSwitchTab('library');
                }
            });
        }

        // Popover rapide "+ Nouvelle page"
        var newPageToggle = document.getElementById('hbToggleNewPageBtn');
        var newPageForm = document.querySelector('.hb-newpage-inline-form');
        if (newPageToggle && newPageForm) {
            newPageToggle.addEventListener('click', function () {
                var shown = newPageForm.classList.toggle('is-open');
                if (shown) {
                    var inp = newPageForm.querySelector('input[name="page_name"]');
                    if (inp) inp.focus();
                }
            });
        }

        // 2. BIBLIOTHÈQUE VISUELLE CATÉGORISÉE (+ Ajouter une section) AVEC MINIATURES SVG
        var modal = document.getElementById('hbCatalogModal');
        if (modal) {
            var body = modal.querySelector('.hb-modal-body');
            var grid = modal.querySelector('.hb-catalog-grid');
            var cards = grid ? Array.prototype.slice.call(grid.querySelectorAll('.hb-catalog-card')) : [];

            var svgMap = {
                hero: '<svg viewBox="0 0 80 46"><rect x="2" y="2" width="76" height="42" rx="5" fill="currentColor" opacity=".16"/><rect x="16" y="12" width="48" height="6" rx="2" fill="currentColor" opacity=".65"/><rect x="22" y="22" width="36" height="4" rx="2" fill="currentColor" opacity=".35"/><rect x="28" y="30" width="24" height="7" rx="3.5" fill="currentColor" opacity=".8"/></svg>',
                split_about: '<svg viewBox="0 0 80 46"><rect x="4" y="6" width="32" height="34" rx="4" fill="currentColor" opacity=".28"/><rect x="42" y="10" width="32" height="5" rx="2" fill="currentColor" opacity=".65"/><rect x="42" y="19" width="34" height="4" rx="2" fill="currentColor" opacity=".3"/><rect x="42" y="26" width="28" height="4" rx="2" fill="currentColor" opacity=".25"/><rect x="42" y="34" width="18" height="6" rx="3" fill="currentColor" opacity=".75"/></svg>',
                columns: '<svg viewBox="0 0 80 46"><rect x="4" y="8" width="22" height="30" rx="4" fill="currentColor" opacity=".16" stroke="currentColor" stroke-opacity=".3"/><rect x="29" y="8" width="22" height="30" rx="4" fill="currentColor" opacity=".16" stroke="currentColor" stroke-opacity=".3"/><rect x="54" y="8" width="22" height="30" rx="4" fill="currentColor" opacity=".16" stroke="currentColor" stroke-opacity=".3"/></svg>',
                container: '<svg viewBox="0 0 80 46"><rect x="4" y="6" width="34" height="34" rx="4" fill="none" stroke="currentColor" stroke-dasharray="3 2" opacity=".6"/><rect x="42" y="6" width="34" height="34" rx="4" fill="none" stroke="currentColor" stroke-dasharray="3 2" opacity=".6"/></svg>',
                cta_banner: '<svg viewBox="0 0 80 46"><rect x="4" y="9" width="72" height="28" rx="6" fill="currentColor" opacity=".22"/><rect x="14" y="16" width="32" height="5" rx="2" fill="currentColor" opacity=".65"/><rect x="50" y="17" width="20" height="10" rx="5" fill="currentColor" opacity=".85"/></svg>',
                button: '<svg viewBox="0 0 80 46"><rect x="22" y="16" width="36" height="14" rx="7" fill="currentColor" opacity=".8"/><rect x="30" y="21" width="20" height="4" rx="2" fill="#fff" opacity=".9"/></svg>',
                faq: '<svg viewBox="0 0 80 46"><rect x="6" y="7" width="68" height="9" rx="3" fill="currentColor" opacity=".22"/><rect x="6" y="19" width="68" height="9" rx="3" fill="currentColor" opacity=".14"/><rect x="6" y="31" width="68" height="9" rx="3" fill="currentColor" opacity=".14"/></svg>',
                stats: '<svg viewBox="0 0 80 46"><rect x="6" y="12" width="20" height="22" rx="4" fill="currentColor" opacity=".15"/><rect x="30" y="12" width="20" height="22" rx="4" fill="currentColor" opacity=".15"/><rect x="54" y="12" width="20" height="22" rx="4" fill="currentColor" opacity=".15"/><circle cx="16" cy="20" r="4" fill="currentColor" opacity=".7"/><circle cx="40" cy="20" r="4" fill="currentColor" opacity=".7"/><circle cx="64" cy="20" r="4" fill="currentColor" opacity=".7"/></svg>',
                testimonials: '<svg viewBox="0 0 80 46"><rect x="6" y="9" width="32" height="28" rx="5" fill="currentColor" opacity=".16"/><rect x="42" y="9" width="32" height="28" rx="5" fill="currentColor" opacity=".16"/><circle cx="15" cy="18" r="4" fill="currentColor" opacity=".6"/><circle cx="51" cy="18" r="4" fill="currentColor" opacity=".6"/></svg>',
                pricing: '<svg viewBox="0 0 80 46"><rect x="6" y="10" width="20" height="28" rx="4" fill="currentColor" opacity=".14"/><rect x="30" y="6" width="20" height="34" rx="4" fill="currentColor" opacity=".26" stroke="currentColor" stroke-opacity=".5"/><rect x="54" y="10" width="20" height="28" rx="4" fill="currentColor" opacity=".14"/></svg>',
                text: '<svg viewBox="0 0 80 46"><rect x="8" y="10" width="42" height="5" rx="2" fill="currentColor" opacity=".65"/><rect x="8" y="20" width="64" height="4" rx="2" fill="currentColor" opacity=".28"/><rect x="8" y="28" width="56" height="4" rx="2" fill="currentColor" opacity=".24"/><rect x="8" y="36" width="38" height="4" rx="2" fill="currentColor" opacity=".2"/></svg>',
                image: '<svg viewBox="0 0 80 46"><rect x="8" y="6" width="64" height="34" rx="5" fill="currentColor" opacity=".18"/><circle cx="24" cy="17" r="4.5" fill="currentColor" opacity=".55"/><path d="M14 35 L34 21 L48 31 L58 24 L68 35 Z" fill="currentColor" opacity=".4"/></svg>'
            };

            // Injecter les miniatures SVG + barre de catégories dans la modale
            var cats = [];
            cards.forEach(function (card) {
                var href = card.getAttribute('href') || '';
                var m = href.match(/[?&]type=([^&]+)/);
                var bType = m ? decodeURIComponent(m[1]) : 'text';
                var badge = card.querySelector('.hb-cat-badge');
                var cat = badge ? badge.textContent.trim() : 'Autre';
                card.setAttribute('data-cat', cat);
                if (cat && cats.indexOf(cat) === -1) cats.push(cat);

                if (!card.querySelector('.hb-cat-svg-thumb')) {
                    var thumb = document.createElement('div');
                    thumb.className = 'hb-cat-svg-thumb';
                    thumb.innerHTML = svgMap[bType] || svgMap.text;
                    card.insertBefore(thumb, card.firstChild);
                }
            });

            if (body && cats.length && !body.querySelector('.hb-modal-cats-bar')) {
                var bar = document.createElement('div');
                bar.className = 'hb-modal-cats-bar';
                var allBtn = document.createElement('button');
                allBtn.type = 'button';
                allBtn.className = 'hb-filter-pill is-active';
                allBtn.textContent = 'Toutes (' + cards.length + ')';
                allBtn.addEventListener('click', function () { filterCat('all', allBtn); });
                bar.appendChild(allBtn);

                cats.forEach(function (c) {
                    var b = document.createElement('button');
                    b.type = 'button';
                    b.className = 'hb-filter-pill';
                    b.textContent = c;
                    b.addEventListener('click', function () { filterCat(c, b); });
                    bar.appendChild(b);
                });

                function filterCat(cat, activeBtn) {
                    bar.querySelectorAll('.hb-filter-pill').forEach(function (x) { x.classList.remove('is-active'); });
                    activeBtn.classList.add('is-active');
                    cards.forEach(function (c) {
                        c.style.display = (cat === 'all' || c.getAttribute('data-cat') === cat) ? '' : 'none';
                    });
                }

                var descEl = body.querySelector('.hb-modal-desc');
                body.insertBefore(bar, descEl ? descEl.nextSibling : grid);
            }
        }

        // 3. SÉLECTION DIRECTE D'UNE SECTION EN CLIQUANT DANS L'APERÇU
        var frame = document.getElementById('hbPreviewFrame');
        if (frame) {
            frame.addEventListener('load', function () {
                var doc;
                try { doc = frame.contentDocument || frame.contentWindow.document; } catch (e) { return; }
                if (!doc || !doc.body) return;
                doc.querySelectorAll('.homepage-block').forEach(function (blk) {
                    if (blk.dataset.hbIndexSelectBound) return;
                    blk.dataset.hbIndexSelectBound = '1';
                    blk.addEventListener('click', function () {
                        var id = (blk.id || '').replace(/^block-/, '');
                        if (!id) return;
                        setDrawerOpen(true);
                        if (typeof window.hbSwitchTab === 'function') window.hbSwitchTab('sections');
                        document.querySelectorAll('.hb-section-card.is-selected-preview').forEach(function (c) {
                            c.classList.remove('is-selected-preview');
                        });
                        var card = document.getElementById('block-card-' + id);
                        if (card) {
                            card.classList.add('is-selected-preview');
                            try { card.scrollIntoView({ behavior: 'smooth', block: 'center' }); } catch (e) {}
                        }
                    });
                });
            });
        }
    });
})();

