<?php

/**
 * Plugin HomeBuilder – fusion Home + HomePageConstructor
 *
 * @copyright (C)
 */

use Utils\Util;

defined('ROOT') or exit('Access denied!');

require_once PLUGINS . 'homebuilder/entities/Block.php';
require_once PLUGINS . 'homebuilder/entities/BlockManager.php';
require_once PLUGINS . 'homebuilder/entities/SectionLibrary.php';
foreach (glob(PLUGINS . 'homebuilder/controllers/*.php') as $controllerFile) {
    require_once $controllerFile;
}

/**
 * Installation du plugin HomeBuilder.
 */
function homebuilderInstall(): void
{
    $dataDir = DATA_PLUGIN . 'homebuilder/';
    if (!is_dir($dataDir)) {
        mkdir($dataDir, 0755, true);
    }

    $defaultBlocksFile = PLUGINS . 'homebuilder/param/blocks.default.json';
    $targetFile = $dataDir . 'blocks.json';

    if (!file_exists($targetFile) && file_exists($defaultBlocksFile)) {
        copy($defaultBlocksFile, $targetFile);
    }

    // Migration automatique depuis l'ancien plugin HomePageConstructor si besoin
    $legacyFile = DATA_PLUGIN . 'homepageconstructor/blocks.json';
    if (file_exists($legacyFile) && !file_exists($targetFile)) {
        copy($legacyFile, $targetFile);
    }
}

/**
 * Hook exécuté avant l'initialisation du plugin.
 */
function homebuilderBeforeRunPlugin(): void
{
    // Rien de spécifique pour l'instant.
}

/**
 * Hook pour intercepter l'affichage de la racine /
 */
function homebuilderRenderHome($param = null)
{
    $pluginManager = \Core\Plugin\PluginsManager::getInstance();
    $plugin = $pluginManager->getPlugin('homebuilder');
    if (!$plugin || !$plugin->getConfigVal('activate') || empty($plugin->getConfigVal('is_homepage'))) {
        return $param;
    }

    $controller = new \HomeBuilder\Controllers\HomeBuilderController();
    return $controller->home();
}

/**
 * Mode aperçu du constructeur (?hb_preview=1) : réservé aux administrateurs,
 * affiche aussi les sections masquées (atténuées) afin de pouvoir les réactiver.
 */
function homebuilderIsPreview(): bool
{
    if (empty($_GET['hb_preview'])) {
        return false;
    }
    $user = \Core\Auth\UsersManager::getCurrentUser();
    if (!$user) {
        return false;
    }
    return \Core\Navigation\AccessPolicyEvaluator::getInstance()
        ->isAdmin(new \Core\Navigation\ConditionContext($user));
}

/**
 * Hook universel PageBuilder : affiche les sections visuelles associées à n'importe quelle page du CMS.
 */
function homebuilderRenderPageSections($pageItem = null): void
{
    if (!is_object($pageItem) || !method_exists($pageItem, 'getId')) {
        return;
    }
    $pageId = (int) $pageItem->getId();
    if ($pageId <= 0) {
        return;
    }

    $target = 'page_' . $pageId;
    $targetFile = DATA_PLUGIN . 'homebuilder/pages/' . $target . '.json';
    $preview = homebuilderIsPreview();
    if (!is_file($targetFile) && !$preview) {
        return;
    }

    $manager = new \HomeBuilder\Entities\BlockManager($target);
    $blocks = $preview ? $manager->getAllBlocks() : $manager->getActiveBlocks();
    if (empty($blocks)) {
        if ($preview) {
            echo '<div class="evo-pb-sections-stack" data-pb-target="' . htmlspecialchars($target, ENT_QUOTES, 'UTF-8') . '"></div>';
        }
        return;
    }

    echo '<div class="evo-pb-sections-stack" data-pb-target="' . htmlspecialchars($target, ENT_QUOTES, 'UTF-8') . '">';
    foreach ($blocks as $block) {
        echo $block->render();
    }
    echo '</div>';
}

/**
 * Désinstallation : suppression des données générées.
 */
function homebuilderUninstall(): void
{
    $dir = DATA_PLUGIN . 'homebuilder';
    if (!is_dir($dir)) {
        return;
    }

    $files = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($dir, RecursiveDirectoryIterator::SKIP_DOTS),
        RecursiveIteratorIterator::CHILD_FIRST
    );

    foreach ($files as $fileInfo) {
        $action = $fileInfo->isDir() ? 'rmdir' : 'unlink';
        $action($fileInfo->getRealPath());
    }

    rmdir($dir);
}