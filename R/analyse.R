#' Analyse chess positions
#'
#' Searches each position with a chess engine, such as 'Stockfish', and
#' returns the best move, the evaluation and the line of play the engine
#' expects.
#'
#' @details
#' The engine is a program of its own, which has to be installed on the
#' computer. 'Stockfish' is free and can be downloaded from
#' <https://stockfishchess.org>. The engine is started once for each call.
#'
#' With `depth` alone, the engine forgets everything between positions and
#' always searches equally far. With one thread, the default of most engines,
#' a position then gets the same result on every computer, wherever it stands
#' in the data. With `ms`, the result depends on the speed of the computer.
#'
#' Each additional half move takes longer than the one before.
#' Try a few rows first to see how long your data will take.
#'
#' A position without legal moves has `NA` as `move`, an empty `line` and a
#' `depth` of 0. Its `mate` is 0 when the side to move is checkmated, and its
#' `cp` is 0 when it is stalemate.
#'
#' Missing positions give a row of missing values. Positions that cannot be
#' read, positions with an illegal move in `moves` and positions at which the
#' engine stops do the same with one warning that names the rows. 'Stockfish'
#' stops at positions that no game can reach, such as one with nine white
#' pawns. The engine is then started again for the next position. An engine
#' that also stops at the starting position of chess gives an error.
#'
#' Each engine evaluates on a scale of its own, so `cp` of two engines cannot
#' be compared directly.
#'
#' @param fen A character vector of positions in Forsyth-Edwards Notation.
#'   The last two fields, which count moves, can be left out.
#' @param depth The depth of the search in half moves, from 1 to 60. The
#'   default is 10, or 60 when `ms` is given.
#' @param ms The most time to think about each position, in milliseconds.
#'   `NULL`, the default, sets no limit.
#' @param moves The moves played since each position, so that the engine
#'   analyses the position after them and sees repetitions. Either a character
#'   vector with the moves of one position in each string, such as
#'   `"e2e4 e7e5"` or `"e4 e5"`, or a list of character vectors, such as
#'   `list(c("e2e4", "e7e5"))`. Moves can be written in UCI notation or in
#'   standard algebraic notation (SAN). One position can be combined with
#'   several sequences of moves.
#' @param engine The path to the engine's program, or its name when the
#'   program is on the search path. The default is `"stockfish"`.
#'   [uci_engine()] describes an engine with options.
#' @param by_depth If `TRUE`, the result has the column `by_depth` with the
#'   result of each depth the search completed.
#'
#' @return A tibble with one row per position, in the order of `fen`:
#' \describe{
#'   \item{fen}{The position as given.}
#'   \item{move}{The best move, as the square it starts from and the square
#'     it goes to, such as `"e2e4"`. A promotion ends in the letter of the new
#'     piece, such as `"e7e8q"`, and castling is the move of the king.}
#'   \item{cp}{The evaluation in hundredths of a pawn, positive when White is
#'     better. `NA` when a mate was found.}
#'   \item{mate}{The number of moves to mate, positive when White mates and
#'     negative when Black mates. `NA` when no mate was found.}
#'   \item{depth}{The depth reached, in half moves. It is lower than asked for
#'     when a mate was found or the time was over.}
#'   \item{nodes}{The number of positions searched.}
#'   \item{line}{A list of character vectors with the best moves for both
#'     sides, at most eight, starting with `move`.}
#'   \item{by_depth}{With `by_depth = TRUE`, a list of tibbles with the
#'     columns `move`, `cp`, `mate`, `depth`, `nodes` and `line` and one row for
#'     each depth, from 1 to the depth reached. `nodes` counts the positions
#'     searched up to that depth. A position without legal moves has no rows,
#'     and a position that cannot be read has `NULL`. `tidyr::unnest()` turns
#'     them into one row per position and depth, which shows at which depth
#'     the engine finds a move.}
#' }
#'
#' @seealso [uci_engine()] to set the options of an engine,
#'   [to_san()] to write `line` in standard algebraic notation and
#'   [plot_position()] to draw a position.
#'
#' @examplesIf nzchar(Sys.which("stockfish"))
#' analyse_positions(c(
#'   "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3",
#'   "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1"
#' ), depth = 6)
#'
#' championship_games |>
#'   dplyr::filter(game == 1, ply <= 12) |>
#'   dplyr::mutate(analyse_positions(fen, depth = 4)) |>
#'   dplyr::select(ply, san, move, cp, depth, nodes)
#'
#' deeper <- analyse_positions(championship_games$fen[20], depth = 6, by_depth = TRUE)
#' deeper$by_depth[[1]]
#'
#' @export
analyse_positions <- function(fen, depth = if (is.null(ms)) 10 else 60, ms = NULL, moves = NULL,
                              engine = "stockfish", by_depth = FALSE) {
  check_number(ms, Inf, optional = TRUE)
  check_number(depth, 60, whole = TRUE)
  check_bool(by_depth)
  positions <- with_moves(fen, moves %||% "")
  session <- start_uci(engine)
  on.exit(session$stop())
  unread <- tibble::tibble(
    move = NA_character_, cp = NA_integer_, mate = NA_integer_, depth = NA_integer_, nodes = NA_real_,
    line = list(NA_character_)
  )
  found <- ask_each(positions, session$ask, depth, if (is.null(ms) || is.infinite(ms)) 0 else ms)
  rows <- purrr::map(found, \(result) if (is.null(result)) unread else search_rows(result)) |>
    purrr::list_rbind(ptype = unread[0, ])
  if (by_depth) {
    rows$by_depth <- purrr::map(found, \(result) if (!is.null(result)) search_rows(result$depths))
  }
  dplyr::bind_cols(positions["fen"], rows)
}

