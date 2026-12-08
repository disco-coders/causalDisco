# Tetrad < 8.0.0: FCI drops required edges (fixed in Tetrad 8.0.0, see
# https://github.com/cmu-phil/tetrad/issues/1947).
.tetrad_required_edge_bug_methods_pre_v8 <- c(
  "fci"
)

# All Tetrad versions: the score-based FCI variants (Star-FCI in Tetrad >=
# 8.0.0) can drop required edges. In Tetrad 8.0.0, `StarFci`'s extra edge
# removal step does not check for required edges.
.tetrad_required_edge_bug_methods <- c(
  "gfci",
  "grasp_fci",
  "sp_fci",
  "boss_fci"
)

# Tetrad < 8.0.0: BOSS may hang with required edges (fixed in Tetrad 8.0.0,
# see https://github.com/cmu-phil/tetrad/issues/1950).
.tetrad_required_edge_hang_methods <- c(
  "boss",
  "boss_fci"
)


check_method_knowledge_bug <- function(method, knowledge) {
  if (is.null(knowledge) || is.null(knowledge$edges)) {
    return(invisible(method))
  }

  if (!identical(attr(method, "engine"), "tetrad")) {
    return(invisible(method))
  }

  has_required <- any(
    knowledge$edges$status == "required",
    na.rm = TRUE
  )

  if (!has_required) {
    return(invisible(method))
  }

  method_classes <- class(method)
  v8 <- tetrad_v8_or_later()

  # ---- hanging bug (fixed in Tetrad 8.0.0) ----
  if (!v8 && any(method_classes %in% .tetrad_required_edge_hang_methods)) {
    stop(
      paste0(
        "The Tetrad BOSS-family algorithms (boss, boss_fci) in Tetrad ",
        "versions before 8.0.0 cannot safely run with required edges in ",
        "knowledge because they may hang indefinitely. Remove required ",
        "edges, use another method, or use Tetrad 8.0.0, where this is ",
        "fixed: run `install_tetrad(\"8.0.0\")` and set ",
        "`options(causalDisco.tetrad.version = \"8.0.0\")`.\n\n",
        "See https://github.com/cmu-phil/tetrad/issues/1950 for more information."
      ),
      call. = FALSE
    )
  }

  # ---- incorrect result bug: fci (fixed in Tetrad 8.0.0) ----
  if (
    !v8 && any(method_classes %in% .tetrad_required_edge_bug_methods_pre_v8)
  ) {
    warning(
      paste0(
        "The Tetrad FCI algorithm (fci) in Tetrad versions before 8.0.0 ",
        "does not correctly enforce required edges from knowledge. The ",
        "resulting PAG may violate required constraints.\n\n",
        "This is fixed in Tetrad 8.0.0. To use required edges safely, run ",
        "`install_tetrad(\"8.0.0\")` and set ",
        "`options(causalDisco.tetrad.version = \"8.0.0\")`, ",
        "or use a different algorithm/engine."
      ),
      call. = FALSE
    )
  }

  # ---- incorrect result bug: score-based FCI variants (all versions) ----
  if (any(method_classes %in% .tetrad_required_edge_bug_methods)) {
    warning(
      paste0(
        "The Tetrad FCI-family algorithms (gfci, grasp_fci, sp_fci, ",
        "boss_fci) do not correctly enforce required edges from knowledge: ",
        "a required edge may be missing from the resulting PAG.\n\n",
        "To use required edges, use `fci()` with Tetrad >= 8.0.0 or a ",
        "different algorithm/engine."
      ),
      call. = FALSE
    )
  }

  invisible(method)
}
