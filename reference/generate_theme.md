# Generate an RStudio editor theme from a handful of role colors

Derives a full `.rstheme` file from `bg`/`fg`/`accent` (and optionally
`accent2`/`muted`/`error`) by repositioning every other color in a
bundled base theme the same relative distance from its role anchor as it
sat in the original – see the package README for how the derivation
works. Terminal (xterm) colors pass through unchanged in this version.

## Usage

``` r
generate_theme(
  name,
  bg,
  fg,
  accent,
  accent2 = NULL,
  muted = NULL,
  error = NULL,
  dark = TRUE,
  base_theme = "idle_fingers",
  path = NULL
)
```

## Arguments

- name:

  Theme name, used both as the RStudio theme name and (by default) the
  output filename.

- bg, fg, accent:

  Required role colors, as hex strings (e.g. `"#16101a"`).

- accent2, muted, error:

  Optional role colors. Any omitted are derived from whichever roles you
  did supply.

- dark:

  `TRUE`/`FALSE` – sets the theme's `rs-theme-is-dark` flag.

- base_theme:

  Which bundled base theme to derive from. Only `"idle_fingers"` (one of
  RStudio's own built-in editor themes) is supported in this version.

- path:

  Output file path. Defaults to a file named `<name>.rstheme` under
  [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html) (the
  `"data"` directory for this package).

## Value

The output file path, invisibly.

## Examples

``` r
path <- generate_theme(
  "my-theme", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c",
  path = tempfile(fileext = ".rstheme")
)
readLines(path, n = 6)
#> [1] "/* rs-theme-name: my-theme */" "/* rs-theme-is-dark: TRUE */" 
#> [3] ""                              ".ace_gutter {"                
#> [5] "  background: #1d1921;"        "  color: rgb(136, 128, 132);" 
```