search_rows <- function(found) {
  line <- purrr::map(found$line %||% character(), split_moves)
  steps <- length(found$depth)
  tibble::tibble(
    move = purrr::map_chr(line, \(moves) moves[1]),
    cp = as.integer(unlist(found$cp) %||% rep(NA, steps)),
    mate = as.integer(unlist(found$mate) %||% rep(NA, steps)),
    depth = as.integer(unlist(found$depth)),
    nodes = as.numeric(unlist(found$nodes)),
    line = line
  )
}

#' White's expected score
#'
#' Turns evaluations into the share of the points that White can expect from
#' each position, from 0 when Black wins to 1 when White wins. Mates and
#' large advantages fit on this scale, and a pawn more counts for more in an
#' even position than in one that is already won.
#'
#' @details
#' The score is `1 / (1 + exp(-0.00368208 * cp))`, and 1 or 0 when a side
#' mates. Lichess fitted the constant in 2022 on 75,000 positions from rated
#' rapid games at 2300 or more
#' (<https://github.com/lichess-org/lila/pull/11148>). Lichess evaluates with
#' 'Stockfish', so the score is an approximation for other engines.
#'
#' @param cp Evaluations in hundredths of a pawn, positive when White is
#'   better, such as `cp` from [analyse_positions()].
#' @param mate The number of moves to mate, as `mate` from
#'   [analyse_positions()]. Where it is not missing, it is used instead of
#'   `cp`.
#' @param fen The positions in Forsyth-Edwards Notation. They are needed only
#'   where `mate` is 0, which means that the side to move is checkmated.
#'
#' @return A numeric vector from 0 to 1, with `NA` where the evaluation is
#'   missing.
#'
#' @seealso [geom_eval()] and [scale_y_eval()] to draw it.
#'
#' @examples
#' expected_score(c(-200, 0, 35, 200))
#'
#' expected_score(NA, mate = c(3, -2))
#' expected_score(NA, mate = 0, fen = "R5k1/5ppp/8/8/8/8/8/4K3 b - - 1 1")
#'
#' @export
expected_score <- function(cp, mate = NULL, fen = NULL) {
  cp <- as_vector(cp, "cp", "numeric")
  mate <- as_vector(mate %||% NA, "mate", "numeric")
  if (is.null(fen) && any(mate == 0, na.rm = TRUE)) {
    rlang::abort("`fen` is needed where `mate` is 0, which means that the side to move is checkmated.")
  }
  given <- vctrs::vec_recycle_common(cp = cp, mate = mate, fen = as_vector(fen %||% NA, "fen"))
  won <- dplyr::case_when(
    given$mate > 0 ~ 1,
    given$mate < 0 ~ 0,
    given$mate == 0 ~ as.numeric(side_to_move(given$fen) == "Black")
  )
  # https://github.com/lichess-org/lila/pull/11148
  dplyr::coalesce(won, 1 / (1 + exp(-0.00368208 * given$cp)))
}
