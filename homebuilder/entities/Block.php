<?php

namespace HomeBuilder\Entities;

use Core\Lang;
use Core\Plugin\PluginsManager;
use Core\Router\Router;
use Core\Storage\JsonActiveRecord;
use Utils\Util;

defined('ROOT') or exit('Access denied!');

class Block extends JsonActiveRecord
{
    protected static string $filePath = DATA_PLUGIN . 'homebuilder/blocks.json';
    protected static string $tableName = 'homepage_blocks';
    protected static string $primaryKey = 'id';
    protected static array $casts = [
        'active' => 'boolean',
        'order' => 'integer',
        'options' => 'json',
        'children' => 'json',
        'styles' => 'json'
    ];

    public function __construct($data = [])
    {
        parent::__construct($data);
        if (empty($this->type)) {
            $this->type = 'text';
        }
        if (empty($this->order)) {
            $this->order = 1;
        }
        if (!isset($this->active)) {
            $this->active = true;
        }
        if (empty($this->styles)) {
            $this->styles = $this->getDefaultStyles();
        }
    }

    // IDE Helpers for properties handled by JsonActiveRecord
    public function getId() { return $this->attributes['id'] ?? null; }
    public function getType() { return $this->attributes['type'] ?? 'text'; }
    public function getTitle() { return $this->attributes['title'] ?? ''; }
    public function getContent() { return $this->attributes['content'] ?? ''; }
    public function getOrder() { return (int) ($this->attributes['order'] ?? 1); }
    public function isActive() { return (bool) ($this->attributes['active'] ?? true); }
    public function getOptions() { return $this->attributes['options'] ?? []; }
    public function getParentId() { return $this->attributes['parentId'] ?? null; }
    public function getChildren() { return $this->attributes['children'] ?? []; }
    public function getStyles() { return $this->attributes['styles'] ?? []; }

    public function setId($val) { $this->id = $val; }
    public function setType($val) { $this->type = $val; }
    public function setTitle($val) { $this->title = $val; }
    public function setContent($val) { $this->content = $val; }
    public function setOrder($val) { $this->order = intval($val); }
    public function setActive($val) { $this->active = (bool)$val; }
    public function setOptions($val) { $this->options = $val; }
    public function setParentId($val) { $this->parentId = $val; }
    public function setChildren($val) { $this->children = $val; }
    public function setStyles($val) { $this->styles = $val; }

    public function toArray(): array
    {
        return $this->attributes;
    }

    private function getDefaultStyles()
    {
        return [
            'container' => [
                'backgroundColor' => 'var(--evo-card-bg, #ffffff)',
                'color' => 'var(--evo-text, #1e293b)',
                'padding' => 'clamp(1.5rem, 3vw, 2.5rem)',
                'margin' => '1.5rem 0',
                'borderRadius' => 'var(--evo-radius-lg, 16px)',
                'border' => '1px solid var(--evo-border, #e2e8f0)',
                'boxShadow' => 'var(--evo-shadow-sm, 0 2px 6px rgba(15,23,42,0.05))',
                'width' => '100%',
                'maxWidth' => 'none',
                'textAlign' => 'left'
            ],
            'title' => [
                'color' => 'var(--evo-heading, #0f172a)',
                'fontSize' => 'clamp(1.4rem, 2.5vw, 1.85rem)',
                'fontWeight' => 'bold',
                'marginBottom' => '1rem',
                'textAlign' => 'left'
            ],
            'content' => [
                'color' => 'var(--evo-text-muted, #475569)',
                'fontSize' => '1rem',
                'lineHeight' => '1.65',
                'marginBottom' => '1rem'
            ],
            'links' => [
                'color' => 'var(--evo-primary, #2563eb)',
                'textDecoration' => 'underline'
            ],
            'button' => [
                'backgroundColor' => 'var(--evo-primary, #2563eb)',
                'color' => 'var(--evo-primary-contrast, #ffffff)',
                'padding' => '10px 22px',
                'borderRadius' => 'var(--evo-radius-md, 8px)',
                'border' => 'none',
                'fontSize' => '1rem',
                'cursor' => 'pointer'
            ],
            'animation' => [
                'type' => 'none',
                'delay' => '0s',
                'duration' => '0.7s'
            ]
        ];
    }

