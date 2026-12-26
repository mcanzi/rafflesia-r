# Evaluation axis

Sets the y axis from 0, where Black mates, to 1, where White mates, for
White's expected score from
[`expected_score()`](https://mcanzi.de/rafflesia-r/reference/expected_score.md),
and labels it with evaluations in pawns.

## Usage

``` r
scale_y_eval(name = "Evaluation", ...)
```

## Arguments

- name:

  The title of the axis.

- ...:

  Other arguments of
  [`ggplot2::scale_y_continuous()`](https://ggplot2.tidyverse.org/reference/scale_continuous.html),
  such as `position`.

## Value

A ggplot2 scale.

## Details

Each label stands at the expected score of its evaluation, so the axis
shrinks large advantages: 2 pawns are at 0.68 and 5 pawns at 0.86.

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
