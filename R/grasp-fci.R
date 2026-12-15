#' @title GRaSP-FCI Algorithm for Causal Discovery
#'
#' @description
#' Run the Greedy Relaxations of the Sparsest Permutation Fast Causal
#' Inference algorithm for causal discovery using one of several engines.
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
#'  \item [TetradDiscovery] for \pkg{Tetrad}.
#' }
#'
#' @examplesIf verify_tetrad()$installed && verify_tetrad()$java_ok
#' data(tpc_example)
#'
#' # Recommended path using disco()
#' grasp_fci_tetrad <- grasp_fci(
#'   engine = "tetrad",
#'   test = "fisher_z",
#'   score = "sem_bic",
#'   alpha = 0.05
#' )
#' disco(tpc_example, grasp_fci_tetrad)
#'
#' # or using grasp_fci_tetrad directly
#' grasp_fci_tetrad(tpc_example)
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
#' grasp_fci_tetrad <- grasp_fci(
#'   engine = "tetrad",
#'   test = "fisher_z",
#'   score = "sem_bic",
#'   alpha = 0.05
#' )
#' disco(tpc_example, grasp_fci_tetrad, knowledge = kn)
#'
#' # or using grasp_fci_tetrad directly
#' grasp_fci_tetrad <- grasp_fci_tetrad |> set_knowledge(kn)
#' grasp_fci_tetrad(tpc_example)
#'
#' # With all algorithm arguments specified
#' grasp_fci_tetrad <- grasp_fci(
#'   engine = "tetrad",
#'   test = "poisson_prior",
#'   score = "rank_bic",
#'   alpha = 0.05,
#'   depth = 3,
#'   max_disc_path_length = 5,
#'   singular_depth = 2,
#'   nonsingular_depth = 2,
#'   ordered_alg = TRUE,
#'   raskutti_uhler = TRUE,
#'   use_data_order = FALSE,
#'   num_starts = 3,
#'   guarantee_pag = TRUE,
#'   use_score = TRUE,
#'   use_heuristic = FALSE,
#'   exclude_selection_bias = FALSE,
#'   seed = 1405
#' )
#' disco(tpc_example, grasp_fci_tetrad)
#'
#' @inheritSection disco_note Recommendation
#' @inheritSection disco_algs_return_doc_pag Value
#' @references
#' Ramsej, J., Andrews, B., Sprites, P. (2025). Efficient Latent Variable
#' Causal Discovery: Combining Score Search and Targeted Testing.
#' <doi:10.48550/arXiv.2510.04263>.
#' @family causal discovery algorithms
#' @concept cd_algorithms
#' @export
grasp_fci <- function(
  engine = "tetrad",
  score,
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)

  make_method(
    method_name = "grasp_fci",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) {
        make_runner(engine = "tetrad", alg = "grasp_fci", ...)
      }
    ),
    score = score,
    test = test,
    alpha = alpha,
    graph_class = "PAG",
    ...
  )
}
