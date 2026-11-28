<?php

namespace HomeBuilder\Entities;

defined('ROOT') or exit('Access denied!');

/**
 * Bibliothèque de sections prêtes à l'emploi (No-Code Section Presets).
 * Chaque modèle s'appuie nativement sur les Design Tokens (--evo-*) du thème actif.
 */
class SectionLibrary
{
    private static function preset(string $id, string $label, string $category, string $icon, string $color, string $desc, string $type, string $title, string $content, array $options, string $keywords = ''): array
    {
        $options['use_theme_tokens'] = true;
        return [
            'id' => $id,
            'label' => $label,
            'category' => $category,
            'icon' => $icon,
            'color' => $color,
            'description' => $desc,
            'keywords' => $keywords,
            'block' => [
                'type' => $type,
                'title' => $title,
                'content' => $content,
                'active' => true,
                'options' => $options,
                'styles' => [],
            ],
        ];
    }

    public static function getPresets(): array
    {
        $p = [];

        // ---- En-têtes ----
        $p[] = self::preset('hero_vitrine', 'Bannière d\'accueil', 'En-tête', 'fa-solid fa-wand-magic-sparkles', '#2563eb',
            'Grand titre, sous-titre et deux boutons.', 'hero',
            'Donnez vie à vos projets avec clarté et élégance', '',
            ['subtitle' => 'Présentez votre activité, vos valeurs et votre savoir-faire à travers une page moderne qui s\'adapte à votre identité visuelle.',
             'btn1_text' => 'Découvrir nos services', 'btn1_url' => '/services', 'btn2_text' => 'Nous contacter', 'btn2_url' => '/contact'],
            'hero accueil bannière titre');
        $p[] = self::preset('hero_minimal', 'Titre de page simple', 'En-tête', 'fa-solid fa-heading', '#3b82f6',
            'Titre et sous-titre, sans bouton.', 'hero',
            'Titre de votre page', '',
            ['subtitle' => 'Une phrase d\'introduction pour situer le visiteur.', 'btn1_text' => '', 'btn1_url' => '', 'btn2_text' => '', 'btn2_url' => ''],
            'titre en-tête page simple');
        $p[] = self::preset('hero_cta', 'Bannière avec un bouton', 'En-tête', 'fa-solid fa-arrow-pointer', '#1d4ed8',
            'Accroche courte et un seul bouton d\'action.', 'hero',
            'Prêt à démarrer ?', '',
            ['subtitle' => 'Contactez-nous pour discuter de votre projet.', 'btn1_text' => 'Prendre contact', 'btn1_url' => '/contact', 'btn2_text' => '', 'btn2_url' => ''],
            'hero bouton accroche');

        // ---- Présentation ----
        $p[] = self::preset('about_split', 'À propos (image + texte)', 'Présentation', 'fa-solid fa-id-card', '#7c3aed',
            'Image d\'un côté, texte et bouton de l\'autre.', 'split_about',
            'Une approche humaine, locale et engagée',
            "Chaque projet mérite une écoute attentive et une identité qui lui ressemble vraiment.\n\nRemplacez ce texte et l'image pour raconter votre parcours.",
            ['badge' => 'À PROPOS', 'image' => '', 'btn_text' => 'En savoir plus', 'btn_url' => '/contact'],
            'à propos présentation image texte équipe');
        $p[] = self::preset('text_block', 'Bloc de texte', 'Présentation', 'fa-solid fa-align-left', '#0ea5e9',
            'Titre et paragraphe libre.', 'text',
            'Un titre pour votre section',
            'Rédigez ici votre texte. Utilisez des paragraphes courts pour faciliter la lecture.',
            [], 'texte paragraphe contenu');
        $p[] = self::preset('steps_3', 'Étapes (comment ça marche)', 'Présentation', 'fa-solid fa-list-ol', '#0d9488',
            'Trois étapes numérotées.', 'steps',
            'Comment ça marche ?', 'Un parcours simple, en trois étapes.',
            ['items' => [
                ['title' => 'On échange', 'text' => 'Vous nous expliquez votre besoin et vos objectifs.'],
                ['title' => 'On construit', 'text' => 'Nous réalisons votre projet avec des points d\'étape réguliers.'],
                ['title' => 'On livre', 'text' => 'Mise en ligne, formation et accompagnement dans la durée.'],
            ]], 'étapes processus méthode');

        // ---- Services ----
        $p[] = self::preset('services_3cols', 'Services (3 colonnes)', 'Services', 'fa-solid fa-table-columns', '#059669',
            'Trois cartes avec icône, titre et texte.', 'columns',
            'Nos domaines d\'accompagnement', 'Des solutions sur mesure pour répondre à vos objectifs.',
            ['columns' => [
                ['icon' => 'fa-solid fa-compass-drafting', 'title' => 'Conseil & Stratégie', 'text' => 'Analyse de vos besoins et feuille de route claire.'],
                ['icon' => 'fa-solid fa-laptop-code', 'title' => 'Création & Mise en œuvre', 'text' => 'Conception soignée, rapide et adaptée au mobile.'],
                ['icon' => 'fa-solid fa-handshake-angle', 'title' => 'Suivi de proximité', 'text' => 'Un accompagnement humain et réactif.'],
            ]], 'services colonnes cartes offres');
        $p[] = self::preset('services_4cols', 'Services (4 colonnes)', 'Services', 'fa-solid fa-grip', '#047857',
            'Quatre cartes compactes.', 'columns',
            'Ce que nous faisons', '',
            ['columns' => [
                ['icon' => 'fa-solid fa-pen-ruler', 'title' => 'Conception', 'text' => 'Des maquettes claires.'],
                ['icon' => 'fa-solid fa-code', 'title' => 'Développement', 'text' => 'Un site rapide et fiable.'],
                ['icon' => 'fa-solid fa-magnifying-glass', 'title' => 'Référencement', 'text' => 'Être trouvé sur Internet.'],
                ['icon' => 'fa-solid fa-life-ring', 'title' => 'Assistance', 'text' => 'Une aide quand il le faut.'],
            ]], 'services 4 colonnes');
        $p[] = self::preset('features_6', 'Avantages (6 points)', 'Services', 'fa-solid fa-circle-check', '#16a34a',
            'Six atouts en grille.', 'columns',
            'Pourquoi nous choisir', 'Six raisons de nous faire confiance.',
            ['columns' => [
                ['icon' => 'fa-solid fa-bolt', 'title' => 'Rapide', 'text' => 'Des pages qui chargent vite.'],
                ['icon' => 'fa-solid fa-shield-halved', 'title' => 'Sécurisé', 'text' => 'Vos données protégées.'],
                ['icon' => 'fa-solid fa-mobile-screen', 'title' => 'Adapté au mobile', 'text' => 'Lisible sur tous les écrans.'],
                ['icon' => 'fa-solid fa-leaf', 'title' => 'Léger', 'text' => 'Sobre et économe.'],
                ['icon' => 'fa-solid fa-universal-access', 'title' => 'Accessible', 'text' => 'Pensé pour tous.'],
                ['icon' => 'fa-solid fa-heart', 'title' => 'Humain', 'text' => 'Un interlocuteur dédié.'],
            ]], 'avantages atouts points forts');

        // ---- Preuve sociale ----
        $p[] = self::preset('testimonials_grid', 'Témoignages clients', 'Preuve sociale', 'fa-solid fa-quote-left', '#d97706',
            'Citations clients en cartes.', 'testimonials',
            'Ils nous font confiance', 'Les retours de celles et ceux que nous accompagnons.',
            ['items' => [
                ['quote' => 'Un accompagnement précieux, à l\'écoute, et un résultat fidèle à nos attentes.', 'author' => 'Claire M.', 'role' => 'Artisane'],
                ['quote' => 'Autonomie totale pour mettre à jour nos pages et nos actualités.', 'author' => 'Thomas R.', 'role' => 'Responsable associatif'],
            ]], 'témoignages avis clients');
        $p[] = self::preset('stats_numbers', 'Chiffres clés', 'Preuve sociale', 'fa-solid fa-chart-simple', '#ea580c',
            'Quatre chiffres mis en avant.', 'stats',
            'En quelques chiffres', '',
            ['items' => [
                ['value' => '10+', 'label' => 'années d\'expérience'],
                ['value' => '150', 'label' => 'projets réalisés'],
                ['value' => '98 %', 'label' => 'clients satisfaits'],
                ['value' => '24 h', 'label' => 'délai de réponse'],
            ]], 'chiffres statistiques nombres');

        // ---- Offres & infos ----
        $p[] = self::preset('pricing_3', 'Tarifs (3 formules)', 'Offres', 'fa-solid fa-tags', '#c026d3',
            'Trois formules avec atouts et bouton.', 'pricing',
            'Nos formules', 'Choisissez l\'offre adaptée à votre besoin.',
            ['items' => [
                ['name' => 'Essentiel', 'price' => '490 €', 'features' => ['Site 5 pages', 'Formulaire de contact', 'Hébergement 1 an'], 'btn_text' => 'Choisir', 'btn_url' => '/contact'],
                ['name' => 'Professionnel', 'price' => '990 €', 'features' => ['Site 10 pages', 'Blog intégré', 'Référencement de base', 'Formation'], 'btn_text' => 'Choisir', 'btn_url' => '/contact'],
                ['name' => 'Sur mesure', 'price' => 'Sur devis', 'features' => ['Fonctionnalités spécifiques', 'Accompagnement dédié'], 'btn_text' => 'Demander un devis', 'btn_url' => '/contact'],
            ]], 'tarifs prix formules offres');
        $p[] = self::preset('faq_list', 'Questions fréquentes (FAQ)', 'Offres', 'fa-solid fa-circle-question', '#0891b2',
            'Questions et réponses dépliables.', 'faq',
            'Questions fréquentes', '',
            ['items' => [
                ['question' => 'Combien de temps prend la réalisation ?', 'answer' => 'En général de deux à quatre semaines selon le projet.'],
                ['question' => 'Puis-je modifier mon site moi-même ?', 'answer' => 'Oui, l\'administration est conçue pour être simple, sans code.'],
                ['question' => 'Proposez-vous un suivi après la mise en ligne ?', 'answer' => 'Oui, un accompagnement est possible dans la durée.'],
            ]], 'faq questions réponses aide');
        $p[] = self::preset('contact_info', 'Coordonnées', 'Contact', 'fa-solid fa-location-dot', '#e11d48',
            'Adresse, téléphone, e-mail et horaires.', 'contact_info',
            'Nous contacter', 'Une question ? Écrivez-nous ou passez nous voir.',
            ['items' => [
                ['icon' => 'fa-solid fa-location-dot', 'label' => 'Adresse', 'value' => '12 rue de la Paix, 75001 Paris', 'url' => ''],
                ['icon' => 'fa-solid fa-phone', 'label' => 'Téléphone', 'value' => '02 00 00 00 00', 'url' => 'tel:0200000000'],
                ['icon' => 'fa-solid fa-envelope', 'label' => 'E-mail', 'value' => 'contact@exemple.fr', 'url' => 'mailto:contact@exemple.fr'],
                ['icon' => 'fa-regular fa-clock', 'label' => 'Horaires', 'value' => 'Du lundi au vendredi, 9 h - 18 h', 'url' => ''],
            ]], 'contact coordonnées adresse téléphone');

        // ---- Conversion ----
        $p[] = self::preset('cta_banner', 'Bandeau d\'action (CTA)', 'Conversion', 'fa-solid fa-bullhorn', '#dc2626',
            'Bandeau d\'appel à l\'action percutant avec bouton principal.', 'cta_banner',
            'Prêt à échanger autour de votre projet ?', 'Parlons de vos envies et construisons une présence en ligne qui vous ressemble.',
            ['btn_text' => 'Demander un devis gratuit', 'btn_url' => '/contact'], 'bouton appel action contact devis');
        $p[] = self::preset('cta_simple', 'Bouton seul', 'Conversion', 'fa-solid fa-hand-pointer', '#be123c',
            'Un titre et un bouton centré.', 'button',
            'Besoin d\'un renseignement ?', 'Notre équipe vous répond rapidement.',
            ['url' => '/contact', 'button_text' => 'Nous écrire', 'color' => 'primary', 'size' => 'large'], 'bouton simple');

        // ---- Équipe & Confiance ----
        $p[] = self::preset('team_cards', 'Notre Équipe (3 profils)', 'Présentation', 'fa-solid fa-users', '#4f46e5',
            'Trois cartes de membres avec fonction et présentation.', 'columns',
            'Les visages derrière vos projets', 'Une équipe passionnée et disponible à chaque étape.',
            ['columns' => [
                ['icon' => 'fa-solid fa-user-tie', 'title' => 'Direction & Stratégie', 'text' => 'Coordination globale de vos projets et accompagnement stratégique.'],
                ['icon' => 'fa-solid fa-laptop-code', 'title' => 'Technique & Développement', 'text' => 'Architecture robuste, performance et sécurité de vos solutions.'],
                ['icon' => 'fa-solid fa-palette', 'title' => 'Design & Expérience', 'text' => 'Création graphique sur mesure et ergonomie intuitive.'],
            ]], 'équipe team membres collaborateurs');

        $p[] = self::preset('trust_badges', 'Engagements & Garanties (4 atouts)', 'Preuve sociale', 'fa-solid fa-shield-halved', '#10b981',
            'Quatre engagements de confiance pour rassurer vos visiteurs.', 'columns',
            'Nos engagements au quotidien', 'Pourquoi nos clients nous font confiance et nous recommandent.',
            ['columns' => [
                ['icon' => 'fa-solid fa-handshake', 'title' => 'Proximité & Écoute', 'text' => 'Un interlocuteur unique et dédié à votre écoute.'],
                ['icon' => 'fa-solid fa-clock-rotate-left', 'title' => 'Délais respectés', 'text' => 'Livraison dans les temps avec planning garanti.'],
                ['icon' => 'fa-solid fa-certificate', 'title' => 'Qualité artisanale', 'text' => 'Soin méticuleux apporté à chaque détail.'],
                ['icon' => 'fa-solid fa-headset', 'title' => 'Support réactif', 'text' => 'Assistance continue et réponse sous 24h.'],
            ]], 'confiance engagements garanties réassurance atouts');

        // ---- Modules du site ----
        $p[] = self::preset('latest_articles', 'Derniers articles du blog', 'Modules', 'fa-solid fa-newspaper', '#0284c7',
            'Affiche automatiquement les publications récentes.', 'latest_articles',
            'Actualités', '', ['count' => 3], 'blog articles actualités');
        $p[] = self::preset('contact_form', 'Formulaire de contact', 'Modules', 'fa-solid fa-envelope-open-text', '#9333ea',
            'Formulaire simple (nom, e-mail, message).', 'form',
            'Écrivez-nous', 'Nous vous répondons dans les meilleurs délais.',
            ['action' => '/contact', 'method' => 'POST', 'fields' => [
                ['type' => 'text', 'name' => 'name', 'label' => 'Nom', 'required' => true],
                ['type' => 'email', 'name' => 'email', 'label' => 'E-mail', 'required' => true],
                ['type' => 'textarea', 'name' => 'message', 'label' => 'Message', 'required' => true],
            ]], 'formulaire contact message');

        return $p;
    }

    public static function getCategories(): array
    {
        $cats = [];
        foreach (self::getPresets() as $preset) {
            $cats[$preset['category']] = ($cats[$preset['category']] ?? 0) + 1;
        }
        return $cats;
    }

    public static function getPreset(string $presetId): ?array
    {
        foreach (self::getPresets() as $preset) {
            if ($preset['id'] === $presetId) {
                return $preset;
            }
        }
        return null;
    }
}
