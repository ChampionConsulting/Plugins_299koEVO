<?php

namespace Blog\Blocks;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;
use Blog\Entities\NewsManager;
use Blog\Entities\CategoriesManager;
use Blog\Services\BlogAccessService;
use Utils\Util;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder : Derniers articles du Blog
 */
class BlogLatestBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'blog_latest';
    }

    public function getLabel(): string
    {
        return 'Blog — Derniers articles';
    }

    public function getIcon(): string
    {
        return 'newspaper';
    }

    public function getColor(): string
    {
        return '#2563eb';
    }

    public function getCategory(): string
    {
        return 'Contenu & Actualités';
    }

    public function getDescription(): string
    {
        return 'Affiche automatiquement les derniers articles publiés sur le blog avec vignette, date et résumé.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'title' => 'Derniers articles du blog',
            'subtitle' => 'Actualités, dossiers et découvertes locales.',
            'count' => 3,
        ];
    }

    public function renderForm(Block $block): string
    {
        $opts = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) $opts['title'], ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) $opts['subtitle'], ENT_QUOTES, 'UTF-8');
        $count = (int) ($opts['count'] ?? 3);

        return <<<HTML
        <div class="hb-form-grid">
            <div class="hb-field">
                <label>Titre</label>
                <input type="text" name="options[title]" value="{$title}" />
            </div>
            <div class="hb-field">
                <label>Sous-titre</label>
                <input type="text" name="options[subtitle]" value="{$subtitle}" />
            </div>
            <div class="hb-field">
                <label>Nombre d'articles</label>
                <input type="number" name="options[count]" min="1" max="12" value="{$count}" />
            </div>
        </div>
        HTML;
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) ($settings['title'] ?: $block->getTitle() ?: 'Derniers articles'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $count = max(1, min(12, (int) ($settings['count'] ?? 3)));

        $plugin = \Core\Plugin\PluginsManager::getInstance()->getPlugin('blog');
        $blogUrl = $plugin ? $plugin->getPublicUrl() : '/blog';
        $items = [];

        try {
            if (class_exists('\\Blog\\Entities\\NewsManager')) {
                $newsManager = new NewsManager();
                $categoriesManager = class_exists('\\Blog\\Entities\\CategoriesManager') ? new CategoriesManager() : null;
                foreach ($newsManager->getItems() as $v) {
                    if (!$v->isPublic()) {
                        continue;
                    }
                    if ($categoriesManager && class_exists('\\Blog\\Services\\BlogAccessService') && !BlogAccessService::canAccessNews($v, $categoriesManager)) {
                        continue;
                    }
                    $items[] = [
                        'name' => $v->getName(),
                        'date' => $v->getReadableDate(),
                        'intro' => mb_strimwidth(trim(strip_tags((string) ($v->getIntro() ?: $v->getContent()))), 0, 140, '…'),
                        'url' => $blogUrl . Util::strToUrl($v->getName()) . '-' . $v->getId() . '.html',
                        'imgUrl' => $v->getImg() ? $v->getImgUrl() : '',
                    ];
                    if (count($items) >= $count) {
                        break;
                    }
                }
            }
        } catch (\Throwable $e) {
            $items = [];
        }

        ob_start();
        ?>
        <section class="hb-plugin-block-card hb-blog-block">
            <div class="hb-plugin-block-header">
                <div>
                    <h2><?= $title ?></h2>
                    <?php if ($subtitle !== ''): ?>
                        <p><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <a href="<?= htmlspecialchars($blogUrl, ENT_QUOTES, 'UTF-8') ?>" class="button secondary">
                    Tous les articles <i class="fa-solid fa-arrow-right"></i>
                </a>
            </div>
            <?php if (empty($items)): ?>
                <p style="margin: 0; color: var(--mu-muted-color);">Aucun article publié pour le moment.</p>
            <?php else: ?>
                <div class="grid" style="gap: 1.15rem;">
                    <?php foreach ($items as $item): ?>
                        <article class="card" style="overflow: hidden; display: flex; flex-direction: column;">
                            <?php if ($item['imgUrl'] !== ''): ?>
                                <a href="<?= htmlspecialchars($item['url'], ENT_QUOTES, 'UTF-8') ?>" style="display: block; aspect-ratio: 16/9; overflow: hidden;">
                                    <img src="<?= htmlspecialchars($item['imgUrl'], ENT_QUOTES, 'UTF-8') ?>" alt="<?= htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') ?>" loading="lazy" style="width: 100%; height: 100%; object-fit: cover;" />
                                </a>
                            <?php endif; ?>
                            <div class="card-body" style="padding: 1.15rem; display: flex; flex-direction: column; gap: 0.45rem; flex: 1;">
                                <small style="color: var(--mu-muted-color);"><i class="fa-regular fa-calendar"></i> <?= htmlspecialchars($item['date'], ENT_QUOTES, 'UTF-8') ?></small>
                                <h3 style="margin: 0; font-size: 1.08rem;">
                                    <a href="<?= htmlspecialchars($item['url'], ENT_QUOTES, 'UTF-8') ?>"><?= htmlspecialchars($item['name'], ENT_QUOTES, 'UTF-8') ?></a>
                                </h3>
                                <?php if ($item['intro'] !== ''): ?>
                                    <p style="margin: 0; font-size: 0.88rem; color: var(--mu-muted-color);"><?= htmlspecialchars($item['intro'], ENT_QUOTES, 'UTF-8') ?></p>
                                <?php endif; ?>
                            </div>
                        </article>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}
