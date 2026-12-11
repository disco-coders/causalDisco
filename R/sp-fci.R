#' @title SP-FCI Algorithm for Causal Discovery
#'
#' @description
#' Run the Sparsest Permutation–based Fast Causal Inference algorithm for causal discovery using
#' one of several engines.
#' Can be computationally intensive.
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
#' sp_fci_tetrad <- sp_fci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, sp_fci_tetrad)
#'
#' # or using sp_fci_tetrad directly
#' sp_fci_tetrad(tpc_example)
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
#' sp_fci_tetrad <- sp_fci(
#'   engine = "tetrad",
#'   score = "sem_bic",
#'   test = "fisher_z"
#' )
#' disco(tpc_example, sp_fci_tetrad, knowledge = kn)
#'
#' # or using sp_fci_tetrad directly
#' sp_fci_tetrad <- sp_fci_tetrad |> set_knowledge(kn)
#' sp_fci_tetrad(tpc_example)
#'
#' # With all algorithm arguments specified
#' sp_fci_tetrad <- sp_fci(
#'   engine = "tetrad",
#'   score = "poisson_prior",
#'   test = "rank_independence",
#'   max_disc_path_length = 5,
#'   use_heuristic = FALSE,
#'   complete_rule_set_used = FALSE,
#'   guarantee_pag = TRUE,
#'   exclude_selection_bias = FALSE,
#'   verbose = FALSE
#' )
#' disco(num_data, sp_fci_tetrad)
#'
#' @inheritSection disco_note Recommendation
#' @inheritSection disco_algs_return_doc_pag Value
#'
#' @family causal discovery algorithms
#' @concept cd_algorithms
#' @export
sp_fci <- function(
  engine = "tetrad",
  score,
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)
  make_method(
    method_name = "sp_fci",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) {
        make_runner(engine = "tetrad", alg = "sp_fci", ...)
      }
    ),
    test = test,
    alpha = alpha,
    score = score,
    graph_class = "PAG",
    ...
  )
}
