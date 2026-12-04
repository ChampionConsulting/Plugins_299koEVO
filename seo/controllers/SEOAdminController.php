<?php

use Core\Controllers\AdminController;
use Core\Responses\AdminResponse;
use Utils\Show;
use Core\Lang;
use Utils\Util;
use Seo\Entities\SocialConfigManager;

/**
 * @copyright (C) 2024, 299Ko
 * @license https://www.gnu.org/licenses/gpl-3.0.en.html GPLv3
 * @author Maxence Cauderlier <mx.koder@gmail.com>
 * 
 * @package 299Ko https://github.com/299Ko/299ko
 */
defined('ROOT') or exit('Access denied!');

class SEOAdminController extends AdminController {
    
    public function home() {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            Show::msg(Lang::get('core-not-authorized'), 'error');
            $this->core->redirect($this->router->generate('admin-home'));
            return;
        }
        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('seo', 'admin');

        $tpl->set('position', $this->runPlugin->getConfigVal('position'));
        $tpl->set('socialConfig', SocialConfigManager::getAll());
        $tpl->set('shareNetworks', ['facebook','x','linkedin']);
        $tpl->set('redirects', \Seo\Entities\Redirect::all());

        // Alertes GSC + Pages Piliers dynamiques
        $suggestionsFile = (defined('DATA_PLUGIN') ? DATA_PLUGIN : (ROOT . 'data/plugin/')) . 'seo/pillar_suggestions.json';
        $pillarSuggestions = [];
        if (is_file($suggestionsFile)) {
            $sData = json_decode((string) @file_get_contents($suggestionsFile), true);
            if (!empty($sData['suggestions']) && is_array($sData['suggestions'])) {
                $pillarSuggestions = $sData['suggestions'];
            }
        }
        $pillarsFile = (defined('DATA_PLUGIN') ? DATA_PLUGIN : (ROOT . 'data/plugin/')) . 'SearchUi/pillar_pages.json';
        $pillarPages = is_file($pillarsFile) ? json_decode((string) @file_get_contents($pillarsFile), true) : [];
        if (!is_array($pillarPages)) {
            $pillarPages = [];
        }
        $popularFile = (defined('DATA_PLUGIN') ? DATA_PLUGIN : (ROOT . 'data/plugin/')) . 'SearchUi/popular_pois.json';
        $popularMeta = is_file($popularFile) ? json_decode((string) @file_get_contents($popularFile), true) : null;

        $tpl->set('pillarSuggestions', $pillarSuggestions);
        $tpl->set('pillarPages', $pillarPages);
        $tpl->set('popularMeta', $popularMeta);

