<?php

namespace ProRdv\Hooks;

use ProRdv\Services\RdvService;

defined('ROOT') or exit('Access denied!');

class ProRdvHooks
{
    /**
     * Hook poi:detail-actions
     * Injecte les boutons d'administration / gestion RDV sur la fiche POI :
     * - Pour le Pro/Propriétaire : Mon Agenda RDV
     * - Pour l'Admin : (A) Gérer RDV
     * (Le bouton visiteur "Prendre RDV" est affiché dans l'onglet dédié via poi:detail-tabs)
     */
    public static function onPoiDetailActions($params): string
    {
        $poi = $params['poi'] ?? null;
        if (!$poi) return '';

        $poiId = is_array($poi) ? ($poi['id'] ?? 0) : (property_exists($poi, 'id') ? $poi->id : 0);
        if (!$poiId) return '';

        $isAdmin = !empty($params['is_admin']);
        $isOwner = !empty($params['is_owner']);

        $service = RdvService::getInstance();
        $commerce = $service->getCommerceByPoiId((int)$poiId);

        // Si aucun commerce RDV n'est associé à ce POI ou s'il est inactif, ne rien afficher
        if (!$commerce || empty($commerce['is_active'])) {
            return '';
        }

        $html = '';

        // 1. Bouton Propriétaire / Pro "Mon Agenda RDV"
        if ($isOwner) {
            $html .= '<a href="/pro/rdv?poi_id=' . $poiId . '" class="button-search button rdv-pro-btn" title="Consulter mon agenda et mes rendez-vous">'
                   . '<i class="fa-solid fa-calendar-days"></i> <span class="button-text">Mon Agenda RDV</span>'
                   . '</a>';
        }

        // 2. Bouton Admin "(A) Gérer RDV"
        if ($isAdmin && !$isOwner) {
            $html .= '<a href="/admin/prordv/commerce/' . $commerce['id'] . '" class="button-search button rdv-admin-btn" title="Superviser les rendez-vous de ce commerce">'
                   . '<i class="fa-solid fa-calendar-week"></i> <span class="button-text">(A) Gérer RDV</span>'
                   . '</a>';
        }

        return $html;
    }

    /**
     * Hook poi:detail-tabs — Ajoute l'onglet Prendre RDV dans la navigation de la fiche
     */
    public static function onPoiDetailTabs($poi): string
    {
        if (!$poi) return '';
        $poiId = is_array($poi) ? ($poi['id'] ?? 0) : (property_exists($poi, 'id') ? $poi->id : 0);
        if (!$poiId) return '';

        $service = RdvService::getInstance();
        $commerce = $service->getCommerceByPoiId((int)$poiId);
        if (!$commerce || empty($commerce['is_active'])) return '';

        return '<button type="button" class="detail-tab-button" role="tab" aria-selected="false" data-tab="rendez-vous">'
             . '<i class="fa-solid fa-calendar-check"></i> <span>Prendre RDV</span>'
             . '</button>';
    }

    /**
     * Hook poi:detail-tab-content — Injecte le widget de prise de RDV dans la fiche
     */
    public static function onPoiDetailTabContent($poi): string
    {
        if (!$poi) return '';
        $poiId = is_array($poi) ? ($poi['id'] ?? 0) : (property_exists($poi, 'id') ? $poi->id : 0);
        if (!$poiId) return '';

        $service = RdvService::getInstance();
        $commerce = $service->getCommerceByPoiId((int)$poiId);
        if (!$commerce || empty($commerce['is_active'])) return '';

        $prestas = $service->getPrestations((int)$commerce['id']);
        $html = '<div class="detail-tab-pane" id="tab-rendez-vous" role="tabpanel">'
              . '<section class="detail-section">'
              . '<div class="header-section-detail"><h2><i class="fa-solid fa-calendar-check"></i> Prendre rendez-vous chez ' . htmlspecialchars($commerce['nom']) . '</h2></div>'
              . '<p style="color: var(--mu-muted-color); margin-bottom: 18px;">Choisissez une prestation pour consulter les créneaux disponibles en direct :</p>'
              . '<div style="display:flex;flex-wrap:wrap;gap:10px;margin-bottom:20px;">';

        foreach ($prestas as $p) {
            $prix = $p['prix'] !== null ? ' • ' . (float)$p['prix'] . ' €' : '';
            $html .= '<a href="/rdv/' . htmlspecialchars($commerce['slug']) . '?p=' . $p['id'] . '" class="button primary">'
                   . htmlspecialchars($p['nom']) . ' (' . $p['duree_min'] . ' min' . $prix . ')'
                   . '</a>';
        }

        $html .= '</div>'
               . '<p><a href="/rdv/' . htmlspecialchars($commerce['slug']) . '" class="button outline">Ouvrir le module complet de réservation &rarr;</a></p>'
               . '</section>'
               . '</div>';

        return $html;
    }

    /**
     * Hook user:avatar-menu — Injecte un lien vers l'agenda Pro dans le menu avatar utilisateur
     */
    public static function onUserAvatarMenu($data): array
    {
        if (!is_array($data)) {
            $data = ['items' => []];
        }
        if (!isset($data['items']) || !is_array($data['items'])) {
            $data['items'] = [];
        }

        // Quand BusinessDashboard (Espace Pro) est actif, l'accès RDV est centralisé dans /espace-pro
        if (class_exists('\\Core\\Plugin\\PluginsManager') && method_exists('\\Core\\Plugin\\PluginsManager', 'isActivePlugin') && \Core\Plugin\PluginsManager::isActivePlugin('BusinessDashboard')) {
            return $data;
        }

        $currentUser = \Core\Auth\CurrentUser::get();
        if (!$currentUser || !$currentUser->isLogged()) {
            return $data;
        }

        // Si l'utilisateur est admin ou possède un commerce avec RDV activé
        $isAdmin = (defined('ADMIN_MODE') && ADMIN_MODE)
            || (defined('IS_ADMIN') && IS_ADMIN)
            || (method_exists($currentUser, 'hasRole') && $currentUser->hasRole('admin'))
            || ((int)($currentUser->attributes['group_id'] ?? 0) === 1);
        if (!$isAdmin && class_exists('\\Core\\Navigation\\AccessPolicyEvaluator') && class_exists('\\Core\\Auth\\UsersManager')) {
            $realUser = \Core\Auth\UsersManager::getCurrentUser();
            if ($realUser !== null) {
                $isAdmin = \Core\Navigation\AccessPolicyEvaluator::getInstance()->isAdmin(new \Core\Navigation\ConditionContext($realUser));
            }
        }
        
        $hasActiveCommerce = false;
        $service = RdvService::getInstance();
        $userId = method_exists($currentUser, 'id') ? $currentUser->id() : (isset($currentUser->id) ? $currentUser->id : null);
        if ($userId) {
            $commerce = $service->getCommerceByUserId((int)$userId);
            if ($commerce && !empty($commerce['is_active'])) {
                $hasActiveCommerce = true;
            }
        }

        // Le lien n'apparaît QUE si le pro a un commerce activé, ou si admin
        if ($hasActiveCommerce || $isAdmin) {
            $data['items'][] = [
                'label' => 'Mon Agenda Pro (RDV)',
                'url'   => '/pro/rdv',
                'icon'  => 'fa-solid fa-calendar-days',
                'class' => 'avatar-menu-item rdv-pro-link',
                'order' => 88
            ];
        }

        return $data;
    }
}
