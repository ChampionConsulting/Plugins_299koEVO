<?php
namespace Guestbook\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Avis, Témoignages & Livre d'or
 */
class GuestbookReviewsBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'guestbook_reviews';
    }

    public function getLabel(): string
    {
        return 'Témoignages & Avis (Livre d\'or)';
    }

    public function getIcon(): string
    {
        return 'comments';
    }

    public function getColor(): string
    {
        return '#eab308'; // Jaune / or avis
    }

    public function getCategory(): string
    {
        return 'Contenu & Médias';
    }

    public function getDescription(): string
    {
        return 'Affiche les derniers avis et messages d\'or laissés par vos visiteurs et clients.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'limit' => 3,
            'title' => 'Ce que disent nos visiteurs',
            'subtitle' => 'Découvrez les retours et témoignages de la communauté',
            'cta_url' => '/guestbook'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $limit = max(1, (int) ($settings['limit'] ?? 3));
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Ce que disent nos visiteurs'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $ctaUrl = htmlspecialchars((string) ($settings['cta_url'] ?? '/guestbook'), ENT_QUOTES, 'UTF-8');

        $entries = [];
        if (class_exists('\\Guestbook\\Entities\\GuestbookManager')) {
            try {
                $mgr = new GuestbookManager();
                $all = $mgr->getItems() ?: [];
                $valid = array_filter($all, fn($e) => method_exists($e, 'getStatus') ? $e->getStatus() === 'approved' : true);
                $entries = array_slice($valid ?: $all, 0, $limit);
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card guestbook-reviews-block" style="padding: 2.5rem 1.5rem;">
            <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                <div>
                    <h2 style="margin: 0; font-size: 1.75rem;"><?= $title ?></h2>
                    <?php if ($subtitle): ?>
                        <p style="margin: 0.35rem 0 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <a href="<?= $ctaUrl ?>" class="button secondary" style="font-size: 0.9rem;">
                    Laisser un message <i class="fa-solid fa-pen" style="margin-left: 0.4rem;"></i>
                </a>
            </div>

            <?php if (empty($entries)): ?>
                <div style="text-align: center; padding: 2.5rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-book-open" style="font-size: 2rem; margin-bottom: 0.75rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucun message pour le moment. Soyez le premier à partager votre expérience !</p>
                </div>
            <?php else: ?>
                <div class="grid" style="--grid-cols: <?= min(3, max(1, count($entries))) ?>; gap: 1.5rem;">
                    <?php foreach ($entries as $item): 
                        $author = htmlspecialchars((string) ($item->getAuthor() ?? 'Visiteur'), ENT_QUOTES, 'UTF-8');
                        $msg = htmlspecialchars((string) strip_tags($item->getMessage() ?? ''), ENT_QUOTES, 'UTF-8');
                        if (mb_strlen($msg) > 160) {
                            $msg = mb_substr($msg, 0, 160) . '...';
                        }
                    ?>
                        <div class="card testimonial-card" style="padding: 1.5rem; display: flex; flex-direction: column; border-radius: var(--mu-border-radius, 12px);">
                            <div style="color: #eab308; margin-bottom: 0.75rem; font-size: 1rem;">
                                <i class="fa-solid fa-star"></i>
                                <i class="fa-solid fa-star"></i>
                                <i class="fa-solid fa-star"></i>
                                <i class="fa-solid fa-star"></i>
                                <i class="fa-solid fa-star"></i>
                            </div>
                            <p style="margin: 0 0 1.25rem; font-style: italic; color: var(--mu-color); font-size: 0.95rem; line-height: 1.55; flex: 1;">
                                "<?= $msg ?>"
                            </p>
                            <div style="margin-top: auto; padding-top: 0.75rem; border-top: 1px solid var(--mu-border-color); display: flex; align-items: center; gap: 0.5rem;">
                                <i class="fa-solid fa-circle-user" style="color: var(--mu-muted-color); font-size: 1.25rem;"></i>
                                <strong style="font-size: 0.9rem;"><?= $author ?></strong>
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

