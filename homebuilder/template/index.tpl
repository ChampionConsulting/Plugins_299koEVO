{# Page d'accueil personnalisable #}

<div class="homepage-container">
    {% IF blocks %}
        {% FOR block IN blocks %}
            {{ block.render() }}
        {% ENDFOR %}
    {% ELSE %}
        <div class="homepage-empty">
            <h1>Bienvenue sur notre site</h1>
            <p>Cette page d'accueil peut être entièrement personnalisée depuis l'administration.</p>
            <p>Connectez-vous à l'administration pour ajouter des blocs de contenu.</p>
        </div>
    {% ENDIF %}
</div>
