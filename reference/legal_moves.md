# Legal moves

Lists the moves that the rules allow in each position.

## Usage

``` r
legal_moves(fen)
```

## Arguments

- fen:

  A character vector of positions in Forsyth-Edwards Notation. The last
  two fields, which count moves, can be left out.

## Value

A list with one character vector of moves in UCI notation for each
position, empty when the game is over. Inside
[`dplyr::mutate()`](https://dplyr.tidyverse.org/reference/mutate.html)
it becomes a list column, which
[`tidyr::unnest()`](https://tidyr.tidyverse.org/reference/unnest.html)
turns into one row per move. Missing positions give `NA`, and positions
that cannot be read do the same with one warning that names the rows.

## Examples

``` r
legal_moves("6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1")
#> [[1]]
#>  [1] "a1b1" "a1c1" "a1d1" "a1a2" "a1a3" "a1a4" "a1a5" "a1a6" "a1a7" "a1a8"
#> [11] "e1f1" "e1d1" "e1e2" "e1f2" "e1d2"
#> 

championship_games |>
  dplyr::filter(game == 1) |>
  dplyr::mutate(choices = lengths(legal_moves(fen))) |>
  dplyr::select(ply, san, choices)
#> # A tibble: 77 × 3
#>      ply san   choices
#>    <int> <chr>   <int>
#>  1     0 e4         20
#>  2     1 e5         20
#>  3     2 Nf3        29
#>  4     3 Nc6        29
#>  5     4 Bb5        27
#>  6     5 Nf6        30
#>  7     6 O-O        32
#>  8     7 Nxe4       28
#>  9     8 d4         29
#> 10     9 Nd6        37
#> # ℹ 67 more rows
```
