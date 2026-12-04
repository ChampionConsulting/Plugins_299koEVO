<?php
namespace Blog\Blocks;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;
use Blog\Entities\NewsManager;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Derniers Articles du Blog / Actualités
 */
class LatestArticlesBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'blog_latest';
    }

    public function getLabel(): string
    {
        return 'Derniers Articles de Blog';
    }

    public function getIcon(): string
    {
        return 'newspaper';
    }

    public function getColor(): string
    {
        return '#0284c7'; // Bleu actualités
    }

    public function getCategory(): string
    {
        return 'Contenu & Médias';
    }

    public function getDescription(): string
    {
        return 'Affiche une grille élégante des derniers articles de blog publiés.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'limit' => 3,
            'title' => 'Dernières Actualités',
            'subtitle' => 'Découvrez les dernières publications, annonces et reportages',
            'show_date' => true,
            'show_author' => true,
            'cta_url' => '/blog'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $limit = max(1, (int) ($settings['limit'] ?? 3));
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Dernières Actualités'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $ctaUrl = htmlspecialchars((string) ($settings['cta_url'] ?? '/blog'), ENT_QUOTES, 'UTF-8');

        $articles = [];
        if (class_exists('\\Blog\\Entities\\NewsManager')) {
            try {
                $manager = new NewsManager();
                $all = $manager->getItems() ?: [];
                $articles = array_slice($all, 0, $limit);
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card blog-latest-block" style="padding: 2.5rem 1.5rem;">
            <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                <div>
                    <h2 style="margin: 0; font-size: 1.75rem;"><?= $title ?></h2>
                    <?php if ($subtitle): ?>
                        <p style="margin: 0.35rem 0 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <a href="<?= $ctaUrl ?>" class="button secondary" style="font-size: 0.9rem;">
                    Tous les articles <i class="fa-solid fa-arrow-right" style="margin-left: 0.4rem;"></i>
                </a>
            </div>

            <?php if (empty($articles)): ?>
                <div style="text-align: center; padding: 2.5rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-newspaper" style="font-size: 2rem; margin-bottom: 0.75rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucun article publié pour le moment.</p>
                </div>
            <?php else: ?>
                <div class="grid" style="--grid-cols: <?= min(3, max(1, count($articles))) ?>; gap: 1.5rem;">
                    <?php foreach ($articles as $art): 
                        $artTitle = htmlspecialchars((string) ($art->getName() ?? ''), ENT_QUOTES, 'UTF-8');
                        $artDesc = htmlspecialchars((string) strip_tags($art->getContent() ?? ''), ENT_QUOTES, 'UTF-8');
                        if (mb_strlen($artDesc) > 130) {
                            $artDesc = mb_substr($artDesc, 0, 130) . '...';
                        }
                        $artUrl = '/blog/' . ($art->getSlug() ?: $art->getId());
                        $artDate = $art->getCreated() ? date('d/m/Y', strtotime($art->getCreated())) : '';
                    ?>
                        <article class="card blog-card-item" style="display: flex; flex-direction: column; overflow: hidden; border-radius: var(--mu-border-radius, 12px);">
                            <div style="padding: 1.5rem; flex: 1; display: flex; flex-direction: column;">
                                <?php if ($artDate): ?>
                                    <div style="font-size: 0.8rem; color: var(--mu-muted-color); margin-bottom: 0.5rem;">
                                        <i class="fa-regular fa-calendar" style="margin-right: 0.3rem;"></i> <?= $artDate ?>
                                    </div>
                                <?php endif; ?>
                                <h3 style="margin: 0 0 0.75rem; font-size: 1.25rem; line-height: 1.35;">
                                    <a href="<?= $artUrl ?>" style="text-decoration: none; color: inherit;"><?= $artTitle ?></a>
                                </h3>
                                <p style="margin: 0 0 1.25rem; color: var(--mu-muted-color); font-size: 0.92rem; line-height: 1.55; flex: 1;">
                                    <?= $artDesc ?>
                                </p>
                                <div style="margin-top: auto; padding-top: 0.75rem; border-top: 1px solid var(--mu-border-color);">
                                    <a href="<?= $artUrl ?>" class="button outline" style="font-size: 0.85rem; padding: 0.4rem 0.85rem;">
                                        Lire l'article <i class="fa-solid fa-arrow-right" style="margin-left: 0.35rem;"></i>
                                    </a>
                                </div>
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

