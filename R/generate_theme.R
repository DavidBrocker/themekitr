#' Generate an RStudio editor theme from a handful of role colors
#'
#' Derives a full `.rstheme` file from `bg`/`fg`/`accent` (and optionally
#' `accent2`/`muted`/`error`) by repositioning every other color in a bundled
#' base theme the same relative distance from its role anchor as it sat in
#' the original -- see the package README for how the derivation works.
#' Terminal (xterm) colors pass through unchanged in this version.
#'
#' @param name Theme name, used both as the RStudio theme name and (by
#'   default) the output filename.
#' @param bg,fg,accent Required role colors, as hex strings (e.g. `"#16101a"`).
#' @param accent2,muted,error Optional role colors. Any omitted are derived
#'   from whichever roles you did supply.
#' @param dark `TRUE`/`FALSE` -- sets the theme's `rs-theme-is-dark` flag.
#' @param base_theme Which bundled base theme to derive from. Only
#'   `"idle_fingers"` (one of RStudio's own built-in editor themes) is
#'   supported in this version.
#' @param path Output file path. Defaults to a file named `<name>.rstheme`
#'   under [tools::R_user_dir()] (the `"data"` directory for this package).
#' @return The output file path, invisibly.
#' @examples
#' path <- generate_theme(
#'   "my-theme", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c",
#'   path = tempfile(fileext = ".rstheme")
#' )
#' readLines(path, n = 6)
#' @export
generate_theme <- function(name, bg, fg, accent, accent2 = NULL, muted = NULL,
                            error = NULL, dark = TRUE, base_theme = "idle_fingers",
                            path = NULL) {
  if (!base_theme %in% names(base_anchors)) {
    stop(sprintf(
      "base_theme = \"%s\" is not supported. Available: %s",
      base_theme, paste(names(base_anchors), collapse = ", ")
    ), call. = FALSE)
  }

  supplied <- list(bg = bg, fg = fg, accent = accent, accent2 = accent2, muted = muted, error = error)
  for (nm in names(supplied)) {
    val <- supplied[[nm]]
    if (!is.null(val) && !grepl("^#[0-9A-Fa-f]{6}$|^#[0-9A-Fa-f]{3}$", val)) {
      stop(sprintf("`%s` must be a hex color like \"#16101a\", got: %s", nm, val), call. = FALSE)
    }
  }

  base <- base_anchors[[base_theme]]
  target <- resolve_target_anchors(bg, fg, accent, accent2, muted, error, base)

  base_theme_path <- system.file("themes", paste0(base_theme, ".rstheme"), package = "themekitr")
  parsed <- parse_rstheme(base_theme_path)

  is_terminal <- grepl("^\\.(x?term)", parsed$declarations$selector, ignore.case = TRUE)
  terminal_block_ids <- unique(parsed$declarations$block_id[is_terminal])

  colors <- parsed$colors
  for (i in seq_len(nrow(colors))) {
    if (colors$block_id[i] %in% terminal_block_ids) next
    colors$hex[i] <- derive_color(colors$hex[i], base, target)
  }
  parsed$colors <- colors
  parsed$header <- list(name = name, is_dark = dark)

  ratio_fg_bg <- contrast_ratio(target[["fg"]], target[["bg"]])
  ratio_muted_bg <- contrast_ratio(target[["muted"]], target[["bg"]])
  if (ratio_fg_bg < 4.5) {
    message(sprintf(
      "themekitr: foreground/background contrast is %.1f:1 (WCAG AA wants >= 4.5:1) -- text may be hard to read.",
      ratio_fg_bg
    ))
  }
  if (ratio_muted_bg < 3) {
    message(sprintf(
      "themekitr: muted/background contrast is %.1f:1 -- comments may be very hard to see.",
      ratio_muted_bg
    ))
  }

  if (is.null(path)) {
    theme_dir <- file.path(tools::R_user_dir("themekitr", "data"), "themes")
    dir.create(theme_dir, recursive = TRUE, showWarnings = FALSE)
    path <- file.path(theme_dir, paste0(name, ".rstheme"))
  }

  write_rstheme(parsed, path)
  invisible(path)
}
