test_that("theme_rand() is reproducible and name-insensitive", {
  skip_if_not_installed("ggplot2")
  a <- suppressMessages(theme_rand("Velvet Moth"))
  b <- suppressMessages(theme_rand("velvet-moth"))
  expect_s3_class(a, "theme")
  expect_identical(attr(a, "palette"), attr(b, "palette"))
  expect_identical(attr(a, "name"), "velvet-moth")
})

test_that("theme_rand() shares its palette with random_theme()", {
  skip_if_not_installed("ggplot2")
  th <- suppressMessages(theme_rand("ember-reef", dark = FALSE))
  rt <- suppressMessages(random_theme("ember-reef", dark = FALSE,
                                      path = tempfile(fileext = ".rstheme")))
  expect_identical(attr(th, "palette"), rt$colors)
})

test_that("theme_rand() with no name coins a name and leaves the RNG alone", {
  skip_if_not_installed("ggplot2")
  set.seed(1); x <- runif(1)
  set.seed(1); th <- suppressMessages(theme_rand()); y <- runif(1)
  expect_identical(x, y)
  expect_match(attr(th, "name"), "^[a-z]+-[a-z]+$")
})

test_that("theme_rand() renders a plot", {
  skip_if_not_installed("ggplot2")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point() + suppressMessages(theme_rand("velvet-moth"))
  expect_no_error(ggplot2::ggplotGrob(p))
})

test_that("title_accent = FALSE uses the foreground colour for titles", {
  skip_if_not_installed("ggplot2")
  on  <- suppressMessages(theme_rand("velvet-moth"))
  off <- suppressMessages(theme_rand("velvet-moth", title_accent = FALSE))
  expect_identical(on$plot.title$colour, attr(on, "palette")[["accent"]])
  expect_identical(off$plot.title$colour, attr(off, "palette")[["fg"]])
})

test_that("version = 'v1' rebuilds the original light palette", {
  skip_if_not_installed("ggplot2")
  v1 <- suppressMessages(theme_rand("velvet-moth", dark = FALSE, version = "v1"))
  v2 <- suppressMessages(theme_rand("velvet-moth", dark = FALSE))
  expect_identical(unname(attr(v1, "palette")[["accent"]]), "#BF4BB2")
  expect_false(identical(attr(v1, "palette"), attr(v2, "palette")))
})
