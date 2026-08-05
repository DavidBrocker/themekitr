# Internal: the "anchor + relative HCL offset" color derivation engine.
#
# A handful of role colors (bg, fg, accent, accent2, muted, error) are
# supplied directly by the caller. Every other color in the theme is
# repositioned relative to whichever role anchor it was originally closest
# to in the base theme -- e.g. if a selector's color sat 8 units darker and
# slightly more saturated than the base theme's `accent`, the generated
# theme's version of that selector sits the same HCL distance from the
# *new* accent. This reuses the base theme's own art-direction instead of
# inventing a second set of rules for "everything that isn't a named role."

#' @importFrom colorspace hex2RGB hex
NULL

.hex_to_hcl <- function(hex) {
  rgb <- colorspace::hex2RGB(hex)
  hcl <- methods::as(rgb, "polarLUV")
  co <- colorspace::coords(hcl)[1, ]
  c(L = unname(co["L"]), C = unname(co["C"]), H = unname(co["H"]))
}

# Not every (L, C, H) triple maps to a real, displayable sRGB color -- high
# chroma at extreme lightness runs outside the gamut. When that happens,
# desaturate (reduce C) in steps until it lands inside the gamut, rather
# than erroring or silently producing NA.
.hcl_to_hex <- function(hcl) {
  hcl["L"] <- max(0, min(100, hcl["L"]))
  hcl["H"] <- hcl["H"] %% 360
  c_val <- max(0, hcl["C"])

  to_hex <- function(c) {
    polar <- methods::new("polarLUV", coords = matrix(c(hcl["L"], c, hcl["H"]), nrow = 1, dimnames = list(NULL, c("L", "C", "H"))))
    tolower(colorspace::hex(methods::as(polar, "RGB")))
  }

  out <- to_hex(c_val)
  step <- c_val / 20
  while (is.na(out) && c_val > 0) {
    c_val <- max(0, c_val - step)
    out <- to_hex(c_val)
  }
  out
}

# Circular-aware delta: b - a, with H wrapped to the shortest angular path.
.hcl_delta <- function(a, b) {
  d <- b - a
  d["H"] <- ((d["H"] + 180) %% 360) - 180
  d
}

.hcl_add <- function(base, delta) {
  out <- base + delta
  out["H"] <- out["H"] %% 360
  out
}

.hcl_distance <- function(a, b) {
  d <- .hcl_delta(a, b)
  sqrt(d["L"]^2 + d["C"]^2 + (2 * sin(d["H"] * pi / 360))^2 * 50^2) # chord distance for H, weighted comparably to L/C
}

#' Find which named anchor a color is closest to in HCL space
#' @keywords internal
nearest_anchor <- function(hex, anchor_hexes) {
  target_hcl <- .hex_to_hcl(hex)
  dists <- vapply(anchor_hexes, function(a) .hcl_distance(.hex_to_hcl(a), target_hcl), numeric(1))
  names(anchor_hexes)[which.min(dists)]
}

#' Derive a new color for `original_hex`, positioned the same HCL distance
#' from its nearest base anchor as it is transferred onto the new anchor set
#'
#' @param original_hex The color as it appears in the base theme.
#' @param base_anchors Named character vector of the base theme's role colors.
#' @param target_anchors Named character vector of the new theme's role colors
#'   (same names as `base_anchors`).
#' @param candidate_roles Which anchor names are eligible as the "nearest"
#'   reference (lets optional-role resolution restrict the candidate set to
#'   only the anchors the caller actually supplied).
#' @keywords internal
derive_color <- function(original_hex, base_anchors, target_anchors,
                          candidate_roles = names(base_anchors)) {
  base_subset <- base_anchors[candidate_roles]
  role <- nearest_anchor(original_hex, base_subset)
  delta <- .hcl_delta(.hex_to_hcl(base_anchors[[role]]), .hex_to_hcl(original_hex))
  .hcl_to_hex(.hcl_add(.hex_to_hcl(target_anchors[[role]]), delta))
}

#' Resolve the full 6-role target anchor set from user input, deriving any
#' omitted optional roles from whichever roles *were* supplied
#'
#' @keywords internal
resolve_target_anchors <- function(bg, fg, accent, accent2, muted, error, base_anchors) {
  required <- c(bg = bg, fg = fg, accent = accent)
  optional_input <- list(accent2 = accent2, muted = muted, error = error)
  supplied_optional <- Filter(Negate(is.null), optional_input)
  supplied_roles <- c(names(required), names(supplied_optional))

  target <- c(required, unlist(supplied_optional))
  missing_roles <- setdiff(c("accent2", "muted", "error"), names(target))

  for (role in missing_roles) {
    target[role] <- derive_color(
      original_hex = base_anchors[[role]],
      base_anchors = base_anchors,
      target_anchors = target,
      candidate_roles = supplied_roles
    )
  }

  target[c("bg", "fg", "accent", "accent2", "muted", "error")]
}
