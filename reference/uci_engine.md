# Chess engine

Describes a chess engine that speaks the Universal Chess Interface
(UCI), such as 'Stockfish', with its options, for
[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md).
The engine has to be installed on the computer, where it runs without a
connection to the internet.

## Usage

``` r
uci_engine(command, args = character(), options = list())
```

## Arguments

- command:

  The path to the engine's program, or its name when the program is on
  the search path, such as `"stockfish"`.

- args:

  Arguments for the program, as a character vector.

- options:

  Options of the engine as a named list, such as `list(Hash = 64)`, with
  `TRUE` or `FALSE` for options that are on or off. Each is set when the
  engine starts. A name that the engine does not list among its options,
  or a value that it does not list for the option, gives an error.

## Value

A list of class `rafflesia_engine` with the command, the arguments and
the options, for the argument `engine` of
[`analyse_positions()`](https://mcanzi.de/rafflesia-r/reference/analyse_positions.md)
and
[`engine_version()`](https://mcanzi.de/rafflesia-r/reference/engine_version.md).

## Examples

``` r
stockfish <- uci_engine("stockfish", options = list(Hash = 32))
engine_version(stockfish)
#> [1] "Stockfish 17.1"
analyse_positions("6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1", depth = 12, engine = stockfish)
#> # A tibble: 1 × 7
#>   fen                               move     cp  mate depth nodes line     
#>   <chr>                             <chr> <int> <int> <int> <dbl> <list>   
#> 1 6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1 a1a8     NA     1    12   180 <chr [1]>
```
