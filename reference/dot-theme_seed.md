# Stable integer seed from a theme slug

Polynomial rolling hash (mod a Mersenne prime) so the same slug yields
the same integer on every platform and R session, with no extra
dependencies.

## Usage

``` r
.theme_seed(slug)
```

## Arguments

- slug:

  A lowercased, hyphenated theme name.

## Value

An integer seed for [`set.seed()`](https://rdrr.io/r/base/Random.html).
