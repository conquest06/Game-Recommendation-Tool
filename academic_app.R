# =====================================================================
# GAME RECOMMENDATION SYSTEM - ACADEMIC EDITION
# =====================================================================
# This is a single-file Shiny application designed for clarity.
# It demonstrates Content-Based Filtering and Database Integration
# in a straight-forward, easily explainable manner.

# ----------------- 1. LOAD REQUIRED LIBRARIES -----------------
library(shiny)      # For building the web application interface
library(DBI)        # Standard Database Interface for R
library(RMariaDB)   # MySQL driver to connect to the database (if available)

# ----------------- 2. DATASET / DATABASE SETUP -----------------
# We use a fallback function. If MySQL fails (wrong password or not running),
# the app automatically falls back to an internal dataset so it never crashes!

get_game_data <- function() {
  # Try to connect to MySQL
  con <- tryCatch({
    dbConnect(RMariaDB::MariaDB(), host="127.0.0.1", port=3306, user="root", password="password", dbname="game_recommender")
  }, error = function(e) {
    return(NULL) # Return NULL if connection fails
  })
  
  if (!is.null(con)) {
    # If connection successful, pull games and close connection
    games <- dbGetQuery(con, "SELECT id, title, genre, tags, rating FROM games")
    dbDisconnect(con)
    return(games)
  } else {
    # FALLBACK DATASET: Used if MySQL is offline.
    return(data.frame(
      id = 1:5,
      title = c("The Witcher 3", "Cyberpunk 2077", "Minecraft", "Call of Duty", "Stardew Valley"),
      genre = c("RPG", "RPG", "Sandbox", "Shooter", "Simulation"),
      tags = c("Story, Fantasy, Open World", "Sci-Fi, Shooter, Open World", "Building, Survival", "FPS, Multiplayer, Fast", "Farming, Relaxing, 2D"),
      rating = c(4.9, 4.0, 4.8, 4.2, 4.9),
      stringsAsFactors = FALSE
    ))
  }
}

# ----------------- 3. RECOMMENDATION LOGIC -----------------
# This function demonstrates Content-Based Filtering.
# It matches the user's typed tags against the tags/genres of each game.

get_content_based_recommendations <- function(user_tags_input, games_df) {
  # 1. Clean the user's input (convert to lowercase and split by commas)
  # Example: "Shooter, Sci-Fi" -> c("shooter", "sci-fi")
  user_prefs <- tolower(strsplit(user_tags_input, "[, ]+")[[1]])
  user_prefs <- user_prefs[user_prefs != ""] # Remove empty spaces
  
  # 2. If the user typed nothing, just return top rated games
  if (length(user_prefs) == 0) {
    return(games_df[order(-games_df$rating), ])
  }
  
  # 3. Calculate a "Match Score" for every single game
  games_df$score <- sapply(1:nrow(games_df), function(i) {
    
    # Combine the game's genre and tags into one text block to search through
    game_text <- tolower(paste(games_df$genre[i], games_df$tags[i], sep = " "))
    
    # Count how many of the user's preferences appear in this game's text
    matches <- sapply(user_prefs, function(pref) grepl(pref, game_text, fixed = TRUE))
    return(sum(matches)) # Sum = Total Score
  })
  
  # 4. Filter out items with 0 score (no matches)
  matches_only <- games_df[games_df$score > 0, ]
  
  # 5. Sort matches by Score (highest first), then by Rating as a tie-breaker
  final_recs <- matches_only[order(-matches_only$score, -matches_only$rating), ]
  
  return(final_recs)
}


# =====================================================================
# FRONTEND UI (USER INTERFACE)
# =====================================================================
# Uses a simple Sidebar layout: Inputs on the left, Results on the right.

ui <- fluidPage(
  titlePanel("Content-Based Game Recommender"),
  
  sidebarLayout(
    sidebarPanel(
      h4("User Profile"),
      textInput("username", "Username", placeholder = "Enter your name"),
      
      # Where user enters testing keywords
      textInput("user_tags", "Favorite Genres / Tags", 
                placeholder = "e.g., RPG, Shooter, Fantasy"),
      helpText("Separate multiple tags with spaces or commas."),
      
      # The Submit trigger
      actionButton("btn_recommend", "Get Recommendations", class = "btn btn-primary")
    ),
    
    mainPanel(
      h3(textOutput("welcome_msg")),
      hr(),
      h4("Your Personalized Recommendations:"),
      # Display results in a simple Table format
      tableOutput("results_table") 
    )
  )
)

# =====================================================================
# BACKEND SERVER LOGIC
# =====================================================================
# Connects the UI inputs to the logic functions defined at the top.

server <- function(input, output, session) {
  
  # 1. We use an eventReactive block. This means the code inside ONLY 
  # runs when the user explicitly clicks the 'btn_recommend' button.
  recommendations <- eventReactive(input$btn_recommend, {
    
    # Get the data (from MySQL or Fallback)
    games <- get_game_data()
    
    # Run our String-Matching Content-Based filtering algorithm
    results <- get_content_based_recommendations(input$user_tags, games)
    
    # Clean up the format before showing to the user (exclude internal row 'id' and 'score')
    if (nrow(results) > 0) {
      formatted_results <- data.frame(
        Title = results$title,
        Genre = results$genre,
        Tags = results$tags,
        Rating = results$rating
      )
      return(formatted_results)
    } else {
      # Handle empty result edge case
      return(data.frame(Message = "No games matched your exact tags. Try different keywords!"))
    }
  })
  
  # 2. Render welcome message using the typed username
  output$welcome_msg <- renderText({
    req(input$btn_recommend) # Wait until button is clicked
    if (input$username == "") return("Results")
    paste("Results for", input$username, "!")
  })
  
  # 3. Render the dynamic table into the UI main panel
  output$results_table <- renderTable({
    recommendations()
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
}

# Run the application 
shinyApp(ui = ui, server = server)
