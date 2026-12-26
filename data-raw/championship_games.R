devtools::load_all()
library(dplyr)

# https://lichess.org/broadcast/fide-world-chess-championship-2026/qfkdt8mn (CC BY-SA 4.0)
broadcast <- withr::local_tempfile(fileext = ".pgn")
download.file("https://lichess.org/api/broadcast/qfkdt8mn.pgn", broadcast, quiet = TRUE)
file <- "inst/extdata/championship_games.pgn"
read_pgn(broadcast) |>
  select(!c(white_fide_id, black_fide_id, variant, broadcast_name, broadcast_url, comment)) |>
  write_pgn(file)

championship_games <- read_pgn(file) |>
  mutate(date = as.Date(date, "%Y.%m.%d")) |>
  select(game, date, white, black, white_elo, black_elo, result, ply, fen, played, san, mark_pgn, clock, cp_pgn, mate_pgn)

usethis::use_data(championship_games, overwrite = TRUE, compress = "xz", version = 3)
