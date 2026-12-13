# ──────────────────────────────────────────────────────────────────────────────
# init_java()
# ──────────────────────────────────────────────────────────────────────────────

test_that("init_java errors when no Tetrad JARs are found", {
  java_ok <- verify_tetrad()$java_ok
  if (!java_ok) {
    skip("Java not available; skipping init_java tests")
  }

  with_mock_rjava({
    pkg <- "causalDisco"
    ns <- asNamespace(pkg)
    orig <- get("get_tetrad_dir", envir = ns)
    withr::defer(assignInNamespace("get_tetrad_dir", orig, pkg))

    assignInNamespace("get_tetrad_dir", function(...) character(), pkg)

    expect_error(
      init_java(heap = "2g"),
      "not found (looked for tetrad-gui-",
      fixed = TRUE
    )
  })
})

test_that("init_java loads only the JAR for the configured version", {
  skip_if_not_installed("rJava")
  root <- file.path(tempdir(), "init_java_two_jars")
  td <- file.path(root, "tetrad_v8.0.0")
  dir.create(td, recursive = TRUE, showWarnings = FALSE)
  withr::defer(unlink(root, recursive = TRUE))
  file.create(file.path(td, "tetrad-gui-7.6.10-launch.jar"))
  file.create(file.path(td, "tetrad-gui-8.0.0-launch.jar"))

  withr::local_options(
    causalDisco.tetrad_cache = root,
    causalDisco.tetrad.version = "8.0.0"
  )

  with_mock_rjava({
    init_java(heap = "2g")
    expect_identical(
      .j_state$class_path,
      normalizePath(
        file.path(td, "tetrad-gui-8.0.0-launch.jar"),
        winslash = "/"
      )
    )
  })
})

test_that("init_java errors on several JARs when none matches the version", {
  skip_if_not_installed("rJava")
  root <- file.path(tempdir(), "init_java_ambiguous")
  td <- file.path(root, "tetrad_v8.0.0")
  dir.create(td, recursive = TRUE, showWarnings = FALSE)
  withr::defer(unlink(root, recursive = TRUE))
  file.create(file.path(td, "tetrad-a.jar"))
  file.create(file.path(td, "tetrad-b.jar"))

  withr::local_options(
    causalDisco.tetrad_cache = root,
    causalDisco.tetrad.version = "8.0.0"
  )

  with_mock_rjava({
    expect_error(init_java(heap = "2g"), "Found several Tetrad JARs")
  })
})

test_that("init_java loads the JAR in causalDisco.tetrad_jar", {
  skip_if_not_installed("rJava")
  td <- withr::local_tempdir()
  jar <- file.path(td, "my-tetrad.jar")
  file.create(jar)
  file.create(file.path(td, "tetrad-gui-8.0.0-launch.jar"))

  withr::local_options(
    causalDisco.tetrad_cache = td,
    causalDisco.tetrad_jar = jar,
    causalDisco.tetrad.version = "8.0.0"
  )

  with_mock_rjava({
    expect_no_message(init_java(heap = "2g"))
    expect_identical(.j_state$class_path, normalizePath(jar, winslash = "/"))
  })
})

test_that("init_java errors when causalDisco.tetrad_jar does not exist", {
  skip_if_not_installed("rJava")
  missing <- file.path(withr::local_tempdir(), "missing.jar")
  withr::local_options(causalDisco.tetrad_jar = missing)

  with_mock_rjava({
    expect_error(init_java(heap = "2g"), "which is not a file", fixed = TRUE)
  })
})

test_that("init_java notes a JAR found by the tetrad*.jar search, once", {
  skip_if_not_installed("rJava")
  root <- withr::local_tempdir()
  td <- file.path(root, "tetrad_v8.0.0")
  dir.create(td)
  jar <- file.path(td, "tetrad-dev.jar")
  file.create(jar)
  withr::local_options(
    causalDisco.tetrad_cache = root,
    causalDisco.tetrad.version = "8.0.0"
  )
  local_reset_tetrad_jar_state()

  with_mock_rjava({
    expect_message(
      init_java(heap = "2g"),
      "options(causalDisco.tetrad_jar = ",
      fixed = TRUE
    )
    expect_identical(.j_state$class_path, normalizePath(jar, winslash = "/"))
    expect_no_message(init_java(heap = "2g"))
  })
})
