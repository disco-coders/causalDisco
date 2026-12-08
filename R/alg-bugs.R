.tetrad_required_edge_bug_methods <- c(
  "fci",
  "gfci",
  "grasp_fci",
  "sp_fci"
)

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

  # Both bugs below are fixed in Tetrad 8.0.0.
  if (tetrad_v8_or_later()) {
    return(invisible(method))
  }

  method_classes <- class(method)

  # ---- incorrect result bug (fixed in Tetrad 8.0.0) ----
  if (any(method_classes %in% .tetrad_required_edge_bug_methods)) {
    warning(
      paste0(
        "The Tetrad FCI-family algorithms (fci, gfci, grasp_fci, sp_fci) ",
        "in Tetrad versions before 8.0.0 do not correctly enforce ",
        "required edges from knowledge. The resulting PAG may violate ",
        "required constraints.\n\n",
        "This is fixed in Tetrad 8.0.0. To use required edges safely, run ",
        "`install_tetrad(\"8.0.0\")` and set ",
        "`options(causalDisco.tetrad.version = \"8.0.0\")`, ",
        "or use a different algorithm/engine."
      ),
      call. = FALSE
    )
  }

  # ---- hanging bug ----
  if (any(method_classes %in% .tetrad_required_edge_hang_methods)) {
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

  invisible(method)
}
