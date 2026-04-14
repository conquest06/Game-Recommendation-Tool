-- Database schema for Game Recommendation Web Application

CREATE DATABASE IF NOT EXISTS game_recommender;
USE game_recommender;

-- Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    preferences TEXT, -- JSON string of favored genres/tags or comma separated
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Games Table
CREATE TABLE IF NOT EXISTS games (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    platform VARCHAR(100),
    rating DECIMAL(3, 2), -- average rating e.g. 4.50
    year INT,
    tags TEXT,
    image_url TEXT
);

-- User Ratings Table
CREATE TABLE IF NOT EXISTS user_ratings (
    user_id INT,
    game_id INT,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    rated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, game_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
);

-- Insert Sample Data
-- Ignore if already populated
INSERT IGNORE INTO games (id, title, genre, platform, rating, year, tags, image_url) VALUES 
(1, 'The Witcher 3: Wild Hunt', 'RPG', 'PC, PS4, Xbox', 4.9, 2015, 'Story-Rich, Open World, Fantasy', 'https://cdn.cloudflare.steamstatic.com/steam/apps/292030/header.jpg'),
(2, 'Cyberpunk 2077', 'RPG', 'PC, PS5, Xbox Series', 4.0, 2020, 'Sci-Fi, Open World, Shooter', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1091500/header.jpg'),
(3, 'Hades', 'Roguelike', 'PC, Switch', 4.8, 2020, 'Action, Indie, Great Soundtrack', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1145360/header.jpg'),
(4, 'Stardew Valley', 'Simulation', 'PC, Switch, Mobile', 4.9, 2016, 'Farming, Relaxing, Multiplayer', 'https://cdn.cloudflare.steamstatic.com/steam/apps/413150/header.jpg'),
(5, 'Elden Ring', 'RPG', 'PC, PS5, Xbox Series', 4.8, 2022, 'Souls-like, Dark Fantasy, Difficult', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1245620/header.jpg'),
(6, 'Portal 2', 'Puzzle', 'PC', 4.9, 2011, 'Co-op, Sci-Fi, Logic', 'https://cdn.cloudflare.steamstatic.com/steam/apps/620/header.jpg'),
(7, 'Doom Eternal', 'Shooter', 'PC, PS4, Xbox', 4.8, 2020, 'Action, Fast-Paced, Gore', 'https://cdn.cloudflare.steamstatic.com/steam/apps/782330/header.jpg'),
(8, 'Baldur''s Gate 3', 'RPG', 'PC, PS5', 4.9, 2023, 'Choices Matter, Turn-Based, Fantasy', 'https://cdn.cloudflare.steamstatic.com/steam/apps/1086940/header.jpg'),
(9, 'Hollow Knight', 'Metroidvania', 'PC, Switch', 4.8, 2017, 'Indie, 2D, Difficult', 'https://cdn.cloudflare.steamstatic.com/steam/apps/367520/header.jpg'),
(10, 'Celeste', 'Platformer', 'PC, Switch', 4.7, 2018, 'Indie, Hardcore, Story', 'https://cdn.cloudflare.steamstatic.com/steam/apps/504230/header.jpg');
