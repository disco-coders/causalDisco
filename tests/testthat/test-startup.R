# ──────────────────────────────────────────────────────────────────────────────
# .onLoad() and .onAttach()
# ──────────────────────────────────────────────────────────────────────────────

test_that(".onLoad sets default heap when option is absent", {
  skip_if_no_tetrad()
  withr::local_options(java.heap.size = NULL)

  with_mocked_bindings(
    default_heap = function() "2g",
    .package = "causalDisco",
    {
      .onLoad(libname = "", pkgname = "causalDisco")
      expect_equal(getOption("java.heap.size"), "2g")
    }
  )
})

test_that(".onAttach prompts and sets heap when interactive and option/env missing", {
  skip_if_no_tetrad()
  withr::local_options(java.heap.size = NULL)
  withr::local_envvar(JAVA_HEAP_SIZE = NULL)
  called <- FALSE
  seen_heap <- NULL

  with_mocked_bindings(
    interactive = function() TRUE,
    ask_heap_size = function() "4g",
    parse_heap_gb = function(x) as.numeric(sub("g$", "", x)),
    init_java = function(heap, processors = NULL) {
      called <<- TRUE
      seen_heap <<- heap
      invisible(NULL)
    },
    current_heap_gb = function() 4,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "Java successfully initialized with 4 GB",
        class = "packageStartupMessage"
      )
      expect_true(called)
      expect_equal(seen_heap, "4g")
      expect_equal(getOption("java.heap.size"), "4g")
    }
  )
})

test_that(".onAttach canonicalises heap option to 'Ng'", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "")
  withr::local_options(java.heap.size = "4096m")

  with_mocked_bindings(
    interactive = function() FALSE,
    parse_heap_gb = function(x) 4,
    init_java = function(heap, processors = NULL) invisible(NULL),
    current_heap_gb = function() 4,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "Java heap size requested: 4 GB",
        class = "packageStartupMessage"
      )
      expect_equal(getOption("java.heap.size"), "4g")
    }
  )
})

test_that(".onAttach warns when runtime heap != requested", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "")
  withr::local_options(java.heap.size = "2g")

  with_mocked_bindings(
    interactive = function() FALSE,
    parse_heap_gb = function(x) 2,
    init_java = function(heap, processors = NULL) invisible(NULL),
    current_heap_gb = function() 6,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "WARNING: Java heap is 6 GB but you requested 2 GB. Restart R to change the heap.",
        fixed = TRUE
      )
    }
  )
})

test_that(".onAttach does not prompt in non-interactive mode", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "")
  withr::local_options(java.heap.size = "3g")
  prompted <- FALSE

  with_mocked_bindings(
    interactive = function() FALSE,
    ask_heap_size = function() {
      prompted <<- TRUE
      "8g"
    },
    parse_heap_gb = function(x) as.numeric(sub("g$", "", x)),
    init_java = function(heap, processors = NULL) invisible(NULL),
    current_heap_gb = function() 3,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      .onAttach(libname = "", pkgname = "causalDisco")
      expect_false(prompted)
      expect_equal(getOption("java.heap.size"), "3g")
    }
  )
})

test_that(".onAttach does not prompt when env var set", {
  skip_if_no_tetrad()
  withr::local_options(java.heap.size = NULL)
  withr::local_envvar(JAVA_HEAP_SIZE = "5g")
  prompted <- FALSE

  with_mocked_bindings(
    interactive = function() TRUE,
    ask_heap_size = function() {
      prompted <<- TRUE
      "9g"
    },
    parse_heap_gb = function(x) 5,
    init_java = function(heap, processors = NULL) invisible(NULL),
    current_heap_gb = function() 5,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      .onAttach(libname = "", pkgname = "causalDisco")
      expect_false(prompted)
      expect_equal(getOption("java.heap.size"), "5g")
    }
  )
})

test_that(".onAttach passes java.processors to init_java and reports it", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "", JAVA_PROCESSORS = NA)
  withr::local_options(java.heap.size = "2g", java.processors = 2)
  seen_processors <- NULL

  with_mocked_bindings(
    interactive = function() FALSE,
    init_java = function(heap, processors = NULL) {
      seen_processors <<- processors
      invisible(NULL)
    },
    current_heap_gb = function() 2,
    current_java_processors = function() 2,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "Processors available to Java: 2",
        fixed = TRUE
      )
      expect_identical(seen_processors, 2L)
    }
  )
})

test_that(".onAttach warns when runtime processors != requested", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "", JAVA_PROCESSORS = NA)
  withr::local_options(java.heap.size = "2g", java.processors = 2)

  with_mocked_bindings(
    interactive = function() FALSE,
    init_java = function(heap, processors = NULL) invisible(NULL),
    current_heap_gb = function() 2,
    current_java_processors = function() 8,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "WARNING: Java uses 8 processors but you requested 2.",
        fixed = TRUE
      )
    }
  )
})

