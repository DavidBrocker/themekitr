# themekitr (development version)

* New `theme_rand()`: a seeded ggplot2 theme, the sibling of `random_theme()`.
  The same name gives the same palette in the editor and in plots, and the
  `dark` and `version` arguments work the same way. `title_accent = FALSE`
  quiets the title and facet labels. On ggplot2 >= 4.0 the default geom colors
  follow the palette. ggplot2 is a suggested package.
* `random_theme()` gains a `version` argument. The new default, `"v2"`, keeps
  every dark theme identical to v1 (so names like `"russet-drake"` look the
  same) and darkens the accent, comment and error colors of light themes so
  they meet the same contrast bar as dark ones. `version = "v1"` rebuilds a
  light theme exactly as v1 made it.
* Coined names now draw from 64 adjectives and 64 nouns (4,096 names, up from
  576). Named themes are unaffected: a palette depends only on its name.
* New "Theme Gallery" article previews a set of named themes.
* Tests pin the palettes of existing names so a future change can't silently
  rebrand them.

# themekitr 0.1.0

* First version: `generate_theme()`, `quick_theme()`, the Quick Theme addin,
  and `random_theme()`.
