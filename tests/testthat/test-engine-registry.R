test_that("unsupported knowledge errors and lists alternatives", {
  data(tpc_example)
  kn <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      oldage ~ starts_with("oldage")
    )
  )

  err <- expect_error(
    disco(tpc_example, pc(engine = "pcalg", test = "fisher_z"), kn)
  )
  msg <- conditionMessage(err)
  expect_match(msg, "`pc(engine = \"pcalg\")` does not support", fixed = TRUE)
  expect_match(msg, "x tiered knowledge", fixed = TRUE)
  expect_match(
    msg,
    paste0(
      "i Same algorithm with an engine that supports all of the supplied ",
      "knowledge:\n* `pc(engine = \"tetrad\")`\n* `pc(engine = \"bnlearn\")`"
    ),
    fixed = TRUE
  )
  expect_match(
    msg,
    paste0(
      "i Temporal algorithm that supports all of the supplied knowledge:\n",
      "* `tpc(engine = \"causalDisco\")`"
    ),
    fixed = TRUE
  )
})

test_that("alternatives must support all of the supplied knowledge", {
  data(tpc_example)
  kn <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      oldage ~ starts_with("oldage")
    ),
    child_x1 %-->% youth_x3
  )

  err <- expect_error(
    disco(tpc_example, fci(engine = "pcalg", test = "fisher_z"), kn)
  )
  msg <- conditionMessage(err)
  expect_match(msg, "x tiered knowledge", fixed = TRUE)
  expect_match(msg, "x required edges", fixed = TRUE)
  expect_match(msg, "* `fci(engine = \"tetrad\")`", fixed = TRUE)
  # tfci supports tiers but not required edges
  expect_no_match(msg, "tfci", fixed = TRUE)
  expect_no_match(msg, "Temporal algorithm", fixed = TRUE)
})

test_that("causalDisco engine resolves tier-shaped forbidden edges", {
  data(tpc_example)

  # a single directed forbidden edge encodes a tier ordering
  kn_ok <- knowledge(tpc_example, child_x1 %!-->% child_x2)
  present <- .knowledge_types_present(kn_ok, "causalDisco")
  expect_false(present[["directed_forbidden"]])
  expect_true(present[["forbidden"]])
  expect_true(.knowledge_types_present(kn_ok, "pcalg")[["directed_forbidden"]])

  # two unrelated directed forbidden edges do not
  kn_bad <- knowledge(
    tpc_example,
    child_x1 %!-->% child_x2,
    youth_x3 %!-->% youth_x4
  )
  expect_true(
    .knowledge_types_present(kn_bad, "causalDisco")[["directed_forbidden"]]
  )
  err <- expect_error(
    disco(tpc_example, tges(score = "tbic"), kn_bad)
  )
  msg <- conditionMessage(err)
  expect_match(msg, "x one-way forbidden edges", fixed = TRUE)
  expect_match(
    msg,
    paste0(
      "i Non-temporal algorithm that supports all of the supplied knowledge:\n",
      "* `ges(engine = \"tetrad\")`"
    ),
    fixed = TRUE
  )
  expect_no_match(msg, "ges(engine = \"pcalg\")", fixed = TRUE)
  # tges has only the causalDisco engine
  expect_no_match(msg, "Same algorithm", fixed = TRUE)
})

test_that("knowledge support check without alternatives or for custom engines", {
  data(tpc_example)
  kn <- knowledge(tpc_example, child_x1 %-->% youth_x3)

  # a method without known alternatives
  m <- pc(engine = "pcalg", test = "fisher_z")
  class(m)[1] <- "not_a_method"
  expect_error(
    check_method_knowledge_support(m, kn),
    "Remove the unsupported knowledge or use another method."
  )

  # engines not in the table are not checked
  attr(m, "engine") <- "my_custom_engine"
  expect_identical(check_method_knowledge_support(m, kn), m)

  # no knowledge
  expect_no_error(
    check_method_knowledge_support(
      pc(engine = "pcalg", test = "fisher_z"),
      NULL
    )
  )
})

test_that("knowledge support table matches what the engines do", {
  # Each built-in engine is run directly (bypassing the support check in
  # disco()) with knowledge of a single type. It must error exactly when
  # `.engine_knowledge_support` marks that type as unsupported.
  skip_if_no_tetrad()
  data(tpc_example)

  kn_by_type <- list(
    tiers = knowledge(
      tpc_example,
      tier(
        child ~ starts_with("child"),
        youth ~ starts_with("youth"),
        oldage ~ starts_with("oldage")
      )
    ),
    forbidden = knowledge(
      tpc_example,
      child_x1 %!-->% youth_x3,
      youth_x3 %!-->% child_x1
    ),
    # two unrelated one-way forbidden edges do not encode a tier ordering
    directed_forbidden = knowledge(
      tpc_example,
      child_x1 %!-->% child_x2,
      youth_x3 %!-->% youth_x4
    ),
    required = knowledge(tpc_example, child_x1 %-->% youth_x3)
  )
  expect_setequal(names(kn_by_type), names(.knowledge_types))

  method_for_engine <- list(
    bnlearn = function() pc(engine = "bnlearn", test = "fisher_z"),
    causalDisco = function() tpc(engine = "causalDisco", test = "fisher_z"),
    pcalg = function() pc(engine = "pcalg", test = "fisher_z"),
    tetrad = function() pc(engine = "tetrad", test = "fisher_z")
  )
  expect_setequal(names(method_for_engine), rownames(.engine_knowledge_support))

  for (engine in names(method_for_engine)) {
    for (type in names(kn_by_type)) {
      kn <- kn_by_type[[type]]
      # the knowledge object must contain exactly this type, as seen by the
      # engine, for the check to be meaningful
      present <- .knowledge_types_present(kn, engine)
      expect_true(present[[type]], label = paste(engine, type, "present"))

      run <- function() {
        method <- set_knowledge(method_for_engine[[engine]](), kn)
        suppressWarnings(method(tpc_example))
      }
      label <- paste0(engine, " with ", type)
      if (.engine_knowledge_support[engine, type]) {
        expect_no_error(run(), message = label)
      } else {
        expect_error(run(), label = label)
      }
    }
  }
})
