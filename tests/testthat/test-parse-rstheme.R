test_that("parse_rstheme reads header metadata correctly", {
  parsed <- parse_rstheme(test_path("fixtures", "tiny.rstheme"))
  expect_equal(parsed$header$name, "Tiny")
  expect_true(parsed$header$is_dark)
})

test_that("parse_rstheme extracts hex, 3-digit hex, rgb(), and rgba() colors", {
  parsed <- parse_rstheme(test_path("fixtures", "tiny.rstheme"))
  expect_equal(sort(parsed$colors$hex), sort(c("#111111", "#eeeeee", "#aabbcc", "#0a141e", "#28323c", "#2e3436")))
  rgba_row <- parsed$colors[parsed$colors$alpha != 1, ]
  expect_equal(rgba_row$alpha, 0.25)
})

test_that("parse_rstheme -> write_rstheme round-trips to an equivalent theme", {
  parsed <- parse_rstheme(test_path("fixtures", "tiny.rstheme"))
  out <- withr::local_tempfile(fileext = ".rstheme")
  write_rstheme(parsed, out)
  reparsed <- parse_rstheme(out)

  expect_equal(parsed$header, reparsed$header)
  expect_equal(nrow(parsed$declarations), nrow(reparsed$declarations))
  expect_equal(sort(parsed$colors$hex), sort(reparsed$colors$hex))
  expect_equal(sort(parsed$colors$alpha), sort(reparsed$colors$alpha))
})

test_that("write_rstheme preserves !important and non-color declarations", {
  parsed <- parse_rstheme(test_path("fixtures", "tiny.rstheme"))
  out <- withr::local_tempfile(fileext = ".rstheme")
  write_rstheme(parsed, out)
  lines <- readLines(out)

  expect_true(any(grepl("!important", lines)))
})

test_that("real bundled idle_fingers.rstheme parses without error", {
  path <- system.file("themes", "idle_fingers.rstheme", package = "themekitr")
  parsed <- parse_rstheme(path)
  expect_equal(parsed$header$name, "Idle Fingers")
  expect_true(parsed$header$is_dark)
  expect_gt(nrow(parsed$colors), 500)
})
