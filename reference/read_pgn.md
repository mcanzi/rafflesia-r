# Read games in PGN

Reads chess games in Portable Game Notation (PGN), the format in which
chess websites and programs export games, into a tibble with one row for
each position.

## Usage

``` r
read_pgn(file)
```

## Arguments

- file:

  The path to a PGN file, which can be compressed with gzip, bzip2 or
  xz, a ZIP file with PGN files, or a connection.

## Value

A tibble with one row for each position:

- game:

  The number of the game in the file, from 1.

- event, site, date, round, white, black, result:

  The seven tags that every game in PGN has. `result` is a factor with
  the levels `"1-0"`, `"1/2-1/2"` and `"0-1"`, and `NA` for an
  unfinished game.

- Other tags:

  In snake case, in the order in which they first appear, such as
  `white_elo` for the tag `WhiteElo`. Tags that end in `Elo` are whole
  numbers, the others text.

- ply:

  The number of half moves played before the position, starting at 0.

- fen:

  The position in Forsyth-Edwards Notation.

- played:

  The move played in the position, in UCI notation, or `NA` at the end
  of the game.

- san:

  The same move in standard algebraic notation.

- mark_pgn:

  The mark of the move: `"!!"`, `"!"`, `"!?"`, `"?!"`, `"?"` or `"??"`,
  written after the move or as the glyphs `$1` to `$6` of the PGN
  standard, or `NA`.

- comment:

  The comment on the move, without the clock and the evaluation.

- clock:

  The time left on the clock of the side that played the move, in
  seconds, from the command `[%clk]` that Lichess and Chess.com write in
  the comments.

- spent:

  The time the move took, in seconds: the clock of the side after its
  previous move, minus `clock`, plus the increment of the tag
  `TimeControl`, such as 2 in `"180+2"`. It is `NA` for the first move
  of each side, which Lichess does not time, and when the clocks or a
  `TimeControl` of this form are missing.

- cp_pgn, mate_pgn:

  The evaluation of the position from the command `[%eval]`, which
  Lichess writes in the comments of analysed games, on the scale of `cp`
  and `mate` in
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md):
  hundredths of a pawn and moves to mate, positive when White is better.
  The comment after a move evaluates the position after it, so the
  evaluation is in the row of that position and can be compared with an
  analysis of `fen`.

- line_pgn:

  The first variation given for the move in `played`, as a list of
  character vectors of moves in UCI notation that start from `fen`, like
  `line` in
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).
  Empty where there is no variation.

Tags that a game does not have, and the values that PGN uses for unknown
tags, `"?"` and `"????.??.??"`, are `NA`.

## Details

Each game gives a row for the position before each move and one for the
position at its end, as in
[championship_games](https://mcanzi.de/rafflesia-r/reference/championship_games.md),
so the positions can go straight into
[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).
The moves are played by the rules from the standard starting position,
or from the tag `FEN` when a game has one. The first variation in
brackets after a move is read into `line_pgn`; variations inside
variations, comments before the first move and annotation glyphs other
than the six marks of moves are left out.

A game with a move that is not legal gives one row of missing values,
and a variation with a move that is not legal gives `NA` in `line_pgn`,
each with one warning that names them. So does a game whose tag
`Variant` names other rules, such as Chess960. King of the Hill and
Three-check have the moves of standard chess and are read. Files can be
in UTF-8 or in Latin-1, the character set of the PGN standard. A result
such as `1-0` ends a game, so games without tags are read too.

## See also

[`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md) to
write games and
[`opening_of()`](https://mcanzi.de/rafflesia-r/reference/opening_of.md)
to name their openings.

## Examples

``` r
games <- read_pgn(system.file("extdata", "championship_games.pgn", package = "rafflesia"))
games
#> # A tibble: 1,141 × 27
#>     game event        site  date  round white black result white_elo white_title
#>    <int> <chr>        <chr> <chr> <chr> <chr> <chr> <fct>      <int> <chr>      
#>  1     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  2     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  3     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  4     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  5     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  6     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  7     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  8     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#>  9     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#> 10     1 FIDE World … Gene… 2026… 1     Sind… Guke… 1/2-1…      2782 GM         
#> # ℹ 1,131 more rows
#> # ℹ 17 more variables: black_elo <int>, black_title <chr>, time_control <chr>,
#> #   eco <chr>, opening <chr>, game_url <chr>, ply <int>, fen <chr>,
#> #   played <chr>, san <chr>, mark_pgn <chr>, comment <chr>, clock <dbl>,
#> #   spent <dbl>, cp_pgn <int>, mate_pgn <int>, line_pgn <list>

games |>
  dplyr::filter(game == 1) |>
  dplyr::mutate(opening_of(fen)) |>
  dplyr::select(ply, san, eco, opening)
#> # A tibble: 77 × 4
#>      ply san   eco   opening                                       
#>    <int> <chr> <chr> <chr>                                         
#>  1     0 e4    NA    NA                                            
#>  2     1 e5    B00   King's Pawn Game                              
#>  3     2 Nf3   C20   King's Pawn Game                              
#>  4     3 Nc6   C40   King's Knight Opening                         
#>  5     4 Bb5   C44   King's Knight Opening: Normal Variation       
#>  6     5 Nf6   C60   Ruy Lopez                                     
#>  7     6 O-O   C65   Ruy Lopez: Berlin Defense                     
#>  8     7 Nxe4  C65   Ruy Lopez: Berlin Defense                     
#>  9     8 d4    C67   Ruy Lopez: Berlin Defense, Rio Gambit Accepted
#> 10     9 Nd6   NA    NA                                            
#> # ℹ 67 more rows
```
