# Changelog

## themekitr 0.1.0

- First release.
- [`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md)
  builds a full `.rstheme` file from a few role colors, and
  [`quick_theme()`](https://davidbrocker.github.io/themekitr/reference/quick_theme.md)
  and the Quick Theme addin apply it in RStudio.
- [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md)
  grows a reproducible theme from a two-word name.
- [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md):
  a seeded ggplot2 theme, the sibling of
  [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md).
  The same name gives the same palette in the editor and in plots, and
  the `dark` and `version` arguments work the same way.
  `title_accent = FALSE` quiets the title and facet labels. On ggplot2
  \>= 4.0 the default geom colors follow the palette. ggplot2 is a
  suggested package.
- [`scale_fill_rand()`](https://davidbrocker.github.io/themekitr/reference/scale_rand.md),
  [`scale_colour_rand()`](https://davidbrocker.github.io/themekitr/reference/scale_rand.md)
  (and
  [`scale_color_rand()`](https://davidbrocker.github.io/themekitr/reference/scale_rand.md)):
  discrete scales that color the data from the same name-seeded palette
  as
  [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md).
  The first two colors are the palette’s accents, and further categories
  are added without changing earlier ones. With no `name`, they follow
  the most recent
  [`theme_rand()`](https://davidbrocker.github.io/themekitr/reference/theme_rand.md).
- [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md)
  gains a `version` argument. The new default, `"v2"`, keeps every dark
  theme identical to v1 (so names like `"russet-drake"` look the same)
  and darkens the accent, comment and error colors of light themes so
  they meet the same contrast bar as dark ones. `version = "v1"`
  rebuilds a light theme exactly as v1 made it.
- Coined names now draw from 64 adjectives and 64 nouns (4,096 names, up
  from 576). Named themes are unaffected: a palette depends only on its
  name.
- A “Theme Gallery” article previews a set of named themes.
- Tests pin the palettes of existing names so a future change can’t
  silently rebrand them.
