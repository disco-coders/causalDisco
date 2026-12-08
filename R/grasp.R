#' @title GRaSP Algorithm for Causal Discovery
#'
#' @description
#' Run the Greedy Relaxations of the Sparsest Permutation algorithm for
#' causal discovery using one of several engines.
#'
#' @param engine Character; which engine to use. Must be one of:
#'   \describe{
#'     \item{\code{"tetrad"}}{\pkg{Tetrad} Java library.}
#'   }
#' @param score Character; name of the scoring function to use.
#' @param test Character; name of the conditional‐independence test.
#' @param alpha Numeric; significance level for the CI tests.
#' @param ... Additional arguments passed to the chosen engine (e.g. score and
#' algorithm parameters).
#'
#' @details
#' For specific details on the supported scores, and parameters for each engine, see:
#' \itemize{
#'  \item [TetradSearch] for \pkg{Tetrad}.
#' }
#'
#' @examplesIf verify_tetrad()$installed && verify_tetrad()$java_ok
#' data(tpc_example)
#'
#' # Recommended path using disco()
#' grasp_tetrad <- grasp(
#'   engine = "tetrad",
#'   test = "fisher_z",
#'   score = "sem_bic",
#'   alpha = 0.05
#' )
#' disco(tpc_example, grasp_tetrad)
#'
#' # or using grasp_tetrad directly
#' grasp_tetrad(tpc_example)
#'
#' #### With tier knowledge ####
#' kn <- knowledge(
#'   tpc_example,
#'   tier(
#'     child ~ tidyselect::starts_with("child"),
#'     youth ~ tidyselect::starts_with("youth"),
#'     oldage ~ tidyselect::starts_with("oldage")
#'   )
#' )
#'
#' # Recommended path using disco()
#' grasp_tetrad <- grasp(
#'   engine = "tetrad",
#'   test = "fisher_z",
#'   score = "sem_bic",
#'   alpha = 0.05
#' )
#' disco(tpc_example, grasp_tetrad, knowledge = kn)
#'
#' # or using grasp_tetrad directly
#' grasp_tetrad <- grasp_tetrad |> set_knowledge(kn)
#' grasp_tetrad(tpc_example)
#'
#' # With all algorithm arguments specified
#' grasp_tetrad <- grasp(
#'   engine = "tetrad",
#'   test = "poisson_prior",
#'   score = "rank_bic",
#'   alpha = 0.05,
#'   covered_depth = 3,
#'   singular_depth = 2,
#'   nonsingular_depth = 2,
#'   ordered_alg = TRUE,
#'   raskutti_uhler = FALSE,
#'   use_data_order = FALSE,
#'   num_starts = 3,
#'   use_score = FALSE,
#'   allow_internal_randomness = FALSE,
#'   output_cpdag = TRUE,
#'   seed = 1405
#' )
#' disco(tpc_example, grasp_tetrad)
#'
#' @inheritSection disco_note Recommendation
#' @inheritSection disco_algs_return_doc_pdag Value
#' @references
#' Lam, W.-Y., Andrews, B., & Ramsey, J. (2022). Greedy Relaxations of the Sparsest Permutation Algorithm.
#' In The 38th Conference on Uncertainty in Artificial Intelligence.
#' @family causal discovery algorithms
#' @concept cd_algorithms
#' @export
grasp <- function(
  engine = "tetrad",
  score,
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)

  make_method(
    method_name = "grasp",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) {
        make_runner(engine = "tetrad", alg = "grasp", ...)
      }
    ),
    score = score,
    test = test,
    alpha = alpha,
    graph_class = "PDAG",
    ...
  )
}