    public function generateCustomCSS()
    {
        if (!empty($this->options['use_theme_tokens'])) {
            return '';
        }
        $css = '';
        $blockId = 'block-' . $this->id;

        $camelToKebab = function($property) {
            return strtolower(preg_replace('/([a-z])([A-Z])/', '$1-$2', $property));
        };

        $styles = $this->styles;

        // Container styles
        if (!empty($styles['container'])) {
            $c = $styles['container'];
            $css .= "#$blockId {";
            $bgType = $c['backgroundType'] ?? 'solid';
            if ($bgType === 'gradient' && !empty($c['gradientStart']) && !empty($c['gradientEnd'])) {
                $dir = !empty($c['gradientDirection']) ? $c['gradientDirection'] : 'to bottom';
                $css .= " background: linear-gradient({$dir}, {$c['gradientStart']}, {$c['gradientEnd']});";
            } elseif (!empty($c['backgroundColor'])) {
                $css .= " background-color: {$c['backgroundColor']};";
            }
            foreach (['padding', 'margin', 'borderRadius', 'border', 'boxShadow', 'width', 'maxWidth'] as $prop) {
                if (isset($c[$prop]) && $c[$prop] !== '') {
                    $css .= " " . $camelToKebab($prop) . ": " . $c[$prop] . ";";
                }
            }
            $css .= " }";
        }

        // Title styles
        if (!empty($styles['title'])) {
            $css .= " #$blockId h1, #$blockId h2, #$blockId h3, #$blockId .hero-title, #$blockId .section-title {";
            foreach ($styles['title'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $css .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            $css .= " }";
        }

        // Content styles
        if (!empty($styles['content'])) {
            $css .= " #$blockId .content, #$blockId .hero-subtitle, #$blockId .section-desc, #$blockId p, #$blockId li {";
            foreach ($styles['content'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $css .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            $css .= " }";
        }

        // Links styles
        if (!empty($styles['links'])) {
            $css .= " #$blockId a {";
            foreach ($styles['links'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $css .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            $css .= " }";
        }

        // Button styles
        if (!empty($styles['button'])) {
            $css .= " #$blockId .btn, #$blockId button, #$blockId .hero-btn {";
            foreach ($styles['button'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $css .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            $css .= " }";
        }

        return $css;
    }

    public function render()
    {
        $blockId = 'block-' . $this->id;
        $useThemeTokens = !empty($this->options['use_theme_tokens']);
        $customCSS = $this->generateCustomCSS();
        $html = '';
        if (!empty($customCSS)) $html .= "<style>$customCSS</style>";
        $cleanClass = ($useThemeTokens ? ' evo-pb-clean' : '') . ($this->isActive() ? '' : ' hb-preview-inactive');
        
        $animAttrs = '';
        if (!empty($this->styles['animation']['type']) && $this->styles['animation']['type'] !== 'none') {
            $animType = htmlspecialchars((string)$this->styles['animation']['type']);
            $animDelay = htmlspecialchars((string)($this->styles['animation']['delay'] ?? '0s'));
            $animDuration = htmlspecialchars((string)($this->styles['animation']['duration'] ?? '0.7s'));
            $animAttrs = ' data-hb-anim="' . $animType . '" data-hb-delay="' . $animDelay . '" data-hb-duration="' . $animDuration . '" style="--hb-anim-del:' . $animDelay . ';--hb-anim-dur:' . $animDuration . ';"';
        }

        $html .= '<div id="' . $blockId . '" class="homepage-block homepage-block-' . $this->type . $cleanClass . '"' . $animAttrs . '>';
        
        $typeNormalized = str_replace(' ', '', ucwords(str_replace('_', ' ', $this->type)));
        $method = 'render' . $typeNormalized;
        if (method_exists($this, $method)) {
            $html .= $this->$method();
        } else {
            $html .= $this->renderText();
        }
        
        $html .= '</div>';
        return $html;
    }

    public static function formatContent(string $raw): string
    {
        $content = trim($raw);
        if ($content === '') return '';
        $paragraphs = preg_split('/\n\s*\n/', $content);
        $html = '';
        foreach ($paragraphs as $para) {
            $para = trim($para);
            if ($para === '') continue;
            $lines = explode("\n", $para);
            $isList = true;
            foreach ($lines as $line) {
                $l = trim($line);
                if ($l !== '' && !str_starts_with($l, '•') && !str_starts_with($l, '-') && !str_starts_with($l, '*')) {
                    $isList = false;
                    break;
                }
            }
            if ($isList && count($lines) > 0) {
                $html .= '<ul class="evo-list">';
                foreach ($lines as $line) {
                    $l = trim($line, " \t\n\r\0\x0B•-*");
                    if ($l !== '') {
                        $html .= '<li>' . self::formatInline(htmlspecialchars($l)) . '</li>';
                    }
                }
                $html .= '</ul>';
            } else {
                $html .= '<p>' . self::formatInline(nl2br(htmlspecialchars($para))) . '</p>';
            }
        }
        return $html;
    }

    public static function formatInline(string $str): string
    {
        $str = preg_replace('/\*\*(.*?)\*\*/', '<strong>$1</strong>', $str);
        $str = preg_replace('/\[(.*?)\]\((.*?)\)/', '<a href="$2">$1</a>', $str);
        return $str;
    }

    private function renderText()
    {
        $html = '<div class="homebuilder-text-section"><div class="container text-inner">';
        if ($this->title) $html .= '<h2 class="section-title">' . htmlspecialchars($this->title) . '</h2>';
        $html .= '<div class="content">' . self::formatContent((string)$this->content) . '</div>';
        $html .= '</div></div>';
        return $html;
    }

    private function renderButton()
    {
        $url = $this->options['url'] ?? '#';
        $buttonText = $this->options['button_text'] ?? 'Cliquer ici';
        $html = $this->renderText();
        $html .= '<a href="' . htmlspecialchars($url) . '" class="btn">' . htmlspecialchars($buttonText) . '</a>';
        return $html;
    }

    private function renderTable()
    {
        $headers = $this->options['headers'] ?? [];
        $rows = $this->options['rows'] ?? [];
        $html = $this->renderText();
        if (!empty($headers) || !empty($rows)) {
            $html .= '<table class="table">';
            if (!empty($headers)) {
                $html .= '<thead><tr>';
                foreach ($headers as $header) $html .= '<th>' . htmlspecialchars($header) . '</th>';
                $html .= '</tr></thead>';
            }
            if (!empty($rows)) {
                $html .= '<tbody>';
                foreach ($rows as $row) {
                    $html .= '<tr>';
                    foreach ($row as $cell) $html .= '<td>' . htmlspecialchars($cell) . '</td>';
                    $html .= '</tr>';
                }
                $html .= '</tbody>';
            }
            $html .= '</table>';
        }
        return $html;
    }

    private function renderForm()
    {
        $fields = $this->options['fields'] ?? [];
        $action = $this->options['action'] ?? '';
        $method = $this->options['method'] ?? 'POST';
        $html = $this->renderText();
        $html .= '<form action="' . htmlspecialchars($action) . '" method="' . $method . '">';
        foreach ($fields as $field) {
            $type = $field['type'] ?? 'text';
            $name = $field['name'] ?? '';
            $label = $field['label'] ?? '';
            $required = ($field['required'] ?? false) ? 'required' : '';
            $html .= '<div class="form-group">';
            if ($label) $html .= '<label for="' . $name . '">' . htmlspecialchars($label) . '</label>';
            if ($type === 'textarea') $html .= '<textarea name="' . $name . '" id="' . $name . '" ' . $required . '></textarea>';
            else $html .= '<input type="' . $type . '" name="' . $name . '" id="' . $name . '" ' . $required . '>';
            $html .= '</div>';
        }
        $html .= '<button type="submit" class="btn">Envoyer</button></form>';
        return $html;
    }

    private function renderImage()
    {
        $src = $this->options['src'] ?? '';
        $alt = $this->options['alt'] ?? '';
        $html = $this->renderText();
        if ($src) $html .= '<img src="' . htmlspecialchars($src) . '" alt="' . htmlspecialchars($alt) . '" class="block-image">';
        return $html;
    }

    private function renderHtml()
    {
        $showTitle = !empty($this->options['show_title']);
        $html = '';
        if ($showTitle && $this->title) {
            $html .= '<h2 class="homepage-block-title">' . htmlspecialchars($this->title) . '</h2>';
        }
        $html .= $this->content;
        return $html;
    }

    private function renderContainer()
    {
        $html = $this->renderText();
        if (!empty($this->children)) {
            $html .= '<div class="block-children">';
            foreach ($this->children as $child) {
                if (is_array($child)) {
                    $childBlock = new Block($child);
                    $html .= $childBlock->render();
                }
            }
            $html .= '</div>';
        }
        return $html;
    }

    public function addChild($childBlock)
    {
        $children = $this->children;
        $children[] = $childBlock;
        $this->children = $children;
    }

    public function removeChild($childId)
    {
        $children = $this->children;
        foreach ($children as $key => $child) {
            if (is_array($child) && $child['id'] === $childId) {
                unset($children[$key]);
                break;
            }
        }
        $this->children = array_values($children);
    }

    public function isContainer() { return $this->type === 'container'; }
    public function hasChildren() { return !empty($this->children); }

    private function renderLatestArticles(): string
    {
        $pluginsManager = PluginsManager::getInstance();
        if (!$pluginsManager->isActivePlugin('blog') || !class_exists('\\Blog\\Entities\\NewsManager')) {
            return $this->renderInfoMessage(Lang::get('homebuilder.messages.blog-unavailable', 'Activez le plugin Blog pour afficher des articles.'));
        }
        $manager = new \Blog\Entities\NewsManager();
        $count = max(1, (int)($this->options['count'] ?? 3));
        $articles = array_slice(array_filter($manager->getItems(), fn($a) => method_exists($a, 'getDraft') && !$a->getDraft()), 0, $count);
        if (empty($articles)) return $this->renderInfoMessage(Lang::get('homebuilder.messages.latest-articles-empty', 'Aucun article disponible pour le moment.'));
        $router = Router::getInstance();
        $html = '<div class="latest-articles">';
        if ($this->title) $html .= '<h2>' . htmlspecialchars($this->title) . '</h2>';
        $html .= '<ul class="latest-articles-list">';
        foreach ($articles as $article) {
            $url = $router->generate('blog-read', ['id' => $article->getId(), 'name' => Util::strToUrl($article->getName())]);
            $intro = $article->getIntro() ? strip_tags(htmlspecialchars_decode($article->getIntro())) : '';
            $intro = mb_substr($intro, 0, 160) . (mb_strlen($intro) > 160 ? '…' : '');
            $html .= '<li class="latest-article-item"><a href="' . htmlspecialchars($url) . '"><span class="article-title">' . htmlspecialchars($article->getName()) . '</span><span class="article-intro">' . htmlspecialchars($intro) . '</span><span class="article-date">' . htmlspecialchars(Util::FormatDate($article->getDate(), 'en', Lang::getLocale())) . '</span></a></li>';
        }
        $html .= '</ul></div>';
        return $html;
    }

    private function renderLatestSondages(): string
    {
        $pluginsManager = PluginsManager::getInstance();
        if (!$pluginsManager->isActivePlugin('sondage') || !class_exists('\\SondageManager')) return $this->renderInfoMessage('Sondage indisponible');
        $manager = new \SondageManager();
        $polls = array_slice($manager->getActiveItems(), 0, (int)($this->options['count'] ?? 2));
        if (empty($polls)) return $this->renderInfoMessage('Aucun sondage');
        $html = '<div class="latest-sondages">';
        if ($this->title) $html .= '<h2>' . htmlspecialchars($this->title) . '</h2>';
        foreach ($polls as $poll) $html .= '<div class="sondage-item"><a href="' . Router::getInstance()->generate('sondage-read', ['id' => $poll->getId()]) . '">' . htmlspecialchars($poll->getTitle()) . '</a></div>';
        $html .= '</div>';
        return $html;
    }

    private function renderGuestbookCta(): string
    {
        if (!PluginsManager::getInstance()->isActivePlugin('guestbook')) return $this->renderInfoMessage('Guestbook indisponible');
        return '<div class="guestbook-cta">' . ($this->title ? '<h2>' . htmlspecialchars($this->title) . '</h2>' : '') . '<a class="btn" href="' . Router::getInstance()->generate('guestbook-home') . '">Signer</a></div>';
    }

    private function renderHero(): string
    {
        $badge = $this->options['badge'] ?? '';
        $subtitle = $this->options['subtitle'] ?? '';
        $btnText1 = $this->options['btn1_text'] ?? '';
        $btnUrl1 = $this->options['btn1_url'] ?? '';
        $btnText2 = $this->options['btn2_text'] ?? '';
        $btnUrl2 = $this->options['btn2_url'] ?? '';
        $image = $this->options['image'] ?? '';
        $isParallax = !empty($this->options['parallax']) && !empty($image);
        $parallaxSpeed = $this->options['parallax_speed'] ?? '0.35';

        if ($isParallax) {
            $html = '<div class="homebuilder-hero-section with-bg is-parallax" data-hb-parallax="' . htmlspecialchars((string)$parallaxSpeed) . '">';
            $html .= '<div class="hb-parallax-bg" style="background-image:url(\'' . htmlspecialchars($image) . '\');"></div>';
        } else {
            $html = '<div class="homebuilder-hero-section' . (!empty($image) ? ' with-bg' : '') . '"' . (!empty($image) ? ' style="background-image:url(\'' . htmlspecialchars($image) . '\');"' : '') . '>';
        }
        $html .= '<div class="hero-inner">';
        if ($badge) {
            $html .= '<span class="hero-badge">' . htmlspecialchars($badge) . '</span>';
        }
        if ($this->title) {
            $html .= '<h1 class="hero-title">' . htmlspecialchars($this->title) . '</h1>';
        }
        if ($subtitle) {
            $html .= '<p class="hero-subtitle">' . nl2br(htmlspecialchars($subtitle)) . '</p>';
        } elseif ($this->content) {
            $html .= '<p class="hero-subtitle">' . nl2br(htmlspecialchars($this->content)) . '</p>';
        }
        if ($btnText1 || $btnText2) {
            $html .= '<div class="hero-ctas">';
            if ($btnText1) {
                $html .= '<a href="' . htmlspecialchars($btnUrl1 ?: '#') . '" class="btn btn-primary hero-btn">' . htmlspecialchars($btnText1) . '</a>';
            }
            if ($btnText2) {
                $html .= '<a href="' . htmlspecialchars($btnUrl2 ?: '#') . '" class="btn btn-secondary hero-btn">' . htmlspecialchars($btnText2) . '</a>';
            }
            $html .= '</div>';
        }
        $html .= '</div></div>';
        return $html;
    }

    private function renderColumns(): string
    {
        $items = $this->options['columns'] ?? [];
        $html = '';
        if ($this->title) {
            $html .= '<h2 class="section-title">' . htmlspecialchars($this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<p class="section-desc">' . nl2br(htmlspecialchars($this->content)) . '</p>';
        }
        if (!empty($items) && is_array($items)) {
            $hasAnyImage = false;
            foreach ($items as $c) {
                if (!empty($c['image'])) { $hasAnyImage = true; break; }
            }
            $html .= '<div class="homebuilder-columns-grid' . ($hasAnyImage ? ' has-image-cards' : '') . '">';
            foreach ($items as $col) {
                $icon = !empty($col['icon']) ? htmlspecialchars((string)$col['icon']) : '';
                $image = !empty($col['image']) ? htmlspecialchars((string)$col['image']) : '';
                $title = !empty($col['title']) ? (string)$col['title'] : '';
                $text = !empty($col['text']) ? (string)$col['text'] : '';
                $btnText = !empty($col['btn_text']) ? (string)$col['btn_text'] : '';
                $btnUrl = !empty($col['btn_url']) ? (string)$col['btn_url'] : '#';

                $html .= '<div class="col-item' . ($image ? ' has-image' : '') . '">';
                if ($image) {
                    $html .= '<div class="col-image-wrap" style="background-image:url(\'' . $image . '\');"><img src="' . $image . '" alt="' . htmlspecialchars($title) . '" class="col-image" loading="lazy" /></div>';
                } elseif ($icon) {
                    $html .= '<div class="col-icon"><i class="' . $icon . '"></i></div>';
                }
                $html .= '<div class="col-content">';
                if ($title !== '') $html .= '<h3 class="col-title">' . htmlspecialchars($title) . '</h3>';
                if ($text !== '') $html .= '<div class="col-text">' . self::formatContent($text) . '</div>';
                if ($btnText !== '') $html .= '<div class="col-btn-wrap"><a href="' . htmlspecialchars($btnUrl) . '" class="btn col-btn">' . htmlspecialchars($btnText) . '</a></div>';
                $html .= '</div>';
                $html .= '</div>';
            }
            $html .= '</div>';
        }
        return $html;
    }

    private function renderSearchmapsMap(): string
    {
        $pluginsManager = PluginsManager::getInstance();
        if (!$pluginsManager->isActivePlugin('SearchMaps')) {
            return $this->renderInfoMessage('Le module SearchMaps n\'est pas activé.');
        }
        $html = '<div class="homebuilder-map-preview">';
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars($this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<p>' . nl2br(htmlspecialchars($this->content)) . '</p>';
        }
        $html .= '<div class="map-action-box" style="padding:28px;text-align:center;background:var(--evo-surface-alt, #f8fafc);border-radius:12px;border:1px dashed var(--evo-border, #cbd5e1);margin-top:16px;">';
        $html .= '<i class="fa-solid fa-map-location-dot" style="font-size:2.5rem;color:var(--evo-primary,#0ea5e9);margin-bottom:12px;display:block;"></i>';
        $html .= '<p style="margin:0 0 16px;font-weight:600;font-size:1.05rem;">Découvrez les commerces, artisans et services locaux sur la carte interactive.</p>';
        $html .= '<a href="/carte" class="btn btn-primary" style="display:inline-flex;align-items:center;gap:8px;"><i class="fa-solid fa-compass"></i> Explorer la carte interactive</a>';
        $html .= '</div></div>';
        return $html;
    }

    private function renderPrordvCta(): string
    {
        $pluginsManager = PluginsManager::getInstance();
        if (!$pluginsManager->isActivePlugin('ProRdv')) {
            return $this->renderInfoMessage('Le module ProRdv n\'est pas activé.');
        }
        $html = '<div class="homebuilder-rdv-box" style="padding:32px;background:linear-gradient(135deg, rgba(16,185,129,0.08), rgba(6,95,70,0.04));border:1px solid rgba(16,185,129,0.25);border-radius:16px;margin:20px 0;">';
        $html .= '<div style="display:flex;align-items:center;gap:20px;flex-wrap:wrap;">';
        $html .= '<div style="width:56px;height:56px;border-radius:50%;background:#ecfdf5;color:#059669;display:flex;align-items:center;justify-content:center;font-size:1.6rem;flex-shrink:0;"><i class="fa-solid fa-calendar-check"></i></div>';
        $html .= '<div style="flex:1;min-width:240px;">';
        $html .= '<h3 style="margin:0 0 6px;color:var(--evo-text,#0f172a);font-size:1.3rem;">' . htmlspecialchars($this->title ?: 'Prenez rendez-vous en ligne') . '</h3>';
        $html .= '<p style="margin:0;color:var(--evo-text-muted,#64748b);font-size:0.95rem;">' . htmlspecialchars($this->content ?: 'Réservez vos prestations et créneaux auprès des professionnels en direct.') . '</p>';
        $html .= '</div>';
        $html .= '<div><a href="/pro/rdv" class="btn" style="background:#10b981;color:#fff;font-weight:700;padding:12px 22px;border-radius:8px;text-decoration:none;display:inline-flex;align-items:center;gap:8px;"><i class="fa-solid fa-bolt"></i> Réserver en direct</a></div>';
        $html .= '</div></div>';
        return $html;
    }

    private function renderSplitAbout(): string
    {
        $badge = $this->options['badge'] ?? '';
        $image = $this->options['image'] ?? ($this->options['src'] ?? '');
        $btnText = $this->options['btn_text'] ?? ($this->options['button_text'] ?? '');
        $btnUrl = $this->options['btn_url'] ?? ($this->options['url'] ?? '#');
        $btnText2 = $this->options['btn2_text'] ?? '';
        $btnUrl2 = $this->options['btn2_url'] ?? '#';
        $reversed = !empty($this->options['reversed']) || !empty($this->options['reverse']);

        $html = '<div class="evo-pb-split' . ($reversed ? ' is-reversed' : '') . '">';
        $html .= '<div class="evo-pb-split-media">';
        if (!empty($image)) {
            $html .= '<img src="' . htmlspecialchars((string) $image) . '" alt="' . htmlspecialchars((string) $this->title) . '" loading="lazy" />';
        } else {
            $html .= '<div class="evo-pb-split-placeholder"><i class="fa-regular fa-image" style="font-size:2rem;"></i><span>Ajoutez votre photo ou illustration depuis l\'éditeur de section</span></div>';
        }
        $html .= '</div>';
        $html .= '<div class="evo-pb-split-body">';
        if (!empty($badge)) {
            $html .= '<div class="evo-pb-badge-wrapper"><span class="evo-pb-badge">' . htmlspecialchars((string) $badge) . '</span></div>';
        }
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<div class="content">' . self::formatContent((string)$this->content) . '</div>';
        }
        if (!empty($btnText) || !empty($btnText2)) {
            $html .= '<div class="evo-pb-split-actions">';
            if (!empty($btnText)) {
                $html .= '<a href="' . htmlspecialchars((string) $btnUrl) . '" class="evo-pb-btn evo-pb-btn-primary">' . htmlspecialchars((string) $btnText) . '</a>';
            }
            if (!empty($btnText2)) {
                $html .= '<a href="' . htmlspecialchars((string) $btnUrl2) . '" class="evo-pb-btn evo-pb-btn-secondary">' . htmlspecialchars((string) $btnText2) . '</a>';
            }
            $html .= '</div>';
        }
        $html .= '</div></div>';
        return $html;
    }

    private function renderTestimonials(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="evo-pb-testimonials">';
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<p>' . nl2br(htmlspecialchars((string) $this->content)) . '</p>';
        }
        if (!empty($items)) {
            $html .= '<div class="evo-pb-testimonials-grid">';
            foreach ($items as $it) {
                $quote = htmlspecialchars((string) ($it['quote'] ?? ''));
                $author = htmlspecialchars((string) ($it['author'] ?? ''));
                $role = htmlspecialchars((string) ($it['role'] ?? ''));
                $html .= '<blockquote class="evo-pb-testimonial-card">';
                $html .= '<p class="evo-pb-testimonial-quote">« ' . $quote . ' »</p>';
                $html .= '<footer class="evo-pb-testimonial-author"><strong>' . $author . '</strong>' . ($role !== '' ? ' · ' . $role : '') . '</footer>';
                $html .= '</blockquote>';
            }
            $html .= '</div>';
        }
        $html .= '</div>';
        return $html;
    }

    private function renderCtaBanner(): string
    {
        $btnText = $this->options['btn_text'] ?? ($this->options['button_text'] ?? 'Nous contacter');
        $btnUrl = $this->options['btn_url'] ?? ($this->options['url'] ?? '/contact');
        $image = $this->options['image'] ?? '';
        $isParallax = !empty($this->options['parallax']) && !empty($image);
        $parallaxSpeed = $this->options['parallax_speed'] ?? '0.25';

        $classes = 'evo-pb-cta-banner' . ($image ? ' with-bg' : '') . ($isParallax ? ' is-parallax' : '');
        $dataAttrs = $isParallax ? ' data-hb-parallax="' . htmlspecialchars((string)$parallaxSpeed) . '"' : '';
        $styleAttr = ($image && !$isParallax) ? ' style="background-image:url(\'' . htmlspecialchars($image) . '\');"' : '';

        $html = '<div class="' . $classes . '"' . $dataAttrs . $styleAttr . '>';
        if ($isParallax) {
            $html .= '<div class="hb-parallax-bg" style="background-image:url(\'' . htmlspecialchars($image) . '\');"></div>';
        }
        $html .= '<div class="cta-inner">';
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<p>' . nl2br(htmlspecialchars((string) $this->content)) . '</p>';
        }
        if (!empty($btnText)) {
            $html .= '<a href="' . htmlspecialchars((string) $btnUrl) . '" class="btn btn-primary cta-btn">' . htmlspecialchars((string) $btnText) . '</a>';
        }
        $html .= '</div></div>';
        return $html;
    }

    private function renderTitleIntro(): string
    {
        $h = '';
        if ($this->title) {
            $h .= '<h2 class="section-title">' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        if ($this->content) {
            $h .= '<p class="section-desc">' . nl2br(htmlspecialchars((string) $this->content)) . '</p>';
        }
        return $h;
    }

    private function renderStats(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $hasSplit = !empty($this->title) || !empty($this->content);
        $html = '<div class="evo-pb-stats' . ($hasSplit ? ' evo-pb-stats-split' : '') . '">';
        if ($hasSplit) {
            $html .= '<div class="evo-pb-stats-intro">';
            if (!empty($this->title)) {
                $html .= '<h2 class="evo-section-title">' . htmlspecialchars((string) $this->title) . '</h2>';
            }
            if (!empty($this->content)) {
                $html .= '<div class="content evo-intro-text">' . self::formatContent((string) $this->content) . '</div>';
            }
            $html .= '</div>';
        }
        $html .= '<div class="evo-pb-stats-grid">';
        foreach ($items as $it) {
            $val = $it['value'] ?? ($it['title'] ?? '');
            $lbl = $it['label'] ?? ($it['text'] ?? '');
            $src = $it['source'] ?? '';
            $html .= '<div class="evo-pb-stat">';
            if (!empty($val)) {
                $html .= '<div class="evo-pb-stat-value">' . htmlspecialchars((string) $val) . '</div>';
            }
            if (!empty($lbl)) {
                $html .= '<div class="evo-pb-stat-label">' . htmlspecialchars((string) $lbl) . '</div>';
            }
            if (!empty($src)) {
                $html .= '<div class="evo-pb-stat-source">' . htmlspecialchars((string) $src) . '</div>';
            }
            $html .= '</div>';
        }
        $html .= '</div></div>';
        return $html;
    }

    private function renderSteps(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="evo-pb-steps">' . $this->renderTitleIntro() . '<ol class="evo-pb-steps-list">';
        foreach ($items as $it) {
            $html .= '<li class="evo-pb-step"><h3>' . htmlspecialchars((string) ($it['title'] ?? '')) . '</h3>'
                . '<p>' . nl2br(htmlspecialchars((string) ($it['text'] ?? ''))) . '</p></li>';
        }
        return $html . '</ol></div>';
    }

    private function renderPricing(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="evo-pb-pricing">' . $this->renderTitleIntro() . '<div class="evo-pb-pricing-grid">';
        foreach ($items as $it) {
            $html .= '<div class="evo-pb-plan"><h3 class="evo-pb-plan-name">' . htmlspecialchars((string) ($it['name'] ?? '')) . '</h3>'
                . '<div class="evo-pb-plan-price">' . htmlspecialchars((string) ($it['price'] ?? '')) . '</div><ul class="evo-pb-plan-features">';
            foreach ((array) ($it['features'] ?? []) as $f) {
                if (trim((string) $f) !== '') {
                    $html .= '<li>' . htmlspecialchars((string) $f) . '</li>';
                }
            }
            $html .= '</ul>';
            if (!empty($it['btn_text'])) {
                $html .= '<a class="evo-pb-btn-primary" href="' . htmlspecialchars((string) ($it['btn_url'] ?? '#')) . '">' . htmlspecialchars((string) $it['btn_text']) . '</a>';
            }
            $html .= '</div>';
        }
        return $html . '</div></div>';
    }

    private function renderFaq(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="evo-pb-faq">' . $this->renderTitleIntro();
        foreach ($items as $it) {
            $html .= '<details class="evo-pb-faq-item"><summary>' . htmlspecialchars((string) ($it['question'] ?? '')) . '</summary>'
                . '<p>' . nl2br(htmlspecialchars((string) ($it['answer'] ?? ''))) . '</p></details>';
        }
        return $html . '</div>';
    }

    private function renderContactInfo(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="evo-pb-contact">' . $this->renderTitleIntro() . '<ul class="evo-pb-contact-list">';
        foreach ($items as $it) {
            $icon = htmlspecialchars((string) ($it['icon'] ?? 'fa-solid fa-circle'));
            $value = htmlspecialchars((string) ($it['value'] ?? ''));
            $url = trim((string) ($it['url'] ?? ''));
            if ($url !== '' && !preg_match('#^(https?://|/|tel:|mailto:|\#)#i', $url)) {
                $url = '';
            }
            $val = $url !== '' ? '<a href="' . htmlspecialchars($url) . '">' . $value . '</a>' : $value;
            $html .= '<li><i class="' . $icon . '" aria-hidden="true"></i><span><strong>' . htmlspecialchars((string) ($it['label'] ?? '')) . '</strong>' . $val . '</span></li>';
        }
        return $html . '</ul></div>';
    }

    private function renderInfoMessage(string $message): string { return '<div class="homebuilder-info">' . htmlspecialchars($message) . '</div>'; }
}