test_that(".onAttach ignores an invalid java.processors with a message", {
  skip_if_no_tetrad()
  withr::local_envvar(JAVA_HEAP_SIZE = "", JAVA_PROCESSORS = NA)
  withr::local_options(java.heap.size = "2g", java.processors = "two")
  seen_processors <- "unset"

  with_mocked_bindings(
    interactive = function() FALSE,
    init_java = function(heap, processors = NULL) {
      seen_processors <<- processors
      invisible(NULL)
    },
    current_heap_gb = function() 2,
    current_java_processors = function() 4,
    .package = "causalDisco",
    {
      expect_message(
        .onAttach(libname = "", pkgname = "causalDisco"),
        "must be a single integer >= 1",
        fixed = TRUE
      )
      expect_null(seen_processors)
    }
  )
})

# ──────────────────────────────────────────────────────────────────────────────
# default_java_processors() and java_parameters()
# ──────────────────────────────────────────────────────────────────────────────

test_that("default_java_processors respects option and env-var", {
  withr::with_envvar(list(JAVA_PROCESSORS = NA), {
    withr::with_options(list(java.processors = NULL), {
      expect_null(default_java_processors())
    })
    withr::with_options(list(java.processors = 2), {
      expect_identical(default_java_processors(), 2L)
    })
  })
  withr::with_envvar(list(JAVA_PROCESSORS = "3"), {
    withr::with_options(list(java.processors = NULL), {
      expect_identical(default_java_processors(), 3L)
    })
    withr::with_options(list(java.processors = 2), {
      expect_identical(default_java_processors(), 2L) # option wins
    })
  })
  withr::with_envvar(list(JAVA_PROCESSORS = ""), {
    withr::with_options(list(java.processors = NULL), {
      expect_null(default_java_processors())
    })
  })
})

test_that("default_java_processors rejects invalid values", {
  withr::local_envvar(JAVA_PROCESSORS = NA)
  for (bad in list("two", 0, 1.5, c(1, 2), -1)) {
    withr::with_options(list(java.processors = bad), {
      expect_error(
        default_java_processors(),
        "java.processors (or JAVA_PROCESSORS)",
        fixed = TRUE
      )
    })
  }
})

test_that("java_parameters adds heap, processors and java.parameters", {
  withr::local_options(java.parameters = NULL)
  expect_identical(java_parameters("2g"), "-Xmx2g")
  expect_identical(
    java_parameters("2g", 3L),
    c("-Xmx2g", "-XX:ActiveProcessorCount=3")
  )
  withr::local_options(java.parameters = c("-Xss4m", "-Dfoo=bar"))
  expect_identical(
    java_parameters("4g", 1L),
    c("-Xss4m", "-Dfoo=bar", "-Xmx4g", "-XX:ActiveProcessorCount=1")
  )
})

# ──────────────────────────────────────────────────────────────────────────────
# ask_heap_size()
# ──────────────────────────────────────────────────────────────────────────────

test_that("ask_heap_size returns default on empty input", {
  with_mocked_bindings(
    .read_line = function(prompt) "",
    .package = "causalDisco",
    {
      expect_equal(ask_heap_size(), "2g")
    }
  )
})

test_that("ask_heap_size returns Ng for numeric input", {
  with_mocked_bindings(
    .read_line = function(prompt) "4",
    .package = "causalDisco",
    {
      expect_equal(ask_heap_size(), "4g")
    }
  )
})

test_that("ask_heap_size reprompts on invalid input and messages once", {
  answers <- c("abc", "8")
  i <- 0
  with_mocked_bindings(
    .read_line = function(prompt) {
      i <<- i + 1
      answers[[i]]
    },
    .package = "causalDisco",
    {
      expect_message(
        {
          out <- ask_heap_size()
          expect_equal(out, "8g")
        },
        "Please enter a positive integer such as 4, 8, 16, etc.",
        fixed = TRUE
      )
    }
  )
})

# ──────────────────────────────────────────────────────────────────────────────
# .check_if_pkgs_are_installed()
# ──────────────────────────────────────────────────────────────────────────────

test_that(".check_if_pkgs_are_installed returns TRUE (invisibly) when packages exist", {
  expect_true(isTRUE(.check_if_pkgs_are_installed(
    pkgs = c("utils", "stats"),
    function_name = "some_function"
  )))
  expect_invisible(.check_if_pkgs_are_installed(
    pkgs = c("utils", "stats"),
    function_name = "some_function"
  ))
})

test_that(".check_if_pkgs_are_installed errors if neither function_name nor class_name is provided", {
  expect_error(
    .check_if_pkgs_are_installed(pkgs = "utils"),
    "Either function_name or class_name must be provided",
    fixed = FALSE
  )
})

test_that(".check_if_pkgs_are_installed errors with helpful message for missing pkgs (function case)", {
  fake <- "definitelyNotARealPkg_abcdef"
  expect_error(
    .check_if_pkgs_are_installed(
      pkgs = c("utils", fake),
      function_name = "needs_pkgs"
    ),
    "The following packages are required for `needs_pkgs()` but are not installed:",
    fixed = TRUE
  )
})

test_that(".check_if_pkgs_are_installed errors with helpful message for missing pkgs (class case)", {
  fake <- "definitelyNotARealARealPkg_ghijkl"
  expect_error(
    .check_if_pkgs_are_installed(
      pkgs = c("stats", fake),
      class_name = "CoolR6Class"
    ),
    paste0(
      "The following packages are required for the R6 class `CoolR6Class` but are not installed"
    ),
    fixed = FALSE
  )
})
