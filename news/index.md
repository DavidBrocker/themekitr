# Changelog

## themekitr (development version)

- [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md)
  gains a `version` argument. The new default, `"v2"`, keeps every dark
  theme identical to v1 (so names like `"russet-drake"` look the same)
  and darkens the accent, comment and error colors of light themes so
  they meet the same contrast bar as dark ones. `version = "v1"`
  rebuilds a light theme exactly as v1 made it.
- Coined names now draw from 64 adjectives and 64 nouns (4,096 names, up
  from 576). Named themes are unaffected: a palette depends only on its
  name.
- New “Theme Gallery” article previews a set of named themes.
- Tests pin the palettes of existing names so a future change can’t
  silently rebrand them.

## themekitr 0.1.0

- First version:
  [`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md),
  [`quick_theme()`](https://davidbrocker.github.io/themekitr/reference/quick_theme.md),
  the Quick Theme addin, and
  [`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md).
