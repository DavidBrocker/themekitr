#' A reproducible random ggplot2 theme from a two-word name
#'
#' The ggplot2 sibling of [random_theme()]. It uses the same name-as-seed idea
#' and the same HCL luminance lanes, so `theme_rand("velvet-moth")` gives the
#' plot the palette that `random_theme("velvet-moth")` gives the editor. Every
#' name rebuilds the same theme on any machine; with no name, a fresh
#' `adjective-noun` name is coined (and reported in a message).
#'
#' The theme sets background, text, grid and strip colours, and (ggplot2 >= 4.0)
#' the default geom `ink`/`accent` so points, lines and bars pick up the
#' palette without extra scales. The full palette is kept on the returned
#' object: `attr(theme_rand("velvet-moth"), "palette")`, handy for
#' `scale_*_manual()`.
#'
#' @inheritParams random_theme
#' @param base_size,base_family Passed to [ggplot2::theme_minimal()].
#' @param version Generator version, `"v2"` (default) or `"v1"`, as in
#'   [random_theme()].
#' @param title_accent If `TRUE` (default), the plot title and facet strip text
#'   use the palette's accent colours. If `FALSE`, they use the plain foreground
#'   colour for a quieter plot.
#' @seealso [scale_fill_rand()] and [scale_colour_rand()] for matching data
#'   colours.
#' @return A ggplot2 theme object, with `name`, `seed`, `version`, `dark` and
#'   `palette` attributes.
#' @examples
#' if (rlang::is_installed("ggplot2", version = "3.5.0")) {
#'   library(ggplot2)
#'   ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
#'     geom_point(size = 3) +
#'     theme_rand("velvet-moth")
#'
#'   # the palette rides along on the theme, handy for scale_*_manual()
#'   attr(theme_rand("velvet-moth"), "palette")
#' }
#' @export
theme_rand <- function(name = NULL, dark = TRUE, base_size = 11, base_family = "",
                       title_accent = TRUE, version = c("v2", "v1")) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("theme_rand() needs the 'ggplot2' package.", call. = FALSE)
  }
  gen_version <- match.arg(version)
  if (is.null(name)) {
    old <- if (exists(".Random.seed", envir = .GlobalEnv)) get(".Random.seed", .GlobalEnv) else NULL
    set.seed(NULL)
    name <- .coin_theme_name()
    if (is.null(old)) rm(".Random.seed", envir = .GlobalEnv) else assign(".Random.seed", old, envir = .GlobalEnv)
  }
  slug <- .theme_slug(name)
  p <- .draw_palette(slug, dark = dark, version = gen_version)

  grid_col <- colorspace::mixcolor(0.25, colorspace::hex2RGB(p[["bg"]]),
                                  colorspace::hex2RGB(p[["muted"]]))
  grid_col <- colorspace::hex(grid_col)

  th <- ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      line  = ggplot2::element_line(colour = p[["muted"]]),
      rect  = ggplot2::element_rect(fill = p[["bg"]], colour = NA),
      text  = ggplot2::element_text(colour = p[["fg"]]),
      axis.text  = ggplot2::element_text(colour = p[["muted"]]),
      axis.title = ggplot2::element_text(colour = p[["fg"]]),
      plot.title = ggplot2::element_text(colour = if (title_accent) p[["accent"]] else p[["fg"]], face = "bold",
                                         hjust = 0),
      plot.subtitle = ggplot2::element_text(colour = p[["muted"]], hjust = 0),
      plot.caption  = ggplot2::element_text(colour = p[["muted"]]),
      plot.background  = ggplot2::element_rect(fill = p[["bg"]], colour = NA),
      panel.background = ggplot2::element_rect(fill = p[["bg"]], colour = NA),
      panel.grid.major = ggplot2::element_line(colour = grid_col, linewidth = 0.3),
      panel.grid.minor = ggplot2::element_blank(),
      strip.text       = ggplot2::element_text(
        colour = if (title_accent) p[["accent2"]] else p[["fg"]], face = "bold"),
      strip.background = ggplot2::element_rect(fill = grid_col, colour = NA),
      legend.background = ggplot2::element_rect(fill = p[["bg"]], colour = NA),
      legend.key        = ggplot2::element_rect(fill = p[["bg"]], colour = NA),
      legend.text  = ggplot2::element_text(colour = p[["fg"]]),
      legend.title = ggplot2::element_text(colour = p[["fg"]])
    )

  # ggplot2 >= 4.0: default geom colours follow the palette.
  if (exists("element_geom", asNamespace("ggplot2"))) {
    th <- th + ggplot2::theme(
      geom = ggplot2::element_geom(ink = p[["fg"]], paper = p[["bg"]],
                                   accent = p[["accent"]])
    )
  }

  message(sprintf("themekitr %s  %s (%s) [ggplot2]", gen_version, slug,
                  if (dark) "dark" else "light"))

  # Remember the latest theme so scale_*_rand() can follow it by default.
  .rand_state$last <- list(name = slug, dark = dark, version = gen_version)

  attr(th, "name") <- slug
  attr(th, "seed") <- .theme_seed(slug)
  attr(th, "version") <- gen_version
  attr(th, "dark") <- dark
  attr(th, "palette") <- p
  th
}
