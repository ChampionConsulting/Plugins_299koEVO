{# Template liste notifications #}

<div class="notifications-container">
    <div class="notifications-header">
        <h1><i class="fa-solid fa-bell"></i> Mes Notifications</h1>
        <div class="notifications-header-actions">
            {% if unreadCount > 0 %}
                <span class="badge badge-error" id="unread-count">{{unreadCount}} non lue(s)</span>
                <form method="POST" action="/notifications/mark-all-read" class="notif-markall-form">
                    <input type="hidden" name="token" value="{{csrfToken}}" />
                    <button type="submit" class="btn-mark-all">Tout marquer comme lu</button>
                </form>
            {% endif %}
        </div>
    </div>

    {% if notifications %}
        <div class="notifications-list">
            {% for notif in notifications %}
            <div class="notification {% if notif.is_read == 0 %}unread{% endif %}" id="notif-{{notif.id}}">
                <div class="notif-source">{{notif.source_plugin}}</div>
                <div class="notif-content">
                    <strong><a href="/notifications/view/{{notif.id}}" class="notif-title-link">{{notif.title}}</a></strong>
                    {% if notif.message %}
                        <div class="notif-message-preview">{{notif.message}}</div>
                    {% endif %}
                    <div class="notif-actions">
                        <a href="/notifications/view/{{notif.id}}" class="notif-link">Lire la notification</a>
                        {% if notif.link_url %}
                            <a href="{{notif.link_url}}" class="notif-external-link">
                                {% if notif.link_url == '/admin' or notif.link_url == '/admin/' %}
                                    Aller au Dashboard <i class="fa-solid fa-arrow-up-right-from-square"></i>
                                {% else %}
                                    Ouvrir le lien associé <i class="fa-solid fa-arrow-up-right-from-square"></i>
                                {% endif %}
                            </a>
                        {% endif %}
                    </div>
                </div>
                <div class="notif-meta">
                    <span class="notif-time">{{ notif.created_at|date("d/m/Y H:i") }}</span>
                    {% if not notif.is_read %}
                        <button type="button" class="mark-read" data-id="{{notif.id}}" data-token="{{csrfToken}}">Marquer comme lu</button>
                    {% endif %}
                </div>
            </div>
            {% endfor %}
        </div>
    {% else %}
        <p class="no-notifications">Aucune notification pour le moment.</p>
    {% endif %}
</div>

<script>
document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('.mark-read').forEach(function(btn) {
        btn.addEventListener('click', function(e) {
            e.preventDefault();
            var id = this.dataset.id;
            var token = this.dataset.token;
            var card = document.getElementById('notif-' + id);

            if (card) {
                card.classList.remove('unread');
                this.remove();
                var badge = document.getElementById('unread-count');
                if (badge) {
                    var count = parseInt(badge.textContent, 10);
                    if (count > 0) {
                        count--;
                        badge.textContent = count + ' non lue(s)';
                        if (count === 0) badge.style.display = 'none';
                    }
                }
            }

            fetch('/notifications/mark-read/' + encodeURIComponent(id), {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: 'id=' + encodeURIComponent(id) + '&token=' + encodeURIComponent(token)
            })
            .then(function(response) { return response.json(); })
            .then(function(data) {
                if (!data.success) {
                    console.error('Erreur lors du marquage comme lu:', data.error);
                }
            })
            .catch(function(error) { console.error('Erreur:', error); });
        });
    });
});
</script>
