#' Deprecated `*Search` R6 classes
#'
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' The `*Search` R6 classes have been renamed to `*Discovery`:
#'
#' * `BnlearnSearch` is now [BnlearnDiscovery].
#' * `CausalDiscoSearch` is now [CausalDiscoDiscovery].
#' * `PcalgSearch` is now [PcalgDiscovery].
#' * `TetradSearch` is now [TetradDiscovery].
#'
#' The old names still work, but warn when `$new()` is called. Objects created
#' with them inherit from the new classes.
#'
#' @name deprecated-search-classes
#' @aliases BnlearnSearch CausalDiscoSearch PcalgSearch TetradSearch
#' @keywords internal
NULL

.warn_deprecated_search_class <- function(self) {
  cls <- class(self)
  lifecycle::deprecate_warn(
    when = "1.4.0",
    what = paste0(cls[[1]], "$new()"),
    with = paste0(cls[[2]], "$new()"),
    user_env = rlang::caller_env(3)
  )
}

#' @noRd
#' @export
BnlearnSearch <- R6::R6Class(
  "BnlearnSearch",
  inherit = BnlearnDiscovery,
  public = list(
    initialize = function(...) {
      .warn_deprecated_search_class(self)
      super$initialize(...)
    }
  )
)

#' @noRd
#' @export
CausalDiscoSearch <- R6::R6Class(
  "CausalDiscoSearch",
  inherit = CausalDiscoDiscovery,
  public = list(
    initialize = function(...) {
      .warn_deprecated_search_class(self)
      super$initialize(...)
    }
  )
)

#' @noRd
#' @export
PcalgSearch <- R6::R6Class(
  "PcalgSearch",
  inherit = PcalgDiscovery,
  public = list(
    initialize = function(...) {
      .warn_deprecated_search_class(self)
      super$initialize(...)
    }
  )
)

#' @noRd
#' @export
TetradSearch <- R6::R6Class(
  "TetradSearch",
  inherit = TetradDiscovery,
  public = list(
    initialize = function(...) {
      .warn_deprecated_search_class(self)
      super$initialize(...)
    }
  )
)
