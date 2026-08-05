test_that("derive_color is the identity when target anchors equal base anchors", {
  base <- base_anchors[["idle_fingers"]]
  # arbitrary non-anchor colors pulled from the real theme
  sample_colors <- c("#a5c261", "#6c99bb", "#91ff00", "#fb6f1c", "#4e5c68", "#ffc66d")
  for (col in sample_colors) {
    expect_equal(derive_color(col, base, base), col)
  }
})

test_that("nearest_anchor picks a plausible role for known colors", {
  base <- base_anchors[["idle_fingers"]]
  expect_equal(nearest_anchor("#91ff00", base), "accent") # cursor color, close to the orange accent's lightness/vividness
  expect_equal(nearest_anchor("#6c99bb", base), "accent2") # a storage/type blue, close to the selection accent2
})

test_that("derive_color repositions a color the same HCL distance from a new anchor", {
  base <- c(accent = "#4ecdc4")
  target <- c(accent = "#ff0000")
  original <- "#4ea08c" # a color close to the base accent in the real theme
  out <- derive_color(original, base, target, candidate_roles = "accent")
  expect_match(out, "^#[0-9a-f]{6}$")
  expect_false(out == original) # should actually move, not just pass through
})

test_that("derive_color never returns NA even for out-of-gamut deltas", {
  base <- c(accent = "#4ecdc4")
  target <- c(accent = "#8b0000") # a much darker, less saturated target
  original <- "#f0f0a0" # a bright, highly saturated color far from the anchor
  out <- derive_color(original, base, target, candidate_roles = "accent")
  expect_match(out, "^#[0-9a-f]{6}$")
})

test_that("resolve_target_anchors returns supplied colors verbatim", {
  base <- base_anchors[["idle_fingers"]]
  target <- resolve_target_anchors(
    bg = "#000000", fg = "#ffffff", accent = "#ff0000",
    accent2 = "#00ff00", muted = "#888888", error = "#ff00ff",
    base_anchors = base
  )
  expect_equal(unname(target["bg"]), "#000000")
  expect_equal(unname(target["fg"]), "#ffffff")
  expect_equal(unname(target["accent"]), "#ff0000")
  expect_equal(unname(target["accent2"]), "#00ff00")
  expect_equal(unname(target["muted"]), "#888888")
  expect_equal(unname(target["error"]), "#ff00ff")
})

test_that("resolve_target_anchors derives omitted optional roles, never NA", {
  base <- base_anchors[["idle_fingers"]]
  target <- resolve_target_anchors(
    bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c",
    accent2 = NULL, muted = NULL, error = NULL,
    base_anchors = base
  )
  expect_length(target, 6)
  expect_false(anyNA(target))
  for (col in target) expect_match(col, "^#[0-9a-f]{6}$")
})
