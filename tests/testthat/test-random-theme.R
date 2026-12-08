# Reproducibility contract: a name must keep generating the same palette.
# These pins were recorded from the v1 generator. If one of them fails, a
# change has rebranded existing names: revert it, or put it in a new version.

test_that("dark names keep their v1 palettes (russet-drake, velvet-moth)", {
  russet <- c(bg = "#002820", fg = "#E4F3EF", accent = "#00B1C0",
              accent2 = "#1BA969", muted = "#698F87", error = "#CA7F5C")
  velvet <- c(bg = "#251D2E", fg = "#F0EDF5", accent = "#F487E7",
              accent2 = "#91A5D7", muted = "#8D8794", error = "#DF7A64")
  for (v in c("v1", "v2")) {
    expect_identical(.draw_palette("russet-drake", dark = TRUE, version = v), russet)
    expect_identical(.draw_palette("velvet-moth", dark = TRUE, version = v), velvet)
  }
})

test_that("v1 light palettes are still reproducible with version = 'v1'", {
  expect_identical(
    .draw_palette("quiet-tide", dark = FALSE, version = "v1"),
    c(bg = "#EFF4ED", fg = "#2A3128", accent = "#9E53AB",
      accent2 = "#7269A7", muted = "#667262", error = "#B75C2A")
  )
})

test_that("v2 changes light lanes only: same bg/fg, darker accents", {
  v1 <- .draw_palette("quiet-tide", dark = FALSE, version = "v1")
  v2 <- .draw_palette("quiet-tide", dark = FALSE, version = "v2")
  expect_identical(v2[c("bg", "fg")], v1[c("bg", "fg")])
  expect_false(identical(v2, v1))
})

test_that("dark palettes are identical across v1 and v2 for many names", {
  nms <- c(paste(.theme_adjectives[1:20], .theme_nouns[1:20], sep = "-"),
           paste0("name-", 1:20))
  for (n in nms) {
    expect_identical(.draw_palette(n, TRUE, "v1"), .draw_palette(n, TRUE, "v2"))
  }
})

test_that("v2 light text clears AA and accents stay legible", {
  nms <- paste(.theme_adjectives[1:40], rev(.theme_nouns)[1:40], sep = "-")
  ratios <- vapply(nms, function(n) {
    p <- .draw_palette(n, dark = FALSE, version = "v2")
    contrast_ratio(p[["fg"]], p[["bg"]])
  }, numeric(1))
  expect_true(all(ratios >= 4.5))
  acc <- vapply(nms, function(n) {
    p <- .draw_palette(n, dark = FALSE, version = "v2")
    min(contrast_ratio(p[["accent"]], p[["bg"]]), contrast_ratio(p[["accent2"]], p[["bg"]]))
  }, numeric(1))
  expect_gte(stats::median(acc), 5)
  expect_true(all(acc >= 4))
})

test_that("names are normalised to one slug", {
  expect_identical(.theme_slug("Velvet Moth"), "velvet-moth")
  expect_identical(.theme_slug("  velvet_moth! "), "velvet-moth")
  expect_identical(.draw_palette(.theme_slug("Russet Drake")),
                   .draw_palette("russet-drake"))
})

test_that("word banks are unique and coin adjective-noun names", {
  expect_false(anyDuplicated(.theme_adjectives) > 0)
  expect_false(anyDuplicated(.theme_nouns) > 0)
  withr::with_seed(1, nm <- .coin_theme_name())
  parts <- strsplit(nm, "-", fixed = TRUE)[[1]]
  expect_length(parts, 2)
  expect_true(parts[1] %in% .theme_adjectives)
  expect_true(parts[2] %in% .theme_nouns)
})

test_that("drawing a palette leaves the caller's RNG stream alone", {
  set.seed(42); a <- stats::runif(1)
  set.seed(42); .draw_palette("russet-drake"); b <- stats::runif(1)
  expect_identical(a, b)
})

test_that("random_theme writes a theme and reports its version", {
  out <- withr::local_tempfile(fileext = ".rstheme")
  res <- suppressMessages(random_theme("russet-drake", path = out))
  expect_true(file.exists(out))
  expect_identical(res$version, "v2")
  expect_identical(res$colors[["bg"]], "#002820")
  res1 <- suppressMessages(random_theme("quiet-tide", dark = FALSE, version = "v1", path = out))
  expect_identical(res1$version, "v1")
  expect_error(random_theme("x", version = "v9", path = out))
})
