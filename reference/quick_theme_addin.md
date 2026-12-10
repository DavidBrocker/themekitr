# RStudio addin: generate and apply a theme from a small color picker form

Launches a small gadget (Addins menu -\> "Quick Theme") with color
pickers for the required and commonly-adjusted roles. `error` is always
derived automatically to keep the form short – use
[`quick_theme()`](https://davidbrocker.github.io/themekitr/reference/quick_theme.md)
directly if you want to set it explicitly.

## Usage

``` r
quick_theme_addin()
```

## Value

Invisible `NULL`; called for its side effect of applying a theme.

## Examples

``` r
# Opens a gadget, so it needs an interactive RStudio session
if (interactive() && rstudioapi::isAvailable()) {
  quick_theme_addin()
}
```
