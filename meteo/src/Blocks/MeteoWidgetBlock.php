<?php

namespace Meteo\Blocks;

use Homebuilder\Entities\AbstractBlockProvider;
use Homebuilder\Entities\Block;
use Core\Plugin\PluginsManager;

defined('ROOT') or exit('Access denied!');

/**
 * Bloc HomeBuilder : Widget Météo & Prévisions locales
 */
class MeteoWidgetBlock extends AbstractBlockProvider
{
    public function getType(): string
    {
        return 'meteo_widget';
    }

    public function getLabel(): string
    {
        return 'Météo — Prévisions locales';
    }

    public function getIcon(): string
    {
        return 'cloud-sun';
    }

    public function getColor(): string
    {
        return '#0ea5e9';
    }

    public function getCategory(): string
    {
        return 'Vie Pratique & Services';
    }

    public function getDescription(): string
    {
        return 'Intègre le widget météo en temps réel (température, ressenti et prévisions) dans n\'importe quelle colonne ou section HomeBuilder.';
    }

    public function getDefaultSettings(): array
    {
        return [
            'title' => 'Météo locale',
            'show_forecast' => true,
            'cta_url' => '/meteo',
        ];
    }

    public function renderForm(Block $block): string
    {
        $opts = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) $opts['title'], ENT_QUOTES, 'UTF-8');
        $checked = !empty($opts['show_forecast']) ? 'checked' : '';

        return <<<HTML
        <div class="hb-form-grid">
            <div class="hb-field">
                <label>Titre du bloc</label>
                <input type="text" name="options[title]" value="{$title}" />
            </div>
            <div class="hb-field">
                <label>
                    <input type="checkbox" name="options[show_forecast]" value="1" {$checked} />
                    Afficher les prévisions multi-jours
                </label>
            </div>
        </div>
        HTML;
    }

    public function render(Block $block): string
    {
        $settings = array_merge($this->getDefaultSettings(), $block->getSettings());
        $title = htmlspecialchars((string) ($settings['title'] ?: $block->getTitle() ?: 'Météo locale'), ENT_QUOTES, 'UTF-8');
        $showForecast = !empty($settings['show_forecast']) ? '1' : '0';

        $plugin = PluginsManager::getInstance()->getPlugin('meteo');
        $territory = \Core\Core::getInstance()->getTerritory();
        $fallbackCity = $territory['city'] !== '' ? $territory['city'] : 'Paris';
        $cfgCity = $plugin ? trim((string) ($plugin->getConfigVal('defaultCity') ?? '')) : '';
        $city = htmlspecialchars($cfgCity !== '' ? $cfgCity : $fallbackCity, ENT_QUOTES, 'UTF-8');
        $country = htmlspecialchars((string) ($plugin ? ($plugin->getConfigVal('defaultCountry') ?: 'FR') : 'FR'), ENT_QUOTES, 'UTF-8');
        $lat = htmlspecialchars((string) ($plugin ? ($plugin->getConfigVal('latitude') ?? '') : ''), ENT_QUOTES, 'UTF-8');
        $lon = htmlspecialchars((string) ($plugin ? ($plugin->getConfigVal('longitude') ?? '') : ''), ENT_QUOTES, 'UTF-8');
        $lang = htmlspecialchars((string) ($plugin ? ($plugin->getConfigVal('language') ?: 'fr') : 'fr'), ENT_QUOTES, 'UTF-8');
        $units = htmlspecialchars((string) ($plugin ? ($plugin->getConfigVal('units') ?: 'metric') : 'metric'), ENT_QUOTES, 'UTF-8');

        $router = \Core\Router\Router::getInstance();
        $apiCurrent = '/meteo/api/current';
        $apiForecast = '/meteo/api/forecast';
        try {
            $apiCurrent = $router->generate('meteo-api-current');
            $apiForecast = $router->generate('meteo-api-forecast');
        } catch (\Throwable $e) {}

        ob_start();
        ?>
        <section class="hb-plugin-block-card hb-meteo-block">
            <div class="hb-plugin-block-header">
                <div>
                    <h2><i class="fa-solid fa-cloud-sun"></i> <?= $title ?></h2>
                </div>
                <a href="/meteo" class="button secondary">
                    Prévisions complètes <i class="fa-solid fa-arrow-right"></i>
                </a>
            </div>
            <div class="meteo-widget"
                 data-current-url="<?= htmlspecialchars($apiCurrent, ENT_QUOTES, 'UTF-8') ?>"
                 data-forecast-url="<?= htmlspecialchars($apiForecast, ENT_QUOTES, 'UTF-8') ?>"
                 data-show-forecast="<?= $showForecast ?>"
                 data-default-city="<?= $city ?>"
                 data-default-country="<?= $country ?>"
                 data-latitude="<?= $lat ?>"
                 data-longitude="<?= $lon ?>"
                 data-language="<?= $lang ?>"
                 data-units="<?= $units ?>">
                <header class="meteo-widget__header">
                    <div class="meteo-widget__location" data-role="location"><?= $city ?>, <?= $country ?></div>
                </header>
                <div class="meteo-widget__current">
                    <div class="meteo-widget__temperature">
                        <span data-role="temperature">--°</span>
                        <div data-role="icon-container" class="weather-icon-container">
                            <div data-role="icon" class="meteo-widget__icon">🌤️</div>
                        </div>
                    </div>
                    <div class="meteo-widget__summary" data-role="description">Chargement de la météo...</div>
                </div>
                <?php if ($showForecast === '1'): ?>
                    <div class="meteo-widget__forecast" data-role="forecast"></div>
                <?php endif; ?>
            </div>
        </section>
        <?php
        return (string) ob_get_clean();
    }
}
