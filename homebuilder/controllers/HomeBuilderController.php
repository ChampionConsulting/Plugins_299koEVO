<?php

namespace HomeBuilder\Controllers;

use Core\Controllers\PublicController;
use Core\Responses\PublicResponse;
use HomeBuilder\Entities\BlockManager;

defined('ROOT') or exit('Access denied!');

class HomeBuilderController extends PublicController
{
    public function home()
    {
        \Template\Template::addGlobal('IS_HOMEPAGE', true);
        \Template\Template::addGlobal('HIDE_PAGE_TITLE', true);
        \Template\Template::addGlobal('isLandingPage', true);
        $manager = new BlockManager();
        $blocks = homebuilderIsPreview() ? $manager->getAllBlocks() : $manager->getActiveBlocks();

        // Définir les métas de la page d'accueil
        $label = $this->runPlugin ? $this->runPlugin->getConfigVal('label') : 'Accueil';
        $this->runPlugin?->setTitleTag($label ?: 'Accueil');
        if ($this->runPlugin && $this->runPlugin->getIsDefaultPlugin()) {
            $this->runPlugin->setMetaDescriptionTag($this->core->getConfigVal('siteDescription'));
        }

        $response = new PublicResponse();
        $response->hidePageTitle(true);
        $tpl = $response->createPluginTemplate('homebuilder', 'index');

        $tpl->set('blocks', $blocks);
        $tpl->set('blockManager', $manager);

        $response->addTemplate($tpl);
        $response->setTitle($label ?: 'Accueil');

        return $response;
    }
}