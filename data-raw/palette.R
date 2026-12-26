devtools::load_all()

source("data-raw/internal.R")

local <- "../mcanzi.github.io/themes/arang/assets/css/palette.css"
css <- readLines(if (file.exists(local)) local else palette_address, warn = FALSE)
palette <- palette_of(css)
season_boards <- season_boards_of(css)
stopifnot(c("board-arrow-alpha", "board-last-alpha", "mark-blunder-at", "piece-white", "floor") %in% names(palette), !anyNA(unlist(season_boards)))

save_internal(palette = palette, season_boards = season_boards)
