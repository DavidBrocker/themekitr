test_that("contrast_ratio matches textbook WCAG values", {
  expect_equal(contrast_ratio("#000000", "#ffffff"), 21, tolerance = 0.01)
  expect_equal(contrast_ratio("#ffffff", "#000000"), 21, tolerance = 0.01) # order-independent
  expect_equal(contrast_ratio("#888888", "#888888"), 1, tolerance = 0.001)
})

test_that("contrast_ratio is always between 1 and 21", {
  set.seed(1)
  for (i in 1:20) {
    a <- sprintf("#%06x", sample(0:16777215, 1))
    b <- sprintf("#%06x", sample(0:16777215, 1))
    ratio <- contrast_ratio(a, b)
    expect_gte(ratio, 1)
    expect_lte(ratio, 21)
  }
})
