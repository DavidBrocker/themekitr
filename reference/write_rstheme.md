# Write a parsed (and possibly recolored) theme back out to a .rstheme file

Write a parsed (and possibly recolored) theme back out to a .rstheme
file

## Usage

``` r
write_rstheme(parsed, path)
```

## Arguments

- parsed:

  A list as returned by
  [`parse_rstheme()`](https://davidbrocker.github.io/themekitr/reference/parse_rstheme.md),
  with `colors$hex` optionally replaced by new values.

- path:

  Output file path.

## Value

`path`, invisibly.
