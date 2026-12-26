# Theme with the colours of the board

A ggplot2 theme with panels in the colour of the board's dark squares,
on which the light and the dark colours of
[`scale_colour_side()`](https://mcanzi.de/rafflesia-r/reference/scale_colour_side.md)
both stand out, inside the darker background that <https://mcanzi.de>
has in the same season. Layers without colours of their own are drawn in
the light colour of the pieces. The theme needs ggplot2 4.0.0 or later.

## Usage

``` r
theme_rafflesia(base_size = 11, palette = "winter")
```

## Arguments

- base_size:

  The size of the text in points.

- palette:

  The colours of the board, `"winter"`, `"spring"`, `"summer"` or
  `"autumn"`, as in
  [`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md).

## Value

A ggplot2 theme.

## Examples

``` r
library(ggplot2)

championship_games |>
  dplyr::distinct(game, white, result) |>
  ggplot(aes(white, fill = result)) +
  geom_bar() +
  scale_fill_side() +
  labs(x = "White", y = "Games", fill = "Result") +
  theme_rafflesia(palette = "autumn")
```
