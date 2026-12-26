# Version of an engine

Gives the name and version of a chess engine. Results can change from
one version to the next, so report it with your analysis.

## Usage

``` r
engine_version(engine = "stockfish")
```

## Arguments

- engine:

  The path to the engine's program, or its name when the program is on
  the search path. The default is `"stockfish"`.
  [`uci_engine()`](https://mcanzi.de/rafflesia-r/reference/uci_engine.md)
  describes an engine with options.

## Value

A string, such as `"Stockfish 19"`.

## Examples

``` r
engine_version("stockfish")
#> [1] "Stockfish 17.1"
```
