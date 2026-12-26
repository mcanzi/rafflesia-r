## Test environments

- Local: macOS 27 (arm64), R 4.6.2
- win-builder: Windows Server 2022, R 4.6.2 and R devel
- GitHub Actions: ubuntu-latest (R devel, R release, R oldrel-1), macos-latest (R release), windows-latest (R release)

## R CMD check results

0 errors | 0 warnings | 1 note

- This is a new submission.

## Data under another licence

The games in `championship_games` and `inst/extdata/championship_games.pgn` come from a broadcast by Lichess and are
under the licence CC BY-SA 4.0. The help page of the data and `inst/COPYRIGHTS` name the source, the licence and the
changes. Everything else is under the MIT licence of the package or, for the table of openings, in the public domain (CC0).

## Chess engines

`analyse_positions()` runs a chess engine that the user has installed, such as Stockfish. The package contains no engine
and downloads none. The examples that need one run only where Stockfish is found, and the tests use a small script in
its place.
