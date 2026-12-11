#' @title causalDisco: Causal Discovery in R
#' @name causalDisco-package
#' @section System requirements (optional):
#' If you want to use algorithms from the Java library Tetrad, a Java JDK (>= 21) is required.
#' The Tetrad `.jar` file can be downloaded using [install_tetrad()].
#'
#' @section Tetrad options:
#' Like the Java options below, set these before loading causalDisco.
#'
#' - `causalDisco.tetrad.version` - The Tetrad version to use. [install_tetrad()]
#'   installs it, and causalDisco loads `tetrad-gui-<version>-launch.jar` from
#'   the cache directory.
#' - `causalDisco.tetrad_cache` - Where [install_tetrad()] installs Tetrad and
#'   where causalDisco looks for it, instead of the default cache directory.
#'   Use it to keep Tetrad somewhere else, e.g. on a cluster with a small home
#'   directory: `options(causalDisco.tetrad_cache = "/scratch/tetrad")`. Each
#'   version gets its own folder in it (e.g. `/scratch/tetrad/tetrad_v8.0.0`),
#'   so switching `causalDisco.tetrad.version` still works.
#' - `causalDisco.tetrad_jar` - A specific Tetrad JAR to load, e.g. one you
#'   downloaded or built yourself:
#'   `options(causalDisco.tetrad_jar = "~/tetrad/my-tetrad.jar")`.
#'   It is used as given, and takes precedence over
#'   `causalDisco.tetrad.version` and the cache directory. causalDisco checks
#'   which Tetrad features are available in the loaded JAR, so
#'   `causalDisco.tetrad.version` need not match it.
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
#'   Number of processors Java reports to Tetrad, which sizes its thread pools
#'   from it, e.g. `options(java.processors = 2)`. Use it to limit the cores
#'   Tetrad uses, e.g. for [boss_fci()], which with Tetrad >= 8.0.0 always
#'   uses all of them. By default, Java uses all processors.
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
