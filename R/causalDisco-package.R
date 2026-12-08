#' @title causalDisco: Causal Discovery in R
#' @name causalDisco-package
#' @section System requirements (optional):
#' If you want to use algorithms from the Java library Tetrad, a Java JDK (>= 21) is required.
#' The Tetrad `.jar` file can be downloaded using [install_tetrad()].
#'
#' @section Java options:
#' causalDisco starts Java when it is loaded, so these must be set *before*
#' loading the package, e.g. at the top of your script or in your `.Rprofile`.
#' To change them later, restart R.
#'
#' - `java.heap.size` (or the `JAVA_HEAP_SIZE` environment variable) -
#'   Maximum memory Java may use, e.g. `options(java.heap.size = "8g")`.
#'   Default `"2g"`. In interactive sessions you are asked if neither is set.
#' - `java.processors` (or the `JAVA_PROCESSORS` environment variable) -
#'   Number of processors Java reports to Tetrad, e.g.
#'   `options(java.processors = 2)`. Tetrad sizes its thread pools from this,
#'   and some algorithms always use all of them (e.g. [boss_fci()] with
#'   Tetrad >= 8.0.0, which ignores `num_threads`). Set it to limit how many
#'   cores Tetrad uses, for example on a shared machine or when running
#'   searches in parallel. By default, Java uses all processors.
#' - `java.parameters` - Other options passed to Java when it starts,
#'   as in rJava, e.g. `options(java.parameters = "-Xss4m")`.
#'
#' The startup message shows the heap size and number of processors Java
#' uses. If Java was already started by another package, these options have
#' no effect.
"_PACKAGE"

## usethis namespace: start
#' @importFrom lifecycle deprecated
## usethis namespace: end
NULL
