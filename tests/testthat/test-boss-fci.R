test_that("boss_fci Tetrad algorithm run without error and return correct classes", {
  skip_if_no_tetrad()

  test_tier_knowledge(
    alg_fun = boss_fci,
    engine = "tetrad",
    score = "sem_bic",
    test = "fisher_z"
  )

  test_forbidden_knowledge(
    alg_fun = boss_fci,
    engine = "tetrad",
    score = "sem_bic",
    test = "fisher_z"
  )

  test_that("required works", {
    skip_if_tetrad_before_8(
      "boss_fci Tetrad runs forever with required. See #1950 in Tetrad."
    )
    test_required_knowledge(
      alg_fun = boss_fci,
      engine = "tetrad",
      score = "sem_bic",
      test = "fisher_z"
    )
  })

  test_additional_alg_args(
    alg_fun = boss_fci,
    engine = "tetrad",
    score = "poisson_prior",
    test = "rank_independence",
    alg_args = c(
      list(
        depth = 3,
        max_disc_path_length = 5,
        use_bes = FALSE,
        complete_rule_set_used = FALSE,
        num_starts = 2,
        exclude_selection_bias = TRUE
      ),
      star_fci_version_args(
        list(use_heuristic = FALSE, guarantee_pag = TRUE, num_threads = 2)
      )
    )
  )

  test_additional_test_or_score_args(
    alg_fun = boss_fci,
    engine = "tetrad",
    score = "poisson_prior",
    test = "basis_function_blocks",
    test_args = list(
      poisson_lambda = 2,
      singularity_lambda = 0.1,
      basis_type = "legendre",
      truncation_limit = 2
    )
  )
})
