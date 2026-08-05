# Dev-only tool: preview the Quick Theme addin's UI in a plain browser tab
# instead of RStudio's dialog viewer -- handy for iterating on
# inst/gadget/gadget.css without needing to keep reopening the real addin.
# Not part of the package itself (not in R/, not exported, not installed).
#
# Run with: Rscript dev/preview_gadget.R
# (or source it from an R session with the working directory at package root)

library(shiny)
library(miniUI)
library(colourpicker)

ui <- miniPage(
  # Shiny sets the working directory to this file's own folder (dev/) for
  # single-file apps, so the CSS path is relative to here, not the package root.
  includeCSS(file.path("..", "inst", "gadget", "gadget.css")),
  gadgetTitleBar("Quick Theme"),
  miniContentPanel(
    textInput("name", "Theme name", value = "my-theme"),
    checkboxInput("dark", "Dark theme", value = TRUE),
    colourpicker::colourInput("bg", "Background", value = "#16101a"),
    colourpicker::colourInput("fg", "Foreground", value = "#ece4e8"),
    colourpicker::colourInput("accent", "Accent", value = "#c17a9c"),
    colourpicker::colourInput("accent2", "Accent 2", value = "#8aa06e"),
    colourpicker::colourInput("muted", "Muted / comments", value = "#776a82"),
    helpText("\"error\" is derived automatically to keep this form short -- use quick_theme() directly to set it.")
  )
)

server <- function(input, output, session) {}

shinyApp(ui, server)
