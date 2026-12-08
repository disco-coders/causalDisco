test_that("grasp_fci Tetrad algorithm run without error and return correct classes", {
  skip_if_no_tetrad()

  test_tier_knowledge(
    alg_fun = grasp_fci,
    engine = "tetrad",
    score = "sem_bic",
    test = "fisher_z"
  )

  test_forbidden_knowledge(
    alg_fun = grasp_fci,
    engine = "tetrad",
    score = "sem_bic",
    test = "fisher_z"
  )

  test_that("required works", {
    # Also broken in Tetrad 8.0.0: the Star-FCI extra edge removal step does
    # not check for required edges. causalDisco warns about it.
    skip("grasp_fci Tetrad can drop required edges (all Tetrad versions).")
    test_required_knowledge(
      alg_fun = grasp_fci,
      engine = "tetrad",
      score = "sem_bic",
      test = "fisher_z"
    )
  })

  test_additional_alg_args(
    alg_fun = grasp_fci,
    engine = "tetrad",
    score = "poisson_prior",
    test = "rank_independence",
    alg_args = list(
      depth = 3,
      max_disc_path_length = 5,
      singular_depth = 2,
      nonsingular_depth = 2,
      ordered_alg = TRUE,
      raskutti_uhler = TRUE,
      use_data_order = FALSE,
      num_starts = 3,
      use_score = FALSE,
      exclude_selection_bias = TRUE
    ) |>
      c(star_fci_version_args(
        list(guarantee_pag = TRUE, use_heuristic = TRUE, seed = 1405)
      ))
  )

  test_additional_test_or_score_args(
    alg_fun = grasp_fci,
    engine = "tetrad",
    score = "rank_bic",
    test = "poisson_prior",
    test_args = list(
      poisson_lambda = 2,
      singularity_lambda = 0.1,
      penalty_discount = 3
    ) |>
      # Tetrad >= 8.0.0 ignores `gamma` for the rank BIC score
      c(if (!tetrad_v8_or_later()) list(gamma = 0.5))
  )
})
