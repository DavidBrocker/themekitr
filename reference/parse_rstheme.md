# Parse a .rstheme file into header metadata, declarations, and colors

Parse a .rstheme file into header metadata, declarations, and colors

## Usage

``` r
parse_rstheme(path)
```

## Arguments

- path:

  Path to a `.rstheme` file.

## Value

A list with `header` (list of `name`, `is_dark`), `declarations`
(data.frame: `block_id`, `selector`, `property`, `value`), and `colors`
(data.frame: one row per color occurrence, with `block_id`, `property`,
`color_index`, `hex`, `alpha`, `start`, `end` for substitution).
