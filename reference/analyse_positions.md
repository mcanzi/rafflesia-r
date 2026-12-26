# Analyse chess positions

Searches each position with a chess engine, such as 'Stockfish', and
returns the best move, the evaluation and the line of play the engine
expects.

## Usage

``` r
analyse_positions(
  fen,
  depth = if (is.null(ms)) 10 else 60,
  ms = NULL,
  moves = NULL,
  engine = "stockfish",
  by_depth = FALSE
)
```

## Arguments

- fen:

  A character vector of positions in Forsyth-Edwards Notation. The last
  two fields, which count moves, can be left out.

- depth:

  The depth of the search in half moves, from 1 to 60. The default is
  10, or 60 when `ms` is given.

- ms:

  The most time to think about each position, in milliseconds. `NULL`,
  the default, sets no limit.

- moves:

  The moves played since each position, so that the engine analyses the
  position after them and sees repetitions. Either a character vector
  with the moves of one position in each string, such as `"e2e4 e7e5"`
  or `"e4 e5"`, or a list of character vectors, such as
  `list(c("e2e4", "e7e5"))`. Moves can be written in UCI notation or in
  standard algebraic notation (SAN). One position can be combined with
  several sequences of moves.

- engine:

  The path to the engine's program, or its name when the program is on
  the search path. The default is `"stockfish"`.
  [`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
  describes an engine with options.

- by_depth:

  If `TRUE`, the result has the column `by_depth` with the result of
  each depth the search completed.

## Value

A tibble with one row per position, in the order of `fen`:

- fen:

  The position as given.

- move:

  The best move, as the square it starts from and the square it goes to,
  such as `"e2e4"`. A promotion ends in the letter of the new piece,
  such as `"e7e8q"`, and castling is the move of the king.

- cp:

  The evaluation in hundredths of a pawn, positive when White is better.
  `NA` when a mate was found.

- mate:

  The number of moves to mate, positive when White mates and negative
  when Black mates. `NA` when no mate was found.

- depth:

  The depth reached, in half moves. It is lower than asked for when a
  mate was found or the time was over.

- nodes:

  The number of positions searched.

- line:

  A list of character vectors with the best moves for both sides, at
  most eight, starting with `move`.

- by_depth:

  With `by_depth = TRUE`, a list of tibbles with the columns `move`,
  `cp`, `mate`, `depth`, `nodes` and `line` and one row for each depth,
  from 1 to the depth reached. `nodes` counts the positions searched up
  to that depth. A position without legal moves has no rows, and a
  position that cannot be read has `NULL`.
  [`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html)
  turns them into one row per position and depth, which shows at which
  depth the engine finds a move.

## Details

The engine is a program of its own, which has to be installed on the
computer. 'Stockfish' is free and can be downloaded from
<https://stockfishchess.org>. The engine is started once for each call.

With `depth` alone, the engine forgets everything between positions and
always searches equally far. With one thread, the default of most
engines, a position then gets the same result on every computer,
wherever it stands in the data. With `ms`, the result depends on the
speed of the computer.

Each additional half move takes longer than the one before. Try a few
rows first to see how long your data will take.

A position without legal moves has `NA` as `move`, an empty `line` and a
`depth` of 0. Its `mate` is 0 when the side to move is checkmated, and
its `cp` is 0 when it is stalemate.

Missing positions give a row of missing values. Positions that cannot be
read, positions with an illegal move in `moves` and positions at which
the engine stops do the same with one warning that names the rows.
'Stockfish' stops at positions that no game can reach, such as one with
nine white pawns. The engine is then started again for the next
position. An engine that also stops at the starting position of chess
gives an error.

Each engine evaluates on a scale of its own, so `cp` of two engines
cannot be compared directly.

## See also

[`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
to set the options of an engine,
[`to_san()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) to write
`line` in standard algebraic notation and
[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
to draw a position.

## Examples

``` r
analyse_positions(c(
  "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3",
  "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1"
), depth = 6)
#> # A tibble: 2 × 7
#>   fen                                        move     cp  mate depth nodes line 
#>   <chr>                                      <chr> <int> <int> <int> <dbl> <lis>
#> 1 r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PP… d2d4     57    NA     6  1715 <chr>
#> 2 6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1          a1a8     NA     1     6    90 <chr>

championship_games |>
  dplyr::filter(game == 1, ply <= 12) |>
  dplyr::mutate(analyse_positions(fen, depth = 4)) |>
  dplyr::select(ply, san, move, cp, depth, nodes)
#> # A tibble: 13 × 6
#>      ply san   move     cp depth nodes
#>    <int> <chr> <chr> <int> <int> <dbl>
#>  1     0 e4    g1f3     39     4   512
#>  2     1 e5    e7e5      8     4   134
#>  3     2 Nf3   f1c4     46     4   162
#>  4     3 Nc6   b8c6     22     4   275
#>  5     4 Bb5   f1c4     44     4   160
#>  6     5 Nf6   d8f6     16     4   386
#>  7     6 O-O   d2d3     10     4   181
#>  8     7 Nxe4  f6e4     -1     4   136
#>  9     8 d4    f1e1     15     4   226
#> 10     9 Nd6   e5d4     16     4   212
#> 11    10 Bxc6  b5c6     38     4   192
#> 12    11 dxc6  d7c6     65     4   156
#> 13    12 dxe5  d4e5     43     4   214

deeper <- analyse_positions(championship_games$fen[20], depth = 6, by_depth = TRUE)
deeper$by_depth[[1]]
#> # A tibble: 6 × 6
#>   move     cp  mate depth nodes line     
#>   <chr> <int> <int> <int> <dbl> <list>   
#> 1 f8e7     26    NA     1    28 <chr [1]>
#> 2 f8e7     11    NA     2    60 <chr [1]>
#> 3 f8e7      2    NA     3    99 <chr [1]>
#> 4 f5e7     21    NA     4   567 <chr [1]>
#> 5 f5e7     19    NA     5   627 <chr [6]>
#> 6 f5e7     19    NA     6   671 <chr [6]>
```
