<?php
namespace Sondage\Entities;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;
use Core\Security\Csrf;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder universel : Sondage actif / Consultation citoyenne
 */
class ActivePollBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'active_poll';
    }

    public function getLabel(): string
    {
        return 'Sondage & Consultation Citoyenne';
    }

    public function getIcon(): string
    {
        return 'square-poll-vertical';
    }

    public function getColor(): string
    {
        return '#f97316'; // Orange participation
    }

    public function getCategory(): string
    {
        return 'Marketing & Engagement';
    }

    public function getDescription(): string
    {
        return 'Affiche le sondage d\'actualité pour recueillir l\'avis des visiteurs et citoyens.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'title' => 'Votre avis compte !',
            'subtitle' => 'Participez à la consultation en cours'
        ];
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) ($settings['title'] ?? 'Votre avis compte !'), ENT_QUOTES, 'UTF-8');
        $subtitle = htmlspecialchars((string) ($settings['subtitle'] ?? ''), ENT_QUOTES, 'UTF-8');

        $activePoll = null;
        if (class_exists('\\Sondage\\Entities\\SondageManager') || class_exists('SondageManager')) {
            try {
                $mgr = class_exists('\\Sondage\\Entities\\SondageManager') ? new \Sondage\Entities\SondageManager() : new \SondageManager();
                $items = $mgr->getItems();
                foreach ($items as $item) {
                    if ($item->getActive()) {
                        $activePoll = $item;
                        break;
                    }
                }
            } catch (\Throwable $e) {
                // Silently fallback
            }
        }

        ob_start();
        ?>
        <section class="card active-poll-block" style="padding: 2.5rem 2rem; max-width: 680px; margin: 0 auto; border-radius: var(--mu-border-radius, 12px);">
            <div style="text-align: center; margin-bottom: 1.5rem;">
                <span class="badge badge-warning" style="margin-bottom: 0.5rem; font-weight: 700;">
                    <i class="fa-solid fa-square-poll-vertical" style="margin-right: 0.35rem;"></i> Consultation en direct
                </span>
                <h2 style="margin: 0.25rem 0 0.5rem; font-size: 1.6rem;"><?= $title ?></h2>
                <?php if ($subtitle): ?>
                    <p style="margin: 0; color: var(--mu-muted-color); font-size: 0.95rem;"><?= $subtitle ?></p>
                <?php endif; ?>
            </div>

            <?php if (!$activePoll): ?>
                <div style="text-align: center; padding: 2rem 1rem; color: var(--mu-muted-color);">
                    <i class="fa-solid fa-check-to-slot" style="font-size: 2rem; margin-bottom: 0.5rem; opacity: 0.5;"></i>
                    <p style="margin: 0;">Aucune consultation active pour le moment.</p>
                </div>
            <?php else: 
                $question = htmlspecialchars((string) ($activePoll->getQuestion() ?? ''), ENT_QUOTES, 'UTF-8');
                $answers = $activePoll->getAnswers() ?: [];
                $pollId = $activePoll->getId();
            ?>
                <form action="/sondage/vote" method="POST" style="margin-top: 1.25rem;">
                    <input type="hidden" name="token" value="<?= Csrf::token() ?>">
                    <input type="hidden" name="poll_id" value="<?= $pollId ?>">
                    <h3 style="font-size: 1.15rem; margin-bottom: 1rem; text-align: center;"><?= $question ?></h3>
                    <div style="display: flex; flex-direction: column; gap: 0.75rem; margin-bottom: 1.5rem;">
                        <?php foreach ($answers as $idx => $ans): 
                            $ansText = htmlspecialchars((string) $ans, ENT_QUOTES, 'UTF-8');
                        ?>
                            <label class="card" style="display: flex; align-items: center; gap: 0.75rem; padding: 0.85rem 1rem; cursor: pointer; border-radius: 8px;">
                                <input type="radio" name="answer" value="<?= $idx ?>" required style="margin: 0;">
                                <span style="font-size: 0.95rem; font-weight: 500;"><?= $ansText ?></span>
                            </label>
                        <?php endforeach; ?>
                    </div>
                    <div style="text-align: center;">
                        <button type="submit" class="button primary" style="padding: 0.75rem 2rem;">
                            Voter maintenant
                        </button>
                    </div>
                </form>
            <?php endif; ?>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}

