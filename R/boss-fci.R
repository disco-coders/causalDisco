#' @title BOSS-FCI Algorithm for Causal Discovery
#'
#' @description
#' Run the Best Order Score Search Fast Causal Inference algorithm for causal discovery using one of
#' several engines.
#'
#' @param engine Character; which engine to use. Must be one of:
#'   \describe{
#'     \item{\code{"tetrad"}}{\pkg{Tetrad} Java library.}
#'   }
#' @inheritParams grasp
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
#' boss_fci_tetrad <- boss_fci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, boss_fci_tetrad)
#'
#' # or using boss_fci_tetrad directly
#' boss_fci_tetrad(tpc_example)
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
#' boss_fci_tetrad <- boss_fci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, boss_fci_tetrad, knowledge = kn)
#'
#' # or using boss_fci_tetrad directly
#' boss_fci_tetrad <- boss_fci_tetrad |> set_knowledge(kn)
#' boss_fci_tetrad(tpc_example)
#'
#' # With all algorithm arguments specified
#' boss_fci_tetrad <- boss_fci(
#'   engine = "tetrad",
#'   score = "poisson_prior",
#'   test = "rank_independence",
#'   depth = 3,
#'   max_disc_path_length = 5,
#'   use_bes = FALSE,
#'   use_heuristic = FALSE,
#'   complete_rule_set_used = FALSE,
#'   guarantee_pag = TRUE,
#'   num_starts = 2,
#'   num_threads = 1,
#'   exclude_selection_bias = FALSE
#' )
#' disco(tpc_example, boss_fci_tetrad)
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
boss_fci <- function(
  engine = "tetrad",
  score,
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)
  make_method(
    method_name = "boss_fci",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) {
        make_runner(engine = "tetrad", alg = "boss_fci", ...)
      }
    ),
    test = test,
    alpha = alpha,
    score = score,
    graph_class = "PAG",
    ...
  )
}
