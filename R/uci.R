#' Chess engine
#'
#' Describes a chess engine that speaks the Universal Chess Interface (UCI),
#' such as 'Stockfish', with its options, for [analyse_positions()]. The
#' engine has to be installed on the computer, where it runs without a
#' connection to the internet.
#'
#' @param command The path to the engine's program, or its name when the
#'   program is on the search path, such as `"stockfish"`.
#' @param args Arguments for the program, as a character vector.
#' @param options Options of the engine as a named list, such as
#'   `list(Hash = 64)`, with `TRUE` or `FALSE` for options that are on or
#'   off. Each is set when the engine starts. A name that the engine does not
#'   list among its options, or a value that it does not list for the option,
#'   gives an error.
#'
#' @return A list of class `rafflesia_engine` with the command, the arguments
#'   and the options, for the argument `engine` of [analyse_positions()] and
#'   [engine_version()].
#'
#' @examplesIf nzchar(Sys.which("stockfish"))
#' stockfish <- uci_engine("stockfish", options = list(Hash = 32))
#' engine_version(stockfish)
#' analyse_positions("6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1", depth = 12, engine = stockfish)
#'
#' @export
uci_engine <- function(command, args = character(), options = list()) {
  check_text(command, "the path to the engine's program")
  single <- \(value) rlang::is_scalar_atomic(value) && !is.na(value)
  if (!is.list(options) || (length(options) > 0 && !rlang::is_named(options)) || !all(purrr::map_lgl(options, single))) {
    rlang::abort("`options` must be a named list of single values, such as `list(Hash = 64)`.")
  }
  structure(list(command = command, args = as_vector(args, "args"), options = options), class = "rafflesia_engine")
}

#' Version of an engine
#'
#' Gives the name and version of a chess engine. Results can change from one
#' version to the next, so report it with your analysis.
#'
#' @inheritParams analyse_positions
#'
#' @return A string, such as `"Stockfish 19"`.
#'
#' @examplesIf nzchar(Sys.which("stockfish"))
#' engine_version("stockfish")
#'
#' @export
engine_version <- function(engine = "stockfish") {
  session <- start_uci(engine)
  on.exit(session$stop())
  session$name
}

start_uci <- function(engine, call = rlang::caller_env()) {
  if (rlang::is_string(engine)) {
    engine <- uci_engine(engine)
  }
  if (!inherits(engine, "rafflesia_engine")) {
    rlang::abort("`engine` must be the path to an engine's program or an engine from `uci_engine()`.", call = call)
  }
  path <- if (is_file(engine$command)) normalizePath(engine$command) else unname(Sys.which(engine$command))
  if (!nzchar(path)) {
    rlang::abort(c(
      paste0("Cannot find the engine `", engine$command, "`."),
      i = "Install an engine such as Stockfish, or give the path to its program."
    ), call = call)
  }
  process <- NULL
  heard <- character()
  plain <- \(number) format(number, scientific = FALSE)
  values <- purrr::map_chr(engine$options, \(value) if (is.logical(value)) tolower(value) else plain(value))
  tell <- function(text) {
    tryCatch(process$write_input(text), error = \(problem) {
      process$kill(close_connections = FALSE)
      raw()
    })
  }
  converse <- function(commands, until, stopped, seconds = Inf) {
    unsent <- paste0(commands, "\n", collapse = "")
    started <- Sys.time()
    repeat {
      if (length(unsent) > 0) {
        unsent <- tell(unsent)
      }
      at <- match(TRUE, stringr::str_detect(heard, until))
      if (!is.na(at)) {
        said <- heard[seq_len(at)]
        heard <<- heard[-seq_len(at)]
        return(said)
      }
      if (!process$is_alive() && !process$is_incomplete_output()) {
        stopped()
      }
      if (difftime(Sys.time(), started, units = "secs") > seconds) {
        rlang::abort(paste0("`", engine$command, "` did not answer as a UCI engine."), call = call)
      }
      process$poll_io(if (length(unsent) > 0) 1 else 200)
      heard <<- c(heard, process$read_output_lines())
    }
  }
  why <- function() {
    reasons <- stringr::str_remove(stringr::str_subset(heard, "ERROR|Reason: "), "^info string (.*Reason: |.*ERROR: )?")
    if (length(reasons) > 0) paste0(": ", paste(reasons, collapse = " ")) else ""
  }
  broken <- \() rlang::abort(paste0("The engine `", engine$command, "` stopped", why()), call = call)
  launch <- function() {
    process <<- processx::process$new(path, engine$args, stdin = "|", stdout = "|", stderr = NULL)
    heard <<- character()
    said <- converse("uci", "^uciok", broken, seconds = 10)
    check_options(engine, values, said, call)
    converse(c(sprintf("setoption name %s value %s", names(values), values), "isready"), "^readyok", broken)
    stringr::str_remove(stringr::str_subset(said, "^id name "), "^id name ")
  }
  run_search <- function(position, go, stopped) {
    converse(c("ucinewgame", paste("position", position), "isready"), "^readyok", stopped)
    converse(paste("go", go), "^bestmove", stopped)
  }
  refused <- function() {
    reason <- why()
    launch()
    run_search("startpos", "depth 1", broken)
    unreadable("The engine stopped", reason)
  }
  ready <- FALSE
  on.exit(if (!ready && !is.null(process)) process$kill())
  name <- launch()
  ready <- TRUE
  list(
    name = c(name, engine$command)[1],
    ask = function(fen, moves, depth, ms) {
      played <- replay_legal(fen, moves)
      if (is_over(played$last)) {
        return(list(cp = if (!played$last$checked) 0, mate = if (played$last$checked) 0, line = "", depth = 0, nodes = 0))
      }
      said <- run_search(
        paste0("fen ", played$fens[1], if (length(played$uci) > 0) paste(c(" moves", played$uci), collapse = " ")),
        paste0("depth ", depth, if (ms > 0) paste0(" movetime ", plain(ms))),
        refused
      )
      read_info(said, side_to_move(utils::tail(played$fens, 1)))
    },
    stop = function() {
      if (process$is_alive()) {
        tell("quit\n")
        process$wait(1000)
        process$kill()
      }
    }
  )
}

