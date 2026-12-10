# Discrete ggplot2 colour scales from a themekitr palette

Companions to
[`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md):
they colour the *data* from the same name-seeded palette that styles the
plot, so bars, points and lines match the theme instead of falling back
on ggplot2's default hues.

## Usage

``` r
scale_fill_rand(name = NULL, dark = NULL, version = NULL, ...)

scale_colour_rand(name = NULL, dark = NULL, version = NULL, ...)

scale_color_rand(name = NULL, dark = NULL, version = NULL, ...)
```

## Arguments

- name:

  A theme name, as in
  [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md).
  `NULL` follows the latest
  [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md).

- dark, version:

  `NULL` (default) follows the latest
  [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md)
  when `name` is also `NULL`, else `TRUE` and `"v2"`. Set them to
  override.

- ...:

  Passed to
  [`ggplot2::discrete_scale()`](https://ggplot2.tidyverse.org/reference/discrete_scale.html)
  (e.g. `name`, `breaks`, `labels`, `guide`).

## Value

A ggplot2 discrete scale.

## Details

The first two colours are the palette's `accent` and `accent2`. Further
categories rotate the hue by the golden angle at the accents' average
chroma and luminance, so the colours stay distinct and legible on the
theme's background. The sequence is prefix-stable: adding a category
never changes the colours already assigned.

With `name = NULL` (default) the scale follows the most recent
[`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md)
call, including its `dark` and `version`, so
`theme_rand("velvet-moth") + scale_fill_rand()` matches. Written before
the theme, or with no theme yet, `NULL` coins a fresh unrelated name, so
pass the name explicitly when the order is not theme first.

## Examples

``` r
if (rlang::is_installed("ggplot2", version = "3.5.0")) {
  library(ggplot2)
  ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
    geom_point(size = 3) +
    theme_rand("velvet-moth") +
    scale_colour_rand()

  # name the palette explicitly when the scale comes before the theme
  ggplot(mtcars, aes(factor(gear), fill = factor(cyl))) +
    geom_bar() +
    scale_fill_rand("velvet-moth") +
    theme_rand("velvet-moth")
}
#> themekitr v2  velvet-moth (dark) [ggplot2]
#> themekitr v2  velvet-moth (dark) [ggplot2]
```
