test_that("iamb-family bnlearn algorithms run without error and return correct classes", {
  algorithms <- list(
    list(
      label = "iamb",
      name = iamb,
      engine = "bnlearn",
      test = c("cor", "mc_cor"),
      test_args = list(B = 100)
    ),
    list(
      label = "iamb_fdr",
      name = iamb_fdr,
      engine = "bnlearn",
      test = c("cor", "smc_cor"),
      test_args = list(B = 100)
    ),
    list(
      label = "inter_iamb",
      name = inter_iamb,
      engine = "bnlearn",
      test = c("fisher_z", "mc_zf"),
      test_args = list(B = 100)
    )
  )

  alg2 <- algorithms[[2]]

  for (alg in algorithms) {
    # bnlearn can give warnings about vstructure not applicable (due to background knowledge); we supress these
    run_all_tests(
      alg_fun = alg$name,
      engine = alg$engine,
      test = alg$test[1],
      alg_args = list(max.sx = 3, debug = FALSE, undirected = FALSE),
      suppress_warnings = TRUE
    )
    test_additional_test_or_score_args(
      alg_fun = alg$name,
      engine = alg$engine,
      test = alg$test[2],
      test_args = alg$test_args,
      suppress_warnings = TRUE
    )
  }
})

test_that("fast_iamb() is deprecated and falls back to iamb()", {
  lifecycle::expect_deprecated(
    m <- fast_iamb(engine = "bnlearn", test = "fisher_z", alpha = 0.05)
  )
  expected <- iamb(engine = "bnlearn", test = "fisher_z", alpha = 0.05)
  expect_equal(disco(tpc_example, m), disco(tpc_example, expected))
})

test_that("BnlearnDiscovery$set_alg('fast_iamb') is deprecated and uses iamb", {
  s <- BnlearnDiscovery$new()
  s$set_test("fisher_z", alpha = 0.05)
  lifecycle::expect_deprecated(s$set_alg("fast_iamb"))
  expect_true(is.function(s$alg))
})
