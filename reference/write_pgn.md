# Write games in PGN

Writes games from a table with one row for each position, such as one
from [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
or
[championship_games](https://mcanzi.de/rafflesia-r/reference/championship_games.md),
to a file in Portable Game Notation (PGN), which chess websites and
programs can import.

## Usage

``` r
write_pgn(data, file)
```

## Arguments

- data:

  A data frame with one row for each position, in the order of play, and
  the columns `game`, `fen` and `played`, the move played in each
  position in UCI or standard algebraic notation, with `NA` at the end
  of the game. Columns `mark_pgn`, `comment`, `clock`, `cp_pgn`,
  `mate_pgn` and `line_pgn`, as from
  [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md),
  are written with the moves: the marks as the glyphs `$1` to `$6` of
  the PGN standard, the variations in brackets after the moves they
  replace, the rest as comments. After
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
  and
  [`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md),
  `dplyr::mutate(cp_pgn = cp, mate_pgn = mate, mark_pgn = mark)` writes
  the analysis, and
  `line_pgn = dplyr::if_else(is.na(mark), list(character()), line)` adds
  the engine's line after each marked move, as Lichess does.

- file:

  The path of the file to write.

## Value

`data`, invisibly.

## Details

The moves of each game are played by the rules from its first position
and written in standard algebraic notation, whichever notation `played`
has. A game whose first position is not the standard starting position
gets the tags `SetUp` and `FEN`. Games with a move that is not legal are
left out, with one warning that names them, and so are games whose first
position is missing. Variations with a move that is not legal are left
out in the same way.

Columns with one value in each game become tags, named as in PGN:
`white_elo` becomes `WhiteElo` and `eco` becomes `ECO`. The seven tags
that every game must have come first, with `"?"` where they are missing,
and a missing `result` is written as `"*"`. Dates are written as in PGN,
such as `"2026.11.27"`. Other columns that change within a game are left
out. The character `}`, which ends a comment in PGN, is left out of
comments, and line breaks in tags and comments become spaces. The file
is in UTF-8.

## Examples

``` r
file <- tempfile(fileext = ".pgn")
championship_games |>
  dplyr::filter(game <= 2) |>
  write_pgn(file)
readLines(file, n = 15)
#>  [1] "[Event \"?\"]"                                                                  
#>  [2] "[Site \"?\"]"                                                                   
#>  [3] "[Date \"2026.11.24\"]"                                                          
#>  [4] "[Round \"?\"]"                                                                  
#>  [5] "[White \"Sindarov, Javokhir\"]"                                                 
#>  [6] "[Black \"Gukesh D\"]"                                                           
#>  [7] "[Result \"1/2-1/2\"]"                                                           
#>  [8] "[WhiteElo \"2782\"]"                                                            
#>  [9] "[BlackElo \"2710\"]"                                                            
#> [10] ""                                                                               
#> [11] "1. e4 { [%eval 0.18] [%clk 1:59:50] } 1... e5 { [%eval 0.22] [%clk 1:59:52] }"  
#> [12] "2. Nf3 { [%eval 0.18] [%clk 1:59:37] } 2... Nc6 { [%eval 0.22] [%clk 1:59:45] }"
#> [13] "3. Bb5 { [%eval 0.15] [%clk 1:59:20] } 3... Nf6 { [%eval 0.17] [%clk 1:59:36] }"
#> [14] "4. O-O { [%eval 0.11] [%clk 1:58:09] } 4... Nxe4 { [%eval 0.14]"                
#> [15] "[%clk 1:59:29] } 5. d4 { [%eval 0.14] [%clk 1:57:56] } 5... Nd6 { [%eval 0.16]" 
unlink(file)
```
