source("R/db.R")
tryCatch({
  user <- get_user_by_username("test")
  print("Success")
}, error = function(e) {
  print(paste("Error:", e$message))
})
