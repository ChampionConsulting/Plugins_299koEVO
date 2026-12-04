<?php

namespace HomeBuilder\Controllers;

use Core\Controllers\AdminController;
use Core\Responses\AdminResponse;
use HomeBuilder\Entities\Block;
use HomeBuilder\Entities\BlockManager;
use HomeBuilder\Entities\SectionLibrary;
use Utils\Show;
use Utils\Util;

defined('ROOT') or exit('Access denied!');

class HomeBuilderAdminController extends AdminController
{
    public function __construct()
    {
        parent::__construct();
    }

    private function resolveCurrentTarget(): string
    {
        $raw = $_GET['target'] ?? ($_POST['target'] ?? 'home');
        return BlockManager::sanitizeTarget(is_string($raw) ? $raw : 'home');
    }

    private function buildAvailableTargets(): array
    {
        $siteBase = rtrim($this->core->getConfigVal('siteUrl') ?: '', '/');
        $targets = [
            ['key' => 'home', 'label' => 'Accueil principal (/home)', 'url' => ($siteBase ?: '/')],
        ];

        // Plugins enrichissables par HomeBuilder
        $pluginsManager = \Core\Plugin\PluginsManager::getInstance();
        if ($pluginsManager->isActivePlugin('blog')) {
            $targets[] = [
                'key' => 'blog',
                'label' => 'Plugin : Blog (/blog)',
                'url' => ($siteBase ? $siteBase . '/blog' : '/blog'),
            ];
        }
        if ($pluginsManager->isActivePlugin('contact')) {
            $targets[] = [
                'key' => 'contact',
                'label' => 'Plugin : Contact (/contact)',
                'url' => ($siteBase ? $siteBase . '/contact' : '/contact'),
            ];
        }

        if (class_exists('\Core\Page\Page')) {
            $pageSvc = new \Core\Page\Page();
            foreach ($pageSvc->getItems() as $item) {
                if (method_exists($item, 'targetIs') && $item->targetIs() === 'page') {
                    $rawUrl = (string) $pageSvc->makeUrl($item);
                    if (!str_starts_with($rawUrl, 'http://') && !str_starts_with($rawUrl, 'https://')) {
                        $fullUrl = $siteBase . '/' . ltrim($rawUrl, '/');
                    } else {
                        $fullUrl = $rawUrl;
                    }
                    $targets[] = [
                        'key' => 'page_' . $item->getId(),
                        'label' => 'Page : ' . $item->getName(),
                        'url' => $fullUrl,
                    ];
                }
            }
        }
        return $targets;
    }

    /**
     * Crée une nouvelle page du site directement depuis le constructeur visuel
     * (page native du CMS, vide, prête à recevoir des sections).
     */
    public function createPage()
    {
        if (!$this->validateCsrfToken()) {
            Show::msg('Jeton de sécurité CSRF invalide.', 'error');
            $this->core->redirect($this->router->generate('admin-homebuilder'));
            return;
        }

        $name = trim(strip_tags((string) ($_POST['page_name'] ?? '')));
        if ($name === '' || mb_strlen($name) > 120) {
            Show::msg('Indiquez un nom de page valide (120 caractères maximum).', 'error');
            $this->core->redirect($this->router->generate('admin-homebuilder'));
            return;
        }

        $pageSvc = new \Core\Page\Page();
        $item = new \Core\Page\PageItem();
        $item->setName($name);
        $item->setMainTitle($name);
        $item->setPosition($pageSvc->makePosition());
        $item->setIsHomepage(0);
        $item->setContent('');
        $item->setIsHidden(0);
        $item->setStatus('published');

        if (!$pageSvc->save($item) || !$item->getId()) {
            Show::msg('Impossible de créer la page.', 'error');
            $this->core->redirect($this->router->generate('admin-homebuilder'));
            return;
        }

        // Pré-initialise le fichier de sections de la page
        new BlockManager('page_' . $item->getId());
        Show::msg('Page « ' . $name . ' » créée. Ajoutez maintenant vos sections.', 'success');
        $this->core->redirect($this->router->generate('admin-homebuilder') . '?target=page_' . urlencode((string) $item->getId()));
    }

