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
  base_theme = "idle_fingers",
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

- version:

  Generator version, `"v2"` (default) or `"v1"`. See the "Generator
  versions" section.

## Value

Invisibly, a list with the resolved `name`, integer `seed`, generator
`version`, `dark` and `applied` flags, the `colors` vector, and the
written `path`.

## Details

Colours are sampled in HCL space with fixed luminance lanes (background
dark, foreground light, accents mid + saturated), so foreground and
accent text clear WCAG AA contrast (4.5:1) against the background by
construction rather than by luck, give or take the odd edge case.
Comments (`muted`) sit deliberately lower, at roughly 3-6:1.

## Generator versions

A name only maps to the same colours within one generator version, so
the version is printed with every theme and returned in the result.

- `"v2"` (default) keeps every dark theme identical to `"v1"`, so a dark
  name like `"russet-drake"` looks the same as before. Light themes use
  darker accent, comment and error lanes so they meet the same contrast
  bar as dark themes.

- `"v1"` is the original generator. Use it to rebuild a light theme
  exactly as `"v1"` made it.

The word banks used to coin names can grow freely: a named theme's
colours depend only on its name, never on the word lists.

## Examples

``` r
# Write the theme to a temporary file and look at its colours
res <- random_theme("velvet-moth", path = tempfile(fileext = ".rstheme"))
#> themekitr v2  velvet-moth (dark)
#>   bg #251D2E
#>   fg #F0EDF5
#>   accent #F487E7
#>   accent2 #91A5D7
#>   muted #8D8794
#>   error #DF7A64
res$colors
#>        bg        fg    accent   accent2     muted     error 
#> "#251D2E" "#F0EDF5" "#F487E7" "#91A5D7" "#8D8794" "#DF7A64" 

# With no name, a fresh adjective-noun name is coined, e.g. "cobalt-heron"
random_theme(path = tempfile(fileext = ".rstheme"))$name
#> themekitr v2  jade-foxglove (dark)
#>   bg #092333
#>   fg #E8EEF4
#>   accent #9289DC
#>   accent2 #00ADC4
#>   muted #6C7D8E
#>   error #DB876A
#> [1] "jade-foxglove"

# A light theme built with the original v1 lanes
random_theme("quiet-tide", dark = FALSE, version = "v1",
             path = tempfile(fileext = ".rstheme"))
#> themekitr v1  quiet-tide (light)
#>   bg #EFF4ED
#>   fg #2A3128
#>   accent #9E53AB
#>   accent2 #7269A7
#>   muted #667262
#>   error #B75C2A

# Generate, install and switch to a theme (needs a running RStudio session)
if (interactive() && rstudioapi::isAvailable()) {
  random_theme("russet-drake", apply = TRUE)
}
```
