test_that("tges causalDisco arguments to tfci_run can be passed along correctly", {
  # Just test no warning given
  data(tpc_example)

  my_tges <- tges(engine = "causalDisco", score = "tbic", verbose = TRUE)

  output <- capture.output(
    expect_no_warning(disco(tpc_example, my_tges))
  )
  # Verify verbose works
  expect_true(any(grepl("Casting graph", output)))
})


test_that("TGES causalDisco respects tier-based background knowledge", {
  data(tpc_example)

  kn <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      old ~ starts_with("old")
    )
  )

  my_tges <- tges(engine = "causalDisco", score = "tbic")

  output <- disco(tpc_example, my_tges, knowledge = kn)
  edges <- output$caugi@edges

  violations <- check_tier_violations(edges, kn)
  expect_true(
    nrow(violations) == 0,
    info = "Tier violations were found in the output graph."
  )

  kn <- knowledge(
    tpc_example,
    tier(
      1 ~ starts_with("old"),
      2 ~ starts_with("youth"),
      3 ~ starts_with("child")
    )
  )

  my_tges <- tges(engine = "causalDisco", score = "tbic")

  output <- disco(tpc_example, my_tges, knowledge = kn)
  edges <- output$caugi@edges

  violations <- check_tier_violations(edges, kn)
  expect_true(
    nrow(violations) == 0,
    info = "Tier violations were found in the output graph."
  )
})

test_that("TGES causalDisco respects forbidden background knowledge", {
  data(tpc_example)
  my_tges <- tges(engine = "causalDisco", score = "tbic")

  has_adj <- function(out, a, b) {
    e <- out$caugi@edges
    any((e$from == a & e$to == b) | (e$from == b & e$to == a))
  }

  # the edge is found without knowledge ...
  out <- disco(data = tpc_example, method = my_tges)
  expect_true(has_adj(out, "child_x1", "child_x2"))

  # ... and removed when forbidden in both directions
  kn <- knowledge(
    tpc_example,
    child_x1 %!-->% child_x2,
    child_x2 %!-->% child_x1
  )
  out_kn <- disco(data = tpc_example, method = my_tges, knowledge = kn)
  expect_false(has_adj(out_kn, "child_x1", "child_x2"))

  # combined with tiers
  kn_tiers <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      oldage ~ starts_with("oldage")
    ),
    child_x1 %!-->% child_x2,
    child_x2 %!-->% child_x1
  )
  out_tiers <- disco(data = tpc_example, method = my_tges, knowledge = kn_tiers)
  expect_false(has_adj(out_tiers, "child_x1", "child_x2"))
  violations <- check_tier_violations(out_tiers$caugi@edges, kn_tiers)
  expect_equal(nrow(violations), 0)
})

test_that("TGES causalDisco with TemporalBDeu respects forbidden edges", {
  set.seed(1405)
  n <- 500
  A <- sample(1:2, n, TRUE)
  B <- ifelse(runif(n) < 0.9, A, 3 - A)
  D <- data.frame(
    A = factor(A),
    B = factor(B),
    C = factor(sample(1:2, n, TRUE))
  )

  my_tges <- tges(engine = "causalDisco", score = "tbdeu")
  out <- disco(data = D, method = my_tges)
  expect_true(nrow(out$caugi@edges) > 0)

  kn <- knowledge(D, A %!-->% B, B %!-->% A)
  out_kn <- disco(data = D, method = my_tges, knowledge = kn)
  e <- out_kn$caugi@edges
  expect_false(any(
    (e$from == "A" & e$to == "B") | (e$from == "B" & e$to == "A")
  ))
})

test_that("TGES causalDisco errors on unsupported edge knowledge", {
  data(tpc_example)
  my_tges <- tges(engine = "causalDisco", score = "tbic")

  # directed forbidden edges that cannot be resolved by tiers
  kn_dir <- knowledge(
    tpc_example,
    child_x1 %!-->% child_x2,
    youth_x3 %!-->% youth_x4
  )
  expect_error(
    disco(data = tpc_example, method = my_tges, knowledge = kn_dir),
    "\\* one-way forbidden edges"
  )

  # required edges, via the score used by tges_run() (disco() already
  # rejects required edges for the causalDisco engine)
  kn_req <- knowledge(tpc_example, child_x1 %-->% youth_x3)
  expect_error(
    new(
      "TemporalBIC",
      data = tpc_example,
      nodes = colnames(tpc_example),
      knowledge = kn_req
    ),
    "cannot represent required edges"
  )
})

test_that("TGES causalDisco treats tier-shaped forbidden edges as tiers", {
  data(tpc_example)

  kn_tiers <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      oldage ~ starts_with("oldage")
    )
  )
  kn_forb <- convert_tiers_to_forbidden(kn_tiers)

  my_tges <- tges(engine = "causalDisco", score = "tbic")
  out_tiers <- disco(data = tpc_example, method = my_tges, knowledge = kn_tiers)
  expect_message(
    out_forb <- disco(
      data = tpc_example,
      method = my_tges,
      knowledge = kn_forb
    ),
    "encode a temporal order"
  )
  expect_equal(out_forb$caugi@edges, out_tiers$caugi@edges)
})
