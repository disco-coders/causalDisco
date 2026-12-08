#' Does the loaded Tetrad define a `Params` field?
#'
#' @param name Character. Name of a static field of `edu.cmu.tetrad.util.Params`,
#'   e.g. `"FCIT_CORRECTNESS"`.
#' @return `TRUE` if the field exists in the Tetrad JAR on the class path,
#'   otherwise `FALSE` (also when the JVM is not running).
#' @keywords internal
#' @noRd
tetrad_has_param <- function(name) {
  if (!requireNamespace("rJava", quietly = TRUE) || !rJava::.jniInitialized) {
    return(FALSE)
  }
  tryCatch(
    {
      rJava::.jfield("edu/cmu/tetrad/util/Params", "S", name)
      TRUE
    },
    error = function(e) FALSE
  )
}

#' Is Tetrad 8.0.0 or later in use?
#'
#' If the JVM is running, this checks the loaded Tetrad JAR for a parameter
#' that was added in Tetrad 8.0.0, so it also works for development JARs whose
#' file name does not match `getOption("causalDisco.tetrad.version")`.
#' Otherwise it compares `getOption("causalDisco.tetrad.version")` with
#' `"8.0.0"`.
#' @return `TRUE` or `FALSE`.
#' @keywords internal
#' @noRd
tetrad_v8_or_later <- function() {
  if (requireNamespace("rJava", quietly = TRUE) && rJava::.jniInitialized) {
    return(tetrad_has_param("FCIT_CORRECTNESS"))
  }
  version <- getOption("causalDisco.tetrad.version", .default_tetrad_version)
  utils::compareVersion(version, "8.0.0") >= 0
}

#' Warn about arguments the running Tetrad version ignores
#'
#' Some Tetrad parameters only exist in some Tetrad versions. Arguments
#' mapping to such parameters are kept so code runs with either version, but
#' a warning is given when one is set to a non-default value and the running
#' Tetrad ignores it.
#'
#' @param fn Character. The algorithm, test or score as shown in the message,
#'   e.g. `` "`gfci()`" `` or `'the "rcit" test'`.
#' @param args Named list of the argument values.
#' @param defaults Named list of the default values of `args`.
#' @param requires_v8 Logical. `TRUE` if the arguments need Tetrad >= 8.0.0
#'   (so they are ignored by older versions), `FALSE` if they are ignored by
#'   Tetrad >= 8.0.0.
#' @return Invisibly, the names of the arguments warned about.
#' @keywords internal
#' @noRd
warn_ignored_tetrad_args <- function(fn, args, defaults, requires_v8) {
  changed <- names(args)[
    !vapply(
      names(args),
      function(n) isTRUE(all.equal(args[[n]], defaults[[n]])),
      logical(1)
    )
  ]
  if (length(changed)) {
    arg_txt <- paste0("`", changed, "`", collapse = ", ")
    msg <- if (requires_v8) {
      paste0(
        arg_txt,
        " in ",
        fn,
        " require(s) Tetrad >= 8.0.0 and is ignored by the Tetrad version ",
        "in use. Run `install_tetrad(\"8.0.0\")` and set ",
        "`options(causalDisco.tetrad.version = \"8.0.0\")` to use it."
      )
    } else {
      paste0(
        arg_txt,
        " in ",
        fn,
        " is ignored by Tetrad >= 8.0.0, which no longer supports it."
      )
    }
    warning(msg, call. = FALSE)
  }
  invisible(changed)
}

#' Deprecate arguments that no Tetrad version uses
#'
#' Gives a deprecation warning for each argument in `args` that is set to a
#' non-default value. Used for arguments that map to Tetrad parameters which
#' the Tetrad wrapper class never reads, in any supported Tetrad version.
#'
#' @param fn Character. The test or score as shown in the message, e.g.
#'   `'"kci" test'`.
#' @param args,defaults Named lists of the argument values and their defaults.
#' @param details Character. Extra text for the warning, e.g. what to use
#'   instead.
#' @return Invisibly, `NULL`.
#' @keywords internal
#' @noRd
deprecate_unused_tetrad_args <- function(
  fn,
  args,
  defaults,
  details = "Tetrad does not use it, so it is ignored."
) {
  for (n in names(args)) {
    if (!isTRUE(all.equal(args[[n]], defaults[[n]]))) {
      lifecycle::deprecate_warn(
        when = "1.4.0",
        what = I(paste0("The `", n, "` argument of the ", fn)),
        details = details
      )
    }
  }
  invisible(NULL)
}
