#' Prepare inputs for constraint-based algorithms
#' @description
#' Internal function to prepare and validate inputs for constraint-based algorithms.
#'
#' @inheritParams tpc_run
#' @param function_name Name of the calling function (for error messages).
#' @return A list containing the prepared inputs:
#'  \item{data}{The (possibly modified) data frame.}
#'  \item{knowledge}{The `Knowledge` object.}
#'  \item{vnames}{The variable names.}
#'  \item{suff_stat}{The sufficient statistics.}
#'  \item{na_method}{The method for handling NAs.}
#' @keywords internal
#' @noRd
constraint_based_prepare_inputs <- function(
  data = NULL,
  knowledge = NULL,
  varnames = NULL,
  na_method = "none",
  test = reg_test,
  suff_stat = NULL,
  function_name
) {
  # check required packages
  .check_if_pkgs_are_installed(
    pkgs = c("methods", "pcalg", "stats", "tidyselect"),
    function_name = function_name
  )

  # NA method validation
  if (!(na_method %in% c("none", "cc", "twd"))) {
    cli::cli_abort("Invalid choice of method for handling NA values.")
  }
  if (is.null(data) && is.null(suff_stat)) {
    cli::cli_abort("Either data or sufficient statistic must be supplied.")
  }

  if (is.null(knowledge)) {
    knowledge <- knowledge()
  }
  is_knowledge(knowledge)

  missing_mode <- attr(test, "missing_mode")
  if (is.null(missing_mode)) {
    missing_mode <- "none"
  }

  has_na <- !is.null(data) && anyNA(data)
  is_mids <- inherits(data, "mids")

  if (missing_mode == "none") {
    if (has_na) {
      if (na_method == "cc") {
        data <- stats::na.omit(data)
        if (nrow(data) == 0) {
          cli::cli_abort(
            "Complete case analysis resulted in empty dataset.",
            call = NULL
          )
        }
      } else if (na_method == "twd") {
        # Handle in tests
      } else {
        cli::cli_abort(
          "Inputted data contains NA but selected CI test does not support missing data.",
          call = NULL
        )
      }
    }
  } else if (missing_mode == "na") {
    # NA-aware tests: allow raw NA, do nothing
  } else if (missing_mode == "mi") {
    if (!is_mids) {
      cli::cli_abort(
        "Selected CI test requires a 'mids' object (multiple imputation data).",
        call = NULL
      )
    }
  }

  if (!is.null(suff_stat)) {
    if (
      is.list(suff_stat) &&
        !is.null(suff_stat[[1]]) &&
        (is.matrix(suff_stat[[1]]) || is.data.frame(suff_stat[[1]]))
    ) {
      # MI-style: list of suff_stats (e.g. one per imputation)
      vnames <- colnames(suff_stat[[1]])
    } else if (is.data.frame(suff_stat)) {
      # single suff_stat stored as data.frame
      vnames <- colnames(suff_stat)
    } else if (is.matrix(suff_stat)) {
      # matrix suff_stat
      vnames <- colnames(suff_stat)
    } else if (is.list(suff_stat) && !is.null(names(suff_stat))) {
      # pcalg-style suff_stat (e.g. $C, $n, etc.)
      if (!is.null(suff_stat$C)) {
        vnames <- colnames(suff_stat$C)
      } else {
        cli::cli_abort("Cannot infer variable names from suff_stat list.")
      }
    } else {
      cli::cli_abort("Unknown suff_stat format; cannot infer variable names.")
    }
  } else if (!is.null(data) && inherits(data, "mids")) {
    vnames <- colnames(data$data)
  } else if (!is.null(data)) {
    vnames <- names(data)
  } else {
    vnames <- varnames
  }

  if (is.null(vnames) || !length(vnames)) {
    cli::cli_abort(
      "Could not determine variable names. Supply `data` or `varnames`."
    )
  }

  # ensure all vars appear in knowledge
  missing_vars <- setdiff(vnames, knowledge$vars$var)
  if (length(missing_vars)) {
    knowledge <- add_vars(knowledge, missing_vars)
  }
  bad_vars <- setdiff(knowledge$vars$var, vnames)
  if (length(bad_vars)) {
    cli::cli_abort(
      "Knowledge contains variables not present in `data`: {bad_vars}"
    )
  }

  # sufficient statistics
  if (is.null(suff_stat)) {
    if (identical(test, reg_test)) {
      suff_stat <- make_suff_stat(data, type = "reg_test")
    } else if (identical(test, cor_test)) {
      suff_stat <- make_suff_stat(data, type = "cor_test")
    } else {
      cli::cli_abort(
        "suff_stat needs to be supplied when using a non-builtin test."
      )
    }
  } else {
    na_method <- "none"
  }

  # Wrap test function to ensure it has camelCase argument for pcalg
  internal_test <- test
  if ("suff_stat" %in% names(formals(test))) {
    # wrap snake_case -> camelCase.
    internal_test <- function(x, y, S, suffStat) {
      test(x, y, S, suffStat)
    }
  }

  list(
    data = data,
    knowledge = knowledge,
    vnames = vnames,
    suff_stat = suff_stat,
    na_method = na_method,
    internal_test = internal_test
  )
}

#' Validate the orientation method for constraint-based algorithms
#' @description
#' Internal function that matches \code{orientation_method} against the
#' supported methods. The legacy spelling \code{"maj.rule"} is accepted as a
#' soft-deprecated alias for \code{"maj_rule"}.
#'
#' @param orientation_method The user-supplied orientation method.
#' @param function_name Name of the calling function (for the deprecation
#'   message).
#' @param user_env Environment of the user's call, used by
#'   [lifecycle::deprecate_soft()] to decide whether to warn.
#' @return One of \code{"conservative"}, \code{"standard"} or
#'   \code{"maj_rule"}.
#' @keywords internal
#' @noRd
.match_orientation_method <- function(
  orientation_method,
  function_name,
  user_env = rlang::caller_env(2)
) {
  if (identical(orientation_method, "maj.rule")) {
    lifecycle::deprecate_soft(
      when = "1.3.0",
      what = I(paste0(function_name, '(orientation_method = "maj.rule")')),
      with = I(paste0(function_name, '(orientation_method = "maj_rule")')),
      user_env = user_env
    )
    orientation_method <- "maj_rule"
  }
  match.arg(orientation_method, c("conservative", "standard", "maj_rule"))
}
