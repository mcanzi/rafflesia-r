test_that("the engine gets the positions, the moves and the depth", {
  out <- analyse_positions(c(start, start, mate_in_1), depth = 7, moves = c("e4 e5", "e2e4", ""), engine = fake_engine())
  expect_named(out, columns)
  expect_equal(out$depth, c(2L, 1L, 0L))
  expect_equal(out$nodes, c(7, 7, 7))
  expect_equal(out$move, rep("e2e4", 3))
  expect_equal(lengths(out$line), rep(8, 3))
})

test_that("evaluations are turned to White's side", {
  out <- analyse_positions(c(start, start), depth = 3, moves = c("", "e4"), engine = fake_engine())
  expect_equal(out$cp, c(30L, -30L))
  mates <- analyse_positions(c(start, start), depth = 3, moves = c("", "e4"), engine = fake_engine(options = list(Score = "mate 3")))
  expect_equal(mates$mate, c(3L, -3L))
  expect_equal(mates$cp, c(NA_integer_, NA_integer_))
})

test_that("positions and moves are checked before the engine gets them", {
  expect_warning(
    out <- analyse_positions(c(start, "x", checkmated, stalemate, NA), moves = c("e5", "", "", "", ""), engine = fake_engine()),
    "2 of 5 positions.*Row 1: Not a legal move: e5, half move 1.*Row 2: Not a chess position"
  )
  expect_equal(out$mate, c(NA, NA, 0L, NA, NA))
  expect_equal(out$cp, c(NA, NA, NA, 0L, NA))
  expect_equal(out$depth, c(NA, NA, 0L, 0L, NA))
})

test_that("the name of the engine is its version", {
  expect_equal(engine_version(fake_engine()), "Fake engine 1.0")
})

test_that("time limits and options of every kind reach the engine, large numbers in full", {
  out <- analyse_positions(start, ms = 1e5, engine = fake_engine(options = list(Silent = FALSE, Pawns = 1e5)))
  expect_equal(out$nodes, 1e5)
  expect_equal(out$cp, 1e7L)
})

test_that("a program in the working directory is found by its name", {
  skip_on_cran()
  skip_on_os("windows")
  fake <- fake_engine()
  withr::local_dir(withr::local_tempdir())
  writeLines(c("#!/bin/sh", paste("exec", shQuote(fake$command), shQuote(fake$args))), "my-engine")
  Sys.chmod("my-engine")
  expect_equal(engine_version("my-engine"), "Fake engine 1.0")
  dir.create("no-such-engine-anywhere")
  expect_error(engine_version("no-such-engine-anywhere"), "Cannot find the engine")
})

test_that("an engine without an evaluation leaves the row missing", {
  expect_warning(out <- analyse_positions(start, depth = 2, engine = fake_engine(options = list(Silent = TRUE))), "The engine gave no evaluation")
  expect_true(is.na(out$move))
})

test_that("a position at which the engine stops leaves only its own row missing", {
  picky <- fake_engine(options = list(Refuse = "4k3"))
  expect_warning(
    out <- analyse_positions(c("4k3/8/8/8/8/8/8/4K3 w - - 0 1", start, "4k3/8/8/8/8/8/8/3K4 w - - 0 1", mate_in_1), depth = 2, engine = picky),
    "2 of 4 positions.*Row 1: The engine stopped: The first reason. Not with 4k3.*Row 3: The engine stopped"
  )
  expect_equal(out$move, c(NA, "e2e4", NA, "e2e4"))
  silent <- fake_engine(options = list(Vanish = "4k3"))
  expect_warning(analyse_positions("4k3/8/8/8/8/8/8/4K3 w - - 0 1", engine = silent), "Row 1: The engine stopped$")
})

test_that("an engine that stops at every position gives an error with its reason", {
  expect_error(analyse_positions(mate_in_1, engine = fake_engine(options = list(Score = "stop"))), "The engine `.*` stopped")
  skip_without_stockfish()
  broken <- uci_engine("stockfish", options = list(EvalFile = "no-such-file.nnue"))
  expect_error(analyse_positions(c(start, mate_in_1), depth = 2, engine = broken), "The engine `stockfish` stopped: .*no-such-file.nnue")
})

test_that("an engine that no longer listens counts as stopped", {
  skip_on_os("windows")
  deaf <- withr::local_tempfile(lines = c(
    "#!/bin/sh", "while read -r line; do", "  case \"$line\" in", "    uci) echo uciok ;;", "    isready) echo readyok ;;",
    "    \"position fen 4k3/\"*) exec 0<&-; echo readyok; exec sleep 20 ;;", "    go*) echo \"info depth 1 score cp 5 nodes 1 pv e2e4\"; echo \"bestmove e2e4\" ;;",
    "    quit) exit ;;", "  esac", "done"
  ))
  Sys.chmod(deaf, "755")
  expect_warning(out <- analyse_positions(c("4k3/8/8/8/8/8/8/4K3 w - - 0 1", start), engine = deaf), "1 of 2 positions.*Row 1: The engine stopped")
  expect_equal(out$move, c(NA, "e2e4"))
})

