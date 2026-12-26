#' Games of the 2026 World Championship
#'
#' The positions of the 13 games between Gukesh D and Javokhir Sindarov at
#' the World Chess Championship in Geneva, played from 24 November to 10
#' December 2026. Sindarov won 7.5 to 5.5.
#'
#' @details
#' The clock times, the evaluations and the marks of the moves come from the
#' broadcast of the match on Lichess. The evaluations are by 'Stockfish', so
#' the games can be judged and drawn without an analysis, and an analysis by
#' another engine can be compared with them. The first position of each game
#' has no evaluation.
#'
#' The file `extdata/championship_games.pgn` of the package has the same games
#' in PGN, with more tags, such as `eco` and `opening`. When it is read with
#' [read_pgn()], `spent` is missing, because the time control changed after
#' move 40.
#'
#' @format A tibble with 1,141 rows and 15 columns. Each row is a position, and
#'   the last row of a game is its final position.
#' \describe{
#'   \item{game}{The number of the game, from 1 to 13.}
#'   \item{date}{The day on which the game was played.}
#'   \item{white, black}{The names of the players.}
#'   \item{white_elo, black_elo}{Their FIDE ratings.}
#'   \item{result}{The result of the game, a factor with the levels `"1-0"`
#'     (White won), `"1/2-1/2"` (a draw) and `"0-1"` (Black won).}
#'   \item{ply}{The number of half moves played before the position, starting
#'     at 0.}
#'   \item{fen}{The position in Forsyth-Edwards Notation.}
#'   \item{played}{The move played in the position, such as `"e2e4"`, or `NA`
#'     in the final position.}
#'   \item{san}{The same move in standard algebraic notation, such as
#'     `"e4"`.}
#'   \item{mark_pgn}{The mark that Lichess gave the move, `"?!"`, `"?"` or
#'     `"??"`, or `NA`.}
#'   \item{clock}{The time left on the clock of the side that played the
#'     move, in seconds.}
#'   \item{cp_pgn, mate_pgn}{The evaluation of the position in hundredths of
#'     a pawn, or the number of moves to mate, positive when White is
#'     better.}
#' }
#'
#' @source The broadcast
#'   <https://lichess.org/broadcast/fide-world-chess-championship-2026/qfkdt8mn>
#'   by Lichess, under the licence CC BY-SA 4.0
#'   (<https://creativecommons.org/licenses/by-sa/4.0/>), which also applies to
#'   this data set and to the PGN file. The script
#'   `data-raw/championship_games.R` on
#'   <https://github.com/mcanzi/rafflesia-r> leaves out the comments
#'   and some tags and adds the positions.
#'
#' @examples
#' championship_games |>
#'   dplyr::distinct(game, white, black, result)
"championship_games"

#' Chess openings
#'
#' The 3,865 named lines of Lichess's table of chess openings, with their
#' codes in the Encyclopaedia of Chess Openings (ECO).
#'
#' @details
#' Each line is a well-known order of moves, or the most common one in games
#' of masters, that reaches the named position. Some openings have more than
#' one line, so that orders of moves that lead to the same position get the
#' same name. The names are in English, in the form
#' `"Opening: Variation, Subvariation"`. [opening_of()] names positions from
#' this table.
#'
#' @format A tibble with 3,865 rows and 5 columns:
#' \describe{
#'   \item{eco}{The code of the opening, from `"A00"` to `"E99"`.}
#'   \item{opening}{The name of the opening.}
#'   \item{san}{The moves of the line in standard algebraic notation, such as
#'     `"e4 c5"`.}
#'   \item{uci}{The same moves in UCI notation, such as `"e2e4 c7c5"`.}
#'   \item{fen}{The position at the end of the line in Forsyth-Edwards
#'     Notation.}
#' }
#'
#' @source The table <https://github.com/lichess-org/chess-openings>, which
#'   Lichess has placed in the public domain (CC0), as it stood on 20 November
#'   2026. The script `data-raw/openings.R` on
#'   <https://github.com/mcanzi/rafflesia-r> adds the moves in UCI
#'   notation and the positions.
#'
#' @examples
#' openings |>
#'   dplyr::count(volume = substr(eco, 1, 1))
"openings"
