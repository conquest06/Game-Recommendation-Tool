# app.R
library(shiny)
library(bslib)
library(shinyjs)
library(shinyWidgets)
library(shinycssloaders)
library(plotly)
source("R/db.R")
source("R/auth.R")
source("R/recommender.R")

# --- UI Helper Functions ---
render_game_card <- function(game) {
  tags$div(class = "col-12 col-md-6 col-lg-4 mb-4",
    tags$div(class = "game-card",
      onclick = sprintf("Shiny.setInputValue('view_game_details', %d, {priority: 'event'});", game$id),
      tags$div(class = "game-image-container",
        tags$img(src = game$image_url, class = "game-image", alt = game$title)
      ),
      tags$div(class = "game-info",
        tags$h4(class = "game-title", game$title),
        tags$div(class = "game-tags",
          tags$span(class = "badge", game$genre),
          tags$span(class = "badge", game$platform)
        ),
        tags$div(class = "game-footer",
          tags$span(class = "rating-badge",
            tags$i(class = "fas fa-star"),
            game$rating
          ),
          tags$button(class = "btn btn-sm btn-outline-light", "Details")
        )
      )
    )
  )
}

# --- Main UI ---
ui <- page_navbar(
  title = div(class = "brand-logo", tags$i(class="fas fa-gamepad me-2"), "GameNexus"),
  id = "nav",
  theme = bs_theme(version = 5),
  header = tagList(
    useShinyjs(),
    tags$head(
      tags$link(rel = "stylesheet", type = "text/css", href = "styles.css"),
      tags$link(rel = "stylesheet", href = "https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css")
    )
  ),
  
  # Inject Dark Mode toggler into navbar right side
  nav_spacer(),
  nav_item(input_dark_mode(id = "dark_mode", mode = "dark")),
  
  # --- Authentication Views ---
  nav_panel("Login", value = "login_tab",
    div(class = "auth-panel",
        h2(class = "auth-title", "Welcome Back"),
        textInput("login_user", "Username"),
        passwordInput("login_pass", "Password"),
        actionButton("btn_login", "Sign In", class = "btn btn-primary w-100 mt-3"),
        hr(class="my-4", style="border-color: rgba(255,255,255,0.1)"),
        p(class = "text-center text-muted mb-3", "Don't have an account?"),
        actionButton("btn_show_register", "Create Account", class = "btn btn-outline-light w-100")
    )
  ),
  
  nav_panel("Register", value = "register_tab",
    div(class = "auth-panel",
        h2(class = "auth-title", "Join Nexus"),
        textInput("reg_user", "Username"),
        passwordInput("reg_pass", "Password"),
        textInput("reg_prefs", "Favorite Tags (e.g. RPG, Shooter)"),
        actionButton("btn_register", "Register Account", class = "btn btn-primary w-100 mt-3"),
        hr(class="my-4", style="border-color: rgba(255,255,255,0.1)"),
        actionButton("btn_show_login", "Back to Login", class = "btn btn-outline-light w-100")
    )
  ),
  
  # --- App Views ---
  nav_panel("Home", value = "home_tab", icon = icon("home"),
    div(class = "hero-section",
      h1(class = "hero-title", "Discover Your Next Obsession"),
      p(class = "hero-subtitle", "Explore top-rated games curated for your platform and taste."),
      actionButton("btn_hero_explore", "Start Exploring", class = "btn btn-primary btn-lg mt-3")
    ),
    div(class = "container fade-in",
      h3(class = "mb-4", tags$i(class="fas fa-fire text-warning me-2"), "Trending Now"),
      uiOutput("featured_games_ui")
    )
  ),
  
  nav_panel("Explore", value = "explore_tab", icon = icon("search"),
    div(class = "container mt-5 fade-in",
      fluidRow(
        column(3,
          div(class = "filter-panel",
            h4(class="mb-4", "Filters"),
            searchInput(
              inputId = "search_term", 
              label = "Search by Title",
              placeholder = "e.g. Witcher...", 
              btnSearch = icon("search"), 
              btnReset = icon("remove"),
              width = "100%"
            ),
            pickerInput(
              "filter_genre", "Select Genre",
              choices = c("All", "RPG", "Shooter", "Puzzle", "Roguelike", "Simulation", "Metroidvania", "Platformer"),
              selected = "All",
              options = list(`style` = "btn-outline-light", `class` = "mb-2")
            ),
            pickerInput(
              "filter_platform", "Select Platform",
              choices = c("All", "PC", "Xbox", "PlayStation", "PSP", "Switch", "Mobile"),
              selected = "All",
              options = list(`style` = "btn-outline-light")
            )
          )
        ),
        column(9,
          withSpinner(uiOutput("explore_ui"), type = 8, color = "#3b82f6", size = 0.5)
        )
      )
    )
  ),
  
  nav_panel("For You", value = "recs_tab", icon = icon("magic"),
    div(class = "container mt-5 fade-in",
      div(class="d-flex justify-content-between align-items-center mb-4",
        h3(tags$i(class="fas fa-bolt text-warning me-2"), "Personalized Recommendations"),
        actionButton("btn_refresh_recs", "Refresh Matches", icon=icon("sync"), class="btn btn-outline-light btn-sm")
      ),
      p(class="text-muted mb-5", "Calculated using Hybrid Content & Collaborative Filtering based on your profile and ratings."),
      withSpinner(uiOutput("recommendations_ui"), type = 8, color = "#3b82f6")
    )
  ),
  
  nav_panel("Quick Rate", value = "quick_rate_tab", icon = icon("fire"),
     div(class = "container mt-5 fade-in",
        h3(class="text-center mb-4", "Train Your Algorithm"),
        uiOutput("quick_rate_ui")
     )
  ),
  
  nav_panel("Profile", value = "profile_tab", icon = icon("user"),
     div(class = "container mt-5 fade-in",
        fluidRow(
           column(4,
              div(class="profile-card",
                 h3(class="mb-1", textOutput("prof_user_name", inline=TRUE)),
                 p(class="text-muted", "Nexus Member"),
                 hr(class="my-4", style="border-color: rgba(255,255,255,0.1)"),
                 h5("Preferences Setup"),
                 textInput("edit_prefs", "Favorite Tags/Genres"),
                 actionButton("btn_save_prefs", "Update Profile", class="btn btn-primary w-100 mt-2"),
                 hr(class="my-4", style="border-color: rgba(255,255,255,0.1)"),
                 actionButton("btn_logout", "Disconnect", class = "btn btn-outline-danger w-100", icon=icon("sign-out-alt"))
              )
           ),
           column(8,
              fluidRow(
                column(6,
                   div(class="stat-box",
                     div(class="stat-value", textOutput("prof_total_ratings", inline=TRUE)),
                     div(class="stat-label", "Games Rated")
                   )
                ),
                column(6,
                   div(class="stat-box",
                     div(class="stat-value", textOutput("prof_avg_rating", inline=TRUE)),
                     div(class="stat-label", "Average Score Given")
                   )
                )
              ),
              div(class="mt-5 p-4" , style="background: var(--bg-secondary); border-radius: 20px; border: 1px solid var(--border-color);",
                h4("Your Genre Layout"),
                plotlyOutput("genre_pie_chart", height = "300px")
              )
           )
        )
     )
  ),
  
  # HIDDEN ADMIN PANEL
  nav_panel("Admin", value = "admin_tab", icon = icon("lock"),
     div(class = "container mt-5 fade-in",
        h3(class="text-danger mb-4", tags$i(class="fas fa-shield-alt me-2"), "Administrator Controls"),
        fluidRow(
          column(6,
            div(class="profile-card",
               h4("Add New Game Database Entry"),
               textInput("admin_title", "Title"),
               textInput("admin_genre", "Genre"),
               textInput("admin_platform", "Platform"),
               numericInput("admin_year", "Release Year", value=2024),
               textInput("admin_tags", "Tags"),
               textInput("admin_img", "Image URL"),
               textInput("admin_trailer", "Trailer URL (YouTube Embed)"),
               textAreaInput("admin_desc", "Description", rows=3),
               actionButton("btn_admin_add", "Publish to Database", class="btn btn-danger w-100 mt-3")
            )
          )
        )
     )
  )
)

