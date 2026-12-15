#' Cast a Java object to a superclass
#'
#' This function takes a Java object and casts it to a superclass, so it can be
#' used in the `TetradDiscovery` class.
#'
#' @param obj A Java object to be cast.
#' @noRd
#' @keywords internal
#'
#' @examplesIf verify_tetrad()$installed && verify_tetrad()$java_ok
#' # This is an example of how to use the cast_obj() function to cast a Java object
#' # The function is internal and is used in the TetradDiscovery class.
#'
#' # Initialize JVM if needed (no-op if already initialized)
#' if (!isTRUE(rJava::.jniInitialized)) {
#'   init_java()
#' }
#'
#' # Example 1 - cast a Tetrad Graph
#' g <- rJava::.jnew("edu/cmu/tetrad/graph/EdgeListGraph")
#' cast_obj(g)
#'
#' # Example 2 - negative control: cannot be cast
#' s <- rJava::.jnew("java/lang/String", "hello")
#' try(cast_obj(s))
#'
#' @return A Java object cast to a superclass that Tetrad takes as input.
cast_obj <- function(obj) {
  # If the object is a score, cast it to ScoreWrapper
  if (
    rJava::.jinstanceof(obj, "edu/cmu/tetrad/algcomparison/score/ScoreWrapper")
  ) {
    rJava::.jcast(obj, "edu/cmu/tetrad/algcomparison/score/ScoreWrapper")
    # If the object is a data object, cast it to DataModel
  } else if (rJava::.jinstanceof(obj, "edu/cmu/tetrad/data/DataModel")) {
    rJava::.jcast(obj, "edu/cmu/tetrad/data/DataModel")
    # If the object is a test, cast it to IndependenceWrapper
  } else if (
    rJava::.jinstanceof(
      obj,
      "edu/cmu/tetrad/algcomparison/independence/IndependenceWrapper"
    )
  ) {
    rJava::.jcast(
      obj,
      "edu/cmu/tetrad/algcomparison/independence/IndependenceWrapper"
    )
    # If the object is an EdgeListGraph, cast it to Graph
  } else if (rJava::.jinstanceof(obj, "edu/cmu/tetrad/graph/Graph")) {
    rJava::.jcast(obj, "edu/cmu/tetrad/graph/Graph")
  } else {
    # Cast error
    cli::cli_abort(
      "The Java object cannot be cast to a superclass by cast_obj.",
      call = NULL
    )
  }
}
