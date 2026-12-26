# Judge moves

Marks the moves of games as `?!`, `?` or `??` by how much of the
expected score they lost, from evaluations such as those of
[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).

## Usage

``` r
judge_moves(fen, played, cp, mate, best = NULL)
```

## Arguments

- fen:

  The positions in Forsyth-Edwards Notation, in the order of play.

- played:

  The move played in each position, in UCI or standard algebraic
  notation, with `NA` at the end of a game.

- cp, mate:

  The evaluation of each position, as `cp` and `mate` from
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).

- best:

  The engine's best move in each position, as `move` from
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).
  `NULL`, the default, marks best moves too.

## Value

A tibble with one row per position:

- lost:

  The share of the expected score that the move lost for the side that
  played it, from -1 to 1. It is negative when the evaluation rose after
  the move, and `NA` when the move is missing or cannot be judged.

- mark:

  `"?!"`, `"?"` or `"??"`, or `NA`.

- accuracy:

  The accuracy of the move from 0 to 100, as Lichess computes it from
  the win percent the move lost: 100 when it lost nothing, about 65 for
  10 percent and about 26 for 30 percent. See
  [`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
  for the win percent and the accuracy of a game.

## Details

Each row is a position and the move played in it, as in
[`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md) and
[championship_games](https://mcanzi.de/rafflesia-r/reference/championship_games.md).
The move is judged by the expected score of the side that played it,
from
[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md),
before the move and in the next row, the position after it. A move that
loses 0.05 of the expected score is marked `?!`, 0.10 `?` and 0.15 `??`,
the limits of Lichess. On Lichess's scale of winning chances, from -1 to
1, these are 0.1, 0.2 and 0.3 (<https://github.com/lichess-org/lila>,
file `modules/tree/src/main/Advice.scala`). Lichess marks moves that
allow or lose a forced mate by rules of its own, so its marks can differ
there.

The engine's best move, `best`, is not marked, because then a deeper
search and not the move changed the evaluation. A move whose next row is
not the position after it, such as the last move of a game cut short
before the next game, is not judged, so games need no grouping.

## See also

[`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
for the accuracy of each side over a game,
[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
and
[`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
to draw the marks, and
[`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md) to
write them.

## Examples

``` r
championship_games |>
  dplyr::mutate(judge_moves(fen, played, cp_pgn, mate_pgn)) |>
  dplyr::filter(mark == "??") |>
  dplyr::select(game, ply, san, lost, mark, accuracy)
#> # A tibble: 8 × 6
#>    game   ply san    lost mark  accuracy
#>   <int> <int> <chr> <dbl> <chr>    <dbl>
#> 1     5    61 Qd2   0.342 ??        21.1
#> 2     5    67 Ke7   0.156 ??        50.2
#> 3     6    44 Qg4   0.312 ??        24.4
#> 4     9    53 Nxd2+ 0.171 ??        46.8
#> 5     9    62 e5    0.211 ??        38.9
#> 6    11   106 Rc4   0.221 ??        37.3
#> 7    12    50 Kd2   0.155 ??        50.4
#> 8    12    62 Qg2   0.170 ??        47.1

championship_games |>
  dplyr::filter(game == 6, ply <= 30) |>
  dplyr::mutate(analyse_positions(fen, depth = 4)) |>
  dplyr::mutate(judge_moves(fen, played, cp, mate, move)) |>
  dplyr::filter(!is.na(mark)) |>
  dplyr::select(ply, san, move, lost, mark)
#> # A tibble: 5 × 5
#>     ply san   move    lost mark 
#>   <int> <chr> <chr>  <dbl> <chr>
#> 1     1 c5    e7e5  0.0504 ?!   
#> 2    22 Qg3   f4h4  0.0989 ?!   
#> 3    26 Qxf3  g2f3  0.0579 ?!   
#> 4    28 Ne4   f1b5  0.175  ??   
#> 5    29 Be6   d8d5  0.0675 ?!   
```
