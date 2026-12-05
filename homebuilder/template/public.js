/**
 * HomeBuilder Public Enhancements (Scroll Reveal & Counter Animation)
 * Performance native 60fps via IntersectionObserver - Aucune dépendance externe
 */
(function() {
    'use strict';

    if (typeof window === 'undefined') return;

    // Respect des préférences d'accessibilité utilisateur
    var prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    // 1. Animation de comptage pour les chiffres clés (Chiffres animés façon Salient)
    function animateCounter(el) {
        if (el.dataset.counterAnimated) return;
        el.dataset.counterAnimated = 'true';

        var text = el.textContent.trim();
        var match = text.match(/(\d+)/);
        if (!match) return;

        var targetNum = parseInt(match[1], 10);
        var prefix = text.substring(0, match.index);
        var suffix = text.substring(match.index + match[1].length);
        var startNum = 0;
        var duration = 1400; // ms
        var startTime = null;

        function step(timestamp) {
            if (!startTime) startTime = timestamp;
            var progress = Math.min((timestamp - startTime) / duration, 1);
            // Easing doux easeOutExpo
            var easeProgress = progress === 1 ? 1 : 1 - Math.pow(2, -10 * progress);
            var current = Math.floor(easeProgress * targetNum);
            el.textContent = prefix + current + suffix;

            if (progress < 1) {
                window.requestAnimationFrame(step);
            } else {
                el.textContent = text; // Assure la valeur exacte finale
            }
        }

        if (prefersReducedMotion) {
            el.textContent = text;
        } else {
            window.requestAnimationFrame(step);
        }
    }

    // 2. IntersectionObserver pour le Scroll Reveal et les compteurs
    function initScrollAnimations() {
        var blocks = document.querySelectorAll('.homepage-block[data-hb-anim]');
        var statBlocks = document.querySelectorAll('.homepage-block-stats, .homebuilder-stat');

        if (!('IntersectionObserver' in window)) {
            // Fallback si navigateur ancien
            blocks.forEach(function(b) { b.classList.add('hb-in-view'); });
            return;
        }

        var observer = new IntersectionObserver(function(entries, obs) {
            entries.forEach(function(entry) {
                if (entry.isIntersecting) {
                    var el = entry.target;
                    el.classList.add('hb-in-view');

                    // Déclenche le comptage si bloc de statistiques
                    var numbers = el.querySelectorAll('.homebuilder-stat-value, .stat-value');
                    numbers.forEach(function(numEl) {
                        animateCounter(numEl);
                    });

                    obs.unobserve(el);
                }
            });
        }, {
            threshold: 0,
            rootMargin: '0px 0px -10px 0px'
        });

        blocks.forEach(function(el) {
            var rect = el.getBoundingClientRect();
            if (rect.top < window.innerHeight && rect.bottom > 0) {
                el.classList.add('hb-in-view');
            } else {
                observer.observe(el);
            }
        });

        // Observer les blocs de stats sans animation d'apparition pour animer leurs chiffres
        statBlocks.forEach(function(sb) {
            var parentBlock = sb.closest('.homepage-block');
            if (parentBlock && !parentBlock.hasAttribute('data-hb-anim')) {
                observer.observe(parentBlock);
            }
        });
    }

    // 3. Parallaxe continue liée au scroll (Scroll-Driven Parallax 60fps)
    function initParallax() {
        var parallaxElements = document.querySelectorAll('[data-hb-parallax]');
        if (!parallaxElements.length) return;

        var ticking = false;

        function updateParallax() {
            var windowH = window.innerHeight || document.documentElement.clientHeight;

            parallaxElements.forEach(function(el) {
                var rect = el.getBoundingClientRect();
                // Seulement si visible ou à proximité immédiate
                if (rect.top < windowH && rect.bottom > 0) {
                    var speed = parseFloat(el.getAttribute('data-hb-parallax')) || 0.35;
                    var centerOffset = (rect.top + rect.height / 2) - (windowH / 2);
                    var yPos = Math.round(centerOffset * speed * -1);

                    var bg = el.querySelector('.hb-parallax-bg');
                    if (bg) {
                        bg.style.transform = 'translate3d(0, ' + yPos + 'px, 0)';
                    } else {
                        el.style.backgroundPosition = 'center calc(50% + ' + yPos + 'px)';
                    }
                }
            });

            ticking = false;
        }

        function onScroll() {
            if (!ticking) {
                window.requestAnimationFrame(updateParallax);
                ticking = true;
            }
        }

        if (!prefersReducedMotion) {
            window.addEventListener('scroll', onScroll, { passive: true });
            window.addEventListener('resize', onScroll, { passive: true });
            updateParallax();
        }
    }

    function initAll() {
        initScrollAnimations();
        initParallax();
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initAll);
    } else {
        initAll();
    }
})();

