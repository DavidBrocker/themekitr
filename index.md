# themekitr

Generate a full RStudio editor theme from a handful of colors, and apply
it instantly.

``` r

quick_theme(
  name    = "sunset",
  bg      = "#16101a",
  fg      = "#ece4e8",
  accent  = "#c17a9c"
)
```

That’s it — `accent2`, `muted`, and `error` are derived automatically if
you don’t supply them. Or run the **Quick Theme** addin (Addins menu)
for a small color-picker form instead of calling the function directly.

Curious exactly what each color controls, and what’s derived vs. fixed?
See
[`vignette("theme-anatomy")`](https://davidbrocker.github.io/themekitr/articles/theme-anatomy.md)
([or the rendered
version](https://davidbrocker.github.io/themekitr/articles/theme-anatomy.html)).

## Random themes

Don’t have colors in mind? Give
[`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md)
any two-word name and it grows a whole palette from it. The name is the
seed, so the same name builds the same theme on any machine.

``` r

random_theme()                              # coins a name, e.g. "lichened-crag"
random_theme("russet-drake", apply = TRUE)  # build, install and switch to it
random_theme("quiet-tide", dark = FALSE)    # light version
```

Browse a few in the [theme
gallery](https://davidbrocker.github.io/themekitr/articles/gallery.html).

## Why this exists

RStudio editor themes (`.rstheme` files) are ~700-line stylesheets with
dozens of syntax-highlighting selectors. Changing your theme “properly”
means hand-editing all of them. `themekitr` instead takes ~6 role colors
and derives the rest from a bundled base theme (“Idle Fingers,” one of
RStudio’s own built-in editor themes) by repositioning every other
selector’s color the same relative distance from its nearest role anchor
as it sat in the original – so the output stays internally consistent
without you having to specify 50+ colors by hand.

Terminal (256-color xterm) selectors pass through unchanged in this
version — recoloring a legible 256-color terminal palette is its own
problem, and not what this tool is for.

## Relationship to {rsthemes}

[`{rsthemes}`](https://github.com/gadenbuie/rsthemes) is a curated
collection of polished themes plus a switcher UI — if you want to pick
from existing, professionally-made themes, use that. `themekitr` is a
**generator**, not a switcher: it’s for when you want a *new* theme
built around colors you already have in mind, in seconds.

## Installation

``` r

# not on CRAN
devtools::install_github("DavidBrocker/themekitr")
```

## Usage

``` r

library(themekitr)

# Generate without applying (e.g. to inspect the file first)
path <- generate_theme(name = "sunset", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c")

# Generate and apply immediately (RStudio only)
quick_theme(name = "sunset", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c")

# Re-running with the same name overwrites cleanly (force = TRUE by default) --
# this is the actual point: iterate on colors in a loop until it looks right.
quick_theme(name = "sunset", bg = "#1a1420", fg = "#ece4e8", accent = "#c17a9c")
```

## Status

Personal tool, v1. A friendlier picker UI (curated palette “stickers”
rather than raw hex inputs) is a planned phase 2, not built yet.
