<?php

namespace Notifications\Entities;

defined('ROOT') or exit('Access denied!');

require_once __DIR__ . '/Notification.php';

class NotificationManager
{
    public function __construct()
    {
        // Le Storage s'en occupe via Notification::class
    }

    public static function sameUserId($a, $b): bool
    {
        $sa = trim((string) $a);
        $sb = trim((string) $b);
        return $sa !== '' && $sa !== '0' && $sa === $sb;
    }

    /**
     * Crée une ou plusieurs notifications en chunk
     */
    public function createBulk(array $notifications): int
    {
        if (empty($notifications)) {
            return 0;
        }

        $count = 0;
        Notification::beginTransaction();
        try {
            foreach ($notifications as $notifData) {
                $notif = new Notification($notifData);
                if ($notif->save()) {
                    $count++;
                    $uid = trim((string) ($notifData['user_id'] ?? ''));
                    if ($uid !== '' && $uid !== '0') {
                        $this->dispatchNotification(
                            $notifData['user_id'],
                            $notifData['type'],
                            $notifData['data']
                        );
                    }
                }
            }
            Notification::commit();
        } catch (\Throwable $e) {
            Notification::rollBack();
            \Core\Core::getInstance()->getLogger()->error("NotificationManager::createBulk - Erreur: " . $e->getMessage());
        }

        return $count;
    }

    /**
     * Crée une notification unique
     */
    public function create(
        $userId,
        string $type,
        string $sourcePlugin,
        array $data,
        ?string $externalId = null
    ): bool {
        if ($externalId !== null && $externalId !== '') {
            $candidates = Notification::query()
                ->where('external_id', '=', (string) $externalId)
                ->get();
            foreach ($candidates as $existing) {
                $eUid = $existing->attributes['user_id'] ?? $existing->user_id ?? '';
                if ((string) $userId === '0' ? ((string) $eUid === '0') : self::sameUserId($eUid, $userId)) {
                    return false;
                }
            }
        }

        $notif = new Notification([
            'user_id' => $userId,
            'type' => $type,
            'source_plugin' => $sourcePlugin,
            'data' => $data,
            'external_id' => $externalId,
            'created_at' => date('Y-m-d H:i:s'),
            'priority' => 1,
            'is_read' => false
        ]);
        return $notif->save();
    }

    /**
     * Dispatch la notification vers les canaux externes (Email, Push)
     */
    private function dispatchNotification($userId, string $type, array $data): void
    {
        $user = \Core\Auth\User::findPK($userId);
        if (!$user || !($user->attributes['allow_notifications'] ?? true)) {
            return;
        }

        if ($user->attributes['notif_email'] ?? false) {
            $this->sendEmailNotification($user, $type, $data);
        }

        if ($user->attributes['notif_push'] ?? false) {
            $this->sendPushNotification($user, $type, $data);
        }
    }

    public static function formatTitle(string $type, array $data): string
    {
        $key = (string) ($data['key'] ?? $type);
        $params = is_array($data['params'] ?? null) ? array_values($data['params']) : [];
        $translated = \Core\Lang::get($key, $params);
        if ($translated !== $key) {
            return $translated;
        }
        $fallback = (string) ($data['fallback_title'] ?? $data['title'] ?? $key);
        if (!empty($params) && strpos($fallback, '%') !== false) {
            $formatted = @vsprintf($fallback, $params);
            if (is_string($formatted) && $formatted !== '') {
                return $formatted;
            }
        }
        return $fallback;
    }

    private function sendEmailNotification($user, string $type, array $data): void
    {
        $core = \Core\Core::getInstance();
        $siteName = $core->getConfigVal('siteName');
        $to = $user->attributes['email'] ?? ($user->email ?? '');
        if (empty($to)) {
            return;
        }

        $title = self::formatTitle($type, $data);
        $username = $user->attributes['username'] ?? ($user->username() ?? '');
        $subject = "[$siteName] " . $title;
        $body = "Bonjour " . $username . ",\n\n" . $title . "\n\n";
        if (!empty($data['message'])) {
            $body .= $data['message'] . "\n\n";
        }

        if (!empty($data['url'])) {
            $siteUrl = rtrim((string) $core->getConfigVal('siteUrl'), '/');
            $url = (strpos($data['url'], 'http') === 0) ? $data['url'] : $siteUrl . '/' . ltrim($data['url'], '/');
            $body .= "Voir : " . $url . "\n\n";
        }

        $body .= "Cordialement,\nL'équipe " . $siteName;

        try {
            $host = parse_url((string) $core->getConfigVal('siteUrl'), PHP_URL_HOST) ?: ($_SERVER['SERVER_NAME'] ?? 'localhost');
            $host = preg_replace('/[^a-zA-Z0-9.-]/', '', (string) $host) ?: 'localhost';
            $from = 'noreply@' . $host;
            \Utils\Util::sendEmail($from, $from, $to, $subject, $body);
        } catch (\Exception $e) {
            $core->getLogger()->error("NotificationManager: Error sending email: " . $e->getMessage());
        }
    }

    private function sendPushNotification($user, string $type, array $data): void
    {
        // Logique de push simplifiée ou déléguée
    }