test_that("an engine that stops before it is ready gives an error", {
  expect_error(engine_version(fake_engine(options = list(Quit = TRUE))), "The engine `.*` stopped")
})

test_that("a program that never answers as an engine gives an error after ten seconds", {
  skip_on_cran()
  silent <- uci_engine(file.path(R.home("bin"), "Rscript"), args = c("-e", "Sys.sleep(60)"))
  expect_error(engine_version(silent), "did not answer as a UCI engine")
})

test_that("options that the engine does not have are named, whatever their case", {
  expect_error(engine_version(fake_engine(options = list(score = "cp 1", Thread = 4))), "has no option `Thread`")
  expect_equal(analyse_positions(start, depth = 1, engine = fake_engine(options = list(score = "cp 77")))$cp, 77L)
  skip_without_stockfish()
  expect_error(engine_version(uci_engine("stockfish", options = list(Hashh = 1, Treads = 2))), "has no option `Hashh` or `Treads`")
  expect_match(engine_version(uci_engine("stockfish", options = list("Move Overhead" = 20))), "^Stockfish")
})

test_that("values that an option does not take are named with what the engine says about it", {
  given <- \(...) engine_version(fake_engine(options = list(...)))
  expect_error(given(Threads = 9, Ponder = 1), "does not take `Threads = 9` or `Ponder = 1`.*option name Threads type spin default 1 min 1 max 8")
  expect_error(given(Style = "Solid"), "does not take `Style = Solid`.*var Very Solid var Normal")
  expect_match(given(Style = "very solid"), "Fake")
  expect_error(given(threads = 0), "does not take `threads = 0`")
  expect_error(given(Threads = "many"), "does not take `Threads = many`")
  expect_equal(given(Threads = 8, Ponder = TRUE), "Fake engine 1.0")
  expect_equal(given(Threads = "1", Ponder = "false"), "Fake engine 1.0")
})

test_that("a game too long for one write reaches the engine", {
  out <- analyse_positions(start, depth = 1, moves = strrep("g1f3 g8f6 f3g1 f6g8 ", 1000), engine = fake_engine())
  expect_equal(out$depth, 4000L)
})

test_that("a program that fails while it starts is stopped", {
  skip_on_os("windows")
  number <- withr::local_tempfile()
  program <- withr::local_tempfile(lines = c("#!/bin/sh", paste("echo $$ >", shQuote(number)), "printf 'a\\000b\\n'", "exec sleep 20"))
  Sys.chmod(program, "755")
  expect_error(engine_version(program))
  expect_false(tools::pskill(as.integer(readLines(number)), 0))
})

test_that("Stockfish's refusal of a position is passed on", {
  skip_without_stockfish()
  expect_warning(
    out <- analyse_positions(c("4k3/pppppppp/ppp5/8/4P3/8/8/4K3 b - - 0 1", start), depth = 3), "1 of 2 positions.*Row 1: The engine stopped: .*8 pawns"
  )
  expect_equal(is.na(out$move), c(TRUE, FALSE))
})

test_that("engines are described plainly", {
  expect_error(uci_engine(c("a", "b")), "`command` must be the path")
  expect_error(uci_engine(NA_character_), "`command` must be the path")
  expect_error(uci_engine(""), "`command` must be the path")
  expect_error(uci_engine("stockfish", options = list(64)), "`options` must be a named list")
  expect_error(uci_engine("stockfish", options = list(Hash = 1:2)), "`options` must be a named list")
  expect_error(uci_engine("stockfish", args = 1), "`args` must be a character vector")
  expect_error(analyse_positions(start, engine = 1), "`engine` must be the path")
  expect_error(analyse_positions(start, engine = NULL), "`engine` must be the path")
  expect_error(analyse_positions(start, engine = "no-such-engine-anywhere"), "Cannot find the engine `no-such-engine-anywhere`.*Install an engine")
})

test_that("the last line of each depth is read", {
  out <- analyse_positions(c(start, start), depth = 7, moves = c("e4 e5", "e2e4"), engine = fake_engine(), by_depth = TRUE)
  expect_equal(out$by_depth[[1]]$depth, 1:2)
  expect_equal(out$by_depth[[1]]$move, c("a2a3", "e2e4"))
  expect_identical(utils::tail(out$by_depth[[1]], 1), out[1, setdiff(columns, "fen")])
  expect_equal(out$by_depth[[2]]$cp, -30L)
})
