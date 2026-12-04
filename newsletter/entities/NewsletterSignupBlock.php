<?php
namespace Newsletter\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;
use Core\Security\Csrf;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Formulaire d'inscription Newsletter
 */
class NewsletterSignupBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'newsletter_signup';
    }

    public function getLabel(): string
    {
        return 'Formulaire Newsletter';
    }

    public function getIcon(): string
    {
        return 'envelope-open-text';
    }

    public function getColor(): string
    {
        return '#06b6d4'; // Cyan
    }

    public function getCategory(): string
    {
        return 'Marketing & Engagement';
    }

    public function getDescription(): string
    {
        return 'Encart d\'inscription à la newsletter avec saisie email et confirmation CSRF.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'title' => 'Restez connecté à votre ville',
            'subtitle' => 'Recevez chaque semaine les temps forts, événements et nouveaux bons plans directement par email.',
            'btn_label' => 'M\'inscrire gratuitement'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) ($settings['title'] ?? ''), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $btnLabel = htmlspecialchars((string) ($settings['btn_label'] ?? 'M\'inscrire gratuitement'), ENT_QUOTES, 'UTF-8');
        $token = Csrf::token();

        ob_start();
        ?>
        <section class="card newsletter-signup-block" style="padding: 2.5rem 2rem; text-align: center; max-width: 720px; margin: 0 auto; border-radius: var(--mu-border-radius, 12px);">
            <div style="font-size: 2.5rem; color: var(--mu-primary); margin-bottom: 0.5rem;">
                <i class="fa-solid fa-paper-plane"></i>
            </div>
            <?php if ($title): ?>
                <h2 style="margin: 0.25rem 0 0.5rem; font-size: 1.7rem;"><?= $title ?></h2>
            <?php endif; ?>
            <?php if ($subtitle): ?>
                <p style="margin: 0 0 1.5rem; color: var(--mu-muted-color); font-size: 0.95rem; line-height: 1.5;"><?= $subtitle ?></p>
            <?php endif; ?>

            <form action="/newsletter/subscribe" method="POST" style="display: flex; gap: 0.75rem; justify-content: center; flex-wrap: wrap; max-width: 520px; margin: 0 auto;">
                <input type="hidden" name="token" value="<?= $token ?>">
                <input type="email" name="email" placeholder="votre.email@exemple.fr" required style="flex: 1; min-width: 240px; margin: 0;">
                <button type="submit" class="button primary" style="margin: 0; padding: 0.75rem 1.4rem;">
                    <?= $btnLabel ?>
                </button>
            </form>
            <p style="margin: 0.75rem 0 0; font-size: 0.78rem; color: var(--mu-muted-color);">
                Désabonnement en un clic à tout moment. Vos données restent strictement confidentielles.
            </p>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}

