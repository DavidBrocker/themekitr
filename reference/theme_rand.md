# A reproducible random ggplot2 theme from a two-word name

The ggplot2 sibling of
[`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md).
It uses the same name-as-seed idea and the same HCL luminance lanes, so
`theme_rand("velvet-moth")` gives the plot the palette that
`random_theme("velvet-moth")` gives the editor. Every name rebuilds the
same theme on any machine; with no name, a fresh `adjective-noun` name
is coined (and reported in a message).

## Usage

``` r
theme_rand(
  name = NULL,
  dark = TRUE,
  base_size = 11,
  base_family = "",
  title_accent = TRUE,
  version = c("v2", "v1")
)
```

## Arguments

- name:

  A theme name. Case- and separator-insensitive: `"Velvet Moth"`,
  `"velvet moth"`, and `"velvet-moth"` all seed the same theme. If
  `NULL` (default), a random `adjective-noun` name is coined.

- dark:

  `TRUE` (default) for a dark theme, `FALSE` for light.

- base_size, base_family:

  Passed to
  [`ggplot2::theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html).

- title_accent:

  If `TRUE` (default), the plot title and facet strip text use the
  palette's accent colours. If `FALSE`, they use the plain foreground
  colour for a quieter plot.

- version:

  Generator version, `"v2"` (default) or `"v1"`, as in
  [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md).

## Value

A ggplot2 theme object, with `name`, `seed`, `version`, `dark` and
`palette` attributes.

## Details

The theme sets background, text, grid and strip colours, and (ggplot2
\>= 4.0) the default geom `ink`/`accent` so points, lines and bars pick
up the palette without extra scales. The full palette is kept on the
returned object: `attr(theme_rand("velvet-moth"), "palette")`, handy for
`scale_*_manual()`.

## See also

[`scale_fill_rand()`](https://davidbrocker.github.io/themekitr/reference/scale_rand.md)
and
[`scale_colour_rand()`](https://davidbrocker.github.io/themekitr/reference/scale_rand.md)
for matching data colours.

## Examples

``` r
if (rlang::is_installed("ggplot2", version = "3.5.0")) {
  library(ggplot2)
  ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
    geom_point(size = 3) +
    theme_rand("velvet-moth")

  # the palette rides along on the theme, handy for scale_*_manual()
  attr(theme_rand("velvet-moth"), "palette")
}
#> themekitr v2  velvet-moth (dark) [ggplot2]
#> themekitr v2  velvet-moth (dark) [ggplot2]
#>        bg        fg    accent   accent2     muted     error 
#> "#251D2E" "#F0EDF5" "#F487E7" "#91A5D7" "#8D8794" "#DF7A64" 
```
