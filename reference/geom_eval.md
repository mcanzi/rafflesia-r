# Draw the evaluation over a game

Fills the area below White's expected score in White's colour and the
area above it in Black's, with a line where the position is even.

## Usage

``` r
geom_eval(mapping = NULL, data = NULL, ...)
```

## Arguments

- mapping, data:

  The aesthetics and the data, as in other ggplot2 layers.

- ...:

  Other arguments of the layer, such as `na.rm` or `alpha`.

## Value

A ggplot2 layer.

## Details

`y` must be White's expected score from
[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md),
and `x` the half move or the move. Each game needs a plot, a facet or a
`group` of its own.
[`scale_y_eval()`](https://mcanzi.de/rafflesia-r/reference/scale_y_eval.md)
labels the axis in pawns. With
`scale_x_continuous(expand = expansion())` and, in facets,
`scales = "free_x"`, each graph fills its panel from the first half move
to the last.

## See also

[`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md)
for the colours of the board around the plot.

## Examples

``` r
library(ggplot2)

championship_games |>
  dplyr::filter(result != "1/2-1/2", ply > 0) |>
  ggplot(aes(ply, expected_score(cp_pgn, mate_pgn, fen))) +
  geom_eval() +
  scale_x_continuous(expand = expansion()) +
  scale_y_eval() +
  facet_wrap(vars(game), scales = "free_x") +
  labs(x = "Half move") +
  theme_rafflesia(palette = "autumn")
```
