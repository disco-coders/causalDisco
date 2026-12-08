# ──────────────────────────────────────────────────────────────────────────────
# Helpers for supporting several Tetrad versions
# ──────────────────────────────────────────────────────────────────────────────

test_that("warn_ignored_tetrad_args warns only about non-default values", {
  expect_no_warning(
    warn_ignored_tetrad_args(
      "gfci",
      list(a = 1, b = TRUE),
      list(a = 1, b = TRUE),
      requires_v8 = TRUE
    )
  )
  # 1L and 1 count as the same value
  expect_no_warning(
    warn_ignored_tetrad_args("gfci", list(a = 1L), list(a = 1), FALSE)
  )

  expect_warning(
    out <- warn_ignored_tetrad_args(
      "gfci",
      list(a = 2, b = TRUE, c = "x"),
      list(a = 1, b = TRUE, c = "y"),
      requires_v8 = TRUE
    ),
    "`a`, `c` in `gfci` require\\(s\\) Tetrad >= 8.0.0"
  )
  expect_identical(out, c("a", "c"))

  expect_warning(
    warn_ignored_tetrad_args("gfci", list(a = 2), list(a = 1), FALSE),
    "is ignored by Tetrad >= 8.0.0"
  )
})

test_that("fcit_correctness_int maps the correctness options", {
  expect_identical(fcit_correctness_int("guarantee_imap"), 1L)
  expect_identical(fcit_correctness_int("score_step"), 2L)
  expect_identical(fcit_correctness_int("Saturating_Step"), 3L)
  expect_error(fcit_correctness_int("foo"), "Unsupported `correctness`")
})

test_that("set_version_specific_params sets or warns depending on version", {
  calls <- list()
  fake_self <- list(
    set_params = function(...) {
      calls[[length(calls) + 1L]] <<- list(...)
    }
  )

  local_mocked_bindings(tetrad_v8_or_later = function() TRUE)
  expect_warning(
    set_version_specific_params(
      fake_self,
      "gfci",
      v8_params = list(FCIT_CORRECTNESS = 3L),
      v8_args = list(correctness = "saturating_step"),
      v8_defaults = list(correctness = "guarantee_imap"),
      legacy_args = list(guarantee_pag = TRUE),
      legacy_defaults = list(guarantee_pag = FALSE)
    ),
    "`guarantee_pag` in `gfci` is ignored by Tetrad >= 8.0.0"
  )
  expect_identical(calls, list(list(FCIT_CORRECTNESS = 3L)))

  calls <- list()
  local_mocked_bindings(tetrad_v8_or_later = function() FALSE)
  expect_warning(
    set_version_specific_params(
      fake_self,
      "gfci",
      v8_params = list(FCIT_CORRECTNESS = 3L),
      v8_args = list(correctness = "saturating_step"),
      v8_defaults = list(correctness = "guarantee_imap"),
      legacy_args = list(guarantee_pag = TRUE),
      legacy_defaults = list(guarantee_pag = FALSE)
    ),
    "`correctness` in `gfci` require\\(s\\) Tetrad >= 8.0.0"
  )
  expect_length(calls, 0)
})

test_that("tetrad_v8_or_later detects the loaded Tetrad version", {
  skip_if_no_tetrad()
  expect_identical(
    tetrad_v8_or_later(),
    utils::compareVersion(verify_tetrad()$version, "8.0.0") >= 0
  )
  expect_true(tetrad_has_param("ALPHA"))
  expect_false(tetrad_has_param("NOT_A_TETRAD_PARAM"))
})

test_that("Star-FCI arguments added in Tetrad 8.0.0 are passed to Tetrad", {
  skip_if_no_tetrad()
  skip_if_tetrad_before_8("Needs Tetrad >= 8.0.0.")

  ts <- TetradSearch$new()
  ts$set_test("fisher_z")
  ts$set_score("sem_bic")
  ts$set_alg(
    "gfci",
    correctness = "saturating_step",
    imap_alpha = 0.01,
    do_possible_dsep = FALSE,
    max_possible_dsep_path_length = 3
  )
  expect_identical(ts$params$getInt("fcitCorrectness"), 3L)
  expect_equal(ts$params$getDouble("imapAlpha"), 0.01)
  expect_false(ts$params$getBoolean("doPossibleDsep"))
  expect_identical(ts$params$getInt("maxPossibleSepPathLength"), 3L)

  # boss_fci and fcit read `use_bes` from a new parameter in Tetrad 8.0.0
  ts <- TetradSearch$new()
  ts$set_test("fisher_z")
  ts$set_score("sem_bic")
  ts$set_alg("boss_fci", use_bes = FALSE)
  expect_false(ts$params$getBoolean("useBesDefaultTrue"))

  expect_warning(
    ts$set_alg("gfci", guarantee_pag = TRUE),
    "ignored by Tetrad >= 8.0.0"
  )
})

test_that("rcit approximation is passed to Tetrad as an integer", {
  skip_if_no_tetrad()
  skip_if_tetrad_before_8("Tetrad < 8.0.0 only uses alpha for RCIT.")

  ts <- TetradSearch$new()
  ts$set_test("rcit", rcit_approx = "permutation")
  expect_identical(ts$params$getInt("rcit.approx"), 4L)

  lifecycle::expect_deprecated(ts$set_test("rcit", rcit_approx = "lpb4"))
  expect_identical(ts$params$getInt("rcit.approx"), 1L)

  lifecycle::expect_deprecated(ts$set_test("rcit", num_feat = 5))
})
