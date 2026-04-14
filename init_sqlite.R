library(DBI)
library(RSQLite)

# Remove old DB if exists to recreate schema with new columns
if(file.exists("game_recommender.sqlite")) {
  file.remove("game_recommender.sqlite")
}

con <- dbConnect(RSQLite::SQLite(), "game_recommender.sqlite")

dbExecute(con, "
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    preferences TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
")

dbExecute(con, "
CREATE TABLE games (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    platform VARCHAR(100),
    rating DECIMAL(3, 2),
    year INT,
    tags TEXT,
    image_url TEXT,
    trailer_url TEXT,
    description TEXT
);
")

dbExecute(con, "
CREATE TABLE user_ratings (
    user_id INT,
    game_id INT,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    rated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, game_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
);
")

# Seed enriched games
games_data <- data.frame(
  title = c('The Witcher 3: Wild Hunt', 'Cyberpunk 2077', 'Hades', 'Stardew Valley', 'Elden Ring', 'Portal 2', 'Doom Eternal', "Baldur's Gate 3", 'Hollow Knight', 'Celeste'),
  genre = c('RPG', 'RPG', 'Roguelike', 'Simulation', 'RPG', 'Puzzle', 'Shooter', 'RPG', 'Metroidvania', 'Platformer'),
  platform = c('PC, PS4, Xbox', 'PC, PS5, Xbox Series', 'PC, Switch', 'PC, Switch, Mobile', 'PC, PS5, Xbox Series', 'PC', 'PC, PS4, Xbox', 'PC, PS5', 'PC, Switch', 'PC, Switch'),
  rating = c(4.9, 4.0, 4.8, 4.9, 4.8, 4.9, 4.8, 4.9, 4.8, 4.7),
  year = c(2015, 2020, 2020, 2016, 2022, 2011, 2020, 2023, 2017, 2018),
  tags = c('Story-Rich, Open World, Fantasy', 'Sci-Fi, Open World, Shooter', 'Action, Indie, Great Soundtrack', 'Farming, Relaxing, Multiplayer', 'Souls-like, Dark Fantasy, Difficult', 'Co-op, Sci-Fi, Logic', 'Action, Fast-Paced, Gore', 'Choices Matter, Turn-Based, Fantasy', 'Indie, 2D, Difficult', 'Indie, Hardcore, Story'),
  image_url = c(
    'https://cdn.cloudflare.steamstatic.com/steam/apps/292030/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/1091500/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/1145360/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/413150/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/1245620/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/620/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/782330/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/1086940/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/367520/header.jpg', 
    'https://cdn.cloudflare.steamstatic.com/steam/apps/504230/header.jpg'
  ),
  trailer_url = c(
    "https://www.youtube.com/embed/c0i88t0Kacs",
    "https://www.youtube.com/embed/8X2kIfS6fb8",
    "https://www.youtube.com/embed/91t0ha9x0fA",
    "https://www.youtube.com/embed/ot7uXNQskO8",
    "https://www.youtube.com/embed/E3Huy2cdih0",
    "https://www.youtube.com/embed/mWWzgONDObI",
    "https://www.youtube.com/embed/CGfS_x0x81Y",
    "https://www.youtube.com/embed/1T22WMqReGY",
    "https://www.youtube.com/embed/UAO2urG23S4",
    "https://www.youtube.com/embed/iofqkz1m18c"
  ),
  description = c(
    "As Geralt of Rivia, explore a massive open world full of monsters, magic, and political intrigue.",
    "A gorgeous but gritty sci-fi RPG set in the metropolis of Night City.",
    "Defy the god of the dead as you hack and slash your way out of the Underworld.",
    "Inherit your grandfather's farm, build a life, and connect with the townsfolk.",
    "A vast punishing world designed by Hidetaka Miyazaki and George R. R. Martin.",
    "The legendary co-op puzzle game where you think with portals.",
    "Rip and tear your way through armies of demons using visceral fast-paced combat.",
    "A revolutionary RPG based on Dungeons & Dragons where every choice shapes the world.",
    "Explore a hauntingly beautiful ruined kingdom of insects and heroes.",
    "Help Madeline survive her inner demons on her journey to the top of Celeste Mountain."
  )
)

dbWriteTable(con, "games", games_data, append = TRUE, row.names = FALSE)
dbDisconnect(con)