    public function getUserNotifications($userId, bool $onlyUnread = false, int $limit = 50): array
    {
        $uid = trim((string) $userId);
        if ($uid === '' || $uid === '0') {
            return [];
        }

        $results = Notification::query()
            ->orderBy('created_at', 'DESC')
            ->get();

        $output = [];
        foreach ($results as $notif) {
            $attrs = $notif->attributes;
            $rowUid = $attrs['user_id'] ?? $notif->user_id ?? '';
            if (!self::sameUserId($rowUid, $uid)) {
                continue;
            }
            $isRead = !empty($attrs['is_read']) || !empty($attrs['read_at']);
            if ($onlyUnread && $isRead) {
                continue;
            }
            $data = is_array($attrs['data'] ?? null) ? $attrs['data'] : [];
            $type = (string) ($attrs['type'] ?? '');
            $attrs['id']         = $attrs['id'] ?? ($notif->id ?? '');
            $attrs['is_read']    = $isRead ? 1 : 0;
            $attrs['read_at']    = $attrs['read_at'] ?? null;
            $attrs['created_at'] = $attrs['created_at'] ?? null;
            $attrs['title']      = self::formatTitle($type, $data);
            $attrs['message']    = (string) ($data['message'] ?? '');
            $attrs['link_url']   = (string) ($data['url'] ?? '');
            $output[] = $attrs;
            if (count($output) >= $limit) {
                break;
            }
        }
        return $output;
    }

    public function getNotification(int|string $notificationId, $userId): ?array
    {
        $nid = trim((string) $notificationId);
        $uid = trim((string) $userId);
        if ($nid === '' || $nid === '0' || $uid === '' || $uid === '0') {
            return null;
        }
        $notif = Notification::findPK($nid);
        if (!$notif || !self::sameUserId($notif->attributes['user_id'] ?? $notif->user_id ?? '', $uid)) {
            return null;
        }
        $attrs = $notif->attributes;
        $isRead = !empty($attrs['is_read']) || !empty($attrs['read_at']);
        $data = is_array($attrs['data'] ?? null) ? $attrs['data'] : [];
        $type = (string) ($attrs['type'] ?? '');
        $attrs['id']         = $attrs['id'] ?? ($notif->id ?? '');
        $attrs['is_read']    = $isRead ? 1 : 0;
        $attrs['read_at']    = $attrs['read_at'] ?? null;
        $attrs['created_at'] = $attrs['created_at'] ?? null;
        $attrs['title']      = self::formatTitle($type, $data);
        $attrs['message']    = (string) ($data['message'] ?? '');
        $attrs['link_url']   = (string) ($data['url'] ?? '');
        return $attrs;
    }

    public function getUnreadCount($userId): int
    {
        $uid = trim((string) $userId);
        if ($uid === '' || $uid === '0') {
            return 0;
        }
        $results = Notification::query()->get();
        $count = 0;
        foreach ($results as $notif) {
            $attrs = $notif->attributes;
            if (!self::sameUserId($attrs['user_id'] ?? $notif->user_id ?? '', $uid)) {
                continue;
            }
            if (empty($attrs['is_read']) && empty($attrs['read_at'])) {
                $count++;
            }
        }
        return $count;
    }

    public function markAsRead(int|string $notificationId, $userId): bool
    {
        $nid = trim((string) $notificationId);
        $uid = trim((string) $userId);
        if ($nid === '' || $nid === '0' || $uid === '' || $uid === '0') {
            return false;
        }
        $notif = Notification::findPK($nid);
        if ($notif && self::sameUserId($notif->attributes['user_id'] ?? $notif->user_id ?? '', $uid)) {
            $notif->is_read = true;
            $notif->read_at = date('Y-m-d H:i:s');
            return $notif->save();
        }
        return false;
    }

    public function markAllAsRead($userId): bool
    {
        $uid = trim((string) $userId);
        if ($uid === '' || $uid === '0') {
            return false;
        }
        $notifs = Notification::query()->get();
        Notification::beginTransaction();
        foreach ($notifs as $notif) {
            $attrs = $notif->attributes;
            if (!self::sameUserId($attrs['user_id'] ?? $notif->user_id ?? '', $uid)) {
                continue;
            }
            if (!empty($attrs['is_read']) && !empty($attrs['read_at'])) {
                continue;
            }
            $notif->is_read = true;
            $notif->read_at = date('Y-m-d H:i:s');
            $notif->save();
        }
        return Notification::commit();
    }

    /**
     * Marque les notifications comme lues via un ID externe
     */
    public function markAsReadByExternalId(int|string $userId, string $externalId): void
    {
        $uid = trim((string) $userId);
        if ($uid === '' || $uid === '0' || $externalId === '') {
            return;
        }
        $notifs = Notification::query()
            ->where('external_id', '=', $externalId)
            ->get();

        foreach ($notifs as $notif) {
            $attrs = $notif->attributes;
            if (!self::sameUserId($attrs['user_id'] ?? $notif->user_id ?? '', $uid)) {
                continue;
            }
            if (!empty($attrs['is_read'])) {
                continue;
            }
            $notif->is_read = true;
            $notif->read_at = date('Y-m-d H:i:s');
            $notif->save();
        }
    }
}
