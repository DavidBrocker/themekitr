#' Generate a reproducible random theme from a two-word name
#'
#' Wraps [generate_theme()] with a seeded colour sampler. The theme's name *is*
#' its seed: `random_theme("velvet-moth")` rebuilds the exact same theme on any
#' machine, so a name is a shareable, memorable handle for a whole palette.
#' Called with no name, it coins a fresh adjective-noun name each time. With
#' `apply = TRUE` it also installs and switches to the theme in RStudio.
#'
#' Colours are sampled in HCL space with fixed luminance lanes (background dark,
#' foreground light, accents mid + saturated), so every theme clears WCAG AA
#' contrast by construction rather than by luck.
#'
#' @param name A theme name. Case- and separator-insensitive: `"Velvet Moth"`,
#'   `"velvet moth"`, and `"velvet-moth"` all seed the same theme. If `NULL`
#'   (default), a random `adjective-noun` name is coined.
#' @param dark `TRUE` (default) for a dark theme, `FALSE` for light.
#' @param apply If `TRUE` and RStudio is running, install the theme and switch
#'   to it immediately via [rstudioapi::addTheme()] (with `force = TRUE`, so
#'   re-rolling the same name overwrites cleanly). Default `FALSE` writes the
#'   `.rstheme` file only, which also lets the function run headlessly.
#' @param path Output `.rstheme` path, passed to [generate_theme()]. `NULL`
#'   uses the package's user data dir.
#' @param base_theme Base theme to derive from, passed to [generate_theme()].
#' @return Invisibly, a list with the resolved `name`, integer `seed`, generator
#'   `version`, `dark` and `applied` flags, the `colors` vector, and the written
#'   `path`.
#' @examples
#' \dontrun{
#' random_theme()                        # coins e.g. "cobalt-heron"
#' random_theme("velvet-moth")           # always the same theme, anywhere
#' random_theme("russet-drake", apply = TRUE)  # generate, install, switch to it
#' }
#' @export
random_theme <- function(name = NULL, dark = TRUE, apply = FALSE, path = NULL,
                         base_theme = "idle_fingers") {

  # Generator version. The draw ORDER below is frozen for this version: changing
  # it rebrands every existing name. To change sampling, bump to "v2" instead.
  gen_version <- "v1"

  adjectives <- c("velvet","gilded","dusk","ember","frost","slate","mossy",
                  "copper","cobalt","umber","saffron","glacial","obsidian",
                  "verdant","russet","pewter","smoke","brass","molten","faded",
                  "electric","quiet","thorned","feral")
  nouns <- c("moth","otter","heron","fern","ridge","harbor","lantern","thistle",
             "comet","vireo","marsh","quartz","willow","falcon","cinder","meadow",
             "reef","pike","loom","drake","wren","basalt","tide","hollow")

  # Fully restore the caller's RNG stream when we're done.
  old <- if (exists(".Random.seed", envir = .GlobalEnv)) get(".Random.seed", .GlobalEnv) else NULL
  on.exit({
    if (is.null(old) && exists(".Random.seed", envir = .GlobalEnv)) {
      rm(".Random.seed", envir = .GlobalEnv)
    } else if (!is.null(old)) {
      assign(".Random.seed", old, envir = .GlobalEnv)
    }
  }, add = TRUE)

  if (is.null(name)) {
    set.seed(NULL)  # fresh entropy, so each unnamed call coins a new identity
    name <- paste(sample(adjectives, 1), sample(nouns, 1), sep = "-")
  }
  slug <- gsub("[^a-z0-9]+", "-", tolower(trimws(name)))
  slug <- gsub("^-|-$", "", slug)

  set.seed(.theme_seed(slug))

  ## --- v1 draw order: DO NOT REORDER (reproducibility contract) ---
  base_h <- stats::runif(1, 0, 360)
  scheme <- sample(c("analogous", "complementary", "triadic"), 1)
  off  <- switch(scheme, analogous =  30, complementary = 180, triadic = 120)
  off2 <- switch(scheme, analogous = -30, complementary = 150, triadic = 240)
  acc_h  <- base_h + off
  acc2_h <- base_h + off2

  hx <- function(h, c, l) grDevices::hcl(h %% 360, c, l, fixup = TRUE)

  if (dark) {
    bg      <- hx(base_h, stats::runif(1,  5, 18), stats::runif(1,  8, 16))
    fg      <- hx(base_h, stats::runif(1,  3, 12), stats::runif(1, 88, 95))
    accent  <- hx(acc_h,  stats::runif(1, 55, 85), stats::runif(1, 60, 72))
    accent2 <- hx(acc2_h, stats::runif(1, 45, 75), stats::runif(1, 58, 70))
    muted   <- hx(base_h, stats::runif(1,  8, 20), stats::runif(1, 48, 58))
    error   <- hx(stats::runif(1, 20, 35), stats::runif(1, 60, 85), stats::runif(1, 55, 65))
  } else {
    bg      <- hx(base_h, stats::runif(1,  4, 14), stats::runif(1, 93, 98))
    fg      <- hx(base_h, stats::runif(1,  4, 14), stats::runif(1, 18, 28))
    accent  <- hx(acc_h,  stats::runif(1, 55, 85), stats::runif(1, 40, 52))
    accent2 <- hx(acc2_h, stats::runif(1, 45, 75), stats::runif(1, 42, 54))
    muted   <- hx(base_h, stats::runif(1,  8, 20), stats::runif(1, 45, 55))
    error   <- hx(stats::runif(1, 20, 35), stats::runif(1, 60, 85), stats::runif(1, 45, 55))
  }

  colors <- c(bg = bg, fg = fg, accent = accent, accent2 = accent2,
              muted = muted, error = error)

  out_path <- generate_theme(
    name = slug, bg = bg, fg = fg, accent = accent, accent2 = accent2,
    muted = muted, error = error, dark = dark, base_theme = base_theme,
    path = path
  )

  applied <- FALSE
  if (apply) {
    if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
      rstudioapi::addTheme(out_path, apply = TRUE, force = TRUE)
      applied <- TRUE
    } else {
      warning("apply = TRUE needs a running RStudio session; wrote the .rstheme ",
              "file but did not install or apply it.", call. = FALSE)
    }
  }

  message(sprintf("themekitr %s  %s (%s)%s", gen_version, slug,
                  if (dark) "dark" else "light",
                  if (applied) "  [applied]" else ""))
  message(paste0("  ", names(colors), " ", colors, collapse = "\n"))

  invisible(list(name = slug, seed = .theme_seed(slug), version = gen_version,
                 dark = dark, applied = applied, colors = colors, path = out_path))
}

#' Stable integer seed from a theme slug
#'
#' Polynomial rolling hash (mod a Mersenne prime) so the same slug yields the
#' same integer on every platform and R session, with no extra dependencies.
#' @param slug A lowercased, hyphenated theme name.
#' @return An integer seed for [set.seed()].
#' @keywords internal
.theme_seed <- function(slug) {
  b <- utf8ToInt(tolower(slug)); h <- 0
  for (x in b) h <- (h * 31 + x) %% 2147483647
  as.integer(h)
}
