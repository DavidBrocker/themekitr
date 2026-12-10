# Generate a theme and apply it immediately in RStudio

A thin wrapper around
[`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md)
that also calls
[`rstudioapi::addTheme()`](https://rstudio.github.io/rstudioapi/reference/addTheme.html)
to install and (by default) apply the result. `force = TRUE` by default
so re-running this with the same `name` while iterating on colors
overwrites cleanly instead of erroring on a name collision.

## Usage

``` r
quick_theme(
  name,
  bg,
  fg,
  accent,
  accent2 = NULL,
  muted = NULL,
  error = NULL,
  dark = TRUE,
  base_theme = "idle_fingers",
  apply = TRUE,
  globally = FALSE,
  force = TRUE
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

- apply:

  Apply the theme immediately after adding it.

- globally:

  Install the theme for all users rather than just the current one – see
  [`rstudioapi::addTheme()`](https://rstudio.github.io/rstudioapi/reference/addTheme.html).

- force:

  Overwrite an existing theme with the same name.

## Value

The theme name, invisibly.

## Examples

``` r
# Needs a running RStudio session
if (interactive() && rstudioapi::isAvailable()) {
  quick_theme("my-theme", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c")
}
```
