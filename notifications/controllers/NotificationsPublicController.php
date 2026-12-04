<?php

namespace Notifications\Controllers;

use Core\Controllers\PublicController;
use Core\Responses\PublicResponse;
use Core\Responses\ApiResponse;
use Core\Responses\RedirectResponse;
use Core\Auth\UsersManager;
use Utils\Show;
use Core\Security\Csrf;

defined('ROOT') or exit('Access denied!');

class NotificationsPublicController extends PublicController
{
    private function resolveUserId(): string
    {
        $user = $this->user ?: UsersManager::getCurrentUser();
        if (!$user) {
            return '';
        }
        return trim((string) ($user->id ?? ($user->attributes['id'] ?? '')));
    }

    /**
     * Liste les notifications de l'utilisateur
     */
    public function list()
    {
        $user = $this->user ?: UsersManager::getCurrentUser();
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($user);
        if (!$user || !$evaluator->canAccess(new \Core\Navigation\GenericResource('notifications:access'), $ctx)) {
            Show::msg('Vous devez être connecté pour consulter vos notifications.', 'error');
            return new RedirectResponse($this->router->generate('login') ?: '/users/login');
        }

        $userId = $this->resolveUserId();

        require_once PLUGINS . 'notifications/entities/NotificationManager.php';
        $manager = new \Notifications\Entities\NotificationManager();

        $notifications = $manager->getUserNotifications($userId);
        $unreadCount = $manager->getUnreadCount($userId);

        $response = new PublicResponse();
        $response->hidePageTitle(true);
        $tpl = $response->createPluginTemplate('notifications', 'list');

        $tpl->set('notifications', $notifications);
        $tpl->set('unreadCount', $unreadCount);
        $tpl->set('csrfToken', Csrf::token());

        $response->setTitle('Mes Notifications');
        $response->addTemplate($tpl);
        return $response;
    }

    /**
     * Affiche le détail d'une notification
     */
    public function view($id = null)
    {
        $user = $this->user ?: UsersManager::getCurrentUser();
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($user);
        if (!$user || !$evaluator->canAccess(new \Core\Navigation\GenericResource('notifications:access'), $ctx)) {
            Show::msg('Vous devez être connecté pour consulter vos notifications.', 'error');
            return new RedirectResponse($this->router->generate('login') ?: '/users/login');
        }

        $userId = $this->resolveUserId();
        $notificationId = trim(rawurldecode((string) ($id ?? '')));

        require_once PLUGINS . 'notifications/entities/NotificationManager.php';
        $manager = new \Notifications\Entities\NotificationManager();

        $notification = $manager->getNotification($notificationId, $userId);
        if (!$notification) {
            Show::msg('Notification introuvable.', 'error');
            return new RedirectResponse('/notifications');
        }

        // Marquer automatiquement comme lue lors de la consultation
        if (empty($notification['is_read'])) {
            $manager->markAsRead($notificationId, $userId);
            $notification['is_read'] = 1;
        }

        $response = new PublicResponse();
        $response->hidePageTitle(true);
        $tpl = $response->createPluginTemplate('notifications', 'detail');
        $tpl->set('notification', $notification);
        $tpl->set('csrfToken', Csrf::token());

        $response->setTitle($notification['title'] ?? 'Détail de la notification');
        $response->addTemplate($tpl);
        return $response;
    }

    /**
     * Marque une notification comme lue
     */
    public function markRead($id = null)
    {
        $user = $this->user ?: UsersManager::getCurrentUser();
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($user);
        if (!$user || !$evaluator->canAccess(new \Core\Navigation\GenericResource('notifications:access'), $ctx)) {
            return new ApiResponse(['success' => false, 'error' => 'Not authorized'], 403);
        }

        $notificationId = trim(rawurldecode((string) ($id ?? $_POST['id'] ?? '')));
        $token = $_POST['token'] ?? $_POST['_csrf'] ?? null;

        if (!Csrf::validate($token, false)) {
            return new ApiResponse(['success' => false, 'error' => 'Invalid CSRF token'], 403);
        }

        require_once PLUGINS . 'notifications/entities/NotificationManager.php';
        $manager = new \Notifications\Entities\NotificationManager();

        $success = $manager->markAsRead($notificationId, $this->resolveUserId());
        return new ApiResponse(['success' => $success]);
    }

    /**
     * Marque toutes les notifications comme lues
     */
    public function markAllAsRead()
    {
        $user = $this->user ?: UsersManager::getCurrentUser();
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($user);
        $isAjax = !empty($_SERVER['HTTP_X_REQUESTED_WITH']) && strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) === 'xmlhttprequest';

        if (!$user || !$evaluator->canAccess(new \Core\Navigation\GenericResource('notifications:access'), $ctx)) {
            if ($isAjax) {
                return new ApiResponse(['success' => false, 'error' => 'Not authorized'], 403);
            }
            return new RedirectResponse($this->router->generate('login') ?: '/users/login');
        }

        $token = $_POST['token'] ?? $_POST['_csrf'] ?? null;
        if (!Csrf::validate($token, false)) {
            if ($isAjax) {
                return new ApiResponse(['success' => false, 'error' => 'Invalid CSRF token'], 403);
            }
            Show::msg('Token invalide.', 'error');
            return new RedirectResponse('/notifications');
        }

        require_once PLUGINS . 'notifications/entities/NotificationManager.php';
        $manager = new \Notifications\Entities\NotificationManager();
        $manager->markAllAsRead($this->resolveUserId());

        if ($isAjax) {
            return new ApiResponse(['success' => true]);
        }
        Show::msg('Toutes les notifications ont été marquées comme lues.', 'success');
        return new RedirectResponse('/notifications');
    }
}
