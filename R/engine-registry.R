.engines <- c("bnlearn", "causalDisco", "pcalg", "tetrad")

#' Supported Engines
#'
#' Available engines: `r paste(.engines, collapse = ", ")`.
#'
#' @keywords internal
#' @noRd
engine_registry <- as.list(.engines)

# ──────────────────────────────────────────────────────────────────────────────
# ─────────────────────── Knowledge support per engine ─────────────────────────
# ──────────────────────────────────────────────────────────────────────────────

#' Knowledge Types
#'
#' The types of background knowledge a `Knowledge` object can contain, with a
#' human-readable description used in error messages.
#'
#' @keywords internal
#' @noRd
.knowledge_types <- c(
  tiers = "tiered knowledge",
  forbidden = "forbidden edges",
  directed_forbidden = "one-way forbidden edges (A %!-->% B without B %!-->% A)",
  required = "required edges"
)

#' Knowledge Support per Engine
#'
#' Which types of background knowledge (see `.knowledge_types`) each built-in
#' engine supports. Rows are engines, columns are knowledge types.
#'
#' For the causalDisco engine, one-way forbidden edges that encode a tier
#' ordering, or go between tiers, are resolved using the tiers (see
#' `.resolve_tier_forbidden()`), so only the remaining ones are unsupported.
#'
#' @keywords internal
#' @noRd
.engine_knowledge_support <- rbind(
  bnlearn = c(
    tiers = TRUE,
    forbidden = TRUE,
    directed_forbidden = TRUE,
    required = TRUE
  ),
  causalDisco = c(
    tiers = TRUE,
    forbidden = TRUE,
    directed_forbidden = FALSE,
    required = FALSE
  ),
  pcalg = c(
    tiers = FALSE,
    forbidden = TRUE,
    directed_forbidden = FALSE,
    required = FALSE
  ),
  tetrad = c(
    tiers = TRUE,
    forbidden = TRUE,
    directed_forbidden = TRUE,
    required = TRUE
  )
)

#' Pairs of Non-Temporal and Temporal Methods
#'
#' Used to suggest the counterpart of a method when the requested knowledge
#' is not supported.
#'
#' @keywords internal
#' @noRd
.temporal_counterparts <- c(
  pc = "tpc",
  tpc = "pc",
  fci = "tfci",
  tfci = "fci",
  ges = "tges",
  tges = "ges"
)

#' Knowledge Types Supported by an Engine
#'
#' @param engine Character; name of the engine.
#'
#' @return A named logical vector over `names(.knowledge_types)`, or `NULL`
#'   if the engine is not a built-in engine.
#' @keywords internal
#' @noRd
.knowledge_support <- function(engine) {
  if (!engine %in% rownames(.engine_knowledge_support)) {
    return(NULL)
  }
  .engine_knowledge_support[engine, ]
}

#' Resolve Forbidden Edges Using Tiers
#'
#' Mirrors how the causalDisco engine prepares knowledge (see
#' `.temporal_knowledge()`): one-way forbidden edges that encode a tier
#' ordering become tiers, and forbidden edges between two tiers (see
#' `.cross_tier_forbidden()`) are implied by, or combine with, the tier
#' ordering, so they are dropped.
#'
#' @param kn A `Knowledge` object.
#'
#' @return A `Knowledge` object.
#' @keywords internal
#' @noRd
.resolve_tier_forbidden <- function(kn) {
  kn <- suppressMessages(.infer_tiers_from_forbidden(kn))
  cross_tier <- .cross_tier_forbidden(kn)
  kn$edges <- kn$edges[
    !(cross_tier$forward | cross_tier$backward),
    ,
    drop = FALSE
  ]
  kn
}

#' Knowledge Types Present in a Knowledge Object
#'
#' @param kn A `Knowledge` object or `NULL`.
#' @param engine Character; the engine the knowledge is used with. For the
#'   causalDisco engine, forbidden edges are first resolved using the tiers
#'   with `.resolve_tier_forbidden()`.
#'
#' @return A named logical vector over `names(.knowledge_types)`.
#' @keywords internal
#' @noRd
.knowledge_types_present <- function(kn, engine = NULL) {
  present <- stats::setNames(
    rep(FALSE, length(.knowledge_types)),
    names(.knowledge_types)
  )
  if (is.null(kn)) {
    return(present)
  }

  # check before resolving, so tiers inferred from forbidden edges still
  # count as forbidden edges
  present[["forbidden"]] <- any(kn$edges$status == "forbidden")
  if (identical(engine, "causalDisco")) {
    kn <- .resolve_tier_forbidden(kn)
  }

  edges <- kn$edges
  forb <- edges[edges$status == "forbidden", , drop = FALSE]

  present[["tiers"]] <- !all(is.na(kn$vars$tier))
  present[["directed_forbidden"]] <- any(.one_way_edges(forb))
  present[["required"]] <- any(edges$status == "required")
  present
}

