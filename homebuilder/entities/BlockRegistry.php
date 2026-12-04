<?php
namespace Homebuilder\Entities;

defined('ROOT') or exit('Access denied!');

/**
 * Registre centralisé des types de blocs dynamiques pour HomeBuilder.
 */
class BlockRegistry
{
    private static ?self $instance = null;
    /** @var array<string, BlockProviderInterface> */
    private array $providers = [];
    private bool $initialized = false;

    private function __construct() {}

    public static function getInstance(): self
    {
        if (self::$instance === null) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    /**
     * Enregistre un fournisseur de bloc.
     */
    public function register(BlockProviderInterface $provider): void
    {
        $this->providers[$provider->getType()] = $provider;
    }

    /**
     * Vérifie si un type de bloc est enregistré.
     */
    public function has(string $type): bool
    {
        $this->init();
        return isset($this->providers[$type]);
    }

    /**
     * Récupère un fournisseur de bloc par son identifiant de type.
     */
    public function get(string $type): ?BlockProviderInterface
    {
        $this->init();
        return $this->providers[$type] ?? null;
    }

    /**
     * Retourne l'ensemble des blocs enregistrés.
     * @return array<string, BlockProviderInterface>
     */
    public function getAll(): array
    {
        $this->init();
        return $this->providers;
    }

    /**
     * Initialise et déclenche le hook d'enregistrement externe auprès du Core.
     */
    private function init(): void
    {
        if ($this->initialized) {
            return;
        }
        $this->initialized = true;

        if (class_exists('\\Core\\Plugin\\PluginsManager')) {
            $pluginsManager = \Core\Plugin\PluginsManager::getInstance();
            if ($pluginsManager) {
                foreach ($pluginsManager->getPlugins() as $plugin) {
                    if ($plugin && !empty($plugin->getConfigVal('activate'))) {
                        $name = $plugin->getName();
                        $mainFile = defined('PLUGINS') ? (PLUGINS . $name . DIRECTORY_SEPARATOR . $name . '.php') : '';
                        if ($mainFile && file_exists($mainFile)) {
                            require_once $mainFile;
                        }
                    }
                }
            }
        }

        if (class_exists('\\Core\\Core')) {
            \Core\Core::getInstance()->callHook('homebuilder:register-blocks', $this);
        }
    }
}

