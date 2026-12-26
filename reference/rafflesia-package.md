# rafflesia: Read, Analyse and Draw Chess Games

Tools for chess games and positions in tidy tables. Games in Portable
Game Notation ('PGN') are read and written with one row per position,
moves are converted between standard algebraic notation and the notation
of the Universal Chess Interface ('UCI'), legal moves are listed, and
openings are named from the table of chess openings by 'Lichess'.
Positions are analysed by any engine that speaks 'UCI' and is installed
on the computer, such as 'Stockfish' <https://stockfishchess.org>. Moves
are marked as inaccuracies, mistakes and blunders by the limits of
'Lichess', and each side gets its accuracy over a game as 'Lichess'
computes it. Positions and the evaluation over games are drawn with
'ggplot2', and games are animated as 'GIF' files with 'gifski'.

## Details

[`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
reads games into a table with one row per position, and
[`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
writes them.
[`to_san()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) and
[`to_uci()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) write
moves in either notation,
[`legal_moves()`](https://mcanzi.de/rafflesia-r/reference/legal_moves.md)
lists the moves of a position,
[`position_after()`](https://mcanzi.de/rafflesia-r/reference/position_after.md)
plays moves, and
[`opening_of()`](https://mcanzi.de/rafflesia-r/reference/opening_of.md)
names openings from
[openings](https://mcanzi.de/rafflesia-r/reference/openings.md).

[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
searches positions for the best move with a chess engine installed on
the computer, such as 'Stockfish'.
[`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
sets the options of the engine and
[`engine_version()`](https://mcanzi.de/rafflesia-r/reference/engine_version.md)
names its version.
[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md)
turns evaluations into White's expected score,
[`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md)
marks the moves that lose some of it, and
[`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
gives the accuracy of each side as Lichess does.

[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
draws a position,
[`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
writes a game as a GIF, and
[`geom_eval()`](https://mcanzi.de/rafflesia-r/reference/geom_eval.md),
[`scale_y_eval()`](https://mcanzi.de/rafflesia-r/reference/scale_y_eval.md),
[`scale_colour_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
and
[`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md)
draw games with ggplot2.
[championship_games](https://mcanzi.de/rafflesia-r/reference/championship_games.md)
has games to try them on.

## See also

Useful links:

- <https://github.com/mcanzi/rafflesia-r>

- <https://mcanzi.de/rafflesia-r/>

- Report bugs at <https://github.com/mcanzi/rafflesia-r/issues>

## Author

**Maintainer**: Massimiliano Canzi <massimiliano.canzi@uni-konstanz.de>
([ORCID](https://orcid.org/0000-0001-6124-0321)) \[copyright holder\]

Authors:

- Massimiliano Canzi <massimiliano.canzi@uni-konstanz.de>
  ([ORCID](https://orcid.org/0000-0001-6124-0321)) \[copyright holder\]
