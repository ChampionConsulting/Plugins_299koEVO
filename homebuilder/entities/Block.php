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
    public function getOptions() {
        $opts = is_array($this->attributes['options'] ?? null) ? $this->attributes['options'] : [];
        $settings = is_array($this->attributes['settings'] ?? null) ? $this->attributes['settings'] : [];
        return array_merge($settings, $opts);
    }
    public function getSettings(): array { return $this->getOptions(); }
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
                'backgroundColor' => '#ffffff',
                'color' => '#1e293b',
                'padding' => '24px',
                'margin' => '12px 0',
                'borderRadius' => '12px',
                'border' => '1px solid #e2e8f0',
                'boxShadow' => '0 2px 6px rgba(15,23,42,0.05)',
                'width' => '100%',
                'maxWidth' => 'none',
                'textAlign' => 'left'
            ],
            'title' => [
                'color' => '#0f172a',
                'fontSize' => '24px',
                'fontWeight' => 'bold',
                'marginBottom' => '15px',
                'textAlign' => 'left'
            ],
            'content' => [
                'color' => '#475569',
                'fontSize' => '16px',
                'lineHeight' => '1.65',
                'marginBottom' => '15px'
            ],
            'links' => [
                'color' => '#2563eb',
                'textDecoration' => 'underline'
            ],
            'button' => [
                'backgroundColor' => '#2563eb',
                'color' => '#ffffff',
                'padding' => '10px 20px',
                'borderRadius' => '8px',
                'border' => 'none',
                'fontSize' => '16px',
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
        $css = '';
        $blockId = 'block-' . $this->id;

        $camelToKebab = function($property) {
            return strtolower(preg_replace('/([a-z])([A-Z])/', '$1-$2', $property));
        };

        $styles = $this->styles;
        $surface = $styles['surface'] ?? ($styles['container']['backgroundType'] ?? '');
        if ($surface === 'seamless') {
            return '';
        }

        // Container styles
        if (!empty($styles['container'])) {
            $c = $styles['container'];
            $bgType = $c['backgroundType'] ?? 'solid';

            // Ambiances sémantiques universelles µCSS
            if ($bgType === 'theme-default') {
                // Hérite naturellement des design tokens du thème actif
            } elseif ($bgType === 'card') {
                $css .= " #$blockId { background-color: var(--mu-card-background-color, #ffffff); border: 1px solid var(--mu-card-border-color, var(--mu-border-color, #e2e8f0)); box-shadow: var(--mu-card-box-shadow, 0 4px 16px rgba(0,0,0,0.06)); border-radius: var(--mu-border-radius, 16px); }";
            } elseif ($bgType === 'bg-alt') {
                $css .= " #$blockId { background-color: var(--section-bg, var(--mu-background-color, #f8fafc)); border: 1px solid var(--mu-border-color, #e2e8f0); border-radius: var(--mu-border-radius, 16px); }";
            } elseif ($bgType === 'primary') {
                $css .= " #$blockId { background-color: var(--mu-primary, #0ea5e9); color: var(--mu-primary-inverse, #ffffff); border-radius: var(--mu-border-radius, 16px); }";
                $css .= " #$blockId h1, #$blockId h2, #$blockId h3, #$blockId p, #$blockId .hero-title, #$blockId .section-title { color: var(--mu-primary-inverse, #ffffff); }";
            } elseif ($bgType === 'gradient' && !empty($c['gradientStart']) && !empty($c['gradientEnd'])) {
                $dir = !empty($c['gradientDirection']) ? $c['gradientDirection'] : 'to bottom';
                $css .= " #$blockId { background: linear-gradient({$dir}, {$c['gradientStart']}, {$c['gradientEnd']}); }";
            } elseif (!empty($c['backgroundColor'])) {
                $css .= " #$blockId { background-color: {$c['backgroundColor']}; }";
                if (!empty($c['backgroundColorDark'])) {
                    $css .= " :root[data-theme=\"dark\"] #$blockId, html[data-theme=\"dark\"] #$blockId { background-color: {$c['backgroundColorDark']}; }";
                }
            }

            $containerProps = '';
            foreach (['padding', 'margin', 'borderRadius', 'border', 'boxShadow', 'width', 'maxWidth'] as $prop) {
                if (isset($c[$prop]) && $c[$prop] !== '') {
                    $containerProps .= " " . $camelToKebab($prop) . ": " . $c[$prop] . ";";
                }
            }
            if ($containerProps !== '') {
                $css .= " #$blockId {{$containerProps} }";
            }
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

        // Links styles (exclut les boutons .button pour ne pas écraser leur couleur de texte)
        if (!empty($styles['links'])) {
            $props = '';
            foreach ($styles['links'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $props .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            if ($props !== '') {
                $css .= " #$blockId a:not(.button) {{$props} }";
            }
        }

        // Button styles (cible tous les boutons µCSS .button, .btn, button, .hero-btn, .cta-btn)
        if (!empty($styles['button'])) {
            $props = '';
            foreach ($styles['button'] as $property => $value) {
                if ($value !== '' && $value !== null) {
                    $props .= " " . $camelToKebab($property) . ": $value;";
                }
            }
            if ($props !== '') {
                $css .= " #$blockId .button, #$blockId .btn, #$blockId button, #$blockId .hero-btn, #$blockId .cta-btn {{$props} }";
            }
        }

        return $css;
    }

    public function render()
    {
        $blockId = 'block-' . $this->id;
        $customCSS = $this->generateCustomCSS();
        $html = '';
        if (!empty($customCSS)) $html .= "<style>$customCSS</style>";
        $surface = $this->styles['surface'] ?? ($this->styles['container']['backgroundType'] ?? '');
        $isSeamless = ($surface === 'seamless');
        $isFullWidth = !empty($this->styles['full_width']) || !empty($this->options['full_width']);
        $variant = preg_replace('/[^a-z0-9_-]/i', '', (string)($this->styles['variant'] ?? ($this->options['variant'] ?? '')));
        $variantClass = ($variant !== '' && $variant !== 'default') ? (' hb-variant-' . $variant) : '';
        $cleanClass = ($isSeamless ? ' hb-seamless' : ' card')
            . ($isFullWidth ? ' is-full-width' : '')
            . $variantClass
            . ($this->isActive() ? '' : ' hb-preview-inactive');
        
        $animAttrs = '';
        if (!empty($this->styles['animation']['type']) && $this->styles['animation']['type'] !== 'none') {
            $animType = htmlspecialchars((string)$this->styles['animation']['type']);
            $animDelay = htmlspecialchars((string)($this->styles['animation']['delay'] ?? '0s'));
            $animDuration = htmlspecialchars((string)($this->styles['animation']['duration'] ?? '0.7s'));
            $animAttrs = ' data-hb-anim="' . $animType . '" data-hb-delay="' . $animDelay . '" data-hb-duration="' . $animDuration . '" style="--hb-anim-del:' . $animDelay . ';--hb-anim-dur:' . $animDuration . ';"';
        }

        $html .= '<div id="' . $blockId . '" class="homepage-block homepage-block-' . $this->type . $cleanClass . '"' . $animAttrs . '>';
        
        $registry = \HomeBuilder\Entities\BlockRegistry::getInstance();
        $provider = $registry->get($this->type);
        if ($provider !== null) {
            $html .= $provider->render($this);
        } else {
            $typeNormalized = str_replace(' ', '', ucwords(str_replace('_', ' ', $this->type)));
            $method = 'render' . $typeNormalized;
            if (method_exists($this, $method)) {
                $html .= $this->$method();
            } else {
                $html .= $this->renderText();
            }
        }
        
        $html .= '</div>';
        return $html;
    }

    public static function formatContent(string $raw): string
    {
        $content = trim($raw);
        if ($content === '') return '';
        // Si le contenu provient de l'éditeur visuel TinyMCE (balises HTML présentes), assainir sans échapper les balises
        if ($content !== strip_tags($content)) {
            return class_exists('\Utils\Sanitizer') ? \Utils\Sanitizer::cleanHtml($content) : $content;
        }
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
        $html .= $this->renderButtonZone('top');
        if ($this->title) $html .= '<h2 class="section-title">' . htmlspecialchars($this->title) . '</h2>';
        $html .= $this->renderButtonZone('middle');
        $formatted = self::formatContent((string)$this->content);
        if (str_contains($formatted, '[') && class_exists('\Content\ContentParser')) {
            $parser = new \Content\ContentParser($formatted);
            $formatted = $parser->getParsedContent();
        }
        $html .= '<div class="content">' . $formatted . '</div>';
        $html .= $this->renderButtonZone('bottom');
        $html .= '</div></div>';
        return $html;
    }

    public function getNormalizedButtons(): array
    {
        $raw = $this->options['buttons'] ?? null;
        $allowedStyles = ['primary', 'secondary', 'outline'];
        $allowedZones = ['top', 'middle', 'bottom'];
        $allowedCols = ['left', 'center', 'right'];

        if (is_array($raw)) {
            $out = [];
            foreach (array_values($raw) as $i => $b) {
                if (!is_array($b)) {
                    continue;
                }
                $text = trim((string) ($b['text'] ?? ''));
                if ($text === '') {
                    continue;
                }
                $style = in_array($b['style'] ?? '', $allowedStyles, true) ? (string) $b['style'] : 'primary';
                $zone = in_array($b['zone'] ?? '', $allowedZones, true) ? (string) $b['zone'] : 'bottom';
                $col = in_array($b['col'] ?? '', $allowedCols, true) ? (string) $b['col'] : 'center';
                $out[] = [
                    'id' => preg_replace('/[^a-zA-Z0-9_-]/', '', (string) ($b['id'] ?? ('btn_' . ($i + 1)))) ?: ('btn_' . ($i + 1)),
                    'text' => $text,
                    'url' => trim((string) ($b['url'] ?? '#')) ?: '#',
                    'style' => $style,
                    'target' => (($b['target'] ?? '') === '_blank') ? '_blank' : '_self',
                    'icon' => trim((string) ($b['icon'] ?? '')),
                    'zone' => $zone,
                    'col' => $col,
                ];
            }
            return $out;
        }

        // Rétro-compatibilité automatique avec les anciens champs btn1_text/btn2_text/btn_text/button_text
        $legacyAlign = in_array($this->options['btn_align'] ?? '', $allowedCols, true)
            ? (string) $this->options['btn_align']
            : ($this->type === 'split_about' ? 'left' : 'center');
        $buttons = [];

        if ($this->type === 'hero') {
            $t1 = trim((string) ($this->options['btn1_text'] ?? ''));
            $t2 = trim((string) ($this->options['btn2_text'] ?? ''));
            if ($t1 !== '') {
                $buttons[] = ['id' => 'btn_1', 'text' => $t1, 'url' => trim((string) ($this->options['btn1_url'] ?? '#')) ?: '#', 'style' => 'primary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
            if ($t2 !== '') {
                $buttons[] = ['id' => 'btn_2', 'text' => $t2, 'url' => trim((string) ($this->options['btn2_url'] ?? '#')) ?: '#', 'style' => 'secondary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
        } elseif ($this->type === 'split_about') {
            $t1 = trim((string) ($this->options['btn_text'] ?? ($this->options['button_text'] ?? '')));
            $t2 = trim((string) ($this->options['btn2_text'] ?? ''));
            if ($t1 !== '') {
                $buttons[] = ['id' => 'btn_1', 'text' => $t1, 'url' => trim((string) ($this->options['btn_url'] ?? ($this->options['url'] ?? '#'))) ?: '#', 'style' => 'primary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
            if ($t2 !== '') {
                $buttons[] = ['id' => 'btn_2', 'text' => $t2, 'url' => trim((string) ($this->options['btn2_url'] ?? '#')) ?: '#', 'style' => 'secondary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
        } elseif ($this->type === 'cta_banner') {
            $t1 = trim((string) ($this->options['btn_text'] ?? ($this->options['button_text'] ?? 'Nous contacter')));
            if ($t1 !== '') {
                $buttons[] = ['id' => 'btn_1', 'text' => $t1, 'url' => trim((string) ($this->options['btn_url'] ?? ($this->options['url'] ?? '/contact'))) ?: '/contact', 'style' => 'primary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
        } elseif ($this->type === 'button') {
            $t1 = trim((string) ($this->options['button_text'] ?? 'Cliquer ici'));
            if ($t1 !== '') {
                $buttons[] = ['id' => 'btn_1', 'text' => $t1, 'url' => trim((string) ($this->options['url'] ?? '#')) ?: '#', 'style' => 'primary', 'target' => '_self', 'icon' => '', 'zone' => 'bottom', 'col' => $legacyAlign];
            }
        }
        return $buttons;
    }

    private function renderButtonZone(string $zone, string $extraBtnClass = ''): string
    {
        $buttons = array_values(array_filter($this->getNormalizedButtons(), static fn ($b) => $b['zone'] === $zone));
        if (empty($buttons)) {
            return '';
        }

        $slots = ['left' => [], 'center' => [], 'right' => []];
        foreach ($buttons as $b) {
            $col = $b['col'] ?? 'center';
            if (!isset($slots[$col])) {
                $col = 'center';
            }
            $cls = 'button ' . $b['style'] . ($extraBtnClass !== '' ? (' ' . $extraBtnClass) : '');
            $targetAttr = $b['target'] === '_blank' ? ' target="_blank" rel="noopener noreferrer"' : '';
            $iconHtml = $b['icon'] !== '' ? '<i class="' . htmlspecialchars($b['icon'], ENT_QUOTES, 'UTF-8') . '"></i> ' : '';
            $btnLabel = (string) $b['text'];
            if ((str_contains($btnLabel, '{{latest_version}}') || str_contains($btnLabel, '[evo-latest-version]'))
                && class_exists('\Core\Settings\ReleaseNotesRenderer')
                && method_exists('\Core\Settings\ReleaseNotesRenderer', 'getLatestRelease')
            ) {
                $latest = \Core\Settings\ReleaseNotesRenderer::getLatestRelease();
                $verTag = $latest['tag'] ?? (defined('VERSION') ? 'v' . ltrim((string)VERSION, 'vV') : '');
                $btnLabel = str_replace(['{{latest_version}}', '[evo-latest-version]'], $verTag, $btnLabel);
            }
            $slots[$col][] = '<a href="' . htmlspecialchars($b['url'], ENT_QUOTES, 'UTF-8') . '" class="' . $cls . '"' . $targetAttr
                . ' data-hb-btn-id="' . htmlspecialchars($b['id'], ENT_QUOTES, 'UTF-8') . '">'
                . $iconHtml . htmlspecialchars($btnLabel, ENT_QUOTES, 'UTF-8') . '</a>';
        }

        $activeCols = array_keys(array_filter($slots, static fn ($list) => !empty($list)));
        if (count($activeCols) === 1) {
            $onlyCol = $activeCols[0];
            return '<div class="hb-btn-zone hb-btn-zone-' . $zone . ' hb-btn-align-' . $onlyCol . '" data-hb-zone="' . $zone . '">'
                . implode('', $slots[$onlyCol])
                . '</div>';
        }

        $html = '<div class="hb-btn-zone hb-btn-zone-' . $zone . ' hb-btn-grid" data-hb-zone="' . $zone . '">';
        foreach (['left', 'center', 'right'] as $col) {
            $html .= '<div class="hb-btn-slot hb-slot-' . $col . '" data-hb-slot="' . $zone . ':' . $col . '">' . implode('', $slots[$col]) . '</div>';
        }
        $html .= '</div>';
        return $html;
    }

    private function renderButton()
    {
        $html = '<div class="homebuilder-text-section"><div class="container text-inner">';
        $html .= $this->renderButtonZone('top');
        if ($this->title) {
            $html .= '<h2 class="section-title">' . htmlspecialchars($this->title) . '</h2>';
        }
        $html .= $this->renderButtonZone('middle');
        if ($this->content) {
            $html .= '<div class="content">' . self::formatContent((string) $this->content) . '</div>';
        }
        $html .= $this->renderButtonZone('bottom');
        $html .= '</div></div>';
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
        $html .= '<button type="submit" class="button primary">Envoyer</button></form>';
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
        $opts = $this->getOptions();
        $html = '';
        if (!empty($this->title) && !empty($opts['show_title'])) {
            $html .= '<div class="hb-container-header"><h2 class="section-title">' . htmlspecialchars((string)$this->title) . '</h2></div>';
        }
        if (!empty($this->children)) {
            $cols = (string) ($opts['columns'] ?? '1');
            $gap = htmlspecialchars((string) ($opts['gap'] ?? '28px'), ENT_QUOTES, 'UTF-8');
            $maxW = htmlspecialchars((string) ($opts['max_width'] ?? '1220px'), ENT_QUOTES, 'UTF-8');
            $pad = htmlspecialchars((string) ($opts['padding'] ?? '28px 20px'), ENT_QUOTES, 'UTF-8');
            $colClass = 'hb-cols-' . preg_replace('/[^a-z0-9-]/i', '', $cols);

            $html .= '<div class="hb-columns-wrap ' . $colClass . '" style="max-width:' . $maxW . '; margin:0 auto; padding:' . $pad . '; gap:' . $gap . ';">';
            foreach ($this->children as $child) {
                if (is_array($child)) {
                    $childBlock = new Block($child);
                    if ($childBlock->isActive()) {
                        $html .= '<div class="hb-col-slot">' . $childBlock->render() . '</div>';
                    }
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
        return '<div class="guestbook-cta">' . ($this->title ? '<h2>' . htmlspecialchars($this->title) . '</h2>' : '') . '<a class="button primary" href="' . Router::getInstance()->generate('guestbook-home') . '">Signer</a></div>';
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
        $html .= $this->renderButtonZone('top', 'hero-btn');
        if ($badge) {
            $html .= '<span class="hero-badge">' . htmlspecialchars($badge) . '</span>';
        }
        if ($this->title) {
            $html .= '<h1 class="hero-title">' . htmlspecialchars($this->title) . '</h1>';
        }
        $html .= $this->renderButtonZone('middle', 'hero-btn');
        if ($subtitle) {
            $html .= '<p class="hero-subtitle">' . nl2br(htmlspecialchars($subtitle)) . '</p>';
        }
        if ($this->content && trim((string) $this->content) !== trim((string) $subtitle)) {
            $rawContent = (string) $this->content;
            $hasHtml = ($rawContent !== strip_tags($rawContent));
            $html .= '<div class="hero-description">' . ($hasHtml ? \Utils\Sanitizer::cleanHtml($rawContent) : self::formatContent($rawContent)) . '</div>';
        }
        $html .= $this->renderButtonZone('bottom', 'hero-btn');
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
                if ($btnText !== '') $html .= '<div class="col-btn-wrap"><a href="' . htmlspecialchars($btnUrl) . '" class="button secondary col-btn">' . htmlspecialchars($btnText) . '</a></div>';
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
        $html .= '<div class="map-action-box" style="padding:28px;text-align:center;background:var(--mu-card-sectioning-background-color);border-radius:12px;border:1px dashed var(--mu-border-color);margin-top:16px;">';
        $html .= '<i class="fa-solid fa-map-location-dot" style="font-size:2.5rem;color:var(--mu-primary);margin-bottom:12px;display:block;"></i>';
        $html .= '<p style="margin:0 0 16px;font-weight:600;font-size:1.05rem;">Découvrez les commerces, artisans et services locaux sur la carte interactive.</p>';
        $html .= '<a href="/carte" class="button primary" style="display:inline-flex;align-items:center;gap:8px;"><i class="fa-solid fa-compass"></i> Explorer la carte interactive</a>';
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
        $html .= '<h3 style="margin:0 0 6px;color:var(--mu-color);font-size:1.3rem;">' . htmlspecialchars($this->title ?: 'Prenez rendez-vous en ligne') . '</h3>';
        $html .= '<p style="margin:0;color:var(--mu-muted-color);font-size:0.95rem;">' . htmlspecialchars($this->content ?: 'Réservez vos prestations et créneaux auprès des professionnels en direct.') . '</p>';
        $html .= '</div>';
        $html .= '<div><a href="/pro/rdv" class="button primary" style="background:#10b981;color:#fff;font-weight:700;padding:12px 22px;border-radius:8px;text-decoration:none;display:inline-flex;align-items:center;gap:8px;"><i class="fa-solid fa-bolt"></i> Réserver en direct</a></div>';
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

        $html = '<div class="homebuilder-split' . ($reversed ? ' is-reversed' : '') . '">';
        $html .= '<div class="homebuilder-split-media">';
        if (!empty($image)) {
            $html .= '<img src="' . htmlspecialchars((string) $image) . '" alt="' . htmlspecialchars((string) $this->title) . '" loading="lazy" />';
        } else {
            $html .= '<div class="homebuilder-split-placeholder"><i class="fa-regular fa-image" style="font-size:2rem;"></i><span>Ajoutez votre photo ou illustration depuis l\'éditeur de section</span></div>';
        }
        $html .= '</div>';
        $html .= '<div class="homebuilder-split-body">';
        $html .= $this->renderButtonZone('top');
        if (!empty($badge)) {
            $html .= '<div class="homebuilder-badge-wrapper"><span class="badge primary">' . htmlspecialchars((string) $badge) . '</span></div>';
        }
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        $html .= $this->renderButtonZone('middle');
        if ($this->content) {
            $formatted = self::formatContent((string)$this->content);
        if (str_contains($formatted, '[') && class_exists('\Content\ContentParser')) {
            $parser = new \Content\ContentParser($formatted);
            $formatted = $parser->getParsedContent();
        }
        $html .= '<div class="content">' . $formatted . '</div>';
        }
        $html .= $this->renderButtonZone('bottom');
        $html .= '</div></div>';
        return $html;
    }

    private function renderTestimonials(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="homebuilder-testimonials">';
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        if ($this->content) {
            $html .= '<p>' . nl2br(htmlspecialchars((string) $this->content)) . '</p>';
        }
        if (!empty($items)) {
            $html .= '<div class="homebuilder-testimonials-grid">';
            foreach ($items as $it) {
                $quote = htmlspecialchars((string) ($it['quote'] ?? ''));
                $author = htmlspecialchars((string) ($it['author'] ?? ''));
                $role = htmlspecialchars((string) ($it['role'] ?? ''));
                $html .= '<blockquote class="homebuilder-testimonial-card card">';
                $html .= '<p class="homebuilder-testimonial-quote">« ' . $quote . ' »</p>';
                $html .= '<footer class="homebuilder-testimonial-author"><strong>' . $author . '</strong>' . ($role !== '' ? ' · ' . $role : '') . '</footer>';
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

        $classes = 'homebuilder-cta-banner card' . ($image ? ' with-bg' : '') . ($isParallax ? ' is-parallax' : '');
        $dataAttrs = $isParallax ? ' data-hb-parallax="' . htmlspecialchars((string)$parallaxSpeed) . '"' : '';
        $styleAttr = ($image && !$isParallax) ? ' style="background-image:url(\'' . htmlspecialchars($image) . '\');"' : '';

        $html = '<div class="' . $classes . '"' . $dataAttrs . $styleAttr . '>';
        if ($isParallax) {
            $html .= '<div class="hb-parallax-bg" style="background-image:url(\'' . htmlspecialchars($image) . '\');"></div>';
        }
        $html .= '<div class="cta-inner">';
        $html .= $this->renderButtonZone('top', 'cta-btn');
        if ($this->title) {
            $html .= '<h2>' . htmlspecialchars((string) $this->title) . '</h2>';
        }
        $html .= $this->renderButtonZone('middle', 'cta-btn');
        if ($this->content) {
            $html .= '<p>' . nl2br(htmlspecialchars((string) $this->content)) . '</p>';
        }
        $html .= $this->renderButtonZone('bottom', 'cta-btn');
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
        $html = '<div class="homebuilder-stats' . ($hasSplit ? ' homebuilder-stats-split' : '') . '">';
        if ($hasSplit) {
            $html .= '<div class="homebuilder-stats-intro">';
            if (!empty($this->title)) {
                $html .= '<h2 class="evo-section-title">' . htmlspecialchars((string) $this->title) . '</h2>';
            }
            if (!empty($this->content)) {
                $html .= '<div class="content evo-intro-text">' . self::formatContent((string) $this->content) . '</div>';
            }
            $html .= '</div>';
        }
        $html .= '<div class="homebuilder-stats-grid">';
        foreach ($items as $it) {
            $val = $it['value'] ?? ($it['title'] ?? '');
            $lbl = $it['label'] ?? ($it['text'] ?? '');
            $src = $it['source'] ?? '';
            $html .= '<div class="homebuilder-stat card">';
            if (!empty($val)) {
                $html .= '<div class="homebuilder-stat-value">' . htmlspecialchars((string) $val) . '</div>';
            }
            if (!empty($lbl)) {
                $html .= '<div class="homebuilder-stat-label">' . htmlspecialchars((string) $lbl) . '</div>';
            }
            if (!empty($src)) {
                $html .= '<div class="homebuilder-stat-source">' . htmlspecialchars((string) $src) . '</div>';
            }
            $html .= '</div>';
        }
        $html .= '</div></div>';
        return $html;
    }

    private function renderSteps(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="homebuilder-steps">' . $this->renderTitleIntro() . '<ol class="homebuilder-steps-list">';
        foreach ($items as $it) {
            $html .= '<li class="homebuilder-step card"><h3>' . htmlspecialchars((string) ($it['title'] ?? '')) . '</h3>'
                . '<p>' . nl2br(htmlspecialchars((string) ($it['text'] ?? ''))) . '</p></li>';
        }
        return $html . '</ol></div>';
    }

    private function renderPricing(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="homebuilder-pricing">' . $this->renderTitleIntro() . '<div class="homebuilder-pricing-grid">';
        foreach ($items as $it) {
            $html .= '<div class="homebuilder-plan card"><h3 class="homebuilder-plan-name">' . htmlspecialchars((string) ($it['name'] ?? '')) . '</h3>'
                . '<div class="homebuilder-plan-price">' . htmlspecialchars((string) ($it['price'] ?? '')) . '</div><ul class="homebuilder-plan-features">';
            foreach ((array) ($it['features'] ?? []) as $f) {
                if (trim((string) $f) !== '') {
                    $html .= '<li>' . htmlspecialchars((string) $f) . '</li>';
                }
            }
            $html .= '</ul>';
            if (!empty($it['btn_text'])) {
                $html .= '<a class="button primary" href="' . htmlspecialchars((string) ($it['btn_url'] ?? '#')) . '">' . htmlspecialchars((string) $it['btn_text']) . '</a>';
            }
            $html .= '</div>';
        }
        return $html . '</div></div>';
    }

    private function renderFaq(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="homebuilder-faq">' . $this->renderTitleIntro();
        foreach ($items as $it) {
            $html .= '<details class="homebuilder-faq-item card"><summary>' . htmlspecialchars((string) ($it['question'] ?? '')) . '</summary>'
                . '<p>' . nl2br(htmlspecialchars((string) ($it['answer'] ?? ''))) . '</p></details>';
        }
        return $html . '</div>';
    }

    private function renderContactInfo(): string
    {
        $items = is_array($this->options['items'] ?? null) ? $this->options['items'] : [];
        $html = '<div class="homebuilder-contact">' . $this->renderTitleIntro() . '<ul class="homebuilder-contact-list">';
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
