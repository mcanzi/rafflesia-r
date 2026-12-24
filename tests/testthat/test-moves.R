test_that("positions after moves follow the rules", {
  expect_equal(position_after(start, "e2e4"), "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1")
  expect_equal(
    position_after(start, "e2e4 a7a6 e4e5 d7d5"),
    "rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3"
  )
  expect_equal(
    position_after(start, "e2e4 a7a6 e4e5 d7d5 e5d6"),
    "rnbqkbnr/1pp1pppp/p2P4/8/8/8/PPPP1PPP/RNBQKBNR b KQkq - 0 3"
  )
  castles <- "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1"
  expect_equal(position_after(castles, "e1g1 e8c8"), "2kr3r/8/8/8/8/8/8/R4RK1 w - - 2 2")
  expect_equal(position_after(castles, "e1c1 e8g8"), "r4rk1/8/8/8/8/8/8/2KR3R w - - 2 2")
  expect_equal(position_after(castles, "h1h8"), "r3k2R/8/8/8/8/8/8/R3K3 b Qq - 0 1")
  expect_equal(position_after("4k3/P7/8/8/8/8/p7/4K3 w - - 5 9", "a7a8q a2a1n"), "Q3k3/8/8/8/8/8/8/n3K3 w - - 0 10")
})

test_that("the example games follow from their moves", {
  games <- championship_games |>
    dplyr::summarise(final = dplyr::last(fen), played = paste(stats::na.omit(played), collapse = " "), .by = game)
  expect_equal(nrow(games), 13)
  expect_equal(position_after(start, games$played), games$final)
  expect_silent(checked <- to_san(start, games$played))
  expect_false(anyNA(checked))
})

test_that("positions without counters, or with other text in their place, count from the start", {
  expect_equal(position_after("4k3/8/8/8/8/8/8/R3K3 w Q -", "a1a2 e8e7"), "8/4k3/8/8/8/8/R7/4K3 w - - 2 2")
  expect_equal(position_after("4k3/8/8/8/8/8/8/R3K3 w Q - bm Ra8+; id 1;", "a1a2"), "4k3/8/8/8/8/8/R7/4K3 b - - 1 1")
  expect_equal(position_after("4k3/8/8/8/8/8/8/R3K3 w", "a1a2"), "4k3/8/8/8/8/8/R7/4K3 b - - 1 1")
})

test_that("moves are played as written, one sequence for each position", {
  expect_equal(
    position_after(start, c("e2e4", "e2e4 e7e5", "")),
    c(
      "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1",
      "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2",
      start
    )
  )
  expect_equal(position_after(start, "e1e3"), "rnbqkbnr/pppppppp/8/8/8/4K3/PPPPPPPP/RNBQ1BNR b kq - 1 1")
  expect_equal(position_after(c(start, NA), list(c("e2e4", "e7e5"), "e2e4"))[2], NA_character_)
})

test_that("unreadable positions and moves give NA with one warning", {
  expect_warning(
    found <- position_after(c(start, "8/8 w - -", start, start), c("e2e4", "e2e4", "e2e9", "e3e4")),
    "3 of 4 positions"
  )
  expect_equal(is.na(found), c(FALSE, TRUE, TRUE, TRUE))
  expect_error(position_after(c(start, start), c("e2e4", "d2d4", "c2c4")), "one element for each position")
  expect_error(position_after(start, 1), "must be a character vector")
  expect_error(position_after(start, NULL), "`moves` must be a character vector, not `NULL`")
  expect_error(to_san(start, NULL), "`moves` must be a character vector, not `NULL`")
})

test_that("every move of the example games is written in both notations", {
  moved <- dplyr::filter(championship_games, !is.na(played))
  expect_equal(to_san(moved$fen, moved$played), moved$san)
  expect_equal(to_uci(moved$fen, moved$san), moved$played)
})

test_that("moves in SAN tell pieces apart, castle, promote and check", {
  queens <- "8/8/1k6/8/4Q2Q/8/8/K6Q w - - 0 1"
  expect_equal(to_san(queens, c("e4e1", "h1e1", "h4e1")), c("Qee1", "Q1e1", "Qh4e1"))
  expect_equal(to_san("4k3/8/8/R7/8/8/8/R3K3 w - - 0 1", c("a1a3", "a5a3", "a1b1")), c("R1a3", "R5a3", "Rb1"))
  expect_equal(to_san("3k4/8/8/2N1N3/8/2N1N3/8/4K3 w - - 0 1", c("c3d5", "c5d3")), c("Ncd5", "Ncd3"))
  promote <- "3r3k/4P3/8/8/8/8/8/K7 w - - 0 1"
  expect_equal(to_san(promote, c("e7d8q", "e7e8q", "e7e8n")), c("exd8=Q+", "e8=Q+", "e8=N"))
  expect_equal(to_san("r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1", "e1g1 e8c8"), "O-O O-O-O")
  expect_equal(to_san("rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3", "e5f6"), "exf6")
  expect_equal(to_san(start, "f2f3 e7e5 g2g4 d8h4"), "f3 e5 g4 Qh4#")
})

test_that("moves in SAN are read with signs, zeros and extra letters", {
  expect_equal(to_uci(start, "e4!? e5?! Ng1f3 Nbc6 Bb5+"), "e2e4 e7e5 g1f3 b8c6 f1b5")
  expect_equal(to_uci("r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1", "0-0 0-0-0"), "e1g1 e8c8")
  expect_equal(to_uci("3r3k/4P3/8/8/8/8/8/K7 w - - 0 1", c("exd8Q", "e8=R", "e8N")), c("e7d8q", "e7e8r", "e7e8n"))
  expect_equal(to_uci(start, "e2e4 e5 g1f3"), "e2e4 e7e5 g1f3")
})

