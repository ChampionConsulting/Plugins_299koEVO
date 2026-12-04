{# Template détail notification #}

<div class="notifications-container notif-detail-container">
    <div class="notifications-header notif-detail-header">
        <a href="/notifications" class="notif-back-link">
            <i class="fa-solid fa-arrow-left"></i> Retour aux notifications
        </a>
        <div class="notif-detail-title-row">
            <h1>{{notification.title}}</h1>
            <div class="notif-header-meta">
                <span class="notif-source">{{notification.source_plugin}}</span>
                {% if notification.created_at %}
                    <span class="notif-time">{{notification.created_at|date("d/m/Y H:i")}}</span>
                {% endif %}
            </div>
        </div>
    </div>

    <div class="notification notif-detail-card">
        <div class="notif-detail-body">
            {% if notification.message %}
                <div class="notif-full-message">{{notification.message}}</div>
            {% else %}
                <p class="notif-empty-message">Aucun message textuel supplémentaire pour cette notification.</p>
            {% endif %}

            {% if notification.link_url %}
                <div class="notif-detail-actions">
                    <a href="{{notification.link_url}}" class="button primary">
                        <i class="fa-solid fa-arrow-up-right-from-square"></i>
                        {% if notification.link_url == '/admin' or notification.link_url == '/admin/' %}
                            Accéder à l'Administration
                        {% else %}
                            Ouvrir le lien associé
                        {% endif %}
                    </a>
                </div>
            {% endif %}
        </div>
    </div>
</div>
