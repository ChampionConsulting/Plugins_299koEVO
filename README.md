# 📚 Suite plugins 299koEVO — Panorama & Documentation Officielle

Ce dépôt héberge **exclusivement** les plugins officiellement compatibles avec **299koEVO** (architecture moderne 299ko / Déclic). Utilisez-le comme référence absolue pour développer, tester et déployer des extensions sur le CMS.

Chaque plugin dispose de son propre dossier de configuration et de templates (`<slug>/param/infos.json`, `<slug>/template/`, etc.).

---

## 🧭 Vue d'ensemble du catalogue (38 plugins)

### ✍️ Contenu & Édition
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Blog** | `blog` | v1.1.1 | Système de blog complet : articles, catégories, commentaires, flux RSS. | `/blog` | `/admin/blog` |
| **Docs** | `docs` | v1.0.1 | Wiki et documentation hiérarchique avec historique de versions. | `/docs` | `/admin/docs` |
| **FAQ** | `faq` | v1.0.2 | Foire aux questions avec filtres par catégories et votes d'utilité. | `/faq` | `/admin/faq` |
| **HomeBuilder** | `homebuilder` | v1.2.0 | Constructeur visuel de pages et sections sans code avec modèles. | `/home` | `/admin/homebuilder` |
| **TinyMCE** | `tinymce` | v1.0.0 | Éditeur visuel WYSIWYG complet pour les contenus riches. | *(hook)* | `/admin/tinymce` |
| **MDEditor** | `mdeditor` | v1.0.0 | Éditeur Markdown EasyMDE ergonomique et rapide. | *(hook)* | — |
| **PellEditor** | `PellEditor` | v1.0.1 | Éditeur WYSIWYG ultra-léger intégrant le gestionnaire de fichiers. | *(hook)* | — |
| **Flux RSS** | `rss` | v1.0.2 | Flux RSS 2.0 unifiés pour tous les contenus (blog, agenda, annonces...). | `/rss` | `/admin/rss` |

### 👥 Communauté & Social
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SocialFeed** | `SocialFeed` | v1.0.2 | Hub communautaire interactif (posts membres, réactions, abonnements). | `/feed` | `/admin/socialfeed` |
| **LiveChat** | `LiveChat` | v1.1.1 | Tchat direct auto-hébergé, webhooks Discord et répondeur admin. | *(widget)* | `/admin/livechat` |
| **Forum** | `forum` | v1.0.0 | Forum de discussion communautaire par catégories et sujets. | `/forum` | `/admin/forum` |
| **Petites Annonces** | `annonces` | v1.2.2 | Plateforme de petites annonces C2C/B2C, modération et multi-photos. | `/annonces` | `/admin/annonces` |
| **Livre d'or** | `guestbook` | v1.0.0 | Témoignages visiteurs, modération RGPD et réponses publiques. | `/guestbook` | `/admin/guestbook` |
| **Messagerie** | `messaging` | v1.0.0 | Messagerie privée sécurisée de membre à membre. | `/messages` | `/admin/messaging` |
| **Sondage** | `sondage` | v1.0.0 | Sondages d'opinion avec graphiques de résultats en temps réel. | `/sondage` | `/admin/sondage` |
| **Gamification** | `gamification` | v1.0.1 | Attribution de points, paliers de fidélité et badges membres. | `/badges` | `/admin/gamification` |

### 💳 E-Commerce, Réservation & Monétisation
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **E-Commerce** | `ecommerce` | v1.1.5 | Boutique B2C complète : catalogue, stock temps réel, panier, tunnel. | `/boutique` | `/admin/ecommerce` |
| **Paiement Unifié** | `paiement` | v1.0.1 | Hub central de paiement (Stripe, PayPal, Mollie) pour tout le site. | — | `/admin/paiement` |
| **Dons en ligne** | `dons` | v1.0.0 | Collecte de dons participatifs avec jauge d'objectifs (PayPal / Stripe). | `/dons` | `/admin/dons` |
| **Rendez-vous Pro** | `ProRdv` | v1.0.1 | Prise de rendez-vous en ligne, collaborateurs, prestations et créneaux. | `/rdv` | `/admin/prordv` |

### 🕹️ Multimédia & Arcade
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Galerie** | `galerie` | v1.0.4 | Albums photo épurés avec redimensionnement automatique côté serveur. | `/galerie` | `/admin/galerie` |
| **Salle d'Arcade** | `game` | v1.2.0 | 4-en-1 rétro (Tetris Game Boy, Donkey Kong 1981, DK Jr. LCD, Pac-Man 1980) avec scores et contrôles tactiles. | `/game` | `/admin/game` |

