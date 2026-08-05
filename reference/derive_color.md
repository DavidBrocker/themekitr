# Derive a new color for `original_hex`, positioned the same HCL distance from its nearest base anchor as it is transferred onto the new anchor set

Derive a new color for `original_hex`, positioned the same HCL distance
from its nearest base anchor as it is transferred onto the new anchor
set

## Usage

``` r
derive_color(
  original_hex,
  base_anchors,
  target_anchors,
  candidate_roles = names(base_anchors)
)
```

## Arguments

- original_hex:

  The color as it appears in the base theme.

- base_anchors:

  Named character vector of the base theme's role colors.

- target_anchors:

  Named character vector of the new theme's role colors (same names as
  `base_anchors`).

- candidate_roles:

  Which anchor names are eligible as the "nearest" reference (lets
  optional-role resolution restrict the candidate set to only the
  anchors the caller actually supplied).