# --- Server Logic ---
server <- function(input, output, session) {
  hideTab(inputId = "nav", target = "home_tab")
  hideTab(inputId = "nav", target = "explore_tab")
  hideTab(inputId = "nav", target = "recs_tab")
  hideTab(inputId = "nav", target = "profile_tab")
  hideTab(inputId = "nav", target = "quick_rate_tab")
  hideTab(inputId = "nav", target = "admin_tab")
  hideTab(inputId = "nav", target = "register_tab")
  
  user_session <- reactiveVal(NULL)
  recs_trigger <- reactiveVal(0)
  quick_rate_trigger <- reactiveVal(0)
  
  observeEvent(input$btn_show_register, {
    hideTab(inputId = "nav", target = "login_tab")
    showTab(inputId = "nav", target = "register_tab")
    updateTabsetPanel(session, "nav", selected = "register_tab")
  })
  
  observeEvent(input$btn_show_login, {
    hideTab(inputId = "nav", target = "register_tab")
    showTab(inputId = "nav", target = "login_tab")
    updateTabsetPanel(session, "nav", selected = "login_tab")
  })
  
  observeEvent(input$btn_hero_explore, {
    updateTabsetPanel(session, "nav", selected = "explore_tab")
  })
  
  # Auth
  observeEvent(input$btn_login, {
    req(input$login_user, input$login_pass)
    res <- login_user(input$login_user, input$login_pass)
    
    if(res$success) {
      user_session(res$user)
      hideTab(inputId = "nav", target = "login_tab")
      hideTab(inputId = "nav", target = "register_tab")
      showTab(inputId = "nav", target = "home_tab")
      showTab(inputId = "nav", target = "explore_tab")
      showTab(inputId = "nav", target = "recs_tab")
      showTab(inputId = "nav", target = "profile_tab")
      showTab(inputId = "nav", target = "quick_rate_tab")
      
      if (res$user$username == "admin") showTab(inputId = "nav", target = "admin_tab")
      
      updateTabsetPanel(session, "nav", selected = "home_tab")
      updateTextInput(session, "edit_prefs", value = res$user$preferences)
    } else {
      sendSweetAlert(session, title = "Login Failed", text = res$message, type = "error")
    }
  })
  
  observeEvent(input$btn_register, {
    req(input$reg_user, input$reg_pass)
    res <- register_user(input$reg_user, input$reg_pass, input$reg_prefs)
    if(res$success) {
      sendSweetAlert(session, title = "Welcome!", text = "Registration successful. Please log in.", type = "success")
      updateTextInput(session, "login_user", value = input$reg_user)
      hideTab(inputId = "nav", target = "register_tab")
      showTab(inputId = "nav", target = "login_tab")
      updateTabsetPanel(session, "nav", selected = "login_tab")
    } else {
      sendSweetAlert(session, title = "Error", text = res$message, type = "error")
    }
  })
  
  observeEvent(input$btn_logout, {
    user_session(NULL)
    hideTab(inputId = "nav", target = "home_tab")
    hideTab(inputId = "nav", target = "explore_tab")
    hideTab(inputId = "nav", target = "recs_tab")
    hideTab(inputId = "nav", target = "profile_tab")
    hideTab(inputId = "nav", target = "quick_rate_tab")
    hideTab(inputId = "nav", target = "admin_tab")
    showTab(inputId = "nav", target = "login_tab")
    updateTabsetPanel(session, "nav", selected = "login_tab")
  })
  
  # Explore (Live Reactive)
  explore_data <- reactive({
    games <- get_games()
    s_term <- input$search_term
    s_genre <- input$filter_genre
    s_platform <- input$filter_platform
    
    if (!is.null(s_term) && s_term != "") {
      games <- games[grepl(tolower(s_term), tolower(games$title)), ]
    }
    if (!is.null(s_genre) && s_genre != "All") {
      games <- games[grepl(tolower(s_genre), tolower(games$genre)), ]
    }
    if (!is.null(s_platform) && s_platform != "All") {
      if (s_platform == "PlayStation") {
         games <- games[grepl("ps4|ps5|playstation", tolower(games$platform)), ]
      } else {
         games <- games[grepl(tolower(s_platform), tolower(games$platform)), ]
      }
    }
    return(games)
  })
  
  output$featured_games_ui <- renderUI({
    games <- get_games()
    top_games <- head(games[order(-games$rating), ], 3)
    cards <- lapply(1:nrow(top_games), function(i) render_game_card(top_games[i, ]))
    tags$div(class = "row", cards)
  })
  
  output$explore_ui <- renderUI({
    games <- explore_data()
    if (nrow(games) == 0) return(h4("No matches found.", class="text-muted text-center mt-5"))
    cards <- lapply(1:nrow(games), function(i) render_game_card(games[i, ]))
    tags$div(class = "row", cards)
  })
  
  # Recommendations
  observeEvent(input$btn_refresh_recs, { recs_trigger(recs_trigger() + 1) })
  
  output$recommendations_ui <- renderUI({
    req(user_session())
    recs_trigger()
    Sys.sleep(0.5) 
    recs <- get_recommendations(user_session()$id, top_n = 6, method = "hybrid")
    if (nrow(recs) == 0) return(h4("Data warming up...", class="text-muted text-center mt-5"))
    cards <- lapply(1:nrow(recs), function(i) render_game_card(recs[i, ]))
    tags$div(class = "row", cards)
  })
  
  # Profile & Plotly Analytics
  observeEvent(input$btn_save_prefs, {
    req(user_session())
    update_user_preferences(user_session()$id, input$edit_prefs)
    u <- user_session(); u$preferences <- input$edit_prefs; user_session(u)
    sendSweetAlert(session, "Profile Updated", "Preferences saved.", "success")
    recs_trigger(recs_trigger() + 1)
  })
  
  output$prof_user_name <- renderText({ user_session()$username })
  output$prof_total_ratings <- renderText({ req(user_session()); nrow(get_user_ratings(user_session()$id)) })
  output$prof_avg_rating <- renderText({
    req(user_session())
    df <- get_user_ratings(user_session()$id)
    if (nrow(df) > 0) round(mean(df$rating), 1) else "-"
  })
  
  output$genre_pie_chart <- renderPlotly({
    req(user_session())
    ratings <- get_user_ratings(user_session()$id)
    if(nrow(ratings) == 0) return(plotly_empty() %>% layout(title = "No ratings yet"))
    
    games <- get_games()
    merged <- merge(ratings, games, by.x="game_id", by.y="id")
    
    # Check if we are in light or dark mode via JS or assume dark default
    bg_col <- "rgba(0,0,0,0)"
    font_col <- "#a1a1aa"
    
    counts <- as.data.frame(table(merged$genre))
    plot_ly(counts, labels = ~Var1, values = ~Freq, type = 'pie',
            textposition = 'inside', textinfo = 'label+percent',
            marker = list(colors = colorspace::rainbow_hcl(nrow(counts)))) %>%
      layout(paper_bgcolor=bg_col, plot_bgcolor=bg_col, 
             font = list(color = font_col), showlegend = FALSE, margin=list(l=20, r=20, t=20, b=20))
  })
  
  # Quick Rate Swiper
  output$quick_rate_ui <- renderUI({
    req(user_session())
    quick_rate_trigger() # dependency
    
    ratings <- get_user_ratings(user_session()$id)
    games <- get_games()
    
    unrated <- games[!games$id %in% ratings$game_id, ]
    if(nrow(unrated) == 0) return(h4(class="text-center text-success", "You've rated everything!"))
    
    # Pick a random game
    g <- unrated[sample(nrow(unrated), 1), ]
    
    div(class="swiper-card text-center pb-4",
      div(style=paste0("height:350px; background: url('", g$image_url, "') center/cover; position:relative;"),
        div(style="position:absolute; bottom:0; left:0; right:0; padding:2rem; background: linear-gradient(transparent, rgba(0,0,0,0.9));",
           h2(class="text-white mb-2", g$title),
           span(class="badge bg-primary", g$genre)
        )
      ),
      div(class="mt-4 d-flex justify-content-center gap-3",
         actionButton("qr_hate", "", icon=icon("thumbs-down"), 
                      class="btn btn-outline-danger", style="width:70px; height:70px; border-radius:50%; font-size:1.5rem;",
                      onclick = sprintf("Shiny.setInputValue('quick_rate_trigger', {id: %d, val: 1}, {priority: 'event'});", g$id)),
         
         actionButton("qr_skip", "SKIP", 
                      class="btn btn-outline-light", style="width:100px; height:70px; border-radius:35px; font-weight:bold;",
                      onclick = "Shiny.setInputValue('quick_rate_trigger', {id: 0, val: 0}, {priority: 'event'});"),
                      
         actionButton("qr_love", "", icon=icon("heart"), 
                      class="btn btn-outline-success", style="width:70px; height:70px; border-radius:50%; font-size:1.5rem;",
                      onclick = sprintf("Shiny.setInputValue('quick_rate_trigger', {id: %d, val: 5}, {priority: 'event'});", g$id))
      )
    )
  })
  
  observeEvent(input$quick_rate_trigger, {
    req(user_session())
    data <- input$quick_rate_trigger
    if (data$id > 0) {
      add_user_rating(user_session()$id, data$id, data$val)
      recs_trigger(recs_trigger() + 1)
    }
    quick_rate_trigger(quick_rate_trigger() + 1)
  })
  
  # Admin Insert
  observeEvent(input$btn_admin_add, {
    req(input$admin_title, input$admin_genre)
    insert_game(input$admin_title, input$admin_genre, input$admin_platform, 
                input$admin_year, input$admin_tags, input$admin_img, 
                input$admin_trailer, input$admin_desc)
    sendSweetAlert(session, "Published!", paste(input$admin_title, "added to global database."), "success")
  })
  
  # Modified Modal Interceptor
  observeEvent(input$view_game_details, {
    req(user_session())
    game_id <- input$view_game_details
    games <- get_games()
    g <- games[games$id == game_id, ]
    if(nrow(g) == 0) return()
    
    # Safe iframe for trailer
    trailer_frame <- HTML(sprintf(
      '<iframe width="100%%" height="315" src="%s" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen style="border-radius:12px; margin-bottom:1rem;"></iframe>',
      ifelse(is.na(g$trailer_url), "", g$trailer_url)
    ))
    
    showModal(modalDialog(
      title = div(tags$i(class="fas fa-gamepad text-primary me-2"), g$title),
      if(!is.na(g$trailer_url)) trailer_frame else tags$img(src=g$image_url, width="100%", style="border-radius:12px; margin-bottom:1rem;"),
      p(class="mb-4", g$description),
      
      div(class="p-3", style="background: rgba(59, 130, 246, 0.1); border-radius: 12px; border: 1px solid rgba(59, 130, 246, 0.3);",
          h5(tags$i(class="fas fa-star text-warning me-2"), "Your Rating"),
          sliderTextInput(
            inputId = "rating_val",
            label = NULL, 
            choices = c(1, 2, 3, 4, 5),
            selected = 4,
            grid = TRUE
          ),
          actionButton("submit_rating", "Submit Rate", class = "btn btn-primary w-100 mt-3")
      ),
      size = "m",
      easyClose = TRUE,
      footer = modalButton("Close")
    ))
    session$userData$current_rating_game <- game_id
  })
  
  observeEvent(input$submit_rating, {
    req(user_session(), session$userData$current_rating_game)
    game_id <- session$userData$current_rating_game
    rating <- as.numeric(input$rating_val)
    
    tryCatch({
      add_user_rating(user_session()$id, game_id, rating)
      sendSweetAlert(session, title = "Thanks!", text = "Rating processed.", type = "success", timer = 1500)
      recs_trigger(recs_trigger() + 1)
      quick_rate_trigger(quick_rate_trigger() + 1)
    }, error = function(e){
      sendSweetAlert(session, title = "Error", text = e$message, type = "error")
    })
    removeModal()
  })
}

shinyApp(ui = ui, server = server)
