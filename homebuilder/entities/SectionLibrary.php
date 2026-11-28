<?php

namespace HomeBuilder\Entities;

defined('ROOT') or exit('Access denied!');

/**
 * Bibliothèque de sections prêtes à l'emploi (No-Code Section Presets).
 * Chaque modèle s'appuie nativement sur les Design Tokens (--evo-*) du thème actif.
 */
class SectionLibrary
{
    public static function getPresets(): array
    {
        return [
            'hero_vitrine' => [
                'id' => 'hero_vitrine',
                'label' => 'Bannière d\'accueil (Hero)',
                'category' => 'En-tête',
                'icon' => 'fa-solid fa-wand-magic-sparkles',
                'color' => '#2563eb',
                'description' => 'Grand titre d\'accroche, sous-titre engageant et double bouton d\'action.',
                'block' => [
                    'type' => 'hero',
                    'title' => 'Donnez vie à vos projets avec clarté et élégance',
                    'content' => '',
                    'active' => true,
                    'options' => [
                        'use_theme_tokens' => true,
                        'subtitle' => 'Présentez votre activité, vos valeurs et votre savoir-faire à travers une page moderne qui s\'adapte automatiquement à votre identité visuelle.',
                        'btn1_text' => 'Découvrir nos services',
                        'btn1_url' => '/services',
                        'btn2_text' => 'Nous contacter',
                        'btn2_url' => '/contact',
                    ],
                    'styles' => [],
                ],
            ],
            'services_3cols' => [
                'id' => 'services_3cols',
                'label' => 'Présentation des Services (3 colonnes)',
                'category' => 'Services',
                'icon' => 'fa-solid fa-table-columns',
                'color' => '#059669',
                'description' => 'Trois cartes équilibrées avec icônes, titres et textes descriptifs.',
                'block' => [
                    'type' => 'columns',
                    'title' => 'Nos domaines d\'accompagnement',
                    'content' => 'Des solutions pensées sur mesure pour répondre à vos objectifs quotidiens.',
                    'active' => true,
                    'options' => [
                        'use_theme_tokens' => true,
                        'columns' => [
                            [
                                'icon' => 'fa-solid fa-compass-drafting',
                                'title' => 'Conseil & Stratégie',
                                'text' => 'Analyse de vos besoins et définition d\'une feuille de route claire et réaliste.',
                            ],
                            [
                                'icon' => 'fa-solid fa-laptop-code',
                                'title' => 'Création & Mise en œuvre',
                                'text' => 'Conception soignée, rapide et accessible sur mobile, tablette et ordinateur.',
                            ],
                            [
                                'icon' => 'fa-solid fa-handshake-angle',
                                'title' => 'Suivi de proximité',
                                'text' => 'Un accompagnement humain et réactif pour faire évoluer votre projet dans la durée.',
                            ],
                        ],
                    ],
                    'styles' => [],
                ],
            ],
            'about_split' => [
                'id' => 'about_split',
                'label' => 'Section « À propos » (2 colonnes)',
                'category' => 'Présentation',
                'icon' => 'fa-solid fa-id-card',
                'color' => '#7c3aed',
                'description' => 'Visuel ou portrait d\'un côté, histoire et bouton de l\'autre.',
                'block' => [
                    'type' => 'split_about',
                    'title' => 'Une approche humaine, locale et engagée',
                    'content' => "Chaque projet mérite une écoute attentive et une identité qui lui ressemble vraiment.\n\nRemplacez simplement ce texte et l'image associée depuis l'éditeur pour raconter votre parcours en quelques clics.",
                    'active' => true,
                    'options' => [
                        'use_theme_tokens' => true,
                        'badge' => 'À PROPOS',
                        'image' => '',
                        'btn_text' => 'En savoir plus',
                        'btn_url' => '/contact',
                    ],
                    'styles' => [],
                ],
            ],
            'testimonials_grid' => [
                'id' => 'testimonials_grid',
                'label' => 'Témoignages Clients',
                'category' => 'Preuve sociale',
                'icon' => 'fa-solid fa-quote-left',
                'color' => '#d97706',
                'description' => 'Citations clients mises en valeur dans des cartes harmonieuses.',
                'block' => [
                    'type' => 'testimonials',
                    'title' => 'Ils nous font confiance',
                    'content' => 'Découvrez les retours des clients et partenaires que nous accompagnons.',
                    'active' => true,
                    'options' => [
                        'use_theme_tokens' => true,
                        'items' => [
                            [
                                'quote' => 'Un accompagnement précieux, à l\'écoute et un résultat final fidèle à nos attentes.',
                                'author' => 'Claire M.',
                                'role' => 'Artisane indépendante',
                            ],
                            [
                                'quote' => 'Autonomie totale au quotidien pour mettre à jour nos pages et nos actualités.',
                                'author' => 'Thomas R.',
                                'role' => 'Responsable associatif',
                            ],
                        ],
                    ],
                    'styles' => [],
                ],
            ],
            'cta_banner' => [
                'id' => 'cta_banner',
                'label' => 'Bandeau Appel à l\'Action (Contact)',
                'category' => 'Conversion',
                'icon' => 'fa-solid fa-paper-plane',
                'color' => '#dc2626',
                'description' => 'Section finale engageante invitant le visiteur à prendre contact.',
                'block' => [
                    'type' => 'cta_banner',
                    'title' => 'Prêt à échanger autour de votre projet ?',
                    'content' => 'Parlons ensemble de vos envies et construisons une présence en ligne qui vous ressemble.',
                    'active' => true,
                    'options' => [
                        'use_theme_tokens' => true,
                        'btn_text' => 'Prendre contact',
                        'btn_url' => '/contact',
                    ],
                    'styles' => [],
                ],
            ],
        ];
    }

    public static function getPreset(string $presetId): ?array
    {
        $all = self::getPresets();
        return $all[$presetId] ?? null;
    }
}
