library(DBI)
library(RMariaDB)
passwords <- c("", "root", "admin", "password", "1234", "12345", "123456", "mysql")
found <- FALSE
for (p in passwords) {
  tryCatch({
    con <- dbConnect(RMariaDB::MariaDB(), host="127.0.0.1", port=3306, user="root", password=p)
    print(paste("FOUND MATCH:", p))
    dbDisconnect(con)
    found <- TRUE
    break
  }, error = function(e) {})
}
if (!found) {
  print("NO PASSWORD FOUND")
}

