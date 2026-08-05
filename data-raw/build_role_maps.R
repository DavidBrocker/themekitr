# One-off script: identify the base theme's anchor colors and save as
# package-internal data. Re-run this only if the bundled base theme changes.
#
# Method: parse the bundled idle_fingers.rstheme, exclude terminal/xterm
# selectors (the 256-color terminal palette passes through unchanged in v1
# -- see ~/.claude/plans/serialized-dazzling-simon.md), then look at which
# hex colors are reused most often across the remaining ~54 editor
# selectors. The most-reused colors line up with the intended semantic
# roles (confirmed by inspecting which selectors use each one):
#
#   #323232 -> bg      (.ace_editor background-color)
#   #ffffff -> fg      (.ace_editor color, .ace_invalid text, ...)
#   #cc7833 -> accent  (.ace_keyword, .ace_meta, .ace_fold background)
#   #5a647e -> accent2 (selection background/border)
#   #bc9458 -> muted   (.ace_comment)
#   #ff0000 -> error   (.ace_invalid background)
#
# Idle Fingers was chosen as the bundled base theme specifically because it
# ships as one of RStudio's own built-in editor themes (part of the RStudio
# Desktop distribution itself), rather than a separately-authored theme
# pulled in from an unrelated third-party repo -- see conversation history
# for why that distinction mattered here.
#
# Every other color in the file (the remaining editor selectors and all 512
# terminal selectors) is handled at runtime by nearest-anchor HCL delta
# transfer (see R/derive_colors.R), not by manual per-selector tagging --
# this generalizes to selectors this script never has to enumerate.

# Run this from the package root (working directory = package top level).
source(file.path("R", "parse_rstheme.R"))

base_theme_name <- "idle_fingers"
base_theme_path <- file.path("inst", "themes", paste0(base_theme_name, ".rstheme"))
parsed <- parse_rstheme(base_theme_path)

base_anchors <- list(
  idle_fingers = c(
    bg      = "#323232",
    fg      = "#ffffff",
    accent  = "#cc7833",
    accent2 = "#5a647e",
    muted   = "#bc9458",
    error   = "#ff0000"
  )
)

usethis::use_data(base_anchors, internal = TRUE, overwrite = TRUE)
