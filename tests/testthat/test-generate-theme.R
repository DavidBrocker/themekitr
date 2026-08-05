test_that("generate_theme identity: feeding Idle Fingers' own anchors reproduces it", {
  base <- base_anchors[["idle_fingers"]]
  out <- withr::local_tempfile(fileext = ".rstheme")
  generate_theme(
    name = "Idle Fingers", bg = base[["bg"]], fg = base[["fg"]], accent = base[["accent"]],
    accent2 = base[["accent2"]], muted = base[["muted"]], error = base[["error"]],
    dark = TRUE, path = out
  )

  original <- parse_rstheme(system.file("themes", "idle_fingers.rstheme", package = "themekitr"))
  regenerated <- parse_rstheme(out)

  expect_equal(regenerated$header, original$header)
  expect_equal(nrow(regenerated$colors), nrow(original$colors))
  # every regenerated color should exactly match the corresponding original
  # (order may differ since blocks are walked in declaration order both times,
  # but block_id/property pairs line up 1:1)
  merged <- merge(
    original$colors, regenerated$colors,
    by = c("block_id", "property", "color_index"), suffixes = c("_orig", "_new")
  )
  expect_equal(nrow(merged), nrow(original$colors))
  expect_true(all(merged$hex_orig == merged$hex_new))
})

test_that("generate_theme writes valid header and every color is well-formed", {
  out <- withr::local_tempfile(fileext = ".rstheme")
  generate_theme(name = "my-theme", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c", dark = TRUE, path = out)

  parsed <- parse_rstheme(out)
  expect_equal(parsed$header$name, "my-theme")
  expect_true(parsed$header$is_dark)
  expect_true(all(grepl("^#[0-9a-f]{6}$", parsed$colors$hex)))
  expect_true(all(parsed$colors$alpha >= 0 & parsed$colors$alpha <= 1))
})

test_that("generate_theme leaves terminal/xterm colors unchanged", {
  out <- withr::local_tempfile(fileext = ".rstheme")
  generate_theme(name = "my-theme", bg = "#000000", fg = "#ffffff", accent = "#ff00ff", dark = TRUE, path = out)

  base_lines <- readLines(system.file("themes", "idle_fingers.rstheme", package = "themekitr"))
  new_lines <- readLines(out)
  expect_true(any(grepl("#4f4f4f", new_lines))) # xtermColor0, unchanged from base
  expect_true(any(grepl("#4f4f4f", base_lines)))
})

test_that("generate_theme rejects an unsupported base_theme", {
  expect_error(
    generate_theme(name = "x", bg = "#000000", fg = "#ffffff", accent = "#ff0000", base_theme = "nope"),
    "not supported"
  )
})

test_that("generate_theme rejects a malformed hex color", {
  expect_error(
    generate_theme(name = "x", bg = "not-a-color", fg = "#ffffff", accent = "#ff0000"),
    "hex color"
  )
})

test_that("generate_theme() emits a message when contrast is poor", {
  out <- withr::local_tempfile(fileext = ".rstheme")
  expect_message(
    generate_theme(name = "low-contrast", bg = "#333333", fg = "#3a3a3a", accent = "#c17a9c", path = out),
    "contrast"
  )
})

test_that("generate_theme() stays silent when contrast is fine", {
  out <- withr::local_tempfile(fileext = ".rstheme")
  expect_no_message(
    generate_theme(name = "good-contrast", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c", path = out)
  )
})
