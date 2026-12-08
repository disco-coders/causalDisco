# ──────────────────────────────────────────────────────────────────────────────
# check_method_knowledge_bug(): unit tests (no Tetrad needed)
# ──────────────────────────────────────────────────────────────────────────────

fake_tetrad_method <- function(alg) {
  structure(list(), class = c(alg, "disco_method"), engine = "tetrad")
}

required_kn <- function() {
  data(tpc_example, envir = environment())
  knowledge(tpc_example, child_x1 %-->% youth_x3)
}

test_that("check_method_knowledge_bug warns for fci before Tetrad 8.0.0", {
  local_mocked_bindings(tetrad_v8_or_later = function() FALSE)
  expect_warning(
    check_method_knowledge_bug(fake_tetrad_method("fci"), required_kn()),
    "The Tetrad FCI algorithm (fci)",
    fixed = TRUE
  )
})

test_that("check_method_knowledge_bug warns for score-based FCI variants in all Tetrad versions", {
  kn <- required_kn()
  for (v8 in c(FALSE, TRUE)) {
    local_mocked_bindings(tetrad_v8_or_later = function() v8)
    for (alg in c("gfci", "grasp_fci", "sp_fci")) {
      expect_warning(
        check_method_knowledge_bug(fake_tetrad_method(alg), kn),
        "The Tetrad FCI-family algorithms (gfci, grasp_fci, sp_fci, boss_fci)",
        fixed = TRUE
      )
    }
  }
  # boss_fci errors before Tetrad 8.0.0 (hang), warns from 8.0.0
  local_mocked_bindings(tetrad_v8_or_later = function() TRUE)
  expect_warning(
    check_method_knowledge_bug(fake_tetrad_method("boss_fci"), kn),
    "The Tetrad FCI-family algorithms (gfci, grasp_fci, sp_fci, boss_fci)",
    fixed = TRUE
  )
})

test_that("check_method_knowledge_bug errors for BOSS family before Tetrad 8.0.0", {
  local_mocked_bindings(tetrad_v8_or_later = function() FALSE)
  kn <- required_kn()

  for (alg in c("boss", "boss_fci")) {
    expect_error(
      check_method_knowledge_bug(fake_tetrad_method(alg), kn),
      "The Tetrad BOSS-family algorithms"
    )
  }
})

test_that("check_method_knowledge_bug is silent for fixed bugs in Tetrad >= 8.0.0", {
  local_mocked_bindings(tetrad_v8_or_later = function() TRUE)
  kn <- required_kn()

  for (alg in c("fci", "boss", "pc")) {
    method <- fake_tetrad_method(alg)
    expect_no_warning(expect_no_error(
      out <- check_method_knowledge_bug(method, kn)
    ))
    expect_identical(out, method)
  }
})

test_that("check_method_knowledge_bug ignores other engines and knowledge without required edges", {
  local_mocked_bindings(tetrad_v8_or_later = function() FALSE)
  data(tpc_example)

  # not Tetrad
  pcalg_fci <- structure(
    list(),
    class = c("fci", "disco_method"),
    engine = "pcalg"
  )
  expect_no_warning(check_method_knowledge_bug(pcalg_fci, required_kn()))

  # no knowledge
  expect_no_warning(check_method_knowledge_bug(fake_tetrad_method("fci"), NULL))

  # only forbidden edges
  kn_forbidden <- knowledge(tpc_example, child_x1 %!-->% youth_x3)
  expect_no_warning(
    check_method_knowledge_bug(fake_tetrad_method("fci"), kn_forbidden)
  )
  expect_no_error(
    check_method_knowledge_bug(fake_tetrad_method("boss"), kn_forbidden)
  )
})

# ──────────────────────────────────────────────────────────────────────────────
# disco(): integration with the Tetrad version in use
# ──────────────────────────────────────────────────────────────────────────────

test_that("disco warns when using known Tetrad bug about required for fci", {
  skip_if_no_tetrad()
  skip_if(tetrad_v8_or_later(), "Bug is fixed in Tetrad >= 8.0.0.")
  data(tpc_example)

  tetrad_fci <- fci(
    engine = "tetrad",
    test = "conditional_gaussian",
    alpha = 0.05
  )
  expect_warning(
    disco(data = tpc_example, method = tetrad_fci, knowledge = required_kn()),
    "The Tetrad FCI algorithm"
  )
})

test_that("disco warns when using known Tetrad bug about required for gfci", {
  skip_if_no_tetrad()
  data(tpc_example)

  tetrad_gfci <- gfci(engine = "tetrad", test = "fisher_z", score = "sem_bic")
  expect_warning(
    disco(data = tpc_example, method = tetrad_gfci, knowledge = required_kn()),
    "The Tetrad FCI-family algorithms"
  )
})

test_that("disco errors when using known Tetrad bug about required for boss alg family", {
  skip_if_no_tetrad()
  skip_if(tetrad_v8_or_later(), "Bug is fixed in Tetrad >= 8.0.0.")
  data(tpc_example)

  tetrad_boss <- boss(
    engine = "tetrad",
    score = "sem_bic"
  )
  expect_error(
    disco(data = tpc_example, method = tetrad_boss, knowledge = required_kn()),
    "The Tetrad BOSS-family algorithms"
  )
})

test_that("disco does not warn about required edges for fci alg family in Tetrad >= 8.0.0", {
  skip_if_no_tetrad()
  skip_if_tetrad_before_8("Bug is only fixed in Tetrad >= 8.0.0.")
  data(tpc_example)

  tetrad_fci <- fci(
    engine = "tetrad",
    test = "conditional_gaussian",
    alpha = 0.05
  )
  expect_no_warning(
    disco(data = tpc_example, method = tetrad_fci, knowledge = required_kn())
  )
})
