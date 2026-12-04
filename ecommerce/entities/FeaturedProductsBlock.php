<?php
namespace Ecommerce\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Produits Phares Boutique / E-commerce
 */
class FeaturedProductsBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'ecommerce_products';
    }

    public function getLabel(): string
    {
        return 'Produits Phares Boutique';
    }

    public function getIcon(): string
    {
        return 'bag-shopping';
    }

    public function getColor(): string
    {
        return '#059669'; // Vert émeraude boutique
    }

    public function getCategory(): string
    {
        return 'Commerces & Économie';
    }

    public function getDescription(): string
    {
        return 'Affiche une vitrine des produits phares de votre boutique avec prix et panier.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'limit' => 4,
            'title' => 'Notre Sélection Boutique',
            'subtitle' => 'Découvrez nos nouveautés et meilleures ventes disponibles en ligne',
            'cta_url' => '/ecommerce'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $limit = max(1, (int) ($settings['limit'] ?? 4));
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Notre Sélection Boutique'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $ctaUrl = htmlspecialchars((string) ($settings['cta_url'] ?? '/ecommerce'), ENT_QUOTES, 'UTF-8');

        $products = [];
        if (class_exists('\\Ecommerce\\Entities\\ProductManager')) {
            try {
                $mgr = new ProductManager();
                $all = $mgr->getAll(true) ?: [];
                $products = array_slice($all, 0, $limit);
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card ecommerce-products-block" style="padding: 2.5rem 1.5rem;">
            <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                <div>
                    <h2 style="margin: 0; font-size: 1.75rem;"><?= $title ?></h2>
                    <?php if ($subtitle): ?>
                        <p style="margin: 0.35rem 0 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <a href="<?= $ctaUrl ?>" class="button secondary" style="font-size: 0.9rem;">
                    Visiter la boutique <i class="fa-solid fa-arrow-right" style="margin-left: 0.4rem;"></i>
                </a>
            </div>

            <?php if (empty($products)): ?>
                <div style="text-align: center; padding: 2.5rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-bag-shopping" style="font-size: 2rem; margin-bottom: 0.75rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucun produit disponible en boutique actuellement.</p>
                </div>
            <?php else: ?>
                <div class="grid" style="--grid-cols: <?= min(4, max(1, count($products))) ?>; gap: 1.5rem;">
                    <?php foreach ($products as $prod): 
                        $pName = htmlspecialchars((string) ($prod->getName() ?? ''), ENT_QUOTES, 'UTF-8');
                        $pPrice = (float) ($prod->getPrice() ?? 0);
                        $pDesc = htmlspecialchars((string) strip_tags($prod->getDescription() ?? ''), ENT_QUOTES, 'UTF-8');
                        if (mb_strlen($pDesc) > 80) {
                            $pDesc = mb_substr($pDesc, 0, 80) . '...';
                        }
                        $pId = $prod->getId();
                        $pUrl = '/ecommerce/product/' . $pId;
                    ?>
                        <div class="card product-card-item" style="display: flex; flex-direction: column; overflow: hidden; border-radius: var(--mu-border-radius, 12px);">
                            <div style="padding: 1.25rem; flex: 1; display: flex; flex-direction: column;">
                                <h3 style="margin: 0 0 0.5rem; font-size: 1.15rem; line-height: 1.3;">
                                    <a href="<?= $pUrl ?>" style="text-decoration: none; color: inherit;"><?= $pName ?></a>
                                </h3>
                                <p style="margin: 0 0 1rem; color: var(--mu-muted-color); font-size: 0.88rem; line-height: 1.5; flex: 1;">
                                    <?= $pDesc ?>
                                </p>
                                <div style="margin-top: auto; padding-top: 0.75rem; border-top: 1px solid var(--mu-border-color); display: flex; justify-content: space-between; align-items: center;">
                                    <span style="font-size: 1.25rem; font-weight: 800; color: var(--mu-primary);">
                                        <?= number_format($pPrice, 2, ',', ' ') ?> €
                                    </span>
                                    <a href="<?= $pUrl ?>" class="button primary" style="font-size: 0.82rem; padding: 0.4rem 0.8rem;">
                                        <i class="fa-solid fa-cart-plus" style="margin-right: 0.3rem;"></i> Voir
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

