start <- start_fen
mate_in_1 <- "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1"
checkmated <- "R5k1/5ppp/8/8/8/8/8/4K3 b - - 1 1"
after_e4 <- "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
white_checkmated <- "4k3/8/8/8/8/8/5PPP/r5K1 w - - 1 1"
stalemate <- "7k/5Q2/6K1/8/8/8/8/8 b - - 0 1"
example_pgn <- system.file("extdata", "championship_games.pgn", package = "rafflesia")
columns <- c("fen", "move", "cp", "mate", "depth", "nodes", "line")

fake_engine <- function(...) {
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  uci_engine(rscript, args = normalizePath(test_path("fake_engine.R")), ...)
}

skip_without_animations <- function() {
  skip_if_not_installed("ggplot2", ggplot2_version)
  skip_if_not_installed("gifski")
  skip_if_not_installed("ragg")
}

skip_without_stockfish <- function() {
  skip_on_cran()
  skip_if_not(nzchar(Sys.which("stockfish")), "Stockfish is installed")
}