### 📢 Communication, Événements & SEO
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Agenda** | `agenda` | v1.0.5 | Calendrier interactif et agenda des sorties et événements. | `/agenda` | `/admin/agenda` |
| **Contact** | `contact` | v1.0.0 | Formulaire de contact sécurisé avec historique des envois. | `/contact` | `/admin/contact` |
| **Newsletter** | `newsletter` | v1.0.0 | Formulaire d'abonnement, gestion de listes et campagnes emailing. | `/newsletter` | `/admin/newsletter` |
| **Notifications** | `notifications` | v1.0.1 | Hub centralisé des alertes et notifications en temps réel. | *(hook)* | `/admin/notifications` |
| **SEO** | `seo` | v1.0.0 | Gestion des balises OpenGraph, Twitter Cards et indexation web. | *(hook)* | `/admin/seo` |
| **Météo** | `meteo` | v1.0.1 | Affichage météo dynamique géolocalisé via API externe. | *(widget)* | `/admin/meteo` |

### 🛡️ Sécurité, Système & Outils Développeur
| Plugin | Slug | Version | Description rapide | Entrée publique | Entrée admin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Antispam** | `antispam` | v1.2.0 | Moteur 299nobot avec preuve de travail SHA-256 locale (zéro CAPTCHA intrusif). | *(hook)* | `/admin/antispam` |
| **OAuth Connect** | `oauth` | v1.0.0 | Inscription et connexion sociale OAuth 2.0 (Google, Facebook). | `/auth/oauth` | `/admin/oauth` |
| **299Search** | `299search` | v1.0.3 | Moteur de recherche interne ultra-rapide sur pages et articles. | `/search` | `/admin/search` |
| **LightStats** | `lightstats` | v1.0.6 | Statistiques d'audience souveraines et respectueuses du RGPD (sans cookies). | *(hook)* | `/admin/lightstats` |
| **PWA** | `pwa` | v1.0.2 | Progressive Web App : manifest, service worker et push notifications. | `/pwa/*` | `/admin/pwa` |
| **CSS Editor** | `csseditor` | v1.0.0 | Éditeur visuel de styles avec aperçu temps réel et tokens CSS. | *(hook)* | `/admin/csseditor` |
| **HighLight** | `highlight` | v1.0.0 | Coloration syntaxique du code source (Highlight.js). | *(hook)* | `/admin/highlight` |
| **LibManager** | `LibManager` | v1.0.1 | Gestionnaire et audit des dépendances front sans Composer. | — | `/admin/libmanager` |
| **BugTracker** | `BugTracker` | v1.0.1 | Outil de suivi d'anomalies et signalement d'erreurs internes. | — | `/admin/bugtracker` |
| **Mode Démo** | `demo` | v1.0.1 | Bac à sable interactif et isolation pour démonstration publique. | — | `/admin/demo` |

---

## 🔒 Principes d'architecture & Bonnes pratiques

- **Protection Antispam & Sécurité Formulaires** : Tous les plugins avec formulaire public intègrent automatiquement la protection `antispam` (299nobot).
- **Protection CSRF** : Toutes les requêtes `POST` en administration comme en front requièrent un jeton valide via `Csrf::token()` ou `[a:token]`.
- **Zéro `!important` dans les CSS** : Les styles des plugins doivent s'adapter aux design tokens µCSS (`--mu-*`) et respecter la cascade naturelle.
- **Support Thème Clair / Thème Sombre** : Tout rendu visuel public ou d'administration doit prendre en compte `[data-theme="dark"]`.
- **Permissions Unix & Serveur** : Fichiers en `644`, dossiers en `755`.

---

## 🚀 Publication & Hub Marketplace

Lors de l'incrémentation de version d'un plugin :
1. Incrémenter `"version"` dans `<slug>/param/infos.json`.
2. Valider et commiter sur la branche `develop` puis `main`.
3. Pousser sur le dépôt distant GitHub `NemStudio18/Plugins_299koEVO`.
4. Vider le cache du Hub API pour distribution immédiate :
   ```bash
   ssh maximeblanc@192.168.1.178 "sudo rm -f /var/www/my_webapp__9/www/storage/state.json /var/www/my_webapp__9/www/storage/cache/*.json && sudo rm -rf /var/www/my_webapp__9/www/storage/repos/*"
   ```
