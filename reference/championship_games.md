# Games of the 2026 World Championship

The positions of the 13 games between Gukesh D and Javokhir Sindarov at
the World Chess Championship in Geneva, played from 24 November to 10
December 2026. Sindarov won 7.5 to 5.5.

## Usage

``` r
championship_games
```

## Format

A tibble with 1,141 rows and 15 columns. Each row is a position, and the
last row of a game is its final position.

- game:

  The number of the game, from 1 to 13.

- date:

  The day on which the game was played.

- white, black:

  The names of the players.

- white_elo, black_elo:

  Their FIDE ratings.

- result:

  The result of the game, a factor with the levels `"1-0"` (White won),
  `"1/2-1/2"` (a draw) and `"0-1"` (Black won).

- ply:

  The number of half moves played before the position, starting at 0.

- fen:

  The position in Forsyth-Edwards Notation.

- played:

  The move played in the position, such as `"e2e4"`, or `NA` in the
  final position.

- san:

  The same move in standard algebraic notation, such as `"e4"`.

- mark_pgn:

  The mark that Lichess gave the move, `"?!"`, `"?"` or `"??"`, or `NA`.

- clock:

  The time left on the clock of the side that played the move, in
  seconds.

- cp_pgn, mate_pgn:

  The evaluation of the position in hundredths of a pawn, or the number
  of moves to mate, positive when White is better.

## Source

The broadcast
<https://lichess.org/broadcast/fide-world-chess-championship-2026/qfkdt8mn>
by Lichess, under the licence CC BY-SA 4.0
(<https://creativecommons.org/licenses/by-sa/4.0/>), which also applies
to this data set and to the PGN file. The script
`data-raw/championship_games.R` on
<https://github.com/mcanzi/rafflesia-r> leaves out the comments and some
tags and adds the positions.

## Details

The clock times, the evaluations and the marks of the moves come from
the broadcast of the match on Lichess. The evaluations are by
'Stockfish', so the games can be judged and drawn without an analysis,
and an analysis by another engine can be compared with them. The first
position of each game has no evaluation.

The file `extdata/championship_games.pgn` of the package has the same
games in PGN, with more tags, such as `eco` and `opening`. When it is
read with
[`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md),
`spent` is missing, because the time control changed after move 40.

## Examples

``` r
championship_games |>
  dplyr::distinct(game, white, black, result)
#> # A tibble: 13 × 4
#>     game white              black              result 
#>    <int> <chr>              <chr>              <fct>  
#>  1     1 Sindarov, Javokhir Gukesh D           1/2-1/2
#>  2     2 Gukesh D           Sindarov, Javokhir 1/2-1/2
#>  3     3 Sindarov, Javokhir Gukesh D           1/2-1/2
#>  4     4 Gukesh D           Sindarov, Javokhir 1/2-1/2
#>  5     5 Sindarov, Javokhir Gukesh D           1-0    
#>  6     6 Gukesh D           Sindarov, Javokhir 0-1    
#>  7     7 Sindarov, Javokhir Gukesh D           1/2-1/2
#>  8     8 Gukesh D           Sindarov, Javokhir 1/2-1/2
#>  9     9 Sindarov, Javokhir Gukesh D           1/2-1/2
#> 10    10 Gukesh D           Sindarov, Javokhir 1/2-1/2
#> 11    11 Sindarov, Javokhir Gukesh D           0-1    
#> 12    12 Gukesh D           Sindarov, Javokhir 0-1    
#> 13    13 Sindarov, Javokhir Gukesh D           1/2-1/2
```
