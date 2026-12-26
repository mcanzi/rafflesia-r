# Names of openings

Gives the code in the Encyclopaedia of Chess Openings (ECO) and the name
of each position that has one in
[openings](https://mcanzi.de/rafflesia-r/reference/openings.md).

## Usage

``` r
opening_of(fen)
```

## Arguments

- fen:

  A character vector of positions in Forsyth-Edwards Notation. The last
  two fields, which count moves, can be left out.

## Value

A tibble with one row per position, in the order of `fen`:

- eco:

  The code of the opening, from `"A00"` to `"E99"`.

- opening:

  The name of the opening, such as
  `"Sicilian Defense: Najdorf Variation"`.

## Details

A position is found by its pieces, the side to move and the castling
rights, so it is named whichever order of moves reached it. Positions
after the opening, and positions that no named line reaches, are `NA`.
To name the opening of each game, fill the names down within the game,
so that each position gets the last name reached before it (see the
examples). This is how Lichess names the openings of games.

One position has two names in
[openings](https://mcanzi.de/rafflesia-r/reference/openings.md), and
gets the first.

## Examples

``` r
opening_of(position_after(
  "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
  c("e2e4 c7c5", "e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6")
))
#> # A tibble: 2 × 2
#>   eco   opening                            
#>   <chr> <chr>                              
#> 1 B20   Sicilian Defense                   
#> 2 B90   Sicilian Defense: Najdorf Variation

if (requireNamespace("tidyr", quietly = TRUE)) {
  championship_games |>
    dplyr::mutate(opening_of(fen), .by = game, .keep = "none") |>
    tidyr::fill(eco, opening, .by = game) |>
    dplyr::slice_tail(n = 1, by = game)
}
#> # A tibble: 13 × 3
#>     game eco   opening                                                          
#>    <int> <chr> <chr>                                                            
#>  1     1 C67   Ruy Lopez: Berlin Defense, l'Hermet Variation, Berlin Wall Defen…
#>  2     2 D02   Queen's Pawn Game: London System                                 
#>  3     3 C67   Ruy Lopez: Berlin Defense, Cordel Variation                      
#>  4     4 C43   Petrov's Defense: Modern Attack                                  
#>  5     5 A05   King's Indian Attack                                             
#>  6     6 B27   Sicilian Defense: Hyperaccelerated Dragon                        
#>  7     7 C01   French Defense: Exchange Variation                               
#>  8     8 A30   English Opening: Symmetrical Variation                           
#>  9     9 B06   Modern Defense                                                   
#> 10    10 C42   Petrov's Defense: Nimzowitsch Attack                             
#> 11    11 A05   King's Indian Attack                                             
#> 12    12 C42   Petrov's Defense: Nimzowitsch Attack                             
#> 13    13 B22   Sicilian Defense: Alapin Variation                               
```
