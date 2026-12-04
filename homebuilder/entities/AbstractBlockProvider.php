<?php
namespace Homebuilder\Entities;

defined('ROOT') or exit('Access denied!');

/**
 * Classe abstraite de commodité pour les fournisseurs de blocs HomeBuilder.
 */
abstract class AbstractBlockProvider implements BlockProviderInterface
{
    abstract public function getType(): string;
    abstract public function getLabel(): string;

    public function getIcon(): string
    {
        return 'cube';
    }

    public function getColor(): string
    {
        return 'var(--mu-primary, #3b82f6)';
    }

    public function getCategory(): string
    {
        return 'Fonctionnalités';
    }

    public function getDescription(): string
    {
        return '';
    }

    public function getDefaultSettings(): array
    {
        return [];
    }

    public function renderForm(Block $block): string
    {
        return '';
    }
}

