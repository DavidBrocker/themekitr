# Internal: parsing and writing .rstheme files.
#
# .rstheme is a constrained CSS dialect (no nesting, no @-rules), so a
# hand-rolled block parser is simpler and more predictable here than pulling
# in a general CSS parser dependency. Colors can appear bare (a `color:`
# declaration) or embedded inside a compound value (`border: 1px solid
# #2a3a52`), so colors are extracted by position within each declaration's
# value string rather than assumed to be the whole value.

.color_pattern <- "#[0-9A-Fa-f]{6}\\b|#[0-9A-Fa-f]{3}\\b|rgba?\\([0-9]+,\\s*[0-9]+,\\s*[0-9]+(?:,\\s*[0-9.]+)?\\)"

#' Parse a .rstheme file into header metadata, declarations, and colors
#'
#' @param path Path to a `.rstheme` file.
#' @return A list with `header` (list of `name`, `is_dark`), `declarations`
#'   (data.frame: `block_id`, `selector`, `property`, `value`), and `colors`
#'   (data.frame: one row per color occurrence, with `block_id`, `property`,
#'   `color_index`, `hex`, `alpha`, `start`, `end` for substitution).
#' @keywords internal
parse_rstheme <- function(path) {
  text <- paste(readLines(path, warn = FALSE), collapse = "\n")

  name_match <- regmatches(text, regexpr("rs-theme-name:\\s*([^*]+?)\\s*\\*/", text, perl = TRUE))
  is_dark_match <- regmatches(text, regexpr("rs-theme-is-dark:\\s*([^*]+?)\\s*\\*/", text, perl = TRUE))
  header <- list(
    name = sub("rs-theme-name:\\s*", "", sub("\\s*\\*/", "", name_match)),
    is_dark = toupper(trimws(sub("rs-theme-is-dark:\\s*", "", sub("\\s*\\*/", "", is_dark_match)))) == "TRUE"
  )

  # Strip header comments before block matching so they don't get parsed as content.
  body <- sub("(?s)^.*?rs-theme-is-dark:[^*]*\\*/", "", text, perl = TRUE)

  block_re <- "([^{}]+)\\{([^{}]*)\\}"
  block_matches <- gregexpr(block_re, body, perl = TRUE)
  blocks <- regmatches(body, block_matches)[[1]]

  declarations <- list()
  block_id <- 0L

  for (block in blocks) {
    parts <- regmatches(block, regexec(block_re, block, perl = TRUE))[[1]]
    selector <- trimws(gsub("\\s+", " ", parts[2]))
    decl_text <- parts[3]
    if (trimws(decl_text) == "") next
    block_id <- block_id + 1L

    decl_lines <- strsplit(decl_text, ";")[[1]]
    for (decl in decl_lines) {
      decl <- trimws(decl)
      if (decl == "") next
      colon_pos <- regexpr(":", decl, fixed = TRUE)
      if (colon_pos < 0) next
      property <- trimws(substr(decl, 1, colon_pos - 1))
      value <- trimws(substr(decl, colon_pos + 1, nchar(decl)))
      declarations[[length(declarations) + 1L]] <- data.frame(
        block_id = block_id, selector = selector, property = property, value = value,
        stringsAsFactors = FALSE
      )
    }
  }

  declarations <- do.call(rbind, declarations)
  rownames(declarations) <- NULL

  colors <- list()
  for (i in seq_len(nrow(declarations))) {
    value <- declarations$value[i]
    matches <- gregexpr(.color_pattern, value, perl = TRUE)[[1]]
    if (matches[1] == -1) next
    match_strs <- regmatches(value, gregexpr(.color_pattern, value, perl = TRUE))[[1]]
    for (j in seq_along(match_strs)) {
      parsed <- .parse_color_token(match_strs[j])
      colors[[length(colors) + 1L]] <- data.frame(
        block_id = declarations$block_id[i],
        property = declarations$property[i],
        color_index = j,
        hex = parsed$hex,
        alpha = parsed$alpha,
        start = matches[j],
        end = matches[j] + attr(matches, "match.length")[j] - 1L,
        stringsAsFactors = FALSE
      )
    }
  }
  colors <- if (length(colors)) do.call(rbind, colors) else
    data.frame(block_id = integer(), property = character(), color_index = integer(),
               hex = character(), alpha = double(), start = integer(), end = integer())
  rownames(colors) <- NULL

  list(header = header, declarations = declarations, colors = colors)
}