        $response->addTemplate($tpl);
        return $response;
    }

    public function save() {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            if (class_exists('\Utils\Show')) {
                \Utils\Show::msg("Session expirée ou jeton de sécurité invalide. Veuillez réessayer.", 'error');
            }
            return $this->home();
        }

        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            return $this->home();
        }
        $pos = $_POST['position'] ?? 'menu';
        $this->seoSavePositionMenu($pos);

        $this->runPlugin->setConfigVal('position', $pos);
        $this->runPlugin->setConfigVal('trackingId', trim($_POST['trackingId'] ?? ''));
        $this->runPlugin->setConfigVal('wt', trim($_POST['wt'] ?? ''));
        $this->runPlugin->setConfigVal('defaultOgImage', trim($_POST['defaultOgImage'] ?? ''));

        // Save social addresses
        $vars = seoGetSocialVars();
        foreach ($vars as $v) {
            $this->runPlugin->setConfigVal($v, trim($_POST[$v] ?? ''));
        }

        // Save new redirection if provided
        if (!empty($_POST['new_redirect_from']) && !empty($_POST['new_redirect_to'])) {
            $rd = new \Seo\Entities\Redirect();
            $rd->old_url = '/' . ltrim(trim($_POST['new_redirect_from']), '/');
            $rd->new_url = trim($_POST['new_redirect_to']);
            $rd->code = (int)$_POST['new_redirect_code'];
            $rd->save();
        }

        // Save extended config
        $cfg = SocialConfigManager::getAll();
        foreach (['facebook','x','linkedin'] as $network) {
            if (!isset($cfg[$network]) || !is_array($cfg[$network])) {
                $cfg[$network] = [];
            }
            $cfg[$network]['enabled'] = !empty($_POST[$network . '_enabled']);
            switch ($network) {
                case 'facebook':
                    $cfg[$network]['appId']       = trim($_POST['facebook_appId'] ?? '');
                    $cfg[$network]['appSecret']   = trim($_POST['facebook_appSecret'] ?? '');
                    $cfg[$network]['accessToken'] = trim($_POST['facebook_accessToken'] ?? '');
                    break;
                case 'x':
                    $cfg[$network]['bearerToken'] = trim($_POST['x_bearerToken'] ?? '');
                    break;
                case 'linkedin':
                    $cfg[$network]['clientId']    = trim($_POST['linkedin_clientId'] ?? '');
                    $cfg[$network]['clientSecret']= trim($_POST['linkedin_clientSecret'] ?? '');
                    $cfg[$network]['accessToken'] = trim($_POST['linkedin_accessToken'] ?? '');
                    break;
            }
        }

        $cfg['languages'] = array_values(array_filter(array_map('trim', explode(',', $_POST['languages'] ?? ''))));

        $pluginSaved = $this->pluginsManager->savePluginConfig($this->runPlugin);
        $socialSaved = SocialConfigManager::saveAll($cfg);

        if ($pluginSaved && $socialSaved) {
            Show::msg(Lang::get('core-changes-saved'), 'success');
        } else {
            Show::msg(Lang::get('core-changes-not-saved'), 'error');
        }
        $this->core->redirect($this->router->generate('seo-admin-home'));
    }

    public function generateSitemap()
    {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            return $this->home();
        }
        $code = seoGenerateSitemap();
        if ($code === 0) {
            Show::msg(Lang::get('seo.sitemap.generated'), 'success');
        } else {
            Show::msg(Lang::get('seo.sitemap.error'), 'error');
        }
        $this->core->redirect($this->router->generate('seo-admin-home'));
    }

    public function deleteRedirect($id)
    {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            return $this->home();
        }
        $rd = \Seo\Entities\Redirect::findPK($id);
        if ($rd) {
            $rd->delete();
            Show::msg('Redirection supprimée.', 'success');
        }
        $this->core->redirect($this->router->generate('seo-admin-home'));
    }

    public function savePillar()
    {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            Show::msg("Session expirée ou jeton de sécurité invalide.", 'error');
            return $this->home();
        }
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            return $this->home();
        }

        $slug = strtolower(trim((string) ($_POST['pillar_slug'] ?? ''), " \t\n\r\0\x0B/"));
        $slug = preg_replace('/[^a-z0-9\-]/', '-', $slug);
        $slug = trim((string) preg_replace('/-+/', '-', (string) $slug), '-');
        if ($slug === '') {
            Show::msg("Le slug de la page pilier est obligatoire.", 'error');
            $this->core->redirect($this->router->generate('seo-admin-home'));
            return;
        }

        $searchUiDir = (defined('DATA_PLUGIN') ? DATA_PLUGIN : (ROOT . 'data/plugin/')) . 'SearchUi';
        if (!is_dir($searchUiDir)) {
            @mkdir($searchUiDir, 0755, true);
        }
        $pillarsFile = $searchUiDir . '/pillar_pages.json';
        $pillars = is_file($pillarsFile) ? json_decode((string) @file_get_contents($pillarsFile), true) : [];
        if (!is_array($pillars)) {
            $pillars = [];
        }

        $entry = [
            'slug' => $slug,
            'title' => trim((string) ($_POST['pillar_title'] ?? $slug)),
            'label' => trim((string) ($_POST['pillar_label'] ?? $_POST['pillar_title'] ?? $slug)),
            'link_label' => trim((string) ($_POST['pillar_link_label'] ?? '')),
            'meta_title' => trim((string) ($_POST['pillar_meta_title'] ?? '')),
            'meta_description' => trim((string) ($_POST['pillar_meta_description'] ?? '')),
            'intro_html' => trim((string) ($_POST['pillar_intro_html'] ?? '')),
            'category' => trim((string) ($_POST['pillar_category'] ?? '')),
            'subcategory' => trim((string) ($_POST['pillar_subcategory'] ?? '')),
            'keyword' => trim((string) ($_POST['pillar_keyword'] ?? '')),
            'min_datascore' => max(0, min(100, (int) ($_POST['pillar_min_datascore'] ?? 60))),
            'active' => !empty($_POST['pillar_active']),
            'updated_at' => date('c'),
        ];

        $updated = false;
        foreach ($pillars as $i => $p) {
            if (($p['slug'] ?? '') === $slug) {
                $pillars[$i] = $entry;
                $updated = true;
                break;
            }
        }
        if (!$updated) {
            $pillars[] = $entry;
        }

        file_put_contents($pillarsFile, json_encode(array_values($pillars), JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
        Show::msg("Page pilier /{$slug} enregistrée.", 'success');
        $this->core->redirect($this->router->generate('seo-admin-home'));
    }

    public function deletePillar()
    {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            Show::msg("Session expirée ou jeton de sécurité invalide.", 'error');
            return $this->home();
        }
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('seo:admin'), $ctx)) {
            return $this->home();
        }
        $slug = trim((string) ($_POST['pillar_slug'] ?? ''), '/');
        $pillarsFile = (defined('DATA_PLUGIN') ? DATA_PLUGIN : (ROOT . 'data/plugin/')) . 'SearchUi/pillar_pages.json';
        if ($slug !== '' && is_file($pillarsFile)) {
            $pillars = json_decode((string) @file_get_contents($pillarsFile), true);
            if (is_array($pillars)) {
                $pillars = array_values(array_filter($pillars, static fn ($p) => ($p['slug'] ?? '') !== $slug));
                file_put_contents($pillarsFile, json_encode($pillars, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
                Show::msg("Page pilier /{$slug} supprimée.", 'success');
            }
        }
        $this->core->redirect($this->router->generate('seo-admin-home'));
    }

    protected function seoSavePositionMenu($position) {
        // Positionnement géré dynamiquement par les hooks selon la valeur en configuration
    }
}