<?php
namespace Homebuilder\Entities;

defined('ROOT') or exit('Access denied!');

/**
 * Interface normalisée pour tout fournisseur de blocs dynamique HomeBuilder.
 * Permet aux plugins tiers et VIP d'injecter des composants sans modifier HomeBuilder.
 */
interface BlockProviderInterface
{
    public function getType(): string;
    public function getLabel(): string;
    public function getIcon(): string;
    public function getColor(): string;
    public function getCategory(): string;
    public function getDescription(): string;
    public function getDefaultSettings(): array;
    public function render(Block $block): string;
    public function renderForm(Block $block): string;
}

