# rafflesia

rafflesia reads, analyses and draws chess games in R. Games become a
tibble with one row per position, which dplyr and ggplot2 take as it is.
Openings get their names, and inaccuracies, mistakes and blunders are
marked by the limits of Lichess. The positions can be analysed by any
engine that speaks the Universal Chess Interface
([UCI](https://backscattering.de/chess/uci/)), such as
[Stockfish](https://stockfishchess.org).

## Installation

``` r

install.packages("pak")
pak::pak("mcanzi/rafflesia-r")
```

Analysing positions also needs a chess engine on the computer.
[Stockfish](https://stockfishchess.org/download/) is free, and on macOS
`brew install stockfish` installs it. Everything else works without an
engine.

## Read games

Lichess, Chess.com and most chess programs export games in [Portable
Game Notation](https://en.wikipedia.org/wiki/Portable_Game_Notation)
(PGN).
[`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
reads a file of games. The package has one with the 13 games of the 2026
World Championship, in which Javokhir Sindarov beat Gukesh D 7.5 to 5.5:

``` r

library(rafflesia)
library(dplyr)

games <- read_pgn(system.file("extdata", "championship_games.pgn", package = "rafflesia"))
games |>
  select(game, white, black, ply, fen, played, san)
#> # A tibble: 1,141 x 7
#>    game white              black      ply fen                                           played san  
#>   <int> <chr>              <chr>    <int> <chr>                                         <chr>  <chr>
#> 1     1 Sindarov, Javokhir Gukesh D     0 rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR ~ e2e4   e4   
#> 2     1 Sindarov, Javokhir Gukesh D     1 rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBN~ e7e5   e5   
#> 3     1 Sindarov, Javokhir Gukesh D     2 rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQK~ g1f3   Nf3  
#> 4     1 Sindarov, Javokhir Gukesh D     3 rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNB~ b8c6   Nc6  
#> # i 1,137 more rows
```

Each game has a row for the position before each move and one for its
final position. `fen` is the position in [Forsyth-Edwards
Notation](https://en.wikipedia.org/wiki/Forsyth%E2%80%93Edwards_Notation)
(FEN), which most chess programs and websites can copy. `played` is the
move in UCI notation, the square it starts from and the square it goes
to, as engines write moves. `san` is the same move in standard algebraic
notation (SAN), as books and websites write them. The tags of the games,
such as `white_elo`, are columns too.

Other columns hold what the file says about each move: marks such as
`?!` in `mark_pgn`, the comments, the first variation in `line_pgn`, and
the clock times that Lichess and Chess.com write, with the time the move
took in `spent`. The evaluations of games analysed on Lichess are in
`cp_pgn` and `mate_pgn`.

Files can be compressed, or ZIP archives of PGN files.
[`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
writes such a table back to a file. The championship games are also in
the data set `championship_games`, which the examples below use.

## Moves and positions

[`to_san()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) and
[`to_uci()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) write
moves in either notation,
[`position_after()`](https://mcanzi.de/rafflesia-r/reference/position_after.md)
gives the position after some moves, and
[`legal_moves()`](https://mcanzi.de/rafflesia-r/reference/legal_moves.md)
lists the moves of a position.

``` r

start <- "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
to_uci(start, "e4 e5 Nf3 Nc6 Bb5")
#> [1] "e2e4 e7e5 g1f3 b8c6 f1b5"

after <- position_after(start, "e2e4 e7e5 g1f3 b8c6")
after
#> [1] "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3"
lengths(legal_moves(after))
#> [1] 27
```

[`position_after()`](https://mcanzi.de/rafflesia-r/reference/position_after.md)
makes the moves as written, even when the rules do not allow them, so a
game recorded with a mistake can still be followed to its end. The other
functions play by the rules and name the moves that are not legal.

## Name openings

[`opening_of()`](https://mcanzi.de/rafflesia-r/reference/opening_of.md)
names positions from `openings`, the 3,865 openings in [Lichess’s
table](https://github.com/lichess-org/chess-openings). A position is
found whichever order of moves reached it. Filled down within each game,
the names give the opening of every game:

``` r

library(tidyr)

championship_games |>
  mutate(opening_of(fen)) |>
  fill(eco, opening, .by = game) |>
  slice_tail(n = 1, by = game) |>
  count(eco, opening, sort = TRUE)
#> # A tibble: 11 x 3
#>   eco   opening                                                                n
#>   <chr> <chr>                                                              <int>
#> 1 A05   King's Indian Attack                                                   2
#> 2 C42   Petrov's Defense: Nimzowitsch Attack                                   2
#> 3 A30   English Opening: Symmetrical Variation                                 1
#> 4 B06   Modern Defense                                                         1
#> # i 7 more rows
```

## Analyse positions

[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
searches positions with an engine and returns the best move, the
evaluation and the expected line of play. It uses Stockfish unless it
gets another engine:

``` r

best <- analyse_positions(c(
  "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3",
  "6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1"
))
best
#> # A tibble: 2 x 7
#>   fen                                                            move     cp  mate depth nodes line 
#>   <chr>                                                          <chr> <int> <int> <int> <dbl> <lis>
#> 1 r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - ~ f1c4     35    NA    10  6444 <chr>
#> 2 6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1                              a1a8     NA     1    10   150 <chr>
```

`cp` is the evaluation in hundredths of a pawn and `mate` the number of
moves to mate. Both are positive when White is better. `line` holds the
best moves for both sides.

The search goes to a fixed depth, 10 half moves by default, and the
engine forgets everything between positions. The same version of an
engine therefore gives the same result on every computer, as long as it
runs on one thread, the default of Stockfish. `ms` sets a time limit for
each position instead.

With `by_depth = TRUE`, the column `by_depth` has the result of each
depth, which shows how the engine’s choice changes as it looks further
ahead:

``` r

deep <- analyse_positions(best$fen[1], by_depth = TRUE)
deep$by_depth[[1]] |>
  select(depth, move, cp, nodes)
#> # A tibble: 10 x 4
#>    depth move     cp nodes
#>    <int> <chr> <int> <dbl>
#>  1     1 c2c3     38    30
#>  2     2 c2c3     52    63
#>  3     3 c2c3     63   218
#>  4     4 f1b5     36  1423
#>  5     5 f1b5     43  1498
#>  6     6 f1b5     43  1566
#>  7     7 f1c4     39  4649
#>  8     8 f1c4     35  6121
#>  9     9 f1c4     35  6263
#> 10    10 f1c4     35  6444
```

A position that cannot be read, or that the engine refuses, gives a row
of missing values, and one warning names all such rows.

The time that an engine needs grows with the depth. These are averages
for Stockfish 19 over 100 positions from `championship_games` on a
MacBook Pro with an M4 Pro:

| Depth | Time per position |
|-------|-------------------|
| 10    | 0.03 seconds      |
| 14    | 0.13 seconds      |
| 18    | 0.65 seconds      |

## Choose an engine

[`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
takes the path to the program of an engine, or its name when it is on
the search path, and its options. An option that the engine does not
have, or a value it does not take, gives an error:

``` r

stockfish <- uci_engine("stockfish", options = list(Hash = 64))
analyse_positions(after, depth = 20, engine = stockfish)
#> # A tibble: 1 x 7
#>   fen                                                           move     cp  mate depth  nodes line 
#>   <chr>                                                         <chr> <int> <int> <int>  <dbl> <lis>
#> 1 r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -~ f1b5     22    NA    20 996312 <chr>
```

Which moves are marked depends on the engine and the depth. Lichess,
which uses Stockfish, marks 40 moves of the championship games as
inaccuracies, mistakes or blunders. With Stockfish 19 at depth 18 and
its default options,
[`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md)
(see below) marks 27 of these moves and 12 others.

Each engine evaluates on its own scale, so `cp` from two engines cannot
be compared directly.
[`engine_version()`](https://mcanzi.de/rafflesia-r/reference/engine_version.md)
gives the name and version of an engine. Evaluations can change from one
version to the next, so report it with your analysis. The engine runs on
the computer, and nothing is sent over the internet.

## Add the results to a table

Inside [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html),
the results become columns of the table:

``` r

game_12 <- championship_games |>
  filter(game == 12) |>
  mutate(analyse_positions(fen, depth = 18, engine = stockfish), best = to_san(fen, move))
game_12 |>
  select(ply, san, best, cp, cp_pgn)
#> # A tibble: 67 x 5
#>     ply san   best     cp cp_pgn
#>   <int> <chr> <chr> <int>  <int>
#> 1     0 e4    e4       37     NA
#> 2     1 e5    e5       32     18
#> 3     2 Nf3   Nf3      28     22
#> 4     3 Nf6   Nc6      30     18
#> # i 63 more rows
```

`cp_pgn` is the evaluation that Lichess wrote in the file, also by
Stockfish.

## Judge moves

[`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md)
marks the moves that lose some of the expected score of the side that
played them: `?!` from 0.05, `?` from 0.10 and `??` from 0.15, the
limits of Lichess. The engine’s best move is not marked:

``` r

judged <- game_12 |>
  mutate(judge_moves(fen, played, cp, mate, move))
judged |>
  filter(!is.na(mark) | !is.na(mark_pgn)) |>
  select(ply, san, lost, mark, mark_pgn, accuracy)
#> # A tibble: 5 x 6
#>     ply san     lost mark  mark_pgn accuracy
#>   <int> <chr>  <dbl> <chr> <chr>       <dbl>
#> 1    48 Kc1   0.0320 <NA>  ?!           87.6
#> 2    50 Kd2   0.0852 ?!    ??           69.0
#> 3    53 Bf4+  0.0742 ?!    ?!           72.5
#> 4    60 Rg7   0.107  ?     ?            62.6
#> 5    62 Qg2   0.166  ??    ??           48.0
```

`mark_pgn` is the mark that Lichess gave the move. `lost` is the share
of the expected score that the move lost, and `accuracy` the accuracy of
the move as Lichess computes it, 100 for a move that loses nothing.
[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
and
[`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
draw the marks, and
[`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
writes them with the evaluations and, after each marked move, the
engine’s line, as Lichess does:

``` r

judged |>
  mutate(cp_pgn = cp, mate_pgn = mate, mark_pgn = mark, line_pgn = if_else(is.na(mark), list(character()), line)) |>
  write_pgn("game_12.pgn")
```

    32. Qg2 $4 { [%eval -6.64] [%clk 0:07:55] } (32. b4 d5 33. Kb2 dxc4 34. Be4 b6 35. Qf1 Bc6) 32... c5 { [%eval -6.83] [%clk 0:36:08] }

[`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
gives the accuracy of each side over a game, as Lichess shows it after a
game. Games from Lichess that have evaluations need no analysis:

``` r

championship_games |>
  filter(result != "1/2-1/2") |>
  summarise(game_accuracy(fen, cp_pgn, mate_pgn), .by = c(game, white, black, result))
#> # A tibble: 4 x 6
#>    game white              black              result accuracy_white accuracy_black
#>   <int> <chr>              <chr>              <fct>           <dbl>          <dbl>
#> 1     5 Sindarov, Javokhir Gukesh D           1-0              94.5           85.2
#> 2     6 Gukesh D           Sindarov, Javokhir 0-1              80.3           95.2
#> 3    11 Sindarov, Javokhir Gukesh D           0-1              89.8           95.6
#> 4    12 Gukesh D           Sindarov, Javokhir 0-1              85.3           97.0
```

## Draw a position

[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
draws a position, here with the engine’s best move as an arrow and the
evaluation as a bar:

``` r

fen <- best$fen[1]
plot_position(fen, arrows = best$move[1], score = expected_score(best$cp[1]))
```

![A chess board after the moves e4 e5, Nf3 Nc6, with an arrow from f1 to
c4 and, to the right, an evaluation bar that is light up to just above
the middle and labelled 0.53](reference/figures/position.png)

The result is a ggplot object with alt text that lists the pieces.
Arrows can be written in either notation, and `white` and `black` write
the names of the players. `last` shades the squares of the move that led
to the position, and `mark` adds its mark in a rounded badge: teal, blue
and violet for good moves, yellow, orange and red for bad ones. `score`
adds the evaluation bar, light from White’s side up to White’s expected
score (see below). Drawing needs ggplot2 4.0.0 or later.

The board has four palettes, named after the seasons. `palette` sets the
colours of the squares, the arrows and the last move, and is `"winter"`
unless another one is given:

``` r

plot_position(fen, arrows = "f1c4", last = "b8c6", palette = "autumn")
```

The four palettes are, from the left, winter, spring, summer and autumn:

![The same position on four chess boards, in slate blue, mauve, sand and
moss green, each with an arrow from f1 to c4 and the squares of the last
move, b8 to c6, shaded](reference/figures/palettes.png)

## Animate a game

[`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
writes a game as a GIF on the same board, with the pieces sliding from
square to square, the last move shaded, the marks of the moves, the
evaluation bar following the game and the names of the players. It needs
the packages gifski and ragg. This is game 6 of the championship, which
Sindarov won with Black:

``` r

championship_games |>
  filter(game == 6) |>
  mutate(analyse_positions(fen, depth = 18, engine = stockfish), judge_moves(fen, played, cp, mate, move)) |>
  animate_game(
    "game.gif", score = expected_score(cp, mate, fen), mark = mark,
    white = paste0(white, " (", white_elo, ")"), black = paste0(black, " (", black_elo, ")"), palette = "autumn"
  )
```

![Game 6 of the 2026 World Championship, Gukesh D (2710) with White
against Sindarov, Javokhir (2782), with the pieces sliding from square
to square, the squares of each move shaded and the evaluation bar beside
the board moving with them. Stockfish marks 16... Bd5 with ?! in a
yellow badge, 21. Qe2 with ? in an orange one and 23. Qg4 with ?? in a
red one. After 25. Bxc4 Qxc4, White
resigns.](reference/figures/game.gif)

Each half move lasts a second by default, of which the piece slides for
0.4 seconds at 25 frames per second. A frame takes about 0.08 seconds to
draw, so the 50 half moves of this game take about 40 seconds.

## Draw games

[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md)
turns `cp` and `mate` into White’s expected score, from 0 when Black
wins to 1 when White wins, so that mates and large advantages fit on one
axis.
[`geom_eval()`](https://mcanzi.de/rafflesia-r/reference/geom_eval.md)
draws it over a game, and
[`scale_y_eval()`](https://mcanzi.de/rafflesia-r/reference/scale_y_eval.md)
labels the axis in pawns. With a free x axis in each facet and no space
added to it, each graph fills its panel.
[`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md)
puts a plot on the darker squares of the board, in the same four
palettes.

``` r

library(ggplot2)

championship_games |>
  filter(result != "1/2-1/2", ply > 0) |>
  ggplot(aes(ply, expected_score(cp_pgn, mate_pgn, fen))) +
  geom_eval() +
  scale_x_continuous(expand = expansion()) +
  scale_y_eval() +
  facet_wrap(vars(game), scales = "free_x") +
  labs(x = "Half move") +
  theme_rafflesia(palette = "autumn")
```

![Evaluation graphs of games 5, 6, 11 and 12, light below the evaluation
and dark above it. Each game is about even until one side gains a large
advantage and wins: White in game 5, after 62 half moves, and Black in
the others, after 45, 107 and 51 half
moves.](reference/figures/games.png)

[`scale_fill_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
and
[`scale_colour_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
give `"White"` and `"1-0"` the light colour of the pieces, `"Black"` and
`"0-1"` the dark one, and a draw, `"1/2-1/2"`, grey.

## Development

The scripts in `data-raw` make the parts that are not written by hand.
`palette.R` reads the default board and the three `data-board` choices
from <https://mcanzi.de/css/palette.css> independently of the page
season, `shade.R` draws the shade of each part in `pieces.svg` as a rim
on the side away from the light, `pieces.R` turns the drawings into
polygons with rims, both reading them with `paths.R`,
`championship_games.R` downloads the games from Lichess, `openings.R`
adds moves and positions to Lichess’s table of openings, and `figure.R`
draws the figures above, for which it needs Stockfish. After a change to
a colour, run `palette.R` and `figure.R`; after a change to a drawing,
run `shade.R`, `pieces.R` and `figure.R`.

## Licence

MIT licence, see
[`LICENSE.md`](https://github.com/mcanzi/rafflesia-r/blob/main/LICENSE.md).
The pieces were made for this project and have the same licence. The
championship games come from the [broadcast by
Lichess](https://lichess.org/broadcast/fide-world-chess-championship-2026/qfkdt8mn)
and are under the licence [CC BY-SA
4.0](https://creativecommons.org/licenses/by-sa/4.0/), like the figures
drawn from them. Lichess has placed its table of openings in the public
domain (CC0).

## AI usage disclosure

Generative AI was used in the development of this repository.

### Models and tools

- Claude Opus 5.5 (Anthropic), in Claude Code 2.1 and in Posit Assistant
  1.16 for RStudio 2026.11.0
- GLM 5.3 Flash (Z.ai), in Posit Assistant 1.16 for RStudio 2026.11.0

### Scope

Both models were used to refactor, debug and review the code, to write
tests and to draft the documentation. Some of this work was carried out
in agentic mode: the models edited files and ran code under the author’s
direction.

### Human oversight

The author made all primary architectural and design decisions, reviewed
and validated all AI-generated content before including it, and modified
it where necessary. The author takes full responsibility for the
accuracy, licensing and compliance of all content in this repository.
