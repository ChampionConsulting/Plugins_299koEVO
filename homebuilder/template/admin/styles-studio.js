/**
 * HomeBuilder Design Studio — Fullscreen Fixed Preview + Top Horizontal Menu Bar
 * + Double Preview (Isolated Block + Live Page Iframe) + 3x3 Button Grid Drag & Drop
 */
(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var form = document.getElementById('styles-form');
        var studioRoot = document.querySelector('section.overflow-auto') || (form && form.closest('section'));
        var pageFrame = document.getElementById('hbStylesPageFrame');
        var pageWrap = document.getElementById('hbStylesPageWrap');
        var isolatedContainer = document.getElementById('hb-rendered-block-container');
        var buttonsInput = document.getElementById('hbStylesButtonsJson');
        var gridHost = document.getElementById('hbBtnGrid3x3');
        if (!form || !studioRoot) return;

        studioRoot.classList.add('hb-styles-fullscreen');
        document.body.classList.add('evo-studio-fullscreen-active');

        var blockId = form.getAttribute('data-block-id') || '';
        var previewBlockUrl = form.getAttribute('data-preview-url') || '';
        var currentDevice = 'desktop';
        var hasScrolledIframe = false;
        var previewTimer = null;

        // 1. MENU HORIZONTAL SUPÉRIEUR : 1 bouton par panneau d'outil + commutateur de vue + tiroir flottant
        var header = studioRoot.querySelector('.hb-studio-header');
        var controlsCol = studioRoot.querySelector('.hb-studio-controls');
        var panels = Array.prototype.slice.call(studioRoot.querySelectorAll('.hb-studio-controls .hb-control-panel'));

        if (header && controlsCol && panels.length) {
            var topNav = document.createElement('div');
            topNav.className = 'hb-styles-top-menu';

            var drawerHead = document.createElement('div');
            drawerHead.className = 'hb-drawer-mini-head';
            drawerHead.innerHTML = '<span id="hbStylesDrawerTitle"><i class="fa-solid fa-sliders"></i> Réglages</span>' +
                '<button type="button" class="hb-drawer-close-btn" title="Masquer le panneau (Échap)"><i class="fa-solid fa-xmark"></i></button>';
            controlsCol.insertBefore(drawerHead, controlsCol.firstChild);

            function setDrawerVisible(vis) {
                studioRoot.classList.toggle('is-drawer-hidden', !vis);
                setTimeout(function () { window.dispatchEvent(new Event('resize')); }, 40);
            }

            drawerHead.querySelector('.hb-drawer-close-btn').addEventListener('click', function () {
                setDrawerVisible(false);
                topNav.querySelectorAll('.hb-top-menu-pill').forEach(function (b) { b.classList.remove('is-active'); });
            });

            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape' && !studioRoot.classList.contains('is-drawer-hidden')) {
                    setDrawerVisible(false);
                    topNav.querySelectorAll('.hb-top-menu-pill').forEach(function (b) { b.classList.remove('is-active'); });
                }
            });

            function showPanel(idx) {
                panels.forEach(function (p, i) {
                    p.style.display = (i === idx) ? 'block' : 'none';
                });
                topNav.querySelectorAll('.hb-top-menu-pill').forEach(function (b, i) {
                    b.classList.toggle('is-active', i === idx);
                });
                var ttl = panels[idx] && panels[idx].querySelector('.hb-panel-title');
                var dt = document.getElementById('hbStylesDrawerTitle');
                if (ttl && dt) dt.innerHTML = ttl.innerHTML;
                setDrawerVisible(true);
            }

            panels.forEach(function (panel, idx) {
                var titleEl = panel.querySelector('.hb-panel-title');
                var labelText = titleEl ? titleEl.textContent.trim().replace(/\s*\(.*\)/, '') : ('Outil ' + (idx + 1));
                var iconEl = titleEl ? titleEl.querySelector('i') : null;
                var iconHtml = iconEl ? iconEl.outerHTML : '<i class="fa-solid fa-sliders"></i>';

                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'hb-top-menu-pill' + (idx === 0 ? ' is-active' : '');
                btn.innerHTML = iconHtml + ' <span>' + labelText + '</span>';
                btn.addEventListener('click', function () {
                    var already = btn.classList.contains('is-active') && !studioRoot.classList.contains('is-drawer-hidden');
                    if (already) {
                        setDrawerVisible(false);
                        btn.classList.remove('is-active');
                    } else {
                        showPanel(idx);
                    }
                });
                topNav.appendChild(btn);
            });

            // Commutateur de mode d'aperçu : Double vue / Section seule / Page complète
            var viewSwitch = document.createElement('div');
            viewSwitch.className = 'hb-view-mode-pills';
            viewSwitch.innerHTML =
                '<button type="button" class="hb-view-pill is-active" data-vmode="split" title="Voir la section isolée + la page complète simultanément"><i class="fa-solid fa-table-columns"></i> Double vue</button>' +
                '<button type="button" class="hb-view-pill" data-vmode="page" title="Page complète plein écran"><i class="fa-solid fa-globe"></i> Page 100%</button>' +
                '<button type="button" class="hb-view-pill" data-vmode="block" title="Section isolée seule"><i class="fa-solid fa-cube"></i> Section</button>';
            viewSwitch.querySelectorAll('[data-vmode]').forEach(function (vb) {
                vb.addEventListener('click', function () {
                    viewSwitch.querySelectorAll('[data-vmode]').forEach(function (x) { x.classList.remove('is-active'); });
                    vb.classList.add('is-active');
                    studioRoot.setAttribute('data-view-mode', vb.getAttribute('data-vmode'));
                    setTimeout(function () { window.dispatchEvent(new Event('resize')); }, 40);
                });
            });

            header.insertBefore(topNav, header.children[1] || null);
            var hActions = header.querySelector('.hb-header-actions');
            if (hActions) {
                hActions.insertBefore(viewSwitch, hActions.firstChild);
            }
            showPanel(0);
        }

        // 2. GRILLE VISUELLE 3x3 DE PLACEMENT INDÉPENDANT DES BOUTONS
        var buttons = [];
        try {
            var parsed = JSON.parse(buttonsInput ? (buttonsInput.value || '[]') : '[]');
            if (Array.isArray(parsed)) buttons = parsed;
        } catch (e) {}

        var ZONES = [
            { key: 'top', label: 'Haut' },
            { key: 'middle', label: 'Milieu' },
            { key: 'bottom', label: 'Bas' }
        ];
        var COLS = [
            { key: 'left', label: 'Gauche' },
            { key: 'center', label: 'Centre' },
            { key: 'right', label: 'Droite' }
        ];

        var selectedBtnId = buttons.length ? buttons[0].id : null;

        function syncButtonsInput() {
            if (buttonsInput) buttonsInput.value = JSON.stringify(buttons);
        }

        function moveButtonToCell(btnId, zoneKey, colKey) {
            var targetBtn = buttons.find(function (b) { return b.id === btnId; });
            if (!targetBtn) return;
            targetBtn.zone = zoneKey;
            targetBtn.col = colKey;
            syncButtonsInput();
            renderGrid3x3();
            requestFullPreviewUpdate();
        }

        function renderGrid3x3() {
            if (!gridHost) return;
            gridHost.innerHTML = '';

            if (!buttons.length) {
                gridHost.innerHTML = '<div class="hb-grid-empty">Aucun bouton sur cette section. Cliquez sur <strong>Gérer les boutons</strong> ci-dessous pour en ajouter.</div>';
                return;
            }
            if (!selectedBtnId || !buttons.some(function (b) { return b.id === selectedBtnId; })) {
                selectedBtnId = buttons[0].id;
            }

            var table = document.createElement('div');
            table.className = 'hb-grid-3x3-matrix';

            ZONES.forEach(function (z) {
                COLS.forEach(function (c) {
                    var cell = document.createElement('div');
                    cell.className = 'hb-grid-cell';
                    cell.setAttribute('data-zone', z.key);
                    cell.setAttribute('data-col', c.key);
                    cell.innerHTML = '<span class="hb-grid-cell-label">' + z.label + ' · ' + c.label + '</span>';

                    buttons.filter(function (b) {
                        return (b.zone || 'bottom') === z.key && (b.col || 'center') === c.key;
                    }).forEach(function (b) {
                        var pill = document.createElement('div');
                        pill.className = 'hb-grid-btn-pill is-' + (b.style || 'primary') + (b.id === selectedBtnId ? ' is-selected' : '');
                        pill.draggable = true;
                        pill.setAttribute('data-btn-id', b.id);
                        pill.title = 'Glisser ou cliquer puis choisir une case (« ' + b.text + ' »)';
                        pill.innerHTML = '<i class="fa-solid fa-grip-vertical"></i> <span>' + String(b.text || 'Bouton').replace(/</g, '&lt;') + '</span>';

                        pill.addEventListener('click', function (e) {
                            e.stopPropagation();
                            selectedBtnId = b.id;
                            renderGrid3x3();
                        });
                        pill.addEventListener('dragstart', function (e) {
                            selectedBtnId = b.id;
                            e.dataTransfer.setData('text/plain', b.id);
                            e.dataTransfer.effectAllowed = 'move';
                            pill.classList.add('is-dragging');
                            table.classList.add('is-dragging-any');
                        });
                        pill.addEventListener('dragend', function () {
                            pill.classList.remove('is-dragging');
                            table.classList.remove('is-dragging-any');
                            table.querySelectorAll('.hb-grid-cell.is-over').forEach(function (el) { el.classList.remove('is-over'); });
                        });
                        cell.appendChild(pill);
                    });

                    // Clic direct sur n'importe quelle case déplace le bouton sélectionné (tactile, pavé tactile & souris) !
                    cell.addEventListener('click', function () {
                        if (selectedBtnId) {
                            moveButtonToCell(selectedBtnId, z.key, c.key);
                        }
                    });
                    cell.addEventListener('dragover', function (e) {
                        e.preventDefault();
                        e.dataTransfer.dropEffect = 'move';
                        cell.classList.add('is-over');
                    });
                    cell.addEventListener('dragleave', function () {
                        cell.classList.remove('is-over');
                    });
                    cell.addEventListener('drop', function (e) {
                        e.preventDefault();
                        cell.classList.remove('is-over');
                        var draggedId = e.dataTransfer.getData('text/plain') || selectedBtnId;
                        if (draggedId) moveButtonToCell(draggedId, z.key, c.key);
                    });

                    table.appendChild(cell);
                });
            });
            gridHost.appendChild(table);
        }

        var resetGridBtn = document.getElementById('hbResetBtnGrid');
        if (resetGridBtn) {
            resetGridBtn.addEventListener('click', function () {
                buttons.forEach(function (b) { b.zone = 'bottom'; b.col = 'center'; });
                syncButtonsInput();
                renderGrid3x3();
                requestFullPreviewUpdate();
            });
        }
        renderGrid3x3();

        // Rendre visible tout bloc animé dès le chargement dans l'aperçu isolé
        if (isolatedContainer) {
            isolatedContainer.querySelectorAll('.homepage-block[data-hb-anim]').forEach(function (b) {
                b.classList.add('hb-in-view');
            });
        }

        // 3. DOUBLE APERÇU SYNCHRONISÉ (BLOC ISOLÉ EN HAUT + PAGE COMPLÈTE EN BAS)
        function updatePageIframeScale() {
            if (!pageFrame || !pageWrap) return;
            var wrapW = pageWrap.clientWidth || 800;
            var wrapH = pageWrap.clientHeight || 420;
            var targetW = currentDevice === 'mobile' ? 390 : (currentDevice === 'tablet' ? 768 : 1280);
            var scale = Math.min(1, wrapW / targetW);
            pageFrame.style.width = targetW + 'px';
            pageFrame.style.height = Math.round(wrapH / scale) + 'px';
            pageFrame.style.transform = 'scale(' + scale + ')';
            pageFrame.style.marginLeft = scale < 1 ? '0px' : Math.max(0, Math.floor((wrapW - targetW) / 2)) + 'px';
        }
        window.addEventListener('resize', updatePageIframeScale);
        updatePageIframeScale();

        document.querySelectorAll('.hb-device-btn[data-width]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var w = btn.getAttribute('data-width');
                currentDevice = w === '375px' ? 'mobile' : (w === '768px' ? 'tablet' : 'desktop');
                updatePageIframeScale();
            });
        });

        var liveStyleTag = document.getElementById('hb-dynamic-live-css');
        function syncCssToIframe() {
            if (!pageFrame || !liveStyleTag) return;
            var doc;
            try { doc = pageFrame.contentDocument || pageFrame.contentWindow.document; } catch (e) { return; }
            if (!doc || !doc.head) return;
            var mirror = doc.getElementById('hb-studio-live-mirror');
            if (!mirror) {
                mirror = doc.createElement('style');
                mirror.id = 'hb-studio-live-mirror';
                doc.head.appendChild(mirror);
            }
            mirror.textContent = liveStyleTag.textContent || '';
        }

        if (liveStyleTag && typeof MutationObserver !== 'undefined') {
            new MutationObserver(syncCssToIframe).observe(liveStyleTag, { childList: true, characterData: true, subtree: true });
        }

        function highlightBlockInIframe() {
            if (!pageFrame || !blockId) return;
            var doc;
            try { doc = pageFrame.contentDocument || pageFrame.contentWindow.document; } catch (e) { return; }
            if (!doc || !doc.body) return;
            var el = doc.getElementById('block-' + blockId);
            if (!el) return;
            if (!doc.getElementById('hb-studio-focus-css')) {
                var st = doc.createElement('style');
                st.id = 'hb-studio-focus-css';
                st.textContent = '.hb-studio-highlight{outline:2px dashed #0ea5e9;outline-offset:4px;}';
                doc.head.appendChild(st);
            }
            el.classList.add('hb-studio-highlight');
            if (el.hasAttribute('data-hb-anim')) el.classList.add('hb-in-view');
            if (!hasScrolledIframe) {
                hasScrolledIframe = true;
                try { el.scrollIntoView({ behavior: 'smooth', block: 'center' }); } catch (e) {}
            }
        }

        if (pageFrame) {
            pageFrame.addEventListener('load', function () {
                updatePageIframeScale();
                syncCssToIframe();
                highlightBlockInIframe();
            });
        }

        function requestFullPreviewUpdate() {
            if (!previewBlockUrl) return;
            clearTimeout(previewTimer);
            previewTimer = setTimeout(function () {
                var fd = new FormData(form);
                fd.set('from_styles', '1');
                fd.set('block_id', blockId);
                fetch(previewBlockUrl, {
                    method: 'POST',
                    body: fd,
                    headers: { 'X-Requested-With': 'XMLHttpRequest' }
                })
                .then(function (r) { return r.json(); })
                .then(function (res) {
                    if (!res || !res.success || !res.html) return;
                    if (isolatedContainer) {
                        isolatedContainer.innerHTML = res.html;
                        isolatedContainer.querySelectorAll('.homepage-block[data-hb-anim]').forEach(function (b) {
                            b.classList.add('hb-in-view');
                        });
                    }
                    if (pageFrame) {
                        var doc;
                        try { doc = pageFrame.contentDocument || pageFrame.contentWindow.document; } catch (e) { return; }
                        if (doc && doc.body) {
                            var tmp = doc.createElement('div');
                            tmp.innerHTML = res.html;
                            var newBlock = tmp.querySelector('.homepage-block');
                            var newStyle = tmp.querySelector('style');
                            var existing = doc.getElementById('block-' + blockId);
                            if (newBlock && existing && existing.parentNode) {
                                if (newBlock.hasAttribute('data-hb-anim')) newBlock.classList.add('hb-in-view');
                                var prev = existing.previousElementSibling;
                                if (prev && prev.tagName === 'STYLE' && prev.textContent.indexOf('#block-' + blockId) !== -1) {
                                    prev.remove();
                                }
                                if (newStyle) existing.parentNode.insertBefore(newStyle, existing);
                                existing.parentNode.replaceChild(newBlock, existing);
                                highlightBlockInIframe();
                            }
                        }
                    }
                    syncCssToIframe();
                })
                .catch(function () {});
            }, 80);
        }

        var reloadPageBtn = document.getElementById('hbStylesReloadPage');
        if (reloadPageBtn && pageFrame) {
            reloadPageBtn.addEventListener('click', function () {
                hasScrolledIframe = false;
                pageFrame.src = pageFrame.src;
            });
        }

        // 4. RE-DIMENSIONNEMENT PAR GLISSER-DÉPOSER DU SÉPARATEUR HAUT/BAS + BOUTONS AGRANDIR
        var previewCol = document.getElementById('hbDoublePreviewCol');
        var resizer = document.getElementById('hbDoubleResizer');
        if (previewCol && resizer) {
            resizer.addEventListener('mousedown', function (e) {
                e.preventDefault();
                resizer.classList.add('is-dragging');
                var rect = previewCol.getBoundingClientRect();
                function onMove(ev) {
                    var relY = ev.clientY - rect.top;
                    var pct = Math.max(15, Math.min(82, Math.round((relY / rect.height) * 100)));
                    previewCol.style.setProperty('--hb-top-pane-h', pct + '%');
                    updatePageIframeScale();
                }
                function onUp() {
                    resizer.classList.remove('is-dragging');
                    document.removeEventListener('mousemove', onMove);
                    document.removeEventListener('mouseup', onUp);
                    updatePageIframeScale();
                }
                document.addEventListener('mousemove', onMove);
                document.addEventListener('mouseup', onUp);
            });
        }

        function setViewMode(mode) {
            studioRoot.setAttribute('data-view-mode', mode);
            document.querySelectorAll('.hb-view-pill[data-vmode]').forEach(function (x) {
                x.classList.toggle('is-active', x.getAttribute('data-vmode') === mode);
            });
            setTimeout(function () { window.dispatchEvent(new Event('resize')); }, 40);
        }

        var isoMaxBtn = document.getElementById('hbIsoMaxBtn');
        if (isoMaxBtn) {
            isoMaxBtn.addEventListener('click', function () {
                var cur = studioRoot.getAttribute('data-view-mode') || 'split';
                setViewMode(cur === 'block' ? 'split' : 'block');
            });
        }
        var pageMaxBtn = document.getElementById('hbPageMaxBtn');
        if (pageMaxBtn) {
            pageMaxBtn.addEventListener('click', function () {
                var cur = studioRoot.getAttribute('data-view-mode') || 'split';
                setViewMode(cur === 'page' ? 'split' : 'page');
            });
        }
    });
})();
