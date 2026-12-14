#' Turn Strings into cli Bullets
#'
#' Name each element of `x` with the bullet `type`, so it can be appended to
#' the message vector of [cli::cli_abort()], [cli::cli_warn()] or
#' [cli::cli_inform()]. Braces in `x` are escaped, so the strings are shown
#' as they are rather than interpolated by cli.
#'
#' @param x Character vector, one bullet per element.
#' @param type Bullet type understood by cli, e.g. `"*"`, `"x"`, `"i"`, `"!"`,
#'   `" "` (indented, no bullet) or `""` (no bullet). Recycled along `x`.
#' @param style Optional cli inline style for each element, e.g. `"code"` or
#'   `"val"`.
#'
#' @return A named character vector.
#' @keywords internal
#' @noRd
.cli_bullets <- function(x, type = "*", style = NULL) {
  x <- .cli_escape(x)
  if (!is.null(style)) {
    x <- paste0("{.", style, " ", x, "}")
  }
  stats::setNames(x, rep_len(type, length(x)))
}

#' Escape Braces for cli
#'
#' Double `{` and `}` so that cli shows `x` as it is instead of interpolating
#' it. Use this when pasting a value into a cli message template.
#'
#' @param x Character vector.
#'
#' @return `x` with braces escaped.
#' @keywords internal
#' @noRd
.cli_escape <- function(x) {
  gsub("}", "}}", gsub("{", "{{", as.character(x), fixed = TRUE), fixed = TRUE)
}
