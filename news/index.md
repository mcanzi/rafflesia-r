# Changelog

## rafflesia 0.3.1

- [`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
  gives an error for a value that an option of the engine does not take,
  which engines ignore without a message.
- An engine that fails or is interrupted while it starts no longer keeps
  running, and
  [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
  no longer waits forever when `moves` has more than about 1,600 half
  moves.
- [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
  reads glyphs written directly after a move, such as `e4$1`. A result,
  a bracket `{` or a line that looks like a tag no longer splits or
  joins games when it stands in a comment, a game without moves is no
  longer joined to the one after it, and a comment after the result no
  longer starts a game.
- [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
  names games of Chess960 and other variants in its warning and gives
  missing values for them. It read some of them with the rules of
  standard chess.
- [`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
  writes clocks just below a full minute as that minute, and gives an
  error for a `mark_pgn` that is not a mark.
- [`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
  gives the accuracy of Lichess for games that end in checkmate too,
  where it could be a point off.
- Reading games takes about 40% less time, and the other functions that
  play moves are faster too.

## rafflesia 0.3.0

- [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
  runs a chess engine that is installed on the computer and speaks the
  UCI protocol, Stockfish by default. The package no longer has an
  engine of its own, so it does not need V8, and `evaluate_positions()`,
  which used that engine, was removed.
- The rules of chess are written in R, so games, moves and openings are
  read without an engine.
- [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md),
  [`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
  and
  [`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md)
  have the argument `palette` for the colours of the board: `"winter"`,
  the default, `"spring"`, `"summer"` or `"autumn"`.
- [`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
  gives an error for an option that the engine does not have, which
  engines ignore without a message.
- A position at which the engine stops, such as one with nine white
  pawns in Stockfish, gives a row of missing values and a warning with
  the engine’s reason. An engine that stops at the starting position too
  gives an error.
- [`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
  writes the exact colours of the board on macOS too. It needs ragg as
  well as gifski.
- [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
  reads move numbers without dots, and
  [`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
  writes line breaks in tags as spaces.

## rafflesia 0.2.0

- The package is now a set of tools for chess games, with the title
  “Read, Analyse and Draw Chess Games”.
- [`read_pgn()`](https://mcanzi.de/rafflesia-r/reference/read_pgn.md)
  reads games in PGN into a tibble with one row per position, with the
  tags, the marks of the moves, comments, clock times, the time each
  move took, the first variation of each move and the evaluations of
  games analysed on Lichess. Files can be compressed or in ZIP archives.
  [`write_pgn()`](https://mcanzi.de/rafflesia-r/reference/write_pgn.md)
  writes such a table to a file, and with it an analysis: evaluations,
  marks and the engine’s lines.
- [`to_san()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) and
  [`to_uci()`](https://mcanzi.de/rafflesia-r/reference/to_san.md) write
  moves in standard algebraic notation and in UCI notation, and
  [`legal_moves()`](https://mcanzi.de/rafflesia-r/reference/legal_moves.md)
  lists the legal moves of positions.
- [`opening_of()`](https://mcanzi.de/rafflesia-r/reference/opening_of.md)
  names openings from `openings`, Lichess’s table of 3,865 openings with
  their ECO codes.
- [`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
  describes an engine that speaks the UCI protocol, such as Stockfish,
  which `analyse_positions(engine = )` uses in place of the package’s
  own and
  [`engine_version()`](https://mcanzi.de/rafflesia-r/reference/engine_version.md)
  names.
- [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
  takes moves in standard algebraic notation too, and names the half
  move of an illegal move. With `by_depth = TRUE` it adds the result of
  each depth of the search.
  [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
  draws arrows for moves in standard algebraic notation too.
- `championship_games` has the 13 games of the 2026 World Championship
  with clock times, evaluations and marks from Lichess, and
  `extdata/championship_games.pgn` has them in PGN. They are under the
  licence CC BY-SA 4.0. They replace `rafflesia_games`, the games that
  the engine played against itself.
- A position that occurs several times, with the same moves, is searched
  once, so games that share an opening take less time.
- [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
  draws the board of <https://mcanzi.de>: slate and ice blue squares,
  pieces at 82% of the square, coordinates inside the squares at the
  edge, and translucent salmon arrows. With `score`, it adds an
  evaluation bar beside the board in the colours of the pieces, with the
  score written below in the colour of the theme’s text, and `white` and
  `black` write the names of the players above and below the board.
  `last` shades the squares of the last move, and `mark` draws its mark
  in a rounded badge on the square the piece moved to.
- [`animate_game()`](https://mcanzi.de/rafflesia-r/reference/animate_game.md)
  writes a game as an animated GIF on the board of
  [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md),
  with the pieces sliding from square to square, the last move shaded,
  the marks of the moves, the evaluation bar following the game and the
  names of the players. Writing it needs gifski.
- [`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md)
  turns evaluations and mates into White’s expected score, from 0 when
  Black wins to 1 when White wins.
- [`judge_moves()`](https://mcanzi.de/rafflesia-r/reference/judge_moves.md)
  marks moves as `?!`, `?` or `??` when they lose 0.05, 0.10 or 0.15 of
  the expected score of the side that played them, the limits of
  Lichess, and gives the accuracy of each move as Lichess computes it.
  [`game_accuracy()`](https://mcanzi.de/rafflesia-r/reference/game_accuracy.md)
  gives the accuracy of each side over a game.
- [`geom_eval()`](https://mcanzi.de/rafflesia-r/reference/geom_eval.md)
  draws the evaluation over a game, and
  [`scale_y_eval()`](https://mcanzi.de/rafflesia-r/reference/scale_y_eval.md)
  labels its axis in pawns.
  [`scale_fill_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
  and
  [`scale_colour_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
  colour White, Black and results like the pieces, and
  [`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md)
  puts plots on the darker squares of the board and draws layers without
  colours of their own in the light colour of the pieces. Plots need
  ggplot2 4.0.0 or later.
- [`position_after()`](https://mcanzi.de/rafflesia-r/reference/position_after.md)
  plays moves on positions as written, also moves that the rules do not
  allow, and gives the positions that result.
- New hex logo: a photo of a green lizard on a branch.

## rafflesia 0.1.0

First version, with an engine of its own.

- [`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
  gives the best move, the evaluation and the expected line of play for
  a column of positions.
- `evaluate_positions()` evaluates positions without search.
- [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md)
  draws a position with ggplot2, with arrows for moves.
- `rafflesia_games` has the 2,823 positions of 24 games that the engine
  played against itself.
- [`engine_version()`](https://mcanzi.de/rafflesia-r/reference/engine_version.md)
  gives the release of the engine.
