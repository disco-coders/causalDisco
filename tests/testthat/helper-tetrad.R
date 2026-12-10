# Lets CI test other Tetrad versions (see .github/workflows/R-CMD-check.yaml)
if (nzchar(Sys.getenv("CAUSALDISCO_TETRAD_VERSION"))) {
  options(causalDisco.tetrad.version = Sys.getenv("CAUSALDISCO_TETRAD_VERSION"))
}

# skip the whole test if Java/rJava/Tetrad jars aren't ready (extra precaution also doing skip_on_cran())
skip_if_no_tetrad <- function() {
  testthat::skip_on_cran()
  if (is.null(verify_tetrad()$version)) {
    testthat::skip("Tetrad not installed or version unknown")
  }

  if (!verify_tetrad()$java_ok) {
    testthat::skip("Java version not sufficient for Tetrad (need >= 21)")
  }

  ok <- tryCatch(
    {
      init_java()
      TRUE
    },
    error = function(e) FALSE
  )

  if (!ok) {
    testthat::skip(
      "Java/Tetrad not initialized (init_java() failed or no JARs found)"
    )
  }
}

# make Knowledge object that respects the data-generating mechanism
make_knowledge_test_object <- function(df) {
  tiered_kn <- knowledge(
    df,
    tier(
      1 ~ Z + X3,
      2 ~ X1 + X2,
      3 ~ Y
    )
  )

  forbidden_kn <- knowledge(
    df,
    Z %!-->% X3
  )

  required_kn <- knowledge(
    df,
    X1 %-->% Y
  )
  combi_kn <- tiered_kn + forbidden_kn + required_kn

  list(
    tiered_kn = tiered_kn,
    forbidden_kn = forbidden_kn,
    required_kn = required_kn,
    combi_kn = combi_kn
  )
}

# small assertion helper for Java objects
expect_jobj <- function(x) {
  testthat::expect_s4_class(x, "jobjRef")
}

# skip a test for known Tetrad bugs that were fixed in Tetrad 8.0.0
skip_if_tetrad_before_8 <- function(message) {
  if (!tetrad_v8_or_later()) {
    testthat::skip(message)
  }
}

# Star-FCI arguments for the Tetrad version in use: the arguments added in
# Tetrad 8.0.0, or `legacy` (arguments older versions use) otherwise
star_fci_version_args <- function(legacy = list()) {
  if (tetrad_v8_or_later()) {
    list(
      do_possible_dsep = FALSE,
      max_possible_dsep_path_length = 3,
      correctness = "saturating_step",
      imap_alpha = 0.01
    )
  } else {
    legacy
  }
}
