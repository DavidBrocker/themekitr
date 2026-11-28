# Generate a reproducible random theme from a two-word name

Wraps
[`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md)
with a seeded colour sampler. The theme's name *is* its seed:
`random_theme("velvet-moth")` rebuilds the exact same theme on any
machine, so a name is a shareable, memorable handle for a whole palette.
Called with no name, it coins a fresh adjective-noun name each time.
With `apply = TRUE` it also installs and switches to the theme in
RStudio.

## Usage

``` r
random_theme(
  name = NULL,
  dark = TRUE,
  apply = FALSE,
  path = NULL,
  base_theme = "idle_fingers"
)
```

## Arguments

- name:

  A theme name. Case- and separator-insensitive: `"Velvet Moth"`,
  `"velvet moth"`, and `"velvet-moth"` all seed the same theme. If
  `NULL` (default), a random `adjective-noun` name is coined.

- dark:

  `TRUE` (default) for a dark theme, `FALSE` for light.

- apply:

  If `TRUE` and RStudio is running, install the theme and switch to it
  immediately via
  [`rstudioapi::addTheme()`](https://rstudio.github.io/rstudioapi/reference/addTheme.html)
  (with `force = TRUE`, so re-rolling the same name overwrites cleanly).
  Default `FALSE` writes the `.rstheme` file only, which also lets the
  function run headlessly.

- path:

  Output `.rstheme` path, passed to
  [`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md).
  `NULL` uses the package's user data dir.

- base_theme:

  Base theme to derive from, passed to
  [`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md).

## Value

Invisibly, a list with the resolved `name`, integer `seed`, generator
`version`, `dark` and `applied` flags, the `colors` vector, and the
written `path`.

## Details

Colours are sampled in HCL space with fixed luminance lanes (background
dark, foreground light, accents mid + saturated), so every theme clears
WCAG AA contrast by construction rather than by luck.

## Examples

``` r
if (FALSE) { # \dontrun{
random_theme()                        # coins e.g. "cobalt-heron"
random_theme("velvet-moth")           # always the same theme, anywhere
random_theme("russet-drake", apply = TRUE)  # generate, install, switch to it
} # }
```
