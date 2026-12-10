#' Generate a reproducible random theme from a two-word name
#'
#' Wraps [generate_theme()] with a seeded colour sampler. The theme's name *is*
#' its seed: `random_theme("velvet-moth")` rebuilds the exact same theme on any
#' machine, so a name is a shareable, memorable handle for a whole palette.
#' Called with no name, it coins a fresh adjective-noun name each time. With
#' `apply = TRUE` it also installs and switches to the theme in RStudio.
#'
#' Colours are sampled in HCL space with fixed luminance lanes (background dark,
#' foreground light, accents mid + saturated), so foreground and accent text
#' clear WCAG AA contrast (4.5:1) against the background by construction rather
#' than by luck, give or take the odd edge case. Comments (`muted`) sit
#' deliberately lower, at roughly 3-6:1.
#'
#' @section Generator versions:
#' A name only maps to the same colours within one generator version, so the
#' version is printed with every theme and returned in the result.
#' * `"v2"` (default) keeps every dark theme identical to `"v1"`, so a dark
#'   name like `"russet-drake"` looks the same as before. Light themes use
#'   darker accent, comment and error lanes so they meet the same contrast bar
#'   as dark themes.
#' * `"v1"` is the original generator. Use it to rebuild a light theme exactly
#'   as `"v1"` made it.
#'
#' The word banks used to coin names can grow freely: a named theme's colours
#' depend only on its name, never on the word lists.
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
#' @param version Generator version, `"v2"` (default) or `"v1"`. See the
#'   "Generator versions" section.
#' @return Invisibly, a list with the resolved `name`, integer `seed`, generator
#'   `version`, `dark` and `applied` flags, the `colors` vector, and the written
#'   `path`.
#' @examples
#' # Write the theme to a temporary file and look at its colours
#' res <- random_theme("velvet-moth", path = tempfile(fileext = ".rstheme"))
#' res$colors
#'
#' # With no name, a fresh adjective-noun name is coined, e.g. "cobalt-heron"
#' random_theme(path = tempfile(fileext = ".rstheme"))$name
#'
#' # A light theme built with the original v1 lanes
#' random_theme("quiet-tide", dark = FALSE, version = "v1",
#'              path = tempfile(fileext = ".rstheme"))
#'
#' # Generate, install and switch to a theme (needs a running RStudio session)
#' if (interactive() && rstudioapi::isAvailable()) {
#'   random_theme("russet-drake", apply = TRUE)
#' }
#' @export
random_theme <- function(name = NULL, dark = TRUE, apply = FALSE, path = NULL,
                         base_theme = "idle_fingers", version = c("v2", "v1")) {

  gen_version <- match.arg(version)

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
    name <- .coin_theme_name()
  }
  slug <- .theme_slug(name)

  colors <- .draw_palette(slug, dark = dark, version = gen_version)

  out_path <- generate_theme(
    name = slug, bg = colors[["bg"]], fg = colors[["fg"]],
    accent = colors[["accent"]], accent2 = colors[["accent2"]],
    muted = colors[["muted"]], error = colors[["error"]],
    dark = dark, base_theme = base_theme, path = path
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

# Word banks for coined names. Add words freely: named themes never depend on
# these lists, because the palette is seeded from the name alone.
.theme_adjectives <- c(
  # v1 originals
  "velvet", "gilded", "dusk", "ember", "frost", "slate", "mossy", "copper",
  "cobalt", "umber", "saffron", "glacial", "obsidian", "verdant", "russet",
  "pewter", "smoke", "brass", "molten", "faded", "electric", "quiet",
  "thorned", "feral",
  # added in v2
  "amber", "ashen", "briny", "burnt", "cinnabar", "crimson", "dappled",
  "dusty", "eerie", "fossil", "gloaming", "hushed", "indigo", "inky", "iron",
  "jade", "lichened", "lunar", "marbled", "midnight", "misty", "neon", "ochre",
  "opal", "pale", "peaty", "plum", "rusted", "sable", "salt", "silver",
  "sodium", "static", "sunken", "tidal", "twilit", "vesper", "wintry",
  "withered", "zinc"
)
.theme_nouns <- c(
  # v1 originals
  "moth", "otter", "heron", "fern", "ridge", "harbor", "lantern", "thistle",
  "comet", "vireo", "marsh", "quartz", "willow", "falcon", "cinder", "meadow",
  "reef", "pike", "loom", "drake", "wren", "basalt", "tide", "hollow",
  # added in v2
  "adder", "alder", "anvil", "aster", "badger", "beacon", "bramble", "cairn",
  "cicada", "crag", "crow", "delta", "dune", "estuary", "fjord", "foxglove",
  "gannet", "grotto", "hare", "heath", "kestrel", "lichen", "lynx", "magpie",
  "mantis", "moraine", "newt", "orchid", "owl", "quarry", "raven", "sedge",
  "spire", "sparrow", "talus", "thicket", "tundra", "vole", "warbler", "yarrow"
)

# Coin a fresh adjective-noun name from the word banks (uses the current RNG).
#' @noRd
.coin_theme_name <- function() {
  paste(sample(.theme_adjectives, 1), sample(.theme_nouns, 1), sep = "-")
}

# Normalise a theme name to its slug: lowercase, hyphen-separated.
#' @noRd
.theme_slug <- function(name) {
  slug <- gsub("[^a-z0-9]+", "-", tolower(trimws(name)))
  gsub("^-|-$", "", slug)
}

# Draw the six role colours for a slug. Base R only, no files written, so it is
# also what previews (and a future shuffle UI) can call.
#
# Reproducibility contract: within a version, the number and ORDER of draws is
# frozen. v2 makes exactly the same draws as v1 in the same order and only
# changes the light-mode lane limits, so dark palettes are identical across
# v1 and v2. Any change to a draw's order, or to a dark lane, needs a new
# version.
#' @noRd
.draw_palette <- function(slug, dark = TRUE, version = "v2") {
  version <- match.arg(version, c("v2", "v1"))

  old <- if (exists(".Random.seed", envir = .GlobalEnv)) get(".Random.seed", .GlobalEnv) else NULL
  on.exit({
    if (is.null(old) && exists(".Random.seed", envir = .GlobalEnv)) {
      rm(".Random.seed", envir = .GlobalEnv)
    } else if (!is.null(old)) {
      assign(".Random.seed", old, envir = .GlobalEnv)
    }
  }, add = TRUE)

  set.seed(.theme_seed(slug))

  ## --- draw order: DO NOT REORDER (reproducibility contract) ---
  base_h <- stats::runif(1, 0, 360)
  scheme <- sample(c("analogous", "complementary", "triadic"), 1)
  off  <- switch(scheme, analogous =  30, complementary = 180, triadic = 120)
  off2 <- switch(scheme, analogous = -30, complementary = 150, triadic = 240)
  acc_h  <- base_h + off
  acc2_h <- base_h + off2

  hx <- function(h, c, l) grDevices::hcl(h %% 360, c, l, fixup = TRUE)
  u  <- function(lims) stats::runif(1, lims[1], lims[2])

  # Luminance lanes (HCL L). Dark lanes are shared by every version.
  lanes <- if (dark) {
    list(bg = c(8, 16), fg = c(88, 95), accent = c(60, 72), accent2 = c(58, 70),
         muted = c(48, 58), error = c(55, 65))
  } else if (version == "v1") {
    list(bg = c(93, 98), fg = c(18, 28), accent = c(40, 52), accent2 = c(42, 54),
         muted = c(45, 55), error = c(45, 55))
  } else {
    list(bg = c(93, 98), fg = c(18, 28), accent = c(32, 42), accent2 = c(32, 42),
         muted = c(40, 50), error = c(35, 44))
  }
  bg_c <- if (dark) c(5, 18) else c(4, 14)
  fg_c <- if (dark) c(3, 12) else c(4, 14)

  # Same call shape as v1 (lazy arguments to hx() are forced in the same
  # order), so the RNG stream lines up draw for draw.
  bg      <- hx(base_h, u(bg_c),     u(lanes$bg))
  fg      <- hx(base_h, u(fg_c),     u(lanes$fg))
  accent  <- hx(acc_h,  u(c(55, 85)), u(lanes$accent))
  accent2 <- hx(acc2_h, u(c(45, 75)), u(lanes$accent2))
  muted   <- hx(base_h, u(c(8, 20)),  u(lanes$muted))
  error   <- hx(u(c(20, 35)), u(c(60, 85)), u(lanes$error))

  c(bg = bg, fg = fg, accent = accent, accent2 = accent2,
    muted = muted, error = error)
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
