<?php

namespace Game\Entities;

use Core\Storage\JsonActiveRecord;

defined('ROOT') or exit('Access denied!');

class GameScore extends JsonActiveRecord
{
    protected static string $tableName = 'game_scores';
    protected static string $filePath = DATA_PLUGIN . 'game/scores.json';
    protected static string $primaryKey = 'id';

    public function __construct(array $attributes = [])
    {
        parent::__construct($attributes);
    }

    public function getId(): int|string
    {
        return $this->attributes['id'] ?? 0;
    }

    public function getGame(): string
    {
        return (string) ($this->attributes['game'] ?? 'tetris');
    }

    public function getPlayerToken(): string
    {
        return (string) ($this->attributes['player_token'] ?? '');
    }

    public function getPlayerName(): string
    {
        return (string) ($this->attributes['player_name'] ?? 'ANON');
    }

    public function getScore(): int
    {
        return (int) ($this->attributes['score'] ?? 0);
    }

    public function getLines(): int
    {
        return (int) ($this->attributes['lines'] ?? 0);
    }

    public function getLevel(): int
    {
        return (int) ($this->attributes['level'] ?? 0);
    }

    public function getPalette(): string
    {
        return (string) ($this->attributes['palette'] ?? 'gbc_color');
    }

    public function getCreatedAt(): string
    {
        return (string) ($this->attributes['created_at'] ?? date('Y-m-d H:i:s'));
    }

    /**
     * Récupère le Top général (Hall of Fame) pour un jeu spécifique
     *
     * @param string $game
     * @param int $limit
     * @return array
     */
    public static function getTopScores(string $game = 'tetris', int $limit = 10): array
    {
        try {
            $all = self::all();
            $filtered = array_filter($all, function ($item) use ($game) {
                return $item->getGame() === $game;
            });
            usort($filtered, function ($a, $b) {
                return $b->getScore() <=> $a->getScore();
            });
            return array_slice($filtered, 0, $limit);
        } catch (\Throwable $e) {
            return [];
        }
    }

    /**
     * Récupère les meilleurs scores du jour pour un jeu spécifique
     *
     * @param string $game
     * @param int $limit
     * @return array
     */
    public static function getTodayTop(string $game = 'tetris', int $limit = 10): array
    {
        try {
            $today = date('Y-m-d');
            $all = self::all();
            $filtered = array_filter($all, function ($item) use ($game, $today) {
                return $item->getGame() === $game && str_starts_with($item->getCreatedAt(), $today);
            });
            usort($filtered, function ($a, $b) {
                return $b->getScore() <=> $a->getScore();
            });
            return array_slice($filtered, 0, $limit);
        } catch (\Throwable $e) {
            return [];
        }
    }

    /**
     * Récupère les meilleurs scores d'un joueur pour un jeu spécifique
     *
     * @param string $token
     * @param string $game
     * @param int $limit
     * @return array
     */
    public static function getPlayerScores(string $token, string $game = 'tetris', int $limit = 5): array
    {
        if (empty($token)) {
            return [];
        }
        try {
            $all = self::all();
            $playerScores = array_filter($all, function ($item) use ($token, $game) {
                return $item->getPlayerToken() === $token && $item->getGame() === $game;
            });
            usort($playerScores, function ($a, $b) {
                return $b->getScore() <=> $a->getScore();
            });
            return array_slice($playerScores, 0, $limit);
        } catch (\Throwable $e) {
            return [];
        }
    }

    /**
     * Statistiques globales ou par jeu
     *
     * @param string|null $game
     * @return array
     */
    public static function getStats(?string $game = null): array
    {
        try {
            $all = self::all();
            if ($game !== null && $game !== 'all') {
                $all = array_filter($all, function ($item) use ($game) {
                    return $item->getGame() === $game;
                });
            }

            usort($all, function ($a, $b) {
                return $b->getScore() <=> $a->getScore();
            });

            $totalGames = count($all);
            $highScore = !empty($all) ? $all[0]->getScore() : 0;
            $uniquePlayers = count(array_unique(array_map(function ($s) {
                return $s->getPlayerToken();
            }, $all)));

            return [
                'total_games' => $totalGames,
                'high_score' => $highScore,
                'unique_players' => $uniquePlayers
            ];
        } catch (\Throwable $e) {
            return ['total_games' => 0, 'high_score' => 0, 'unique_players' => 0];
        }
    }
}
