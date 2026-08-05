# Internal: WCAG 2.x contrast ratio, used as a post-generation nudge (not a
# gate) -- see generate_theme().

.srgb_channel_to_linear <- function(c) {
  c <- c / 255
  ifelse(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055)^2.4)
}

.relative_luminance <- function(hex) {
  rgb <- grDevices::col2rgb(hex)
  lin <- .srgb_channel_to_linear(rgb)
  0.2126 * lin[1] + 0.7152 * lin[2] + 0.0722 * lin[3]
}

#' WCAG contrast ratio between two colors (1 = identical, 21 = black/white)
#' @keywords internal
contrast_ratio <- function(hex1, hex2) {
  l1 <- .relative_luminance(hex1)
  l2 <- .relative_luminance(hex2)
  lighter <- max(l1, l2)
  darker <- min(l1, l2)
  (lighter + 0.05) / (darker + 0.05)
}
