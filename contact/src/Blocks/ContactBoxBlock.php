<?php

namespace Contact\Blocks;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder : Contact (Accès rapide ou Formulaire intégré)
 */
class ContactBoxBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'contact_box';
    }

    public function getLabel(): string
    {
        return 'Contact — Formulaire / Accès direct';
    }

    public function getIcon(): string
    {
        return 'envelope';
    }

    public function getColor(): string
    {
        return '#8b5cf6';
    }

    public function getCategory(): string
    {
        return 'Interaction & Communauté';
    }

    public function getDescription(): string
    {
        return 'Intègre un encart de contact direct ou un formulaire de contact prêt à l\'emploi dans n\'importe quelle grille.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'title' => 'Contactez notre équipe',
            'subtitle' => 'Une question, une suggestion ou un partenariat ? Écrivez-nous directement.',
            'mode' => 'card',
            'cta_label' => 'Ouvrir le formulaire de contact',
        ];
    }

    public function renderForm(Block $block): string
    {
        $opts = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) $opts['title'], ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) $opts['subtitle'], ENT_QUOTES, 'UTF-8');
        $ctaLabel = htmlspecialchars((string) $opts['cta_label'], ENT_QUOTES, 'UTF-8');
        $selCard = ($opts['mode'] ?? 'card') === 'card' ? 'selected' : '';
        $selForm = ($opts['mode'] ?? 'card') === 'inline_form' ? 'selected' : '';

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
                <label>Mode d'affichage</label>
                <select name="options[mode]">
                    <option value="card" {$selCard}>Carte d'appel à l'action</option>
                    <option value="inline_form" {$selForm}>Formulaire rapide intégré</option>
                </select>
            </div>
            <div class="hb-field">
                <label>Texte du bouton</label>
                <input type="text" name="options[cta_label]" value="{$ctaLabel}" />
            </div>
        </div>
        HTML;
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) ($settings['title'] ?: $block->getTitle() ?: 'Contactez-nous'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $ctaLabel = htmlspecialchars((string) ($settings['cta_label'] ?? 'Nous contacter'), ENT_QUOTES, 'UTF-8');
        $mode = (string) ($settings['mode'] ?? 'card');

        $router = \Core\Router\Router::getInstance();
        $contactUrl = '/contact';
        $sendUrl = '/contact/send';
        try {
            $contactUrl = $router->generate('contact');
        } catch (\Throwable $e) {}
        try {
            $sendUrl = $router->generate('contact-send');
        } catch (\Throwable $e) {}

        ob_start();
        ?>
        <section class="hb-plugin-block-card hb-contact-block">
            <div class="hb-plugin-block-header">
                <div>
                    <h2><i class="fa-solid fa-envelope"></i> <?= $title ?></h2>
                    <?php if ($subtitle !== ''): ?>
                        <p><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
                <?php if ($mode !== 'inline_form'): ?>
                    <a href="<?= htmlspecialchars($contactUrl, ENT_QUOTES, 'UTF-8') ?>" class="button primary">
                        <?= $ctaLabel ?> <i class="fa-solid fa-arrow-right"></i>
                    </a>
                <?php endif; ?>
            </div>
            <?php if ($mode === 'inline_form'): ?>
                <form method="post" action="<?= htmlspecialchars($sendUrl, ENT_QUOTES, 'UTF-8') ?>" style="display: grid; gap: 0.85rem;">
                    <?= \Core\Security\Csrf::field() ?>
                    <input type="text" name="_name" value="" style="display:none;" tabindex="-1" autocomplete="off" />
                    <div class="grid" style="gap: 0.75rem;">
                        <div>
                            <label>Nom *</label>
                            <input type="text" name="name" required placeholder="Votre nom" />
                        </div>
                        <div>
                            <label>Prénom *</label>
                            <input type="text" name="firstname" required placeholder="Votre prénom" />
                        </div>
                    </div>
                    <div>
                        <label>Email *</label>
                        <input type="email" name="email" required placeholder="nom@exemple.fr" />
                    </div>
                    <div>
                        <label>Message *</label>
                        <textarea name="message" rows="4" required placeholder="Votre message..."></textarea>
                    </div>
                    <div>
                        <button type="submit" class="button primary"><?= $ctaLabel ?></button>
                    </div>
                </form>
            <?php endif; ?>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}
