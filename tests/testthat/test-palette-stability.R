# Reproducibility contract: within a generator version, a theme name must give
# the same palette forever. If this fails, a draw or lane in .draw_palette()
# changed, which rebrands every existing name. Add a new version instead of
# editing these values.
test_that("v1 palettes are frozen for known names", {
  pal <- function(name, dark) unname(.draw_palette(name, dark, version = "v1"))
  # order: bg, fg, accent, accent2, muted, error
  expect_identical(pal("velvet-moth", TRUE),
    c("#251D2E", "#F0EDF5", "#F487E7", "#91A5D7", "#8D8794", "#DF7A64"))
  expect_identical(pal("velvet-moth", FALSE),
    c("#F5F1FB", "#423E48", "#BF4BB2", "#667CAD", "#85808C", "#C26047"))
  expect_identical(pal("ember-reef", TRUE),
    c("#231715", "#F7EDEC", "#B98A45", "#DC7E9E", "#8D716D", "#CE7E67"))
  expect_identical(pal("ember-reef", FALSE),
    c("#F2EBEA", "#4A3E3C", "#835800", "#B05375", "#866A65", "#B2644B"))
})

test_that("v2 light palettes are frozen for known names", {
  pal <- function(name) unname(.draw_palette(name, FALSE, version = "v2"))
  expect_identical(pal("velvet-moth"),
    c("#F5F1FB", "#423E48", "#A7279B", "#475F90", "#78737F", "#A44425"))
  expect_identical(pal("ember-reef"),
    c("#F2EBEA", "#4A3E3C", "#6F4400", "#94355A", "#795D59", "#95492C"))
})

test_that("the seed hash is stable", {
  expect_identical(.theme_seed("velvet-moth"), .theme_seed("Velvet-Moth"))
  expect_type(.theme_seed("velvet-moth"), "integer")
})