#' Engines Available for a Method
#'
#' Reads the `engine` argument of the exported method function.
#'
#' @param method_name Character; name of the method, e.g. `"pc"`.
#'
#' @return Character vector of engines, or `character(0)` if `method_name` is
#'   not a method function of this package.
#' @keywords internal
#' @noRd
.method_engines <- function(method_name) {
  ns <- asNamespace("causalDisco")
  if (!exists(method_name, envir = ns, inherits = FALSE)) {
    return(character(0))
  }
  fn <- get(method_name, envir = ns, inherits = FALSE)
  if (!is.function(fn) || !"engine" %in% names(formals(fn))) {
    return(character(0))
  }
  eval(formals(fn)$engine, envir = ns)
}

#' Check that a Method Supports the Supplied Knowledge
#'
#' Throws an informative error if `method` cannot use (some of) the
#' knowledge in `knowledge`, listing alternative methods and engines that
#' support all of it. Methods using engines without an entry in
#' `.engine_knowledge_support` (e.g. custom registered engines) are not
#' checked.
#'
#' @param method A `disco_method` object.
#' @param knowledge A `Knowledge` object or `NULL`.
#'
#' @return `method`, invisibly.
#' @keywords internal
#' @noRd
check_method_knowledge_support <- function(method, knowledge) {
  method_name <- class(method)[1]
  engine <- attr(method, "engine")
  support <- .knowledge_support(engine)
  if (is.null(support)) {
    return(invisible(method))
  }

  present <- .knowledge_types_present(knowledge, engine)
  unsupported <- names(present)[present & !support[names(present)]]
  if (!length(unsupported)) {
    return(invisible(method))
  }

  # alternatives that support all of the supplied knowledge, grouped into the
  # same method with another engine and the (non-)temporal counterpart, which
  # is a different algorithm
  supported_engines <- function(cand) {
    engines <- .method_engines(cand)
    ok <- vapply(
      engines,
      function(eng) {
        if (cand == method_name && eng == engine) {
          return(FALSE)
        }
        cand_support <- .knowledge_support(eng)
        !is.null(cand_support) &&
          all(cand_support[.knowledge_types_present(knowledge, eng)])
      },
      logical(1)
    )
    engines[ok]
  }
  engine_calls <- function(cand) {
    engines <- supported_engines(cand)
    if (length(engines)) paste0(cand, "(engine = \"", engines, "\")")
  }

  alternatives <- character(0)
  same_algorithm <- engine_calls(method_name)
  if (length(same_algorithm)) {
    alternatives <- c(
      i = paste(
        "Same algorithm with an engine that supports all of the supplied",
        "knowledge:"
      ),
      .cli_bullets(same_algorithm, style = "code")
    )
  }
  counterpart <- .temporal_counterparts[method_name]
  if (!is.na(counterpart)) {
    counterpart_algorithm <- engine_calls(counterpart)
    if (length(counterpart_algorithm)) {
      is_temporal <- method_name %in% c("tpc", "tfci", "tges")
      alternatives <- c(
        alternatives,
        i = paste(
          if (is_temporal) "Non-temporal" else "Temporal",
          "algorithm that supports all of the supplied knowledge:"
        ),
        .cli_bullets(counterpart_algorithm, style = "code")
      )
    }
  }
  if (!length(alternatives)) {
    alternatives <- c(
      i = "Remove the unsupported knowledge or use another method."
    )
  }

  method_call <- paste0(method_name, "(engine = \"", engine, "\")")
  cli::cli_abort(
    c(
      "{.code {method_call}} does not support the following knowledge:",
      .cli_bullets(.knowledge_types[unsupported], "x"),
      alternatives
    ),
    call = NULL
  )
}
