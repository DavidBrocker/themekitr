#' RStudio addin: generate and apply a theme from a small color picker form
#'
#' Launches a small gadget (Addins menu -> "Quick Theme") with color pickers
#' for the required and commonly-adjusted roles. `error` is always derived
#' automatically to keep the form short -- use [quick_theme()] directly if
#' you want to set it explicitly.
#'
#' @return Invisible `NULL`; called for its side effect of applying a theme.
#' @examples
#' # Opens a gadget, so it needs an interactive RStudio session
#' if (interactive() && rstudioapi::isAvailable()) {
#'   quick_theme_addin()
#' }
#' @export
quick_theme_addin <- function() {
  rlang::check_installed(c("shiny", "miniUI", "colourpicker"), reason = "to use the Quick Theme addin")

  ui <- miniUI::miniPage(
    shiny::includeCSS(system.file("gadget", "gadget.css", package = "themekitr")),
    miniUI::gadgetTitleBar("Quick Theme"),
    miniUI::miniContentPanel(
      shiny::textInput("name", "Theme name", value = "my-theme"),
      shiny::checkboxInput("dark", "Dark theme", value = TRUE),
      colourpicker::colourInput("bg", "Background", value = "#16101a"),
      colourpicker::colourInput("fg", "Foreground", value = "#ece4e8"),
      colourpicker::colourInput("accent", "Accent", value = "#c17a9c"),
      colourpicker::colourInput("accent2", "Accent 2", value = "#8aa06e"),
      colourpicker::colourInput("muted", "Muted / comments", value = "#776a82"),
      shiny::helpText("\"error\" is derived automatically to keep this form short -- use quick_theme() directly to set it.")
    )
  )

  server <- function(input, output, session) {
    shiny::observeEvent(input$done, {
      tryCatch({
        quick_theme(
          name = input$name, bg = input$bg, fg = input$fg, accent = input$accent,
          accent2 = input$accent2, muted = input$muted, dark = input$dark
        )
        shiny::stopApp()
      }, error = function(e) {
        shiny::showNotification(conditionMessage(e), type = "error", duration = NULL)
      })
    })
    shiny::observeEvent(input$cancel, shiny::stopApp())
  }

  shiny::runGadget(ui, server, viewer = shiny::dialogViewer("Quick Theme", width = 380, height = 560))
}
