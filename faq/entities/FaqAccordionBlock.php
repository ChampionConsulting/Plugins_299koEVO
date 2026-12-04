<?php
namespace Faq\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : FAQ / Foire Aux Questions (Accordéons µCSS)
 */
class FaqAccordionBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'faq_accordion';
    }

    public function getLabel(): string
    {
        return 'Foire Aux Questions (FAQ)';
    }

    public function getIcon(): string
    {
        return 'circle-question';
    }

    public function getColor(): string
    {
        return '#8b5cf6'; // Violet
    }

    public function getCategory(): string
    {
        return 'Informations Pratiques';
    }

    public function getDescription(): string
    {
        return 'Affiche les questions fréquentes sous forme d\'accordéons interactifs natifs HTML5 / µCSS.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'limit' => 6,
            'title' => 'Foire Aux Questions',
            'subtitle' => 'Toutes les réponses à vos interrogations les plus fréquentes',
            'category' => ''
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $limit = max(1, (int) ($settings['limit'] ?? 6));
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Foire Aux Questions'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');
        $catFilter = trim((string) ($settings['category'] ?? ''));

        $questions = [];
        if (class_exists('\\Faq\\Entities\\FaqManager')) {
            try {
                $mgr = new FaqManager();
                $all = !empty($catFilter) ? $mgr->getQuestionsByCategory($catFilter) : $mgr->getActiveQuestions();
                $questions = array_slice($all ?: [], 0, $limit);
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card faq-block-container" style="padding: 2.5rem 2rem;">
            <?php if ($title): ?>
                <div style="text-align: center; margin-bottom: 2rem;">
                    <h2 style="margin: 0; font-size: 1.75rem;"><?= $title ?></h2>
                    <?php if ($subtitle): ?>
                        <p style="margin: 0.35rem 0 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                    <?php endif; ?>
                </div>
            <?php endif; ?>

            <?php if (empty($questions)): ?>
                <div style="text-align: center; padding: 2rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-circle-question" style="font-size: 2rem; margin-bottom: 0.75rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucune question disponible pour le moment.</p>
                </div>
            <?php else: ?>
                <div class="faq-accordion-list" style="display: flex; flex-direction: column; gap: 0.75rem; max-width: 800px; margin: 0 auto;">
                    <?php foreach ($questions as $q): 
                        $qTitle = htmlspecialchars((string) ($q->getQuestion() ?? ''), ENT_QUOTES, 'UTF-8');
                        $qAnswer = (string) ($q->getAnswer() ?? '');
                    ?>
                        <details class="card faq-item" style="padding: 1rem 1.25rem; border-radius: var(--mu-border-radius, 12px); cursor: pointer;">
                            <summary style="font-weight: 600; font-size: 1.05rem; color: var(--mu-color); outline: none;">
                                <?= $qTitle ?>
                            </summary>
                            <div class="faq-answer" style="margin-top: 0.75rem; padding-top: 0.75rem; border-top: 1px solid var(--mu-border-color); color: var(--mu-muted-color); font-size: 0.95rem; line-height: 1.6; cursor: auto;">
                                <?= $qAnswer ?>
                            </div>
                        </details>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}

