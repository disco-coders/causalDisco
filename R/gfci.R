#' @title GFCI Algorithm for Causal Discovery
#'
#' @description
#' Run the Greedy Fast Causal Inference algorithm for causal discovery using
#' one of several engines.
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
#' data(num_data)
#'
#' # Recommended path using disco()
#' gfci_tetrad <- gfci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, gfci_tetrad)
#'
#' # or using gfci_tetrad directly
#' gfci_tetrad(tpc_example)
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
#' gfci_tetrad <- gfci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, gfci_tetrad, knowledge = kn)
#'
#' # or using gfci_tetrad directly
#' gfci_tetrad <- gfci_tetrad |> set_knowledge(kn)
#' gfci_tetrad(tpc_example)
#'
#' # With all algorithm arguments specified
#' gfci_tetrad <- gfci(
#'   engine = "tetrad",
#'   score = "poisson_prior",
#'   test = "rank_independence",
#'   depth = 3,
#'   max_degree = 2,
#'   max_disc_path_length = 5,
#'   use_heuristic = FALSE,
#'   complete_rule_set_used = FALSE,
#'   guarantee_pag = TRUE,
#'   start_complete = TRUE,
#'   num_threads = 2,
#'   exclude_selection_bias = FALSE,
#'   verbose = TRUE
#' )
#' disco(num_data, gfci_tetrad)
#' @references
#' Ogarrio, J. M., Spirtes, P., and Ramsey, J. (2016). A hybrid causal search algorithm
#' for latent variable models. In Conference on probabilistic graphical models, pages 368–379.
#' PMLR.
#' @inheritSection disco_note Recommendation
#' @inheritSection disco_algs_return_doc_pag Value
#'
#' @family causal discovery algorithms
#' @concept cd_algorithms
#' @export
gfci <- function(
  engine = "tetrad",
  score,
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)

  make_method(
    method_name = "gfci",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) make_runner(engine = "tetrad", alg = "gfci", ...)
    ),
    score = score,
    test = test,
    alpha = alpha,
    graph_class = "PAG",
    ...
  )
}
