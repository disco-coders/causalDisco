test_that("tetrad test argument works (discrete)", {
  skip_if_no_tetrad()
  data(cat_data)

  run_pc_test <- function(data, test) {
    pc_method <- pc(engine = "tetrad", test = test, alpha = 0.05)
    pc_result <- disco(data, method = pc_method)
    expect_equal(class(pc_result), "Disco")
    pc_result
  }

  tests <- c(
    "chi_square",
    "g_square",
    "basis_function_lrt",
    "probabilistic"
  )

  lapply(tests, function(t) run_pc_test(cat_data, t))
})

test_that("tetrad test argument works (continuous)", {
  skip_if_no_tetrad()
  data(num_data)

  run_pc_test <- function(data, test) {
    pc_method <- pc(engine = "tetrad", test = test)
    pc_result <- disco(data, method = pc_method)
    expect_equal(class(pc_result), "Disco")
    pc_result
  }

  tests <- c(
    "fisher_z",
    "poisson_prior",
    "sem_bic",
    "rank_independence"
  )

  lapply(tests, function(t) run_pc_test(num_data, t))
})

test_that("tetrad test argument works (mixed)", {
  skip_if_no_tetrad()
  data(mix_data)
  # Use a small dataset to speed up
  mix_data <- mix_data[1:30, ]

  run_pc_test <- function(data, test) {
    pc_method <- pc(engine = "tetrad", test = test, alpha = 0.05)
    if (test == "gin") {
      pc_method <- pc(engine = "tetrad", test = test, num_permutations = 10)
    }
    if (test == "rcot") {
      pc_method <- pc(engine = "tetrad", test = "rcit", use_rcit = FALSE)
    }
    pc_result <- disco(data, method = pc_method)
    expect_equal(class(pc_result), "Disco")
    pc_result
  }

  tests <- c(
    "degenerate_gaussian",
    "conditional_gaussian",
    "kci",
    "gin",
    "rcit",
    "rcot",
    "basis_function_lrt",
    "basis_function_blocks"
  )

  lapply(tests, function(t) run_pc_test(mix_data, t))
})


test_that("tetrad score argument works (continuous)", {
  skip_if_no_tetrad()

  data(num_data)
  run_ges_test <- function(data, score) {
    ges_method <- ges(engine = "tetrad", score = score)
    ges_result <- disco(data, method = ges_method)
    expect_equal(class(ges_result), "Disco")
    ges_result
  }

  tests <- c(
    "sem_bic",
    "ebic",
    "gic",
    "poisson_prior",
    "zhang_shen_bound",
    "rank_bic"
  )

  lapply(tests, function(t) run_ges_test(num_data, t))
})


test_that("tetrad score argument works (discrete)", {
  skip_if_no_tetrad()

  data(cat_data)
  run_ges_test <- function(data, score) {
    ges_method <- ges(engine = "tetrad", score = score)
    ges_result <- disco(data, method = ges_method)
    expect_equal(class(ges_result), "Disco")
    ges_result
  }

  tests <- c(
    "bdeu",
    "discrete_bic"
  )

  lapply(tests, function(t) run_ges_test(cat_data, t))
})

test_that("tetrad score argument works (mixed)", {
  skip_if_no_tetrad()

  data(mix_data)
  run_ges_test <- function(data, score) {
    ges_method <- ges(engine = "tetrad", score = score)
    ges_result <- disco(data, method = ges_method)
    expect_equal(class(ges_result), "Disco")
    ges_result
  }

  tests <- c(
    "conditional_gaussian",
    "degenerate_gaussian",
    "basis_function_bic",
    "mag_degenerate_gaussian_bic",
    "basis_function_blocks_bic",
    "basis_function_sem_bic"
  )

  lapply(tests, function(t) run_ges_test(mix_data, t))
})

test_that("Tetrad 8.0.0 tests work", {
  skip_if_no_tetrad()
  skip_if_tetrad_before_8("Needs Tetrad >= 8.0.0.")
  data(num_data)
  data(mix_data)
  num_data <- num_data[1:200, ]
  mix_data <- mix_data[1:100, ]

  run_pc_test <- function(data, test) {
    pc_result <- disco(data, method = pc(engine = "tetrad", test = test))
    expect_equal(class(pc_result), "Disco")
  }

  for (test in c("ffci", "gcm", "basis_expanded_gcm", "trff_lr")) {
    run_pc_test(num_data, test)
  }
  for (test in c("ffci", "basis_expanded_gcm", "trff_lr")) {
    run_pc_test(mix_data, test)
  }
})

test_that("Tetrad 8.0.0 scores work", {
  skip_if_no_tetrad()
  skip_if_tetrad_before_8("Needs Tetrad >= 8.0.0.")
  data(num_data)
  data(mix_data)
  num_data <- num_data[1:200, ]
  mix_data <- mix_data[1:100, ]

  run_ges_test <- function(data, score) {
    ges_result <- disco(data, method = ges(engine = "tetrad", score = score))
    expect_equal(class(ges_result), "Disco")
  }

  for (score in c("ffml", "kernel_marginal_likelihood", "trff_bic", "bge")) {
    run_ges_test(num_data, score)
  }
  for (score in c(
    "ffml",
    "kernel_marginal_likelihood",
    "trff_bic",
    "degenerate_gaussian_bge",
    "basis_function_bge"
  )) {
    run_ges_test(mix_data, score)
  }
})
