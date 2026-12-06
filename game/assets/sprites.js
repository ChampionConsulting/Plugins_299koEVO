/**
 * HD Vector SVG Sprite Atlas for 299ko EVO Arcade Hub
 * Renders crisp shaded, outlined character sprites into cached Image objects for HiDPI Canvas 2D.
 */
(function () {
    'use strict';

    const CACHE = {};
    const HD_CACHE = {};
    const BASE_IMG = (document.currentScript && document.currentScript.src)
        ? document.currentScript.src.replace(/[^/]+$/, 'img/')
        : '/plugin/game/assets/img/';

    const HD_FILES = {
        dk: 'sprite_dk.png',
        bomberman: 'sprite_bomberman.png',
        flappy_up: 'sprite_flappy.png',
        flappy_down: 'sprite_flappy.png'
    };

    function makeSvg(viewBox, body) {
        const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${viewBox}">${body}</svg>`;
        const img = new Image();
        img.src = 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);
        return img;
    }

    const DEFS = {
        mario: () => makeSvg('0 0 64 64', `
            <defs>
                <linearGradient id="mc" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ef4444"/><stop offset="1" stop-color="#991b1b"/></linearGradient>
                <linearGradient id="mo" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3b82f6"/><stop offset="1" stop-color="#1e3a8a"/></linearGradient>
            </defs>
            <ellipse cx="32" cy="60" rx="16" ry="3.5" fill="rgba(0,0,0,0.35)"/>
            <rect x="16" y="51" width="13" height="9" rx="4" fill="#78350f" stroke="#271204" stroke-width="2.5"/>
            <rect x="35" y="51" width="13" height="9" rx="4" fill="#78350f" stroke="#271204" stroke-width="2.5"/>
            <rect x="17" y="34" width="30" height="20" rx="6" fill="url(#mo)" stroke="#0f172a" stroke-width="2.5"/>
            <rect x="12" y="34" width="40" height="10" rx="4" fill="#dc2626" stroke="#0f172a" stroke-width="2.5"/>
            <rect x="21" y="34" width="22" height="17" rx="3" fill="url(#mo)" stroke="#0f172a" stroke-width="2"/>
            <circle cx="25" cy="40" r="2.6" fill="#facc15" stroke="#854d0e" stroke-width="1"/>
            <circle cx="39" cy="40" r="2.6" fill="#facc15" stroke="#854d0e" stroke-width="1"/>
            <circle cx="11" cy="43" r="4.5" fill="#fff" stroke="#0f172a" stroke-width="2"/>
            <circle cx="53" cy="43" r="4.5" fill="#fff" stroke="#0f172a" stroke-width="2"/>
            <circle cx="32" cy="23" r="13" fill="#fed7aa" stroke="#451a03" stroke-width="2.5"/>
            <ellipse cx="42" cy="24" rx="4.5" ry="3.5" fill="#fdba74" stroke="#451a03" stroke-width="2"/>
            <path d="M23 28 Q32 32 41 27 Q37 25 32 26 Q27 25 23 28Z" fill="#451a03"/>
            <ellipse cx="28" cy="20" rx="2.3" ry="3.2" fill="#fff" stroke="#0f172a" stroke-width="1.2"/>
            <ellipse cx="36" cy="20" rx="2.3" ry="3.2" fill="#fff" stroke="#0f172a" stroke-width="1.2"/>
            <circle cx="29" cy="20" r="1.3" fill="#0f172a"/><circle cx="37" cy="20" r="1.3" fill="#0f172a"/>
            <path d="M17 17 C17 6 47 6 47 17 Z" fill="url(#mc)" stroke="#450a0a" stroke-width="2.5"/>
            <rect x="16" y="14" width="36" height="5" rx="2.5" fill="#b91c1c" stroke="#450a0a" stroke-width="2"/>
            <circle cx="32" cy="11" r="4.5" fill="#fff"/>
            <text x="32" y="13.5" font-family="Arial Black,sans-serif" font-size="6.5" font-weight="900" fill="#dc2626" text-anchor="middle">M</text>
        `),

        dk: () => makeSvg('0 0 96 96', `
            <defs>
                <radialGradient id="dkf" cx="40%" cy="35%" r="65%"><stop offset="0" stop-color="#a16207"/><stop offset="0.6" stop-color="#78350f"/><stop offset="1" stop-color="#451a03"/></radialGradient>
            </defs>
            <ellipse cx="48" cy="90" rx="34" ry="5" fill="rgba(0,0,0,0.45)"/>
            <path d="M18 46 Q8 62 16 78 L28 76 Q25 60 28 50Z" fill="url(#dkf)" stroke="#271204" stroke-width="3"/>
            <path d="M78 46 Q88 62 80 78 L68 76 Q71 60 68 50Z" fill="url(#dkf)" stroke="#271204" stroke-width="3"/>
            <ellipse cx="22" cy="79" rx="8" ry="6" fill="#fcd34d" stroke="#451a03" stroke-width="2.5"/>
            <ellipse cx="74" cy="79" rx="8" ry="6" fill="#fcd34d" stroke="#451a03" stroke-width="2.5"/>
            <rect x="24" y="34" width="48" height="48" rx="18" fill="url(#dkf)" stroke="#271204" stroke-width="3"/>
            <ellipse cx="48" cy="60" rx="18" ry="15" fill="#fbbf24" stroke="#78350f" stroke-width="2"/>
            <path d="M44 40 L52 40 L50 56 L48 60 L46 56 Z" fill="#dc2626" stroke="#7f1d1d" stroke-width="1.5"/>
            <path d="M30 28 C30 10 66 10 66 28 C68 38 60 44 48 44 C36 44 28 38 30 28Z" fill="url(#dkf)" stroke="#271204" stroke-width="3"/>
            <path d="M42 12 L48 5 L54 13 Z" fill="#78350f" stroke="#271204" stroke-width="2"/>
            <ellipse cx="48" cy="31" rx="14" ry="10" fill="#fde68a" stroke="#78350f" stroke-width="2"/>
            <path d="M35 20 Q42 24 48 21 Q54 24 61 20" fill="none" stroke="#271204" stroke-width="3.5" stroke-linecap="round"/>
            <ellipse cx="42" cy="24" rx="3.2" ry="3.8" fill="#fff"/><ellipse cx="54" cy="24" rx="3.2" ry="3.8" fill="#fff"/>
            <circle cx="42.5" cy="24.5" r="1.8" fill="#0f172a"/><circle cx="54.5" cy="24.5" r="1.8" fill="#0f172a"/>
            <path d="M40 34 Q48 39 56 34" fill="none" stroke="#451a03" stroke-width="2.5" stroke-linecap="round"/>
        `),

        pauline: () => makeSvg('0 0 48 64', `
            <ellipse cx="24" cy="60" rx="12" ry="3" fill="rgba(0,0,0,0.35)"/>
            <path d="M12 56 L17 28 L31 28 L36 56 Z" fill="#ec4899" stroke="#831843" stroke-width="2.5"/>
            <path d="M18 32 L24 55 L30 32" fill="none" stroke="#f9a8d4" stroke-width="1.5"/>
            <circle cx="24" cy="18" r="10" fill="#fed7aa" stroke="#451a03" stroke-width="2"/>
            <path d="M13 18 C13 6 35 6 35 18 C35 24 32 25 30 22 C28 15 20 15 18 22 C16 25 13 24 13 18Z" fill="#78350f" stroke="#271204" stroke-width="2"/>
            <circle cx="20.5" cy="17.5" r="1.6" fill="#0f172a"/><circle cx="27.5" cy="17.5" r="1.6" fill="#0f172a"/>
            <path d="M21 22 Q24 24 27 22" fill="none" stroke="#be185d" stroke-width="1.8" stroke-linecap="round"/>
        `),

        dkjr: () => makeSvg('0 0 64 64', `
            <defs>
                <radialGradient id="jrf" cx="40%" cy="35%" r="65%"><stop offset="0" stop-color="#b45309"/><stop offset="1" stop-color="#78350f"/></radialGradient>
            </defs>
            <ellipse cx="32" cy="60" rx="16" ry="3.5" fill="rgba(0,0,0,0.3)"/>
            <path d="M15 34 Q8 40 12 48" fill="none" stroke="#78350f" stroke-width="6" stroke-linecap="round"/>
            <path d="M49 34 Q56 40 52 48" fill="none" stroke="#78350f" stroke-width="6" stroke-linecap="round"/>
            <rect x="18" y="30" width="28" height="24" rx="9" fill="#fef2f2" stroke="#451a03" stroke-width="2.5"/>
            <rect x="18" y="39" width="28" height="5" fill="#dc2626"/>
            <text x="32" y="37" font-family="Arial,sans-serif" font-size="8" font-weight="900" fill="#dc2626" text-anchor="middle">J</text>
            <circle cx="14" cy="18" r="5" fill="#fde68a" stroke="#451a03" stroke-width="2"/>
            <circle cx="50" cy="18" r="5" fill="#fde68a" stroke="#451a03" stroke-width="2"/>
            <circle cx="32" cy="19" r="14" fill="url(#jrf)" stroke="#451a03" stroke-width="2.5"/>
            <ellipse cx="32" cy="22" rx="10" ry="7.5" fill="#fde68a"/>
            <circle cx="27" cy="17" r="2.8" fill="#fff"/><circle cx="37" cy="17" r="2.8" fill="#fff"/>
            <circle cx="27.5" cy="17" r="1.5" fill="#0f172a"/><circle cx="37.5" cy="17" r="1.5" fill="#0f172a"/>
            <path d="M27 24 Q32 28 37 24" fill="none" stroke="#451a03" stroke-width="2" stroke-linecap="round"/>
        `),

        croc: () => makeSvg('0 0 64 40', `
            <path d="M8 24 Q4 18 10 14 L44 12 Q58 14 60 22 Q58 29 44 30 L12 30 Z" fill="#16a34a" stroke="#052e16" stroke-width="2.5"/>
            <path d="M16 12 L20 6 L24 12 L28 6 L32 12 L36 6 L40 12" fill="#22c55e" stroke="#052e16" stroke-width="2" stroke-linejoin="round"/>
            <ellipse cx="34" cy="27" rx="18" ry="3.5" fill="#fef08a"/>
            <path d="M44 20 L59 20 L56 26 L44 25 Z" fill="#052e16"/>
            <path d="M46 20 L48 24 L50 20 L52 24 L54 20 L56 24 L58 20" fill="#fff"/>
            <circle cx="45" cy="14" r="4.5" fill="#fff" stroke="#052e16" stroke-width="1.8"/>
            <circle cx="46" cy="14" r="2" fill="#dc2626"/>
        `),

        bomberman: () => makeSvg('0 0 64 64', `
            <defs>
                <linearGradient id="bmh" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#cbd5e1"/></linearGradient>
            </defs>
            <ellipse cx="32" cy="60" rx="15" ry="3.5" fill="rgba(0,0,0,0.35)"/>
            <ellipse cx="23" cy="55" rx="6" ry="4" fill="#ec4899" stroke="#831843" stroke-width="2"/>
            <ellipse cx="41" cy="55" rx="6" ry="4" fill="#ec4899" stroke="#831843" stroke-width="2"/>
            <rect x="20" y="34" width="24" height="19" rx="8" fill="#2563eb" stroke="#0f172a" stroke-width="2.5"/>
            <rect x="20" y="42" width="24" height="4" fill="#0f172a"/>
            <rect x="29" y="41" width="6" height="6" rx="1" fill="#facc15"/>
            <circle cx="15" cy="43" r="5" fill="#f472b6" stroke="#831843" stroke-width="2"/>
            <circle cx="49" cy="43" r="5" fill="#f472b6" stroke="#831843" stroke-width="2"/>
            <line x1="32" y1="14" x2="32" y2="6" stroke="#0f172a" stroke-width="3"/>
            <circle cx="32" cy="6" r="4.5" fill="#ec4899" stroke="#831843" stroke-width="2"/>
            <ellipse cx="32" cy="24" rx="17" ry="15" fill="url(#bmh)" stroke="#0f172a" stroke-width="2.5"/>
            <rect x="20" y="17" width="24" height="14" rx="6" fill="#fed7aa" stroke="#0f172a" stroke-width="2"/>
            <ellipse cx="27" cy="24" rx="2.5" ry="4.5" fill="#0284c7"/>
            <ellipse cx="37" cy="24" rx="2.5" ry="4.5" fill="#0284c7"/>
            <ellipse cx="27" cy="22.5" rx="1" ry="1.5" fill="#fff"/>
            <ellipse cx="37" cy="22.5" rx="1" ry="1.5" fill="#fff"/>
        `),

        flappy_up: () => makeSvg('0 0 64 52', `
            <defs>
                <radialGradient id="fbu" cx="35%" cy="35%" r="65%"><stop offset="0" stop-color="#fef08a"/><stop offset="0.6" stop-color="#facc15"/><stop offset="1" stop-color="#ca8a04"/></radialGradient>
            </defs>
            <ellipse cx="28" cy="26" rx="19" ry="15" fill="url(#fbu)" stroke="#713f12" stroke-width="3"/>
            <ellipse cx="26" cy="33" rx="12" ry="6" fill="#fef9c3"/>
            <ellipse cx="22" cy="21" rx="10" ry="7" transform="rotate(-18 22 21)" fill="#ffffff" stroke="#713f12" stroke-width="2.5"/>
            <circle cx="38" cy="19" r="7" fill="#ffffff" stroke="#713f12" stroke-width="2.5"/>
            <circle cx="40.5" cy="19" r="3" fill="#0f172a"/>
            <circle cx="41.5" cy="17.5" r="1.1" fill="#ffffff"/>
            <path d="M44 24 L59 27 L44 31 Z" fill="#f97316" stroke="#7c2d12" stroke-width="2.5" stroke-linejoin="round"/>
            <path d="M44 31 L56 33 L44 36 Z" fill="#ea580c" stroke="#7c2d12" stroke-width="2" stroke-linejoin="round"/>
        `),

        flappy_down: () => makeSvg('0 0 64 52', `
            <defs>
                <radialGradient id="fbd" cx="35%" cy="35%" r="65%"><stop offset="0" stop-color="#fef08a"/><stop offset="0.6" stop-color="#facc15"/><stop offset="1" stop-color="#ca8a04"/></radialGradient>
            </defs>
            <ellipse cx="28" cy="26" rx="19" ry="15" fill="url(#fbd)" stroke="#713f12" stroke-width="3"/>
            <ellipse cx="26" cy="33" rx="12" ry="6" fill="#fef9c3"/>
            <ellipse cx="22" cy="30" rx="10" ry="7" transform="rotate(18 22 30)" fill="#ffffff" stroke="#713f12" stroke-width="2.5"/>
            <circle cx="38" cy="19" r="7" fill="#ffffff" stroke="#713f12" stroke-width="2.5"/>
            <circle cx="40.5" cy="19" r="3" fill="#0f172a"/>
            <circle cx="41.5" cy="17.5" r="1.1" fill="#ffffff"/>
            <path d="M44 24 L59 27 L44 31 Z" fill="#f97316" stroke="#7c2d12" stroke-width="2.5" stroke-linejoin="round"/>
            <path d="M44 31 L56 33 L44 36 Z" fill="#ea580c" stroke="#7c2d12" stroke-width="2" stroke-linejoin="round"/>
        `)
    };

    function get(key) {
        if (HD_CACHE[key] && HD_CACHE[key].complete && HD_CACHE[key].naturalWidth > 0) {
            return HD_CACHE[key];
        }
        if (!DEFS[key]) return null;
        if (!CACHE[key]) {
            CACHE[key] = DEFS[key]();
        }
        const img = CACHE[key];
        return img.complete && img.naturalWidth > 0 ? img : null;
    }

    function draw(ctx, key, cx, cy, w, h, flipX = false) {
        const img = get(key);
        if (!img) return false;
        ctx.save();
        ctx.translate(cx, cy);
        if (flipX) ctx.scale(-1, 1);
        ctx.drawImage(img, -w / 2, -h / 2, w, h);
        ctx.restore();
        return true;
    }

    // Précharger dès le chargement (SVG + PNG HD)
    Object.keys(DEFS).forEach(k => { CACHE[k] = DEFS[k](); });
    Object.keys(HD_FILES).forEach(k => {
        const hd = new Image();
        hd.src = BASE_IMG + HD_FILES[k];
        HD_CACHE[k] = hd;
    });

    window.ArcadeSprites = { get, draw };
})();

