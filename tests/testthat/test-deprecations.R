test_that("generate_dag_data deprecated", {
  out <- sim_dag(n = 5, m = 4)
  lifecycle::expect_deprecated(generate_dag_data(out, n = 5))
})

test_that("summary Knowledge deprecated", {
  kn <- knowledge(A %-->% B)
  lifecycle::expect_deprecated(summary(kn))
})

test_that("summary Disco deprecated", {
  pc_pcalg <- pc(engine = "pcalg", test = "fisher_z", alpha = 0.05)
  fit <- disco(tpc_example, pc_pcalg)
  lifecycle::expect_deprecated(summary(fit))
})

test_that("directed_as_undirected deprecated in tpc_run and tfci_run", {
  data(tpc_example)
  kn <- knowledge(
    tpc_example,
    tier(
      child ~ starts_with("child"),
      youth ~ starts_with("youth"),
      oldage ~ starts_with("old")
    )
  )
  lifecycle::expect_deprecated(
    tpc_run(
      tpc_example,
      knowledge = kn,
      test = cor_test,
      directed_as_undirected = TRUE
    )
  )
  lifecycle::expect_deprecated(
    tfci_run(
      tpc_example,
      knowledge = kn,
      test = cor_test,
      directed_as_undirected = TRUE
    )
  )
})

test_that("directed_as_undirected deprecated in CausalDiscoDiscovery$set_knowledge", {
  kn <- knowledge(A %-->% B)
  s <- CausalDiscoDiscovery$new()
  lifecycle::expect_deprecated(
    s$set_knowledge(kn, directed_as_undirected = TRUE)
  )
})

test_that("directed_as_undirected deprecated in PcalgDiscovery$set_knowledge", {
  kn <- knowledge(A %-->% B)
  s <- PcalgDiscovery$new()
  lifecycle::expect_deprecated(
    s$set_knowledge(kn, directed_as_undirected = TRUE)
  )
})

test_that("output_cpdag deprecated in boss() and grasp()", {
  skip_if_no_tetrad()
  data(tpc_example)
  lifecycle::expect_deprecated(
    disco(
      tpc_example,
      boss(engine = "tetrad", score = "sem_bic", output_cpdag = FALSE)
    )
  )
  lifecycle::expect_deprecated(
    disco(
      tpc_example,
      grasp(
        engine = "tetrad",
        score = "sem_bic",
        test = "fisher_z",
        output_cpdag = FALSE
      )
    )
  )
})

test_that("*Search R6 classes are deprecated aliases of *Discovery", {
  for (cls in c("CausalDisco", "Pcalg", "Bnlearn")) {
    old <- get(paste0(cls, "Search"))
    new <- paste0(cls, "Discovery")
    lifecycle::expect_deprecated(s <- old$new())
    expect_s3_class(s, new)
  }
})

test_that("TetradSearch is a deprecated alias of TetradDiscovery", {
  skip_if_no_tetrad()
  lifecycle::expect_deprecated(s <- TetradSearch$new())
  expect_s3_class(s, "TetradDiscovery")
})