# Normalize any supported color token (#RGB, #RRGGBB, rgb(), rgba()) to a
# #RRGGBB hex + separate alpha (1 = opaque).
.parse_color_token <- function(token) {
  if (startsWith(token, "#")) {
    hex <- token
    if (nchar(hex) == 4) {
      chars <- strsplit(substr(hex, 2, 4), "")[[1]]
      hex <- paste0("#", paste0(rep(chars, each = 2), collapse = ""))
    }
    return(list(hex = tolower(hex), alpha = 1))
  }
  nums <- as.numeric(regmatches(token, gregexpr("[0-9.]+", token))[[1]])
  hex <- grDevices::rgb(nums[1] / 255, nums[2] / 255, nums[3] / 255)
  alpha <- if (length(nums) >= 4) nums[4] else 1
  list(hex = tolower(hex), alpha = alpha)
}

# Reconstruct a color token in its original family (hex stays hex, rgba stays
# rgba with its original alpha) so a `background: rgba(...)` declaration
# doesn't turn into a flat hex and silently lose its transparency.
.format_color_token <- function(hex, alpha, original_token) {
  if (startsWith(original_token, "#")) return(hex)
  rgb_vals <- grDevices::col2rgb(hex)
  if (alpha == 1 && grepl("^rgb\\(", original_token)) {
    sprintf("rgb(%d, %d, %d)", rgb_vals[1], rgb_vals[2], rgb_vals[3])
  } else {
    sprintf("rgba(%d, %d, %d, %s)", rgb_vals[1], rgb_vals[2], rgb_vals[3], format(alpha, trim = TRUE))
  }
}

#' Write a parsed (and possibly recolored) theme back out to a .rstheme file
#'
#' @param parsed A list as returned by [parse_rstheme()], with `colors$hex`
#'   optionally replaced by new values.
#' @param path Output file path.
#' @return `path`, invisibly.
#' @keywords internal
write_rstheme <- function(parsed, path) {
  lines <- c(
    sprintf("/* rs-theme-name: %s */", parsed$header$name),
    sprintf("/* rs-theme-is-dark: %s */", if (parsed$header$is_dark) "TRUE" else "FALSE"),
    ""
  )

  decl <- parsed$declarations
  colors <- parsed$colors

  for (bid in unique(decl$block_id)) {
    block_decls <- decl[decl$block_id == bid, , drop = FALSE]
    selector <- block_decls$selector[1]
    lines <- c(lines, sprintf("%s {", selector))
    for (i in seq_len(nrow(block_decls))) {
      value <- block_decls$value[i]
      property <- block_decls$property[i]
      row_colors <- colors[colors$block_id == bid & colors$property == property, , drop = FALSE]
      if (nrow(row_colors)) {
        row_colors <- row_colors[order(-row_colors$start), , drop = FALSE]
        for (k in seq_len(nrow(row_colors))) {
          orig_token <- substr(value, row_colors$start[k], row_colors$end[k])
          new_token <- .format_color_token(row_colors$hex[k], row_colors$alpha[k], orig_token)
          value <- paste0(
            substr(value, 1, row_colors$start[k] - 1L),
            new_token,
            substr(value, row_colors$end[k] + 1L, nchar(value))
          )
        }
      }
      lines <- c(lines, sprintf("  %s: %s;", property, value))
    }
    lines <- c(lines, "}", "")
  }

  writeLines(lines, path)
  invisible(path)
}