check_options <- function(engine, values, said, call) {
  listed <- stringr::str_match(said, "^option name (.+?) type (\\w+)(?:.* min (-?\\d+) max (-?\\d+))?")
  at <- match(tolower(names(values)), tolower(listed[, 2]))
  if (anyNA(at)) {
    rlang::abort(paste0("The engine `", engine$command, "` has no option ", in_words(names(values)[is.na(at)], "or"), "."), call = call)
  }
  number <- as.numeric(stringr::str_extract(values, "^-?\\d+$"))
  nearest <- pmin(pmax(number, as.numeric(listed[at, 4]), na.rm = TRUE), as.numeric(listed[at, 5]), na.rm = TRUE)
  choices <- stringr::str_split(tolower(said[at]), " var ")
  taken <- dplyr::case_when(
    listed[at, 3] == "check" ~ values %in% c("true", "false"),
    listed[at, 3] == "spin" ~ (number == nearest) %in% TRUE,
    listed[at, 3] == "combo" ~ purrr::map2_lgl(tolower(values), choices, \(value, given) value %in% given[-1]),
    .default = TRUE
  )
  if (!all(taken)) {
    rlang::abort(c(
      paste0("The engine `", engine$command, "` does not take ", in_words(paste(names(values), "=", values)[!taken], "or"), "."),
      rlang::set_names(said[at[!taken]], "i")
    ), call = call)
  }
}

read_info <- function(said, side) {
  scored <- stringr::str_subset(said, "^info .*\\bscore (cp|mate) ") |>
    stringr::str_subset("\\b(lowerbound|upperbound|multipv (?!1\\b)\\d+)\\b", negate = TRUE)
  if (length(scored) == 0) {
    unreadable("The engine gave no evaluation.")
  }
  field <- \(name) as.numeric(stringr::str_match(scored, paste0("\\b", name, " (-?\\d+)"))[, 2])
  line <- dplyr::coalesce(stringr::str_match(scored, paste0("\\bpv ((?:", uci_pattern, "\\s*)+)"))[, 2], "")
  depth <- field("depth")
  kept <- !duplicated(depth, fromLast = TRUE)
  depths <- list(
    cp = towards_white(side) * field("score cp"),
    mate = towards_white(side) * field("score mate"),
    depth = depth,
    nodes = field("nodes"),
    line = purrr::map_chr(line, \(moves) paste(utils::head(split_moves(moves), 8), collapse = " "))
  ) |>
    purrr::map(\(values) values[kept])
  c(purrr::map(depths, \(values) utils::tail(values, 1)), list(depths = depths))
}
