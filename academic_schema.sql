-- =====================================================================
-- DATABASE SCHEMA - ACADEMIC EDITION
-- =====================================================================
-- This script creates a simple database table for the Recommendation
-- Application. It stores basic game information and categorical tags.

CREATE DATABASE IF NOT EXISTS game_recommender;
USE game_recommender;

-- Create the core games table
CREATE TABLE IF NOT EXISTS games (
    id INT AUTO_INCREMENT PRIMARY KEY,     -- Unique identifier for each game
    title VARCHAR(255) NOT NULL,           -- The name of the game
    genre VARCHAR(100),                    -- Primary category (e.g., RPG, Shooter)
    tags TEXT,                             -- Comma-separated descriptive words
    rating DECIMAL(3, 2)                   -- Average user score (e.g., 4.5)
);

-- Insert sample data to populate the application
INSERT INTO games (title, genre, tags, rating) VALUES
('The Witcher 3: Wild Hunt', 'RPG', 'Story, Fantasy, Open World, Mature', 4.9),
('Cyberpunk 2077', 'RPG', 'Sci-Fi, Shooter, Open World', 4.0),
('Minecraft', 'Sandbox', 'Building, Survival, Co-op, Procedural', 4.8),
('Call of Duty', 'Shooter', 'FPS, Multiplayer, Fast, Military', 4.2),
('Stardew Valley', 'Simulation', 'Farming, Relaxing, 2D, Indie', 4.9),
('Elden Ring', 'RPG', 'Dark Fantasy, Difficult, Open World', 4.8),
('Hades', 'Roguelike', 'Action, Mythology, Fast-Paced', 4.8);
