<?php
namespace Annonces\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Petites Annonces Locales
 */
class LatestListingsBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'annonces_latest';
    }

    public function getLabel(): string
    {
        return 'Petites Annonces Locales';
    }

    public function getIcon(): string
    {
        return 'bullhorn';
    }

    public function getColor(): string
    {
        return '#0284c7'; // Bleu annonces
    }

    public function getCategory(): string
    {
        return 'Commerces & Économie';
    }

    public function getDescription(): string
    {
        return 'Affiche le flux des dernières petites annonces entre particuliers et professionnels.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'limit' => 3,
            'title' => 'Petites Annonces Récentes',
            'subtitle' => 'Affaires, troc et opportunités près de chez vous',
            'cta_url' => '/annonces'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $limit = max(1, (int) ($settings['limit'] ?? 3));
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Petites Annonces Récentes'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $ctaUrl = htmlspecialchars((string) ($settings['cta_url'] ?? '/annonces'), ENT_QUOTES, 'UTF-8');

        $annonces = [];
        if (class_exists('\\Annonces\\Entities\\Annonce')) {
            try {
                $all = Annonce::all() ?: [];
                $public = array_filter($all, fn($a) => method_exists($a, 'isPublic') ? $a->isPublic() : true);
                $annonces = array_slice($public ?: $all, 0, $limit);
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card annonces-latest-block" style="padding: 2.5rem 1.5rem;">
            <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                <div>
                    <h2 style="margin: 0; font-size: 1.75rem;"><?= $title ?></h2>
                    <?php if ($subtitle): ?>
                        <p style="margin: 0.35rem 0 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <a href="<?= $ctaUrl ?>" class="button secondary" style="font-size: 0.9rem;">
                    Toutes les annonces <i class="fa-solid fa-arrow-right" style="margin-left: 0.4rem;"></i>
                </a>
            </div>

            <?php if (empty($annonces)): ?>
                <div style="text-align: center; padding: 2.5rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-bullhorn" style="font-size: 2rem; margin-bottom: 0.75rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucune annonce en ligne pour le moment. Déposez la vôtre gratuitement !</p>
                </div>
            <?php else: ?>
                <div class="grid" style="--grid-cols: <?= min(3, max(1, count($annonces))) ?>; gap: 1.5rem;">
                    <?php foreach ($annonces as $ann): 
                        $annTitle = htmlspecialchars((string) ($ann->title ?? ''), ENT_QUOTES, 'UTF-8');
                        $annPrice = (float) ($ann->price ?? 0);
                        $annCity = htmlspecialchars((string) ($ann->city ?? 'Bourges'), ENT_QUOTES, 'UTF-8');
                        $annUrl = method_exists($ann, 'getPublicUrl') ? $ann->getPublicUrl() : '/annonces/' . $ann->getId();
                    ?>
                        <div class="card annonce-card-item" style="display: flex; flex-direction: column; overflow: hidden; border-radius: var(--mu-border-radius, 12px);">
                            <div style="padding: 1.25rem; flex: 1; display: flex; flex-direction: column;">
                                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem;">
                                    <span class="badge badge-secondary" style="font-size: 0.78rem;">
                                        <i class="fa-solid fa-location-dot" style="margin-right: 0.25rem;"></i> <?= $annCity ?>
                                    </span>
                                </div>
                                <h3 style="margin: 0 0 0.5rem; font-size: 1.15rem; line-height: 1.3;">
                                    <a href="<?= $annUrl ?>" style="text-decoration: none; color: inherit;"><?= $annTitle ?></a>
                                </h3>
                                <div style="margin-top: auto; padding-top: 0.75rem; border-top: 1px solid var(--mu-border-color); display: flex; justify-content: space-between; align-items: center;">
                                    <span style="font-size: 1.25rem; font-weight: 800; color: var(--mu-primary);">
                                        <?= $annPrice > 0 ? number_format($annPrice, 2, ',', ' ') . ' €' : 'Gratuit' ?>
                                    </span>
                                    <a href="<?= $annUrl ?>" class="button outline" style="font-size: 0.82rem; padding: 0.4rem 0.8rem;">
                                        Consulter
                                    </a>
                                </div>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}

