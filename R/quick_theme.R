#' Generate a theme and apply it immediately in RStudio
#'
#' A thin wrapper around [generate_theme()] that also calls
#' [rstudioapi::addTheme()] to install and (by default) apply the result.
#' `force = TRUE` by default so re-running this with the same `name` while
#' iterating on colors overwrites cleanly instead of erroring on a name
#' collision.
#'
#' @inheritParams generate_theme
#' @param apply Apply the theme immediately after adding it.
#' @param globally Install the theme for all users rather than just the
#'   current one -- see [rstudioapi::addTheme()].
#' @param force Overwrite an existing theme with the same name.
#' @return The theme name, invisibly.
#' @examples
#' # Needs a running RStudio session
#' if (interactive() && rstudioapi::isAvailable()) {
#'   quick_theme("my-theme", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c")
#' }
#' @export
quick_theme <- function(name, bg, fg, accent, accent2 = NULL, muted = NULL,
                         error = NULL, dark = TRUE, base_theme = "idle_fingers",
                         apply = TRUE, globally = FALSE, force = TRUE) {
  if (!rstudioapi::isAvailable()) {
    stop("quick_theme() requires a running RStudio session (rstudioapi::isAvailable() is FALSE). ",
         "Use generate_theme() to write the .rstheme file without applying it.", call. = FALSE)
  }

  path <- generate_theme(
    name = name, bg = bg, fg = fg, accent = accent,
    accent2 = accent2, muted = muted, error = error,
    dark = dark, base_theme = base_theme
  )

  rstudioapi::addTheme(path, apply = apply, force = force, globally = globally)
  invisible(name)
}
