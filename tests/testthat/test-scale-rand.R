test_that(".rand_colors() starts with the accents and is prefix-stable", {
  pal <- .draw_palette("velvet-moth", TRUE, "v2")
  expect_identical(.rand_colors(pal, 1), unname(pal[["accent"]]))
  expect_identical(.rand_colors(pal, 2), unname(c(pal[["accent"]], pal[["accent2"]])))
  expect_identical(.rand_colors(pal, 5)[1:3], .rand_colors(pal, 3))
  expect_length(.rand_colors(pal, 12), 12)
  expect_equal(anyDuplicated(.rand_colors(pal, 12)), 0)
  expect_identical(.rand_colors(pal, 0), character())
})

test_that("scale_*_rand() colours data from the named palette", {
  skip_if_not_installed("ggplot2", minimum_version = "3.5.0")
  pal <- .draw_palette("velvet-moth", TRUE, "v2")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(cyl))) +
    ggplot2::geom_point() + scale_colour_rand("velvet-moth")
  b <- ggplot2::ggplot_build(p)
  expect_setequal(unique(b$data[[1]]$colour), .rand_colors(pal, 3))
  expect_identical(scale_color_rand, scale_colour_rand)
})

test_that("scale_fill_rand() follows the most recent theme_rand()", {
  skip_if_not_installed("ggplot2", minimum_version = "3.5.0")
  suppressMessages(theme_rand("ember-reef", dark = FALSE, version = "v1"))
  pal <- .draw_palette("ember-reef", FALSE, "v1")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), fill = factor(am))) +
    ggplot2::geom_bar() + scale_fill_rand()
  b <- ggplot2::ggplot_build(p)
  expect_setequal(unique(b$data[[1]]$fill), .rand_colors(pal, 2))
})

test_that("an explicit name overrides the remembered theme", {
  skip_if_not_installed("ggplot2", minimum_version = "3.5.0")
  suppressMessages(theme_rand("ember-reef"))
  pal <- .draw_palette("velvet-moth", TRUE, "v2")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(am))) +
    ggplot2::geom_point() + scale_colour_rand("velvet-moth")
  b <- ggplot2::ggplot_build(p)
  expect_setequal(unique(b$data[[1]]$colour), .rand_colors(pal, 2))
})
