#' @details
#' [read_pgn()] reads games into a table with one row per position, and
#' [write_pgn()] writes them. [to_san()] and [to_uci()] write moves in either
#' notation, [legal_moves()] lists the moves of a position, [position_after()]
#' plays moves, and [opening_of()] names openings from [openings].
#'
#' [analyse_positions()] searches positions for the best move with a chess
#' engine installed on the computer, such as 'Stockfish'. [uci_engine()] sets
#' the options of the engine and [engine_version()] names its version.
#' [expected_score()] turns evaluations into White's expected score,
#' [judge_moves()] marks the moves that lose some of it, and [game_accuracy()]
#' gives the accuracy of each side as Lichess does.
#'
#' [plot_position()] draws a position, [animate_game()] writes a game as a
#' GIF, and [geom_eval()], [scale_y_eval()], [scale_colour_side()] and
#' [theme_rafflesia()] draw games with ggplot2. [championship_games] has games
#' to try them on.
#'
#' @importFrom rlang %||%
#' @keywords internal
"_PACKAGE"

utils::globalVariables(c(
  "across", "along", "arrow", "at", "badge", "branch", "clock", "colour", "column", "comment", "cp", "ends", "fen",
  "fill", "frame", "game", "group", "hjust", "id", "kind", "label", "landed", "layer", "least", "letter", "level", "line",
  "mark", "mark_pgn", "mate", "move", "moves", "moving", "name", "noted", "order", "part", "piece", "pieces", "played",
  "repeated", "score", "shape", "side", "square", "token", "up", "ux", "uy", "value", "variation", "vjust", "x", "x_end", "x_shape", "x_to",
  "xmax", "xmin", "y", "y_end", "y_shape", "y_to", "ymax", "ymin"
))
