# Colours of the sides

Colours White and Black, and results, in the colours of the pieces in
[`plot_position()`](https://mcanzi.de/rafflesia-r/reference/plot_position.md):
light for `"White"` and `"1-0"`, dark for `"Black"` and `"0-1"`, and
grey for a draw, `"1/2-1/2"`. Other values are drawn in `na.value`, grey
by default.

## Usage

``` r
scale_colour_side(..., aesthetics = "colour")

scale_fill_side(..., aesthetics = "fill")
```

## Arguments

- ...:

  Other arguments of
  [`ggplot2::scale_colour_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html),
  such as `name`.

- aesthetics:

  The aesthetics the scale is for.

## Value

A ggplot2 scale.

## See also

[`theme_rafflesia()`](https://mcanzi.de/rafflesia-r/reference/theme_rafflesia.md),
on whose background both colours stand out.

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
