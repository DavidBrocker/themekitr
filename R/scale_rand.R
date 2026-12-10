# Remembers the most recent theme_rand() so the scales can follow it.
.rand_state <- new.env(parent = emptyenv())

#' Discrete ggplot2 colour scales from a themekitr palette
#'
#' Companions to [theme_rand()]: they colour the *data* from the same
#' name-seeded palette that styles the plot, so bars, points and lines match the
#' theme instead of falling back on ggplot2's default hues.
#'
#' The first two colours are the palette's `accent` and `accent2`. Further
#' categories rotate the hue by the golden angle at the accents' average chroma
#' and luminance, so the colours stay distinct and legible on the theme's
#' background. The sequence is prefix-stable: adding a category never changes
#' the colours already assigned.
#'
#' With `name = NULL` (default) the scale follows the most recent
#' [theme_rand()] call, including its `dark` and `version`, so
#' `theme_rand("velvet-moth") + scale_fill_rand()` matches. Written before the
#' theme, or with no theme yet, `NULL` coins a fresh unrelated name, so pass the
#' name explicitly when the order is not theme first.
#'
#' @param name A theme name, as in [theme_rand()]. `NULL` follows the latest
#'   `theme_rand()`.
#' @param dark,version `NULL` (default) follows the latest `theme_rand()` when
#'   `name` is also `NULL`, else `TRUE` and `"v2"`. Set them to override.
#' @param ... Passed to [ggplot2::discrete_scale()] (e.g. `name`, `breaks`,
#'   `labels`, `guide`).
#' @return A ggplot2 discrete scale.
#' @examples
#' if (rlang::is_installed("ggplot2", version = "3.5.0")) {
#'   library(ggplot2)
#'   ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
#'     geom_point(size = 3) +
#'     theme_rand("velvet-moth") +
#'     scale_colour_rand()
#'
#'   # name the palette explicitly when the scale comes before the theme
#'   ggplot(mtcars, aes(factor(gear), fill = factor(cyl))) +
#'     geom_bar() +
#'     scale_fill_rand("velvet-moth") +
#'     theme_rand("velvet-moth")
#' }
#' @name scale_rand
NULL

#' @rdname scale_rand
#' @export
scale_fill_rand <- function(name = NULL, dark = NULL, version = NULL, ...) {
  .scale_rand("fill", name, dark, version, ...)
}

#' @rdname scale_rand
#' @export
scale_colour_rand <- function(name = NULL, dark = NULL, version = NULL, ...) {
  .scale_rand("colour", name, dark, version, ...)
}

#' @rdname scale_rand
#' @export
scale_color_rand <- scale_colour_rand

#' @noRd
.scale_rand <- function(aesthetic, name, dark, version, ...) {
  rlang::check_installed("ggplot2", version = "3.5.0",
                         reason = paste0("to use scale_", aesthetic, "_rand()"))
  last <- .rand_state$last
  if (is.null(name) && !is.null(last)) {
    name <- last$name
    if (is.null(dark)) dark <- last$dark
    if (is.null(version)) version <- last$version
  }
  if (is.null(name)) {
    old <- if (exists(".Random.seed", envir = .GlobalEnv)) get(".Random.seed", .GlobalEnv) else NULL
    set.seed(NULL)
    name <- .coin_theme_name()
    if (is.null(old)) rm(".Random.seed", envir = .GlobalEnv) else assign(".Random.seed", old, envir = .GlobalEnv)
  }
  if (is.null(dark)) dark <- TRUE
  version <- if (is.null(version)) "v2" else match.arg(version, c("v2", "v1"))

  pal <- .draw_palette(.theme_slug(name), dark = dark, version = version)
  ggplot2::discrete_scale(aesthetic, palette = function(n) .rand_colors(pal, n), ...)
}

# n distinct colours from a palette: accent, accent2, then golden-angle hue steps
# at the accents' mean chroma/luminance. Prefix-stable in n.
#' @noRd
.rand_colors <- function(pal, n) {
  if (n < 1) return(character())
  base <- c(pal[["accent"]], pal[["accent2"]])
  if (n <= 2) return(unname(base[seq_len(n)]))
  luv <- methods::as(colorspace::hex2RGB(base), "polarLUV")@coords
  C <- mean(luv[, "C"]); L <- mean(luv[, "L"]); H0 <- luv[1, "H"]
  k <- seq_len(n - 2)
  extra <- grDevices::hcl((H0 + k * 137.508) %% 360, C, L, fixup = TRUE)
  unname(c(base, extra))
}