test_that("moves that are not legal or not clear are named", {
  knights <- "3k4/8/8/2N1N3/8/2N1N3/8/4K3 w - - 0 1"
  expect_warning(
    out <- to_uci(c(knights, start, start, start), c("Nd5", "e4 e4", "e8=Q", "Bb5")),
    "4 of 4 positions.*Row 1: Not a legal move: Nd5, half move 1.*Row 2: Not a legal move: e4, half move 2"
  )
  expect_equal(out, rep(NA_character_, 4))
  expect_warning(to_uci("3r3k/4P3/8/8/8/8/8/K7 w - - 0 1", "e8"), "Not a legal move: e8")
})

test_that("errors come from the function called, without the place in a loop", {
  problem <- rlang::catch_cnd(to_san(start, list("e4", 1)), "error")
  expect_equal(rlang::cnd_message(problem), "`moves` must be a character vector, not an object of class numeric.")
  expect_equal(rlang::call_name(problem$call), "to_san")
  local_mocked_bindings(start_uci = \(engine) list(stop = \() NULL, ask = \(...) rlang::abort("The engine stopped.")))
  problem <- rlang::catch_cnd(analyse_positions(start), "error")
  expect_equal(rlang::cnd_message(problem), "The engine stopped.")
})

test_that("moves keep their form", {
  expect_equal(
    to_san(c(start, mate_in_1, checkmated), list(c("e2e4", "e7e5"), "a1a8", character())),
    list(c("e4", "e5"), "Ra8#", character())
  )
  expect_equal(to_san(c(start, NA), c("", "e2e4")), c("", NA))
  expect_equal(to_uci(start, list(c("e4", "e5"), NA)), list(c("e2e4", "e7e5"), NA_character_))
  expect_equal(to_san(character(), character()), character())
  expect_equal(to_san(factor(start), "e2e4"), "e4")
})

test_that("legal moves are listed for each position", {
  kiwipete <- "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1"
  expect_equal(lengths(legal_moves(c(start, kiwipete, checkmated, stalemate))), c(20, 48, 0, 0))
  expect_setequal(legal_moves(start)[[1]], to_uci(start, c("a3", "a4", "b3", "b4", "c3", "c4", "d3", "d4", "e3", "e4", "f3", "f4", "g3", "g4", "h3", "h4", "Na3", "Nc3", "Nf3", "Nh3")))
  expect_warning(out <- legal_moves(c("x", NA)), "1 of 2 positions")
  expect_equal(out, list(NA_character_, NA_character_))
  expect_equal(legal_moves(character()), list())
  expect_error(legal_moves(1), "`fen` must be a character vector")
})

test_that("the legal moves lead to the known numbers of positions", {
  # https://www.chessprogramming.org/Perft_Results
  counts <- c(
    "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1" = 2039,
    "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1" = 191,
    "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1" = 264,
    "rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8" = 1486
  )
  replies <- purrr::map_int(names(counts), \(fen) sum(lengths(legal_moves(position_after(fen, legal_moves(fen)[[1]])))))
  expect_equal(replies, unname(counts))
})

test_that("a pawn is not taken en passant when that opens the king to a check", {
  expect_false("e4d3" %in% legal_moves("8/8/8/8/k2Pp2Q/8/8/3K4 b - d3 0 1")[[1]])
  expect_true("e4d3" %in% legal_moves("8/8/8/8/k2Pp3/8/8/3K4 b - d3 0 1")[[1]])
})

test_that("a king does not castle out of, through or into a check", {
  castles <- \(board) intersect(legal_moves(paste(board, "w KQ - 0 1"))[[1]], c("e1g1", "e1c1"))
  expect_equal(castles("4k3/8/8/8/8/8/8/R3K2R"), c("e1g1", "e1c1"))
  expect_equal(castles("4k3/8/8/8/8/8/4r3/R3K2R"), character())
  expect_equal(castles("4kr2/8/8/8/8/8/8/R3K2R"), "e1c1")
  expect_equal(castles("2r1k3/8/8/8/8/8/8/R3K2R"), "e1g1")
  expect_equal(castles("1r2k3/8/8/8/8/8/8/R3K2R"), c("e1g1", "e1c1"))
  expect_equal(castles("4k3/8/8/8/8/8/8/RN2K1NR"), character())
})

test_that("positions that break the rules are not read", {
  wrong <- c(
    "k6R/8/8/8/8/8/8/K7 w - - 0 1", "kk6/8/8/8/8/8/8/K7 w - - 0 1", "k7/8/8/8/8/8/8/KP6 w - - 0 1", "k7/8/8/8/8/8/K7 w - - 0 1",
    "k7/8/8/8/8/8/8/K8 w - - 0 1", "k7/8/8/8/8/8/8/K7 x - - 0 1", "k7/8/8/8/8/8/8/K7 w X - 0 1", "k7/8/8/8/8/8/8/K7 w - e5 0 1"
  )
  expect_warning(out <- legal_moves(wrong), "8 of 8 positions.*Row 1: The side that has just moved is in check.*Row 2: Not a chess position")
  expect_true(all(is.na(out)))
})