    public function insertPreset()
    {
        if (!$this->validateCsrfToken()) {
            Show::msg('Jeton de sécurité CSRF invalide.', 'error');
            $this->core->redirect($this->router->generate('admin-homebuilder'));
            return;
        }

        $target = $this->resolveCurrentTarget();
        $presetId = (string) ($_POST['preset_id'] ?? '');
        $preset = SectionLibrary::getPreset($presetId);
        if (!$preset) {
            Show::msg('Modèle de section introuvable.', 'error');
            $this->core->redirect($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
            return;
        }

        $manager = new BlockManager($target);
        $blockData = $preset['block'];
        $blockData['id'] = $manager->generateBlockId();
        $blockData['order'] = count($manager->getAllBlocks()) + 1;
        $blockData['children'] = [];

        if ($manager->addBlock($blockData)) {
            Show::msg('Section « ' . $preset['label'] . ' » ajoutée avec succès. Remplacez simplement les textes selon vos besoins.', 'success');
        } else {
            Show::msg('Impossible d\'insérer la section.', 'error');
        }

        $this->core->redirect($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
    }

    public function index()
    {
        $target = $this->resolveCurrentTarget();
        $availableTargets = $this->buildAvailableTargets();
        $BlockManager = new BlockManager($target);
        $blocks = $BlockManager->getAllBlocks();
        $blockMeta = $BlockManager->getBlockTypeMeta();
        $blockTypes = $BlockManager->getAvailableBlockTypes();
        $blocksData = [];
        
        $activeCount = 0;
        foreach ($blocks as $block) {
            $type = $block->getType();
            $meta = $blockMeta[$type] ?? [
                'label' => $blockTypes[$type] ?? $type,
                'icon' => 'fa-solid fa-cube',
                'color' => '#64748b',
                'category' => 'Autre',
                'desc' => ''
            ];
            $isActive = $block->isActive();
            if ($isActive) {
                $activeCount++;
            }

            // Aperçu visuel intelligent selon le type
            $preview = '';
            $options = $block->getOptions();
            if ($type === 'hero') {
                $sub = !empty($options['subtitle']) ? $options['subtitle'] : $block->getContent();
                $preview = $sub ? mb_substr(strip_tags((string)$sub), 0, 110) . '…' : 'Bannière d\'accroche principale';
            } elseif ($type === 'latest_articles') {
                $count = $options['count'] ?? 3;
                $preview = "Flux dynamique des {$count} derniers articles publiés";
            } elseif ($type === 'searchmaps_map') {
                $preview = 'Carte interactive et mise en valeur des commerces locaux';
            } elseif ($type === 'prordv_cta') {
                $preview = 'Module de réservation en direct connecté à ProRdv';
            } elseif ($type === 'button') {
                $btnText = $options['button_text'] ?? 'Bouton d\'action';
                $preview = "Bouton CTA : \"{$btnText}\"";
            } elseif ($type === 'guestbook_cta') {
                $btnText = $options['button_text'] ?? 'Signer le livre d\'or';
                $preview = "Appel à signature : \"{$btnText}\"";
            } elseif ($type === 'latest_sondages') {
                $count = $options['count'] ?? 2;
                $preview = "Affiche les {$count} sondages actifs";
            } elseif ($type === 'columns') {
                $colsCount = is_array($options['columns'] ?? null) ? count($options['columns']) : 0;
                $preview = "Grille de {$colsCount} colonnes d'avantages";
            } else {
                $clean = trim(strip_tags((string)$block->getContent()));
                $preview = $clean ? mb_substr($clean, 0, 110) . (mb_strlen($clean) > 110 ? '…' : '') : 'Section sans description textuelle';
            }

            $blocksData[] = [
                'id' => $block->getId(),
                'title' => $block->getTitle() ?: $meta['label'],
                'type' => $type,
                'typeLabel' => $meta['label'],
                'typeIcon' => $meta['icon'],
                'typeColor' => $meta['color'],
                'typeCategory' => $meta['category'],
                'content' => $block->getContent(),
                'order' => $block->getOrder(),
                'active' => $isActive,
                'isActive' => $isActive,
                'contentPreview' => $preview,
                'editUrl' => $this->router->generate('admin-homebuilder-edit', ['id' => $block->getId()]) . '?target=' . urlencode($target),
                'stylesUrl' => $this->router->generate('admin-homebuilder-styles', ['id' => $block->getId()]) . '?target=' . urlencode($target),
                'duplicateUrl' => $this->router->generate('admin-homebuilder-duplicate', ['id' => $block->getId()]) . '?target=' . urlencode($target),
                'deleteUrl' => $this->router->generate('admin-homebuilder-delete', ['id' => $block->getId()]) . '?target=' . urlencode($target),
                'toggleUrl' => $this->router->generate('admin-homebuilder-toggle', ['id' => $block->getId()]) . '?target=' . urlencode($target)
            ];
        }
        
        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('homebuilder', 'admin/index');
        
        $currentTargetUrl = $this->core->getConfigVal('siteUrl') ?: '/';
        foreach ($availableTargets as $tInfo) {
            if ($tInfo['key'] === $target) {
                $currentTargetUrl = $tInfo['url'];
                break;
            }
        }

        $tpl->set('blocks', $blocksData);
        $tpl->set('blockTypes', $blockTypes);
        $tpl->set('blockMeta', $blockMeta);
        $tpl->set('sectionPresets', array_values(SectionLibrary::getPresets()));
        $tpl->set('insertPresetUrl', $this->router->generate('admin-homebuilder-insert-preset'));
        $tpl->set('createPageUrl', $this->router->generate('admin-homebuilder-create-page'));
        $tpl->set('reorderUrl', $this->router->generate('admin-homebuilder-reorder'));
        $tpl->set('currentTarget', $target);
        $tpl->set('availableTargets', $availableTargets);
        $tpl->set('hasBlocks', count($blocksData) > 0);
        $tpl->set('totalBlocks', count($blocksData));
        $tpl->set('activeCount', $activeCount);
        $tpl->set('siteHomeUrl', $currentTargetUrl);
        $tpl->set('_csrfToken', \Core\Security\Csrf::token());
        $previewBase = (string) $currentTargetUrl;
        if (parse_url($previewBase, PHP_URL_PATH) === null || parse_url($previewBase, PHP_URL_PATH) === '') {
            $previewBase = rtrim($previewBase, '/') . '/';
        }
        $tpl->set('previewUrl', $previewBase . (str_contains($previewBase, '?') ? '&' : '?') . 'hb_preview=1');
        
        $response->addTemplate($tpl);
        $response->setTitle('Constructeur Visuel de Pages & Sections');
        
        return $response;
    }

    private function sanitizeButtonsJson(?string $raw): ?array
    {
        if ($raw === null || trim($raw) === '') {
            return null;
        }
        $decoded = json_decode($raw, true);
        if (!is_array($decoded)) {
            return null;
        }
        $allowedStyles = ['primary', 'secondary', 'outline'];
        $allowedZones = ['top', 'middle', 'bottom'];
        $allowedCols = ['left', 'center', 'right'];
        $clean = [];
        foreach (array_values($decoded) as $i => $b) {
            if (!is_array($b)) {
                continue;
            }
            $text = trim(strip_tags((string) ($b['text'] ?? '')));
            if ($text === '') {
                continue;
            }
            $url = trim((string) ($b['url'] ?? '#'));
            if ($url === '' || preg_match('/^\s*javascript:/i', $url)) {
                $url = '#';
            }
            $clean[] = [
                'id' => preg_replace('/[^a-zA-Z0-9_-]/', '', (string) ($b['id'] ?? ('btn_' . ($i + 1)))) ?: ('btn_' . ($i + 1)),
                'text' => mb_substr($text, 0, 120),
                'url' => mb_substr($url, 0, 300),
                'style' => in_array($b['style'] ?? '', $allowedStyles, true) ? (string) $b['style'] : 'primary',
                'target' => (($b['target'] ?? '') === '_blank') ? '_blank' : '_self',
                'icon' => preg_replace('/[^a-zA-Z0-9\s_-]/', '', trim((string) ($b['icon'] ?? ''))),
                'zone' => in_array($b['zone'] ?? '', $allowedZones, true) ? (string) $b['zone'] : 'bottom',
                'col' => in_array($b['col'] ?? '', $allowedCols, true) ? (string) $b['col'] : 'center',
            ];
        }
        return $clean;
    }

    public function duplicate($id)
    {
        $csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        $target = $this->resolveCurrentTarget();
        if (!\Core\Security\Csrf::validate($csrf, false)) {
            Show::msg('Jeton de sécurité CSRF invalide.', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        }

        $manager = new BlockManager($target);
        $orig = $manager->getBlock($id);
        if (!$orig) {
            Show::msg('Section introuvable.', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        }

        $copy = $orig->toArray();
        $copy['id'] = $manager->generateBlockId();
        $copy['title'] = trim((string) ($copy['title'] ?? 'Section')) . ' (copie)';
        $copy['order'] = count($manager->getAllBlocks()) + 1;
        if ($manager->addBlock($copy)) {
            Show::msg('Section dupliquée avec succès.', 'success');
        } else {
            Show::msg('Erreur lors de la duplication.', 'error');
        }
        return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
    }

    private function resolvePreviewUrls(string $target, ?array $availableTargets = null): array
    {
        $targets = $availableTargets ?? $this->buildAvailableTargets();
        $currentTargetUrl = $this->core->getConfigVal('siteUrl') ?: '/';
        foreach ($targets as $tInfo) {
            if ($tInfo['key'] === $target) {
                $currentTargetUrl = $tInfo['url'];
                break;
            }
        }
        $previewBase = (string) $currentTargetUrl;
        if (parse_url($previewBase, PHP_URL_PATH) === null || parse_url($previewBase, PHP_URL_PATH) === '') {
            $previewBase = rtrim($previewBase, '/') . '/';
        }
        $previewUrl = $previewBase . (str_contains($previewBase, '?') ? '&' : '?') . 'hb_preview=1';
        return [
            'siteHomeUrl' => (string) $currentTargetUrl,
            'previewUrl' => $previewUrl,
        ];
    }

    public function previewBlock(): \Core\Responses\ApiResponse
    {
        $response = new \Core\Responses\ApiResponse();
        $csrf = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? ($_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null)));
        if (!\Core\Security\Csrf::validate($csrf, false)) {
            $response->status = \Core\Responses\ApiResponse::STATUS_BAD_REQUEST;
            $response->body = ['success' => false, 'error' => 'Jeton CSRF invalide.'];
            return $response;
        }

        $target = $this->resolveCurrentTarget();
        $manager = new BlockManager($target);
        $rawId = trim((string) ($_POST['block_id'] ?? ''));
        $existingBlock = $rawId !== '' ? $manager->getBlock($rawId) : null;
        $blockId = $existingBlock ? $existingBlock->getId() : ($rawId !== '' ? preg_replace('/[^a-zA-Z0-9_-]/', '', $rawId) : 'preview_new');

        $existingOpts = $existingBlock ? ($existingBlock->getOptions() ?? []) : [];
        if (!isset($_POST['type']) && $existingBlock) {
            $_POST['type'] = $existingBlock->getType();
        }
        $processedOpts = isset($_POST['from_styles']) ? [] : $this->processOptions($_POST);
        if (isset($_POST['options']) && is_array($_POST['options'])) {
            $processedOpts = array_merge($processedOpts, $_POST['options']);
        }
        $mergedOpts = array_merge($existingOpts, $processedOpts);

        if (isset($_POST['from_styles']) && $_POST['from_styles'] === '1') {
            $styles = $this->processStyles($_POST);
            $mergedOpts['use_theme_tokens'] = false;
            $parsedButtons = $this->sanitizeButtonsJson($_POST['buttons_json'] ?? null);
            if ($parsedButtons !== null) {
                $mergedOpts['buttons'] = $parsedButtons;
            }
            $newType = $existingBlock ? $existingBlock->getType() : 'text';
            $tempBlock = new Block([
                'id' => $blockId,
                'type' => $newType,
                'title' => $existingBlock ? $existingBlock->getTitle() : '',
                'content' => $existingBlock ? $existingBlock->getContent() : '',
                'order' => $existingBlock ? $existingBlock->getOrder() : 999,
                'active' => $existingBlock ? $existingBlock->isActive() : true,
                'options' => $mergedOpts,
                'parentId' => $existingBlock ? $existingBlock->getParentId() : null,
                'children' => $existingBlock ? $existingBlock->getChildren() : [],
                'styles' => $styles,
            ]);
            $response->status = \Core\Responses\ApiResponse::STATUS_SUCCESS;
            $response->body = [
                'success' => true,
                'blockId' => $blockId,
                'html' => $tempBlock->render(),
            ];
            return $response;
        }

        $styles = $existingBlock ? ($existingBlock->getStyles() ?? []) : (new Block(['id' => $blockId]))->getStyles();
        if (isset($_POST['block_variant'])) {
            $styles['variant'] = preg_replace('/[^a-z0-9_-]/i', '', (string) $_POST['block_variant']) ?: 'default';
        }
        $styles['full_width'] = !empty($_POST['block_full_width']);
        if (!empty($_POST['block_seamless'])) {
            $styles['surface'] = 'seamless';
        } elseif (isset($_POST['block_seamless_present'])) {
            unset($styles['surface']);
        }
        if (isset($_POST['block_animation'])) {
            if (!isset($styles['animation']) || !is_array($styles['animation'])) {
                $styles['animation'] = ['delay' => '0s', 'duration' => '0.7s'];
            }
            $styles['animation']['type'] = preg_replace('/[^a-z0-9_-]/i', '', (string) $_POST['block_animation']) ?: 'none';
        }

        $children = $existingBlock ? $existingBlock->getChildren() : [];
        $newType = (string) ($_POST['type'] ?? ($existingBlock ? $existingBlock->getType() : 'text'));
        if ($newType === 'container' && isset($_POST['children_json'])) {
            $decodedChildren = json_decode((string) $_POST['children_json'], true);
            if (is_array($decodedChildren)) {
                $cleanChildren = [];
                foreach (array_values($decodedChildren) as $idx => $ch) {
                    if (!is_array($ch) || empty($ch['type'])) {
                        continue;
                    }
                    $cid = !empty($ch['id']) ? preg_replace('/[^a-zA-Z0-9_-]/', '', (string) $ch['id']) : ('child_' . $idx);
                    $cleanChildren[] = [
                        'id' => $cid,
                        'type' => preg_replace('/[^a-zA-Z0-9_-]/', '', (string) $ch['type']),
                        'title' => (string) ($ch['title'] ?? ''),
                        'content' => (string) ($ch['content'] ?? ''),
                        'order' => $idx + 1,
                        'active' => !isset($ch['active']) || !empty($ch['active']),
                        'styles' => is_array($ch['styles'] ?? null) ? $ch['styles'] : ['surface' => 'seamless'],
                        'options' => is_array($ch['options'] ?? null) ? $ch['options'] : [],
                    ];
                }
                $children = $cleanChildren;
            }
        }

        $tempBlock = new Block([
            'id' => $blockId,
            'type' => $newType,
            'title' => (string) ($_POST['title'] ?? ''),
            'content' => (string) ($_POST['content'] ?? ''),
            'order' => $existingBlock ? $existingBlock->getOrder() : 999,
            'active' => isset($_POST['active']),
            'options' => $mergedOpts,
            'parentId' => $_POST['parentId'] ?? ($existingBlock ? $existingBlock->getParentId() : null),
            'children' => $children,
            'styles' => $styles,
        ]);

        $response->status = \Core\Responses\ApiResponse::STATUS_SUCCESS;
        $response->body = [
            'success' => true,
            'blockId' => $blockId,
            'html' => $tempBlock->render(),
        ];
        return $response;
    }

    public function add()
    {
        $target = $this->resolveCurrentTarget();
        $manager = new BlockManager($target);
        $previewInfo = $this->resolvePreviewUrls($target);
        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('homebuilder', 'admin/edit');

        $tpl->set('edit_send_link', $this->router->generate('admin-homebuilder-add-send') . '?target=' . urlencode($target));
        $tpl->set('back_link', $this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        $tpl->set('styles_link', '');
        $tpl->set('previewUrl', $previewInfo['previewUrl']);
        $tpl->set('siteHomeUrl', $previewInfo['siteHomeUrl']);
        $tpl->set('previewBlockUrl', $this->router->generate('admin-homebuilder-preview-block'));
        $tpl->set('currentTarget', $target);
        $tpl->set('block_id', '');
        $tpl->set('is_new_block', true);
        $tpl->set('btn_align', '');
        $tpl->set('btn_order', '1,2');
        $tpl->set('btn_offset_x', 0);
        $tpl->set('btn_offset_y', 0);
        $tpl->set('elements_order', '');
        $tpl->set('buttons_json', '[]');
        $tpl->set('blockTypes', $manager->getAvailableBlockTypes());
        $tpl->set('colors', $manager->getAvailableColors());
        $tpl->set('sizes', $manager->getAvailableSizes());
        $tpl->set('title', 'Nouveau bloc');
        $allowedTypes = array_keys($manager->getAvailableBlockTypes());
        $requestedType = preg_replace('/[^a-zA-Z0-9_-]/', '', (string) ($_GET['type'] ?? ''));
        $tpl->set('type', in_array($requestedType, $allowedTypes, true) ? $requestedType : 'text');
        $tpl->set('content', '');
        $tpl->set('active', true);
        $tpl->set('button_url', '');
        $tpl->set('button_text', '');
        $tpl->set('button_color', 'primary');
        $tpl->set('button_size', 'medium');
        $tpl->set('table_headers', '');
        $tpl->set('table_rows', '');
        $tpl->set('form_action', '');
        $tpl->set('form_method', 'POST');
        $tpl->set('is_post', true);
        $tpl->set('is_get', false);
        $tpl->set('form_fields', '');
        $tpl->set('image_src', '');
        $tpl->set('image_alt', '');
        $tpl->set('image_width', '');
        $tpl->set('image_height', '');
        $tpl->set('latest_articles_count', 3);
        $tpl->set('latest_sondages_count', 2);
        $tpl->set('guestbook_button_text', "Signer le livre d'or");
        $tpl->set('hero_subtitle', '');
        $tpl->set('hero_btn1_text', '');
        $tpl->set('hero_btn1_url', '');
        $tpl->set('hero_btn2_text', '');
        $tpl->set('hero_btn2_url', '');
        $tpl->set('hero_image', '');
        for ($i = 1; $i <= 3; $i++) {
            $tpl->set("col_{$i}_icon", 'fa-solid fa-star');
            $tpl->set("col_{$i}_title", '');
            $tpl->set("col_{$i}_text", '');
        }
        $tpl->set('searchmaps_height', '400px');
        $tpl->set('prordv_button_text', 'Prendre rendez-vous en ligne');
        $tpl->set('prordv_url', '/rendez-vous');

        $response->addTemplate($tpl);
        $response->setTitle('Ajouter un bloc');
        return $response;
    }

    public function addSend()
    {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            if (class_exists('\Utils\Show')) {
                \Utils\Show::msg("Session expirée ou jeton de sécurité invalide. Veuillez réessayer.", 'error');
            }
            return $this->index();
        }

        $target = $this->resolveCurrentTarget();
        $manager = new BlockManager($target);

        $blockData = [
            'id' => $manager->generateBlockId(),
            'type' => $_POST['type'] ?? 'text',
            'title' => trim($_POST['title'] ?? ''),
            'content' => $_POST['content'] ?? '',
            'order' => count($manager->getAllBlocks()) + 1,
            'active' => isset($_POST['active']),
            'options' => $this->processOptions($_POST),
            'parentId' => $_POST['parentId'] ?? null,
            'children' => [],
            'styles' => (new Block(['id' => 'default']))->getStyles()
        ];

        $errors = $manager->validateBlockData($blockData);

        if (!empty($errors)) {
            foreach ($errors as $error) {
                Show::msg($error, 'error');
            }
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder-add') . '?target=' . urlencode($target));
        }

        if ($manager->addBlock($blockData)) {
            Show::msg('Bloc créé avec succès', 'success');
        } else {
            Show::msg('Erreur lors de la création du bloc', 'error');
        }

        return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
    }

    public function edit($id)
    {
        $target = $this->resolveCurrentTarget();
        $manager = new BlockManager($target);
        $block = $manager->getBlock($id);

        if (!$block) {
            Show::msg('Bloc non trouvé', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        }

        $options = $block->getOptions() ?? [];
        $previewInfo = $this->resolvePreviewUrls($target);

        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('homebuilder', 'admin/edit');

        $tpl->set('edit_send_link', $this->router->generate('admin-homebuilder-edit-send', ['id' => $block->getId()]) . '?target=' . urlencode($target));
        $tpl->set('back_link', $this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        $tpl->set('styles_link', $this->router->generate('admin-homebuilder-styles', ['id' => $block->getId()]) . '?target=' . urlencode($target));
        $tpl->set('previewUrl', $previewInfo['previewUrl']);
        $tpl->set('siteHomeUrl', $previewInfo['siteHomeUrl']);
        $tpl->set('previewBlockUrl', $this->router->generate('admin-homebuilder-preview-block'));
        $tpl->set('currentTarget', $target);
        $tpl->set('block_id', $block->getId());
        $tpl->set('is_new_block', false);
        $tpl->set('btn_align', (string) ($options['btn_align'] ?? ''));
        $tpl->set('btn_order', (string) ($options['btn_order'] ?? '1,2'));
        $tpl->set('btn_offset_x', (int) ($options['btn_offset_x'] ?? 0));
        $tpl->set('btn_offset_y', (int) ($options['btn_offset_y'] ?? 0));
        $elOrder = $options['elements_order'] ?? [];
        $tpl->set('elements_order', is_array($elOrder) ? implode(',', $elOrder) : (string) $elOrder);
        $tpl->set('buttons_json', json_encode($block->getNormalizedButtons(), JSON_UNESCAPED_UNICODE));
        $tpl->set('blockTypes', $manager->getAvailableBlockTypes());
        $tpl->set('colors', $manager->getAvailableColors());
        $tpl->set('sizes', $manager->getAvailableSizes());
        $tpl->set('title', $block->getTitle());
        $tpl->set('type', $block->getType());
        $tpl->set('content', $block->getContent());
        $tpl->set('active', $block->isActive());
        $tpl->set('button_url', $options['url'] ?? '');
        $tpl->set('button_text', $options['button_text'] ?? '');
        $tpl->set('button_color', $options['color'] ?? 'primary');
        $tpl->set('button_size', $options['size'] ?? 'medium');
        $tpl->set('table_headers', isset($options['headers']) ? implode(',', $options['headers']) : '');
        $tpl->set('table_rows', isset($options['rows']) ? json_encode($options['rows']) : '');
        $tpl->set('form_action', $options['action'] ?? '');
        $tpl->set('form_method', strtoupper($options['method'] ?? 'POST'));
        $tpl->set('is_post', strtoupper($options['method'] ?? 'POST') === 'POST');
        $tpl->set('is_get', strtoupper($options['method'] ?? 'POST') === 'GET');
        $tpl->set('form_fields', isset($options['fields']) ? json_encode($options['fields']) : '');
        $tpl->set('image_src', $options['src'] ?? '');
        $tpl->set('image_alt', $options['alt'] ?? '');
        $tpl->set('image_width', $options['width'] ?? '');
        $tpl->set('image_height', $options['height'] ?? '');
        $tpl->set('latest_articles_count', $block->getType() === 'latest_articles' ? ($options['count'] ?? 3) : 3);
        $tpl->set('latest_sondages_count', $block->getType() === 'latest_sondages' ? ($options['count'] ?? 2) : 2);
        $tpl->set('guestbook_button_text', $block->getType() === 'guestbook_cta' ? ($options['button_text'] ?? "Signer le livre d'or") : "Signer le livre d'or");
        $tpl->set('hero_badge', $options['badge'] ?? '');
        $tpl->set('hero_subtitle', $options['subtitle'] ?? '');
        $tpl->set('hero_btn1_text', $options['btn1_text'] ?? '');
        $tpl->set('hero_btn1_url', $options['btn1_url'] ?? '');
        $tpl->set('hero_btn2_text', $options['btn2_text'] ?? '');
        $tpl->set('hero_btn2_url', $options['btn2_url'] ?? '');
        $tpl->set('hero_image', $options['image'] ?? '');
        $tpl->set('hero_parallax', !empty($options['parallax']));
        $tpl->set('hero_parallax_speed', $options['parallax_speed'] ?? '0.35');
        $cols = $options['columns'] ?? [];
        for ($i = 1; $i <= 6; $i++) {
            $idx = $i - 1;
            $tpl->set("col_{$i}_icon", $cols[$idx]['icon'] ?? 'fa-solid fa-star');
            $tpl->set("col_{$i}_image", $cols[$idx]['image'] ?? '');
            $tpl->set("col_{$i}_title", $cols[$idx]['title'] ?? '');
            $tpl->set("col_{$i}_text", $cols[$idx]['text'] ?? '');
            $tpl->set("col_{$i}_btn_text", $cols[$idx]['btn_text'] ?? '');
            $tpl->set("col_{$i}_btn_url", $cols[$idx]['btn_url'] ?? '');
        }
        $tpl->set('searchmaps_height', $options['height'] ?? '400px');
        $tpl->set('split_badge', $options['badge'] ?? 'À PROPOS');
        $tpl->set('split_image', $options['image'] ?? '');
        $tpl->set('split_btn_text', $options['btn_text'] ?? '');
        $tpl->set('split_btn_url', $options['btn_url'] ?? '');
        $tpl->set('split_reversed', !empty($options['reversed']));
        $tpl->set('cta_btn_text', $options['btn_text'] ?? 'Prendre contact');
        $tpl->set('cta_btn_url', $options['btn_url'] ?? '/contact');
        $tpl->set('cta_image', $options['image'] ?? '');
        $tpl->set('cta_parallax', !empty($options['parallax']));
        $tpl->set('cta_parallax_speed', $options['parallax_speed'] ?? '0.25');
        $tpl->set('items_json', isset($options['items']) ? json_encode($options['items'], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE) : '');
        $tpl->set('prordv_button_text', $options['button_text'] ?? 'Prendre rendez-vous en ligne');
        $tpl->set('prordv_url', $options['url'] ?? '/rendez-vous');

        // Gabarit / variante visuelle, pleine largeur & animation rapide
        $styles = $block->getStyles() ?? [];
        $tpl->set('block_variant', (string)($styles['variant'] ?? ($options['variant'] ?? 'default')));
        $tpl->set('block_full_width', !empty($styles['full_width']) || !empty($options['full_width']));
        $tpl->set('block_seamless', ($styles['surface'] ?? '') === 'seamless');
        $tpl->set('block_animation', (string)($styles['animation']['type'] ?? 'none'));

        // Options Conteneur / Grille libre & blocs enfants (Agenda, Météo, Carte, etc.)
        $tpl->set('container_columns', (string)($options['columns'] ?? '2'));
        $tpl->set('container_gap', (string)($options['gap'] ?? '24px'));
        $tpl->set('container_max_width', (string)($options['max_width'] ?? '1220px'));
        $tpl->set('container_show_title', !empty($options['show_title']));
        $tpl->set('children_json', json_encode(array_values($block->getChildren() ?: []), JSON_UNESCAPED_UNICODE));

        // Liste des types de blocs ajoutables dans une grille libre (natifs + plugins)
        $childTypes = $manager->getAvailableBlockTypes();
        unset($childTypes['container']);
        $tpl->set('childBlockTypesJson', json_encode($childTypes, JSON_UNESCAPED_UNICODE));

        // Formulaire natif d'un bloc plugin dynamique (ex: agenda_grid, weather_capsule, interactive_map...)
        $providerFormHtml = '';
        $provider = \HomeBuilder\Entities\BlockRegistry::getInstance()->get($block->getType());
        if ($provider !== null && method_exists($provider, 'renderForm')) {
            $providerFormHtml = (string) $provider->renderForm($block);
        }
        $tpl->set('provider_form_html', $providerFormHtml);

        $response->addTemplate($tpl);
        $response->setTitle('Modifier le bloc');
        return $response;
    }

    public function editSend($id)
    {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            if (class_exists('\Utils\Show')) {
                \Utils\Show::msg("Session expirée ou jeton de sécurité invalide. Veuillez réessayer.", 'error');
            }
            return $this->index();
        }

        $target = $this->resolveCurrentTarget();
        $BlockManager = new BlockManager($target);
        $block = $BlockManager->getBlock($id);
        
        if (!$block) {
            Show::msg('Bloc non trouvé', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
        }
        
        $existingOpts = $block->getOptions() ?? [];
        $processedOpts = $this->processOptions($_POST);
        // Fusion des options envoyées par les formulaires de blocs plugins dynamiques (name="options[...]")
        if (isset($_POST['options']) && is_array($_POST['options'])) {
            $processedOpts = array_merge($processedOpts, $_POST['options']);
        }
        $mergedOpts = array_merge($existingOpts, $processedOpts);

        // Mise à jour des styles rapides (gabarit/variante, pleine largeur, surface, animation)
        $styles = $block->getStyles() ?? [];
        if (isset($_POST['block_variant'])) {
            $styles['variant'] = preg_replace('/[^a-z0-9_-]/i', '', (string)$_POST['block_variant']) ?: 'default';
        }
        $styles['full_width'] = !empty($_POST['block_full_width']);
        if (!empty($_POST['block_seamless'])) {
            $styles['surface'] = 'seamless';
        } elseif (isset($_POST['block_seamless_present'])) {
            unset($styles['surface']);
        }
        if (isset($_POST['block_animation'])) {
            if (!isset($styles['animation']) || !is_array($styles['animation'])) {
                $styles['animation'] = ['delay' => '0s', 'duration' => '0.7s'];
            }
            $styles['animation']['type'] = preg_replace('/[^a-z0-9_-]/i', '', (string)$_POST['block_animation']) ?: 'none';
        }

        // Mise à jour des blocs enfants si conteneur grille libre
        $children = $block->getChildren();
        $newType = $_POST['type'] ?? $block->getType();
        if ($newType === 'container' && isset($_POST['children_json'])) {
            $decodedChildren = json_decode((string)$_POST['children_json'], true);
            if (is_array($decodedChildren)) {
                $cleanChildren = [];
                foreach (array_values($decodedChildren) as $idx => $ch) {
                    if (!is_array($ch) || empty($ch['type'])) {
                        continue;
                    }
                    $cid = !empty($ch['id']) ? preg_replace('/[^a-zA-Z0-9_-]/', '', (string)$ch['id']) : ('child_' . uniqid());
                    $cStyles = is_array($ch['styles'] ?? null) ? $ch['styles'] : ['surface' => 'seamless'];
                    $cleanChildren[] = [
                        'id'      => $cid,
                        'type'    => preg_replace('/[^a-zA-Z0-9_-]/', '', (string)$ch['type']),
                        'title'   => (string)($ch['title'] ?? ''),
                        'content' => (string)($ch['content'] ?? ''),
                        'order'   => $idx + 1,
                        'active'  => !isset($ch['active']) || !empty($ch['active']),
                        'styles'  => $cStyles,
                        'options' => is_array($ch['options'] ?? null) ? $ch['options'] : [],
                    ];
                }
                $children = $cleanChildren;
            }
        }

        $blockData = [
            'id' => $id,
            'type' => $newType,
            'title' => $_POST['title'] ?? '',
            'content' => $_POST['content'] ?? '',
            'order' => $block->getOrder(),
            'active' => isset($_POST['active']),
            'options' => $mergedOpts,
            'parentId' => $_POST['parentId'] ?? $block->getParentId(),
            'children' => $children,
            'styles' => $styles
        ];
        
        $errors = $BlockManager->validateBlockData($blockData);
        
        if (empty($errors)) {
            if ($BlockManager->updateBlock($id, $blockData)) {
                Show::msg('Bloc modifié avec succès', 'success');
                return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
            } else {
                Show::msg('Erreur lors de la modification du bloc', 'error');
            }
        } else {
            foreach ($errors as $error) {
                Show::msg($error, 'error');
            }
        }
        
        // En cas d'erreur, retour au formulaire d'édition
        return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder-edit', ['id' => $id]) . '?target=' . urlencode($target));
    }

    public function delete($id)
    {
        $target = $this->resolveCurrentTarget();
        $BlockManager = new BlockManager($target);
        
        if ($BlockManager->deleteBlock($id)) {
            Show::msg('Bloc supprimé avec succès', 'success');
        } else {
            Show::msg('Erreur lors de la suppression du bloc', 'error');
        }
        
        return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($target));
    }

    public function reorder()
    {
        $data = !empty($this->jsonData) ? $this->jsonData : json_decode((string)file_get_contents('php://input'), true);
        if (!is_array($data)) {
            $data = [];
        }

        $csrfToken = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? ($data['_csrf'] ?? ($_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null))));
        if ($csrfToken !== null && !\Core\Security\Csrf::validate($csrfToken, false)) {
            header('Content-Type: application/json');
            http_response_code(403);
            echo json_encode(['success' => false, 'error' => 'Jeton de sécurité CSRF invalide ou session expirée.']);
            exit;
        }

        if (isset($_POST['blocks'])) {
            $data['blocks'] = is_string($_POST['blocks']) ? json_decode($_POST['blocks'], true) : $_POST['blocks'];
        }

        if (!isset($data['blocks']) || !is_array($data['blocks'])) {
            header('Content-Type: application/json');
            echo json_encode(['success' => false, 'error' => 'Données manquantes']);
            exit;
        }

        $target = BlockManager::sanitizeTarget($data['target'] ?? $this->resolveCurrentTarget());
        $blockManager = new BlockManager($target);
        $orderedIds = [];
        foreach ($data['blocks'] as $item) {
            if (is_array($item) && isset($item['id'])) {
                $orderedIds[] = $item['id'];
            } elseif (is_string($item)) {
                $orderedIds[] = $item;
            }
        }

        if (empty($orderedIds)) {
            header('Content-Type: application/json');
            echo json_encode(['success' => false, 'error' => 'Aucun bloc fourni']);
            exit;
        }

        $saved = $blockManager->reorderBlocks($orderedIds);
        header('Content-Type: application/json');
        echo json_encode(['success' => (bool)$saved]);
        exit;
    }

    public function toggle($id)
    {
        $target = $this->resolveCurrentTarget();
        $manager = new BlockManager($target);
        $block = $manager->getBlock($id);
        if (!$block) {
            header('Content-Type: application/json');
            echo json_encode(['success' => false, 'error' => 'Bloc introuvable']);
            exit;
        }

        $newActive = !$block->isActive();
        $blockData = [
            'id' => $block->getId(),
            'type' => $block->getType(),
            'title' => $block->getTitle(),
            'content' => $block->getContent(),
            'order' => $block->getOrder(),
            'active' => $newActive,
            'options' => $block->getOptions(),
            'parentId' => $block->getParentId(),
            'children' => $block->getChildren(),
            'styles' => $block->getStyles()
        ];

        $success = $manager->updateBlock($id, $blockData);
        header('Content-Type: application/json');
        echo json_encode([
            'success' => $success,
            'active' => $newActive,
            'id' => $id
        ]);
        exit;
    }

    public function styles($id)
    {
        $BlockManager = new BlockManager($this->resolveCurrentTarget());
        $block = $BlockManager->getBlock($id);
        
        if (!$block) {
            Show::msg('Bloc non trouvé', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($this->resolveCurrentTarget()));
        }
        
        // Récupérer les styles existants
        $styles = $block->getStyles();
        
        // Debug: Afficher les styles récupérés
        
        $defaultStyles = [
            'container' => [
                'backgroundColor' => '#ffffff',
                'backgroundType' => 'solid',
                'gradientStart' => '#ffffff',
                'gradientEnd' => '#f0f0f0',
                'gradientDirection' => 'to bottom',
                'padding' => '20px',
                'margin' => '10px 0',
                'borderRadius' => '8px',
                'border' => '1px solid #e0e0e0',
                'boxShadow' => '0 2px 4px rgba(0,0,0,0.1)',
                'width' => '100%',
                'maxWidth' => 'none'
            ],
            'title' => [
                'color' => '#333333',
                'fontSize' => '24px',
                'fontWeight' => 'bold',
                'marginBottom' => '15px',
                'textAlign' => 'left'
            ],
            'content' => [
                'color' => '#666666',
                'fontSize' => '16px',
                'lineHeight' => '1.6',
                'marginBottom' => '15px'
            ],
            'links' => [
                'color' => '#007bff',
                'textDecoration' => 'underline'
            ],
            'button' => [
                'backgroundColor' => '#007bff',
                'color' => '#ffffff',
                'padding' => '10px 20px',
                'borderRadius' => '5px',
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
        
        // Fusionner les styles existants avec les valeurs par défaut
        foreach ($defaultStyles as $section => $defaults) {
            if (!isset($styles[$section])) {
                $styles[$section] = [];
            }
            foreach ($defaults as $property => $defaultValue) {
                // Ne pas écraser les valeurs existantes, même si elles sont vides
                if (!isset($styles[$section][$property])) {
                    $styles[$section][$property] = $defaultValue;
                }
            }
        }

        // Assainir les couleurs pour les champs HTML5 <input type="color"> (doit être un #hex à 7 caractères valide)
        if (empty($styles['container']['backgroundColor']) || str_starts_with((string)$styles['container']['backgroundColor'], 'var(')) {
            $styles['container']['backgroundColor'] = '#ffffff';
        }
        if (empty($styles['container']['gradientStart']) || str_starts_with((string)$styles['container']['gradientStart'], 'var(')) {
            $styles['container']['gradientStart'] = '#ffffff';
        }
        if (empty($styles['container']['gradientEnd']) || str_starts_with((string)$styles['container']['gradientEnd'], 'var(')) {
            $styles['container']['gradientEnd'] = '#f0f0f0';
        }
        if (empty($styles['title']['color']) || str_starts_with((string)$styles['title']['color'], 'var(')) {
            $styles['title']['color'] = '#0f172a';
        }
        if (empty($styles['content']['color']) || str_starts_with((string)$styles['content']['color'], 'var(')) {
            $styles['content']['color'] = '#475569';
        }
        if (empty($styles['links']['color']) || str_starts_with((string)$styles['links']['color'], 'var(')) {
            $styles['links']['color'] = '#2563eb';
        }
        if (empty($styles['button']['backgroundColor']) || str_starts_with((string)$styles['button']['backgroundColor'], 'var(')) {
            $styles['button']['backgroundColor'] = '#2563eb';
        }
        if (empty($styles['button']['color']) || str_starts_with((string)$styles['button']['color'], 'var(')) {
            $styles['button']['color'] = '#ffffff';
        }
        
        // Préparer les variables booléennes pour les sélections
        $currentTarget = $this->resolveCurrentTarget();
        $previewInfo = $this->resolvePreviewUrls($currentTarget);
        $templateData = [
            'block' => $block,
            'block_id' => $block->getId(),
            'block_title' => $block->getTitle(),
            'block_type' => $block->getType(),
            'block_html' => $block->render(),
            'styles' => $styles,
            'currentTarget' => $currentTarget,
            'previewUrl' => $previewInfo['previewUrl'],
            'siteHomeUrl' => $previewInfo['siteHomeUrl'],
            'previewBlockUrl' => $this->router->generate('admin-homebuilder-preview-block'),
            'buttons_json' => json_encode($block->getNormalizedButtons(), JSON_UNESCAPED_UNICODE),
            'edit_block_link' => $this->router->generate('admin-homebuilder-edit', ['id' => $block->getId()]) . '?target=' . urlencode($currentTarget),
            'edit_link' => $this->router->generate('admin-homebuilder-styles-send', ['id' => $block->getId()]) . '?target=' . urlencode($currentTarget),
            'back_link' => $this->router->generate('admin-homebuilder') . '?target=' . urlencode($currentTarget)
        ];

        // Variables booléennes pour le type de fond
        $bgType = $styles['container']['backgroundType'] ?? 'solid';
        $templateData['isSolid'] = ($bgType === 'solid');
        $templateData['isGradient'] = ($bgType === 'gradient');
        $gradDir = $styles['container']['gradientDirection'] ?? 'to bottom';
        $templateData['gradToBottom'] = ($gradDir === 'to bottom');
        $templateData['gradToTop'] = ($gradDir === 'to top');
        $templateData['gradToRight'] = ($gradDir === 'to right');
        $templateData['gradToLeft'] = ($gradDir === 'to left');
        $templateData['grad45deg'] = ($gradDir === '45deg');
        $templateData['grad135deg'] = ($gradDir === '135deg');
        
        // Variables booléennes pour les sélections du titre
        $templateData['titleFontWeightNormal'] = ($styles['title']['fontWeight'] ?? 'bold') === 'normal';
        $templateData['titleFontWeightBold'] = ($styles['title']['fontWeight'] ?? 'bold') === 'bold';
        $templateData['titleFontWeightLighter'] = ($styles['title']['fontWeight'] ?? 'bold') === 'lighter';
        $templateData['titleTextAlignLeft'] = ($styles['title']['textAlign'] ?? 'left') === 'left';
        $templateData['titleTextAlignCenter'] = ($styles['title']['textAlign'] ?? 'left') === 'center';
        $templateData['titleTextAlignRight'] = ($styles['title']['textAlign'] ?? 'left') === 'right';
        
        // Variables booléennes pour les sélections des liens
        $templateData['linksTextDecorationNone'] = ($styles['links']['textDecoration'] ?? 'underline') === 'none';
        $templateData['linksTextDecorationUnderline'] = ($styles['links']['textDecoration'] ?? 'underline') === 'underline';
        $templateData['linksTextDecorationOverline'] = ($styles['links']['textDecoration'] ?? 'underline') === 'overline';
        $templateData['linksTextDecorationLineThrough'] = ($styles['links']['textDecoration'] ?? 'underline') === 'line-through';
        
        // Variables booléennes pour les sélections des boutons
        $templateData['buttonCursorPointer'] = ($styles['button']['cursor'] ?? 'pointer') === 'pointer';
        $templateData['buttonCursorDefault'] = ($styles['button']['cursor'] ?? 'pointer') === 'default';
        $templateData['buttonCursorNotAllowed'] = ($styles['button']['cursor'] ?? 'pointer') === 'not-allowed';

        // Variables booléennes pour les animations d'apparition
        $animType = $styles['animation']['type'] ?? 'none';
        $templateData['animNone'] = ($animType === 'none');
        $templateData['animFadeInUp'] = ($animType === 'fade-in-up');
        $templateData['animFadeInDown'] = ($animType === 'fade-in-down');
        $templateData['animFadeInLeft'] = ($animType === 'fade-in-left');
        $templateData['animFadeInRight'] = ($animType === 'fade-in-right');
        $templateData['animZoomIn'] = ($animType === 'zoom-in');
        $templateData['animFlipUp'] = ($animType === 'flip-up');
        
        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('homebuilder', 'admin/styles');
        
        // Passer toutes les données au template
        foreach ($templateData as $key => $value) {
            $tpl->set($key, $value);
        }
        
        $response->addTemplate($tpl);
        $response->setTitle('Styles du bloc : ' . $block->getTitle());
        
        return $response;
    }

    public function stylesSend($id)
    {
        $BlockManager = new BlockManager($this->resolveCurrentTarget());
        $block = $BlockManager->getBlock($id);
        
        if (!$block) {
            Show::msg('Bloc non trouvé', 'error');
            return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($this->resolveCurrentTarget()));
        }
        
        $styles = $this->processStyles($_POST);
        
        // Debug: Afficher les styles traités
        
        $blockData = $block->toArray();
        $blockData['styles'] = $styles;
        if (!isset($blockData['options']) || !is_array($blockData['options'])) {
            $blockData['options'] = [];
        }
        $blockData['options']['use_theme_tokens'] = false;
        $parsedButtons = $this->sanitizeButtonsJson($_POST['buttons_json'] ?? null);
        if ($parsedButtons !== null) {
            $blockData['options']['buttons'] = $parsedButtons;
        }
        
        if ($BlockManager->updateBlock($id, $blockData)) {
            Show::msg('Styles appliqués avec succès', 'success');
        } else {
            Show::msg('Erreur lors de l\'application des styles', 'error');
        }
        
        return new \Core\Responses\RedirectResponse($this->router->generate('admin-homebuilder') . '?target=' . urlencode($this->resolveCurrentTarget()));
    }

    private function processOptions($postData)
    {
        $options = [];
        
        switch ($postData['type'] ?? '') {
            case 'button':
                $options['url'] = $postData['button_url'] ?? '#';
                $options['button_text'] = $postData['button_text'] ?? 'Cliquer ici';
                $options['color'] = $postData['button_color'] ?? 'primary';
                $options['size'] = $postData['button_size'] ?? 'medium';
                break;
                
            case 'table':
                $options['headers'] = isset($postData['table_headers']) ? explode(',', $postData['table_headers']) : [];
                $options['rows'] = isset($postData['table_rows']) ? json_decode($postData['table_rows'], true) : [];
                break;
                
            case 'form':
                $options['action'] = $postData['form_action'] ?? '';
                $options['method'] = $postData['form_method'] ?? 'POST';
                $options['fields'] = isset($postData['form_fields']) ? json_decode($postData['form_fields'], true) : [];
                break;
                
            case 'image':
                $options['src'] = $postData['image_src'] ?? '';
                $options['alt'] = $postData['image_alt'] ?? '';
                $options['width'] = $postData['image_width'] ?? '';
                $options['height'] = $postData['image_height'] ?? '';
                break;
            case 'hero':
                $options['badge'] = $postData['hero_badge'] ?? '';
                $options['subtitle'] = $postData['hero_subtitle'] ?? '';
                $options['btn1_text'] = $postData['hero_btn1_text'] ?? '';
                $options['btn1_url'] = $postData['hero_btn1_url'] ?? '';
                $options['btn2_text'] = $postData['hero_btn2_text'] ?? '';
                $options['btn2_url'] = $postData['hero_btn2_url'] ?? '';
                $options['image'] = $postData['hero_image'] ?? '';
                $options['parallax'] = !empty($postData['hero_parallax']);
                $options['parallax_speed'] = $postData['hero_parallax_speed'] ?? '0.35';
                break;
            case 'columns':
                $cols = [];
                for ($i = 1; $i <= 6; $i++) {
                    if (!empty($postData["col_{$i}_title"]) || !empty($postData["col_{$i}_text"]) || !empty($postData["col_{$i}_image"])) {
                        $cols[] = [
                            'icon' => $postData["col_{$i}_icon"] ?? 'fa-solid fa-check',
                            'image' => $postData["col_{$i}_image"] ?? '',
                            'title' => $postData["col_{$i}_title"] ?? '',
                            'text' => $postData["col_{$i}_text"] ?? '',
                            'btn_text' => $postData["col_{$i}_btn_text"] ?? '',
                            'btn_url' => $postData["col_{$i}_btn_url"] ?? ''
                        ];
                    }
                }
                $options['columns'] = $cols;
                break;
            case 'searchmaps_map':
                $options['height'] = $postData['searchmaps_height'] ?? '400px';
                break;
            case 'prordv_cta':
                $options['button_text'] = $postData['prordv_button_text'] ?? 'Prendre rendez-vous en ligne';
                $options['url'] = $postData['prordv_url'] ?? '/rendez-vous';
                break;
            case 'latest_articles':
                $options['count'] = max(1, (int)($postData['latest_articles_count'] ?? 3));
                break;
            case 'latest_sondages':
                $options['count'] = max(1, (int)($postData['latest_sondages_count'] ?? 2));
                break;
            case 'guestbook_cta':
                $options['button_text'] = $postData['guestbook_button_text'] ?? 'Signer le livre d\'or';
                break;
            case 'split_about':
                $options['badge'] = $postData['split_badge'] ?? 'À PROPOS';
                $options['image'] = $postData['split_image'] ?? '';
                $options['btn_text'] = $postData['split_btn_text'] ?? '';
                $options['btn_url'] = $postData['split_btn_url'] ?? '';
                $options['reversed'] = !empty($postData['split_reversed']);
                break;
            case 'cta_banner':
                $options['btn_text'] = $postData['cta_btn_text'] ?? 'Prendre contact';
                $options['btn_url'] = $postData['cta_btn_url'] ?? '/contact';
                $options['image'] = $postData['cta_image'] ?? '';
                $options['parallax'] = !empty($postData['cta_parallax']);
                $options['parallax_speed'] = $postData['cta_parallax_speed'] ?? '0.25';
                break;
            case 'container':
                $options['columns'] = preg_replace('/[^0-9-]/', '', (string)($postData['container_columns'] ?? '2')) ?: '2';
                $options['gap'] = trim((string)($postData['container_gap'] ?? '24px')) ?: '24px';
                $options['max_width'] = trim((string)($postData['container_max_width'] ?? '1220px')) ?: '1220px';
                $options['show_title'] = !empty($postData['container_show_title']);
                break;
            case 'stats':
            case 'steps':
            case 'testimonials':
            case 'pricing':
            case 'faq':
            case 'contact_info':
                if (isset($postData['items_json']) && trim($postData['items_json']) !== '') {
                    $decoded = json_decode($postData['items_json'], true);
                    if (is_array($decoded)) {
                        $options['items'] = $decoded;
                    }
                }
                break;
        }
        
        // Boutons dynamiques (0..N avec position sur la grille 3x3)
        if (isset($postData['buttons_json'])) {
            $parsedButtons = $this->sanitizeButtonsJson((string) $postData['buttons_json']);
            if ($parsedButtons !== null) {
                $options['buttons'] = $parsedButtons;
            }
        }

        // Options transverses de placement visuel (alignement, ordre, décalage X/Y des boutons & ordre des éléments internes)
        if (isset($postData['btn_align'])) {
            $align = trim((string) $postData['btn_align']);
            $options['btn_align'] = in_array($align, ['left', 'center', 'right'], true) ? $align : '';
        }
        if (isset($postData['btn_order'])) {
            $order = trim((string) $postData['btn_order']);
            $options['btn_order'] = ($order === '2,1') ? '2,1' : '1,2';
        }
        if (isset($postData['btn_offset_x'])) {
            $options['btn_offset_x'] = max(-320, min(320, (int) $postData['btn_offset_x']));
        }
        if (isset($postData['btn_offset_y'])) {
            $options['btn_offset_y'] = max(-120, min(120, (int) $postData['btn_offset_y']));
        }
        if (isset($postData['elements_order'])) {
            $rawOrder = trim((string) $postData['elements_order']);
            if ($rawOrder !== '') {
                $allowed = ['badge', 'title', 'subtitle', 'content', 'buttons'];
                $clean = [];
                foreach (explode(',', $rawOrder) as $k) {
                    $k = trim($k);
                    if (in_array($k, $allowed, true) && !in_array($k, $clean, true)) {
                        $clean[] = $k;
                    }
                }
                $options['elements_order'] = $clean;
            } else {
                $options['elements_order'] = [];
            }
        }

        return $options;
    }

    private function processStyles($postData)
    {
        // Debug: Afficher toutes les données POST reçues
        
        $styles = [
            'container' => [],
            'title' => [],
            'content' => [],
            'links' => [],
            'button' => []
        ];
        
        // Traiter les styles du conteneur
        $containerProps = ['backgroundColor', 'backgroundType', 'gradientStart', 'gradientEnd', 'gradientDirection', 'padding', 'margin', 'borderRadius', 'border', 'boxShadow', 'width', 'maxWidth'];
        foreach ($containerProps as $prop) {
            $key = 'container_' . $prop;
            if (isset($postData[$key])) {
                $value = trim($postData[$key]);
                $styles['container'][$prop] = $value; // Sauvegarder même si vide
            }
        }
        
        // Traiter les styles du titre
        $titleProps = ['color', 'fontSize', 'fontWeight', 'marginBottom', 'textAlign'];
        foreach ($titleProps as $prop) {
            $key = 'title_' . $prop;
            if (isset($postData[$key])) {
                $value = trim($postData[$key]);
                $styles['title'][$prop] = $value; // Sauvegarder même si vide
            }
        }
        
        // Traiter les styles du contenu
        $contentProps = ['color', 'fontSize', 'lineHeight', 'marginBottom'];
        foreach ($contentProps as $prop) {
            $key = 'content_' . $prop;
            if (isset($postData[$key])) {
                $value = trim($postData[$key]);
                $styles['content'][$prop] = $value; // Sauvegarder même si vide
            }
        }
        
        // Traiter les styles des liens
        $linkProps = ['color', 'textDecoration'];
        foreach ($linkProps as $prop) {
            $key = 'links_' . $prop;
            if (isset($postData[$key])) {
                $value = trim($postData[$key]);
                $styles['links'][$prop] = $value; // Sauvegarder même si vide
            }
        }
        
        // Traiter les styles des boutons
        $buttonProps = ['backgroundColor', 'color', 'padding', 'borderRadius', 'border', 'fontSize', 'cursor'];
        foreach ($buttonProps as $prop) {
            $key = 'button_' . $prop;
            if (isset($postData[$key])) {
                $value = trim($postData[$key]);
                $styles['button'][$prop] = $value; // Sauvegarder même si vide
            }
        }

        // Traiter les styles d'animation d'apparition
        $styles['animation'] = [
            'type' => !empty($postData['animation_type']) ? trim((string)$postData['animation_type']) : 'none',
            'delay' => !empty($postData['animation_delay']) ? trim((string)$postData['animation_delay']) : '0s',
            'duration' => !empty($postData['animation_duration']) ? trim((string)$postData['animation_duration']) : '0.7s',
        ];
        
        // Debug: Afficher les styles traités
        
        return $styles;
    }
} 
