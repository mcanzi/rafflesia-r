# Accuracy of games

Gives the accuracy of each side over a game, from 0 to 100, as Lichess
computes it from the evaluations of the positions.

## Usage

``` r
game_accuracy(fen, cp, mate)
```

## Arguments

- fen:

  The positions of one game in Forsyth-Edwards Notation, in the order of
  play, including the final position.

- cp, mate:

  The evaluation of each position, as `cp` and `mate` from
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).

## Value

A tibble with one row and the columns `accuracy_white` and
`accuracy_black`, `NA` for a side without judged moves.

## Details

Each move gets an accuracy from the win percent that it lost for the
side that played it, as `accuracy` in
[`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md).
The accuracy of a side is the mean of two means of its moves: a mean
weighted by how much the win percent varies around each move, so that
moves in sharp positions count for more, and the harmonic mean, which
weighs poor moves heavily. This is the method of Lichess
(<https://github.com/lichess-org/lila>, file
`modules/analyse/src/main/AccuracyPercent.scala`).

The win percent is 100 times
[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md),
with evaluations limited to 10 pawns either way and mates counted as 10
pawns, as on Lichess. The first position counts as 0.15 pawns where its
evaluation is missing, as in games from
[`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md).
Other moves without an evaluation before and after them, or near a
missing evaluation, are left out.

With the evaluations of Lichess, `cp_pgn` and `mate_pgn`, the accuracy
is the one Lichess shows for games it analysed before October 2026.
Since then Lichess evaluates the first position too, which its PGN
leaves out, so the accuracy can differ by a point.

## See also

[`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md)
for the accuracy of each move.

## Examples

``` r
championship_games |>
  dplyr::summarise(game_accuracy(fen, cp_pgn, mate_pgn), .by = c(game, white, black))
#> # A tibble: 13 × 5
#>     game white              black              accuracy_white accuracy_black
#>    <int> <chr>              <chr>                       <dbl>          <dbl>
#>  1     1 Sindarov, Javokhir Gukesh D                     98.6           98.9
#>  2     2 Gukesh D           Sindarov, Javokhir           98.3           98.4
#>  3     3 Sindarov, Javokhir Gukesh D                     98.7           99.2
#>  4     4 Gukesh D           Sindarov, Javokhir           98.5           98.7
#>  5     5 Sindarov, Javokhir Gukesh D                     94.5           85.2
#>  6     6 Gukesh D           Sindarov, Javokhir           80.3           95.2
#>  7     7 Sindarov, Javokhir Gukesh D                     98.3           98.6
#>  8     8 Gukesh D           Sindarov, Javokhir           97.4           97.4
#>  9     9 Sindarov, Javokhir Gukesh D                     90.6           91.5
#> 10    10 Gukesh D           Sindarov, Javokhir           95.4           95.9
#> 11    11 Sindarov, Javokhir Gukesh D                     89.8           95.6
#> 12    12 Gukesh D           Sindarov, Javokhir           85.3           97.0
#> 13    13 Sindarov, Javokhir Gukesh D                     97.1           97.6
```
