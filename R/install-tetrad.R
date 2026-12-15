#' Cache directory for a Tetrad version
#'
#' Each Tetrad version is cached in its own directory,
#' `tools::R_user_dir("causalDisco/tetrad_v<version>", which = "cache")`.
#' Setting the option `causalDisco.tetrad_cache` moves the cache root: each
#' version is then cached in `<causalDisco.tetrad_cache>/tetrad_v<version>`.
#' @param version Character. The Tetrad version.
#' @return The directory path (which need not exist).
#' @keywords internal
#' @noRd
tetrad_cache_dir <- function(
  version = getOption("causalDisco.tetrad.version")
) {
  subdir <- paste0("tetrad_v", version)
  override <- getOption("causalDisco.tetrad_cache")
  if (!is.null(override)) {
    return(file.path(override, subdir))
  }
  tools::R_user_dir(file.path("causalDisco", subdir), which = "cache")
}

#' Find the Tetrad JAR(s) in a directory
#'
#' Prefers the JAR named `tetrad-gui-<version>-launch.jar`. If that does not
#' exist, falls back to any `tetrad*.jar` in `dir`. This fallback is deprecated
#' in favour of `options(causalDisco.tetrad_jar)`; see
#' `tetrad_jar_search_note()`.
#' @param dir Character. Directory to search, or `NULL`.
#' @param version Character. The Tetrad version.
#' @return A character vector of JAR paths: length 0 if none were found,
#'   length 1 if a unique JAR was found, and longer if the choice is ambiguous.
#' @keywords internal
#' @noRd
find_tetrad_jar <- function(
  dir,
  version = getOption("causalDisco.tetrad.version")
) {
  if (is.null(dir) || !length(dir) || !dir.exists(dir)) {
    return(character(0))
  }
  jar <- file.path(dir, tetrad_jar_name(version))
  if (file.exists(jar)) {
    return(jar)
  }
  list.files(
    dir,
    pattern = "^tetrad.*\\.jar$",
    full.names = TRUE,
    ignore.case = TRUE
  )
}

#' File name `install_tetrad()` gives the Tetrad JAR for a version
#' @keywords internal
#' @noRd
tetrad_jar_name <- function(version) {
  paste0("tetrad-gui-", version, "-launch.jar")
}

#' Message for when no Tetrad JAR is found
#'
#' Says where the JAR was looked for, and how to point causalDisco to a JAR
#' installed manually.
#' @param version Character. The Tetrad version.
#' @keywords internal
#' @noRd
tetrad_not_found_msg <- function(version) {
  jar_name <- tetrad_jar_name(version)
  paste0(
    "Tetrad ",
    version,
    " not found (looked for ",
    jar_name,
    " in ",
    tetrad_cache_dir(version),
    "). Run install_tetrad(), or if you installed Tetrad manually, point ",
    "causalDisco to the JAR with ",
    "options(causalDisco.tetrad_jar = \"/path/to/",
    jar_name,
    "\")."
  )
}

#' Was the Tetrad JAR found by the deprecated `tetrad*.jar` search?
#'
#' @param jar Character. The JAR path in use.
#' @param version Character. The Tetrad version.
#' @return `TRUE` if `causalDisco.tetrad_jar` is unset and `jar` is not named
#'   `tetrad-gui-<version>-launch.jar`, otherwise `FALSE`.
#' @keywords internal
#' @noRd
tetrad_jar_was_searched <- function(
  jar,
  version = getOption("causalDisco.tetrad.version")
) {
  is.null(getOption("causalDisco.tetrad_jar")) &&
    basename(jar) != tetrad_jar_name(version)
}

#' Note about a Tetrad JAR found by the deprecated `tetrad*.jar` search
#'
#' The `options()` call is shown on its own line without spaces, so cli never
#' wraps it and it can be copied as is.
#'
#' @param jar Character. The JAR path found.
#' @return A cli message vector, for [cli::cli_inform()] or
#'   [cli::format_message()]. Values are already inserted, so it can be
#'   rendered from any environment.
#' @keywords internal
#' @noRd
tetrad_jar_search_note <- function(jar) {
  opt <- paste0("options(causalDisco.tetrad_jar=\"", jar, "\")")
  c(
    paste0(
      "Using {.file ",
      .cli_escape(jar),
      "}, found by searching its directory for {.file tetrad*.jar}."
    ),
    "!" = "This search is deprecated and will be removed. To keep using this JAR, set:",
    .cli_bullets(opt, " ", style = "code")
  )
}

#' Session state for messages about the Tetrad JAR
#' @keywords internal
#' @noRd
tetrad_jar_state <- new.env(parent = emptyenv())

#' Show `tetrad_jar_search_note()` as a message, once per session
#' @param jar Character. The JAR path found.
#' @return Invisibly, `NULL`.
#' @keywords internal
#' @noRd
inform_tetrad_jar_search <- function(jar) {
  if (!isTRUE(tetrad_jar_state$search_note_shown)) {
    tetrad_jar_state$search_note_shown <- TRUE
    note <- tetrad_jar_search_note(jar)
    note[1] <- paste0("causalDisco: ", note[1])
    cli::cli_inform(note)
  }
  invisible(NULL)
}

#' Message for a directory with several Tetrad JARs but none for `version`
#' @keywords internal
#' @noRd
ambiguous_tetrad_jar_msg <- function(dir, version) {
  paste0(
    "Found several Tetrad JARs in ",
    dir,
    " but none named ",
    tetrad_jar_name(version),
    ". Set `options(causalDisco.tetrad_jar)` to the JAR to use."
  )
}

#' Locate the Tetrad JAR to use
#'
#' Uses `getOption("causalDisco.tetrad_jar")` if set. Otherwise looks in `dir`
#' with `find_tetrad_jar()`.
#' @param dir Character. Directory to search, or `NULL`.
#' @param version Character. The Tetrad version.
#' @return A list with `jar`, the normalized JAR path (`NULL` if none can be
#'   used), and `problem`, a message saying why not (`NULL` if `jar` is found).
#' @keywords internal
#' @noRd
locate_tetrad_jar <- function(
  dir,
  version = getOption("causalDisco.tetrad.version")
) {
  jar <- getOption("causalDisco.tetrad_jar")
  if (!is.null(jar)) {
    if (
      !is.character(jar) ||
        length(jar) != 1L ||
        !file.exists(jar) ||
        dir.exists(jar)
    ) {
      return(list(
        jar = NULL,
        problem = paste0(
          "`causalDisco.tetrad_jar` is set to ",
          paste(format(jar), collapse = ", "),
          ", which is not a file."
        )
      ))
    }
  } else {
    jar <- find_tetrad_jar(dir, version)
    if (length(jar) > 1L) {
      # Putting several Tetrad JARs on the classpath makes the loaded classes
      # depend on file order.
      return(list(
        jar = NULL,
        problem = ambiguous_tetrad_jar_msg(dir, version)
      ))
    }
    if (!length(jar)) {
      return(list(
        jar = NULL,
        problem = tetrad_not_found_msg(version)
      ))
    }
  }
  list(jar = normalizePath(jar, winslash = "/"), problem = NULL)
}

#' Directory holding the Tetrad JAR for a version
#'
#' The cache directory for `version` (where [install_tetrad()] installs it).
#' @param version Character. The Tetrad version.
#' @return The directory path, or `NULL` if it does not exist.
#' @keywords internal
#' @noRd
get_tetrad_dir <- function(version = getOption("causalDisco.tetrad.version")) {
  cache <- tetrad_cache_dir(version)
  if (dir.exists(cache)) {
    return(cache)
  }
  NULL
}

#' @title Get Java Version
#' @description Retrieves the installed Java version.
#' @return A character string representing the Java version, or NA if Java is not found.
#' @keywords internal
#' @noRd
get_java_version <- function() {
  java <- Sys.which("java")

  # If java not found, try JAVA_HOME/bin
  if (!nzchar(java)) {
    java_home <- Sys.getenv("JAVA_HOME", "")
    java_bin <- file.path(java_home, "bin", "java.exe")
    if (file.exists(java_bin)) {
      java <- normalizePath(java_bin, winslash = "/")
    }
  }

  if (!nzchar(java) || !file.exists(java)) {
    return(NA_character_)
  }

  ver_lines <- tryCatch(
    system2(java, "-version", stdout = TRUE, stderr = TRUE),
    error = function(e) NA_character_
  )

  if (is.na(ver_lines[1])) {
    return(NA_character_)
  }

  ver_line <- ver_lines[1]
  m <- regmatches(ver_line, regexpr('"[0-9._]+"', ver_line))
  if (length(m) == 0) {
    return(NA_character_)
  }

  gsub('"', "", m)
}


#' Check Tetrad Installation
#'
#' Checks that Java >= 21 is available and finds the Tetrad JAR: the file in
#' `getOption("causalDisco.tetrad_jar")` if set, otherwise
#' `tetrad-gui-<version>-launch.jar` in the directory [install_tetrad()]
#' installs it in. See the Tetrad options in [causalDisco-package].
#' @param version Character. The version of Tetrad to check.
#'  Default is the value of `getOption("causalDisco.tetrad.version")`.
#'  Not used when `causalDisco.tetrad_jar` is set.
#' @return A list with elements:
#'  - `installed`: Logical, whether Tetrad is installed.
#'  - `version`: Character or NULL, the installed version if found. When
#'    `causalDisco.tetrad_jar` is set, this is `version` as given, which need
#'    not match the JAR.
#'  - `jar`: Character or NULL, the path of the Tetrad JAR if found.
#'  - `java_ok`: Logical, whether Java >= 21.
#'  - `java_version`: Character, the installed Java version.
#'  - `message`: Character, a message describing the status.
#' @examples
#' verify_tetrad()
#' @export
verify_tetrad <- function(
  version = getOption("causalDisco.tetrad.version")
) {
  tetrad_dir <- get_tetrad_dir(version)

  out <- function(installed, java_ok, java_version, message, jar = NULL) {
    list(
      installed = installed,
      version = if (installed) version else NULL,
      jar = jar,
      java_ok = java_ok,
      java_version = java_version,
      message = message
    )
  }

  # ---- Java check ----
  java_version <- get_java_version()

  if (is.na(java_version)) {
    return(out(FALSE, FALSE, NULL, "Java not found. Install Java >= 21."))
  }

  java_major <- as.integer(sub("\\..*", "", java_version))
  java_ok <- !is.na(java_major) && java_major >= 21

  if (!java_ok) {
    return(out(
      FALSE,
      FALSE,
      java_version,
      paste0("Java >= 21 required (found ", java_version, ").")
    ))
  }

  # ---- Tetrad check ----
  located <- locate_tetrad_jar(tetrad_dir, version)
  if (!is.null(located$problem)) {
    return(out(FALSE, TRUE, java_version, located$problem))
  }
  jar <- located$jar

  msg <- if (!is.null(getOption("causalDisco.tetrad_jar"))) {
    paste0(
      "Using the Tetrad JAR ",
      jar,
      ", set by `options(causalDisco.tetrad_jar)`."
    )
  } else if (tetrad_jar_was_searched(jar, version)) {
    cli::format_message(tetrad_jar_search_note(jar))
  } else {
    paste0(
      "Tetrad version ",
      version,
      " is installed and ready to use (",
      jar,
      ")."
    )
  }

  out(TRUE, TRUE, java_version, msg, jar = jar)
}

#' Install Tetrad GUI
#'
#' @description
#' Downloads and installs the Tetrad GUI JAR file from
#' [Maven Central](https://repo1.maven.org/maven2/io/github/cmu-phil/tetrad-gui/).
#' It downloads the specified version of the Tetrad GUI JAR and its corresponding SHA256 checksum file, and saves them
#' in the specified directory (or cache). If the JAR already exists and `force = FALSE`, it will skip downloading.
#'
#' @param version Character; the Tetrad version to install. Default is
#'   `getOption("causalDisco.tetrad.version")`.
#' @param dir Character; the directory where the JAR should be installed. If
#'   `NULL` (default), the JAR is installed in the cache directory for
#'   `version`, i.e.
#'   `tools::R_user_dir("causalDisco/tetrad_v<version>", which = "cache")`, or
#'   in `<getOption("causalDisco.tetrad_cache")>/tetrad_v<version>` if that
#'   option is set. The
#'   directory will be created if it does not exist.
#' @param force Logical; if `TRUE`, forces re-download even if the JAR already
#'   exists. Default is `FALSE`.
#' @param quiet Logical; if `FALSE`, shows progress and messages about
#'   downloading and checksum verification. Default is `FALSE`.
#' @param temp_dir Logical; if `TRUE`, installs the JAR in a temporary directory
#'   instead of the cache. Default is `FALSE`.
#'
#' @return Invisibly returns the full path to the installed Tetrad JAR.
#'
#' @details
#' In line with [CRAN policies](https://cran.r-project.org/web/packages/policies.html) this function will only
#' return messages and not throw warnings/errors if the installation fails (e.g. due to no internet connection),
#' and return `NULL`.
#'
#' @examples
#' \dontrun{
#' # Install default version in cache directory
#' install_tetrad()
#'
#' # Install a specific version and force re-download
#' install_tetrad(version = "7.6.10", force = TRUE)
#'
#' # Install in a temporary directory
#' install_tetrad(temp_dir = TRUE)
#'
#' # Install quietly (suppress messages)
#' install_tetrad(quiet = TRUE)
#' }
#'
#' @importFrom utils download.file
#' @importFrom digest digest
#'
#' @export
install_tetrad <- function(
  version = getOption("causalDisco.tetrad.version"),
  dir = NULL,
  force = FALSE,
  quiet = FALSE,
  temp_dir = FALSE
) {
  checkmate::assert_logical(force)
  checkmate::assert_logical(quiet)
  checkmate::assert_logical(temp_dir)

  old_options <- options()
  on.exit(options(old_options), add = TRUE)
  options(timeout = max(300, getOption("timeout")))

  if (temp_dir) {
    dir <- tempdir()
  } else if (is.null(dir)) {
    dir <- tetrad_cache_dir(version)
  }

  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  dir <- normalizePath(dir, winslash = "/", mustWork = TRUE)

  base <- "https://repo1.maven.org/maven2/io/github/cmu-phil/tetrad-gui"
  jar_name <- paste0("tetrad-gui-", version, "-launch.jar")
  checksum_name <- paste0(jar_name, ".sha256")

  jar_url <- paste0(base, "/", version, "/", jar_name)
  checksum_url <- paste0(base, "/", version, "/", checksum_name)

  jar_path <- file.path(dir, jar_name)
  checksum_path <- file.path(dir, checksum_name)

  jar_tmp <- paste0(jar_path, ".tmp")
  checksum_tmp <- paste0(checksum_path, ".tmp")

  cleanup_install <- function() {
    unlink(jar_path, force = TRUE)
    unlink(checksum_path, force = TRUE)
    unlink(jar_tmp, force = TRUE)
    unlink(checksum_tmp, force = TRUE)
  }

  maybe_clean_old_versions <- function(current_version, dir, quiet = FALSE) {
    all_jars <- list.files(
      dir,
      pattern = "tetrad-gui-.*-launch\\.jar$",
      full.names = TRUE
    )
    old <- all_jars[!grepl(current_version, all_jars, fixed = TRUE)]
    if (!length(old)) {
      return()
    }

    if (interactive()) {
      ans <- readline(
        paste0(
          "Found ",
          length(old),
          " old Tetrad version(s). Remove them? [y/N] "
        )
      )
      if (tolower(ans) == "y") {
        unlink(old, recursive = TRUE, force = TRUE)
        if (!quiet) cli::cli_inform("Old versions removed.")
      }
    } else if (!quiet) {
      cli::cli_inform(
        "Found {length(old)} old Tetrad version(s) in cache. Run `unlink()` manually to remove."
      )
    }
  }

  need_download <- force ||
    !file.exists(jar_path) ||
    !file.exists(checksum_path)

  if (need_download) {
    cleanup_install()
    if (!quiet) {
      cli::cli_inform("Downloading Tetrad {version} ...")
    }

    download_ok <- {
      success <- FALSE

      suppressWarnings({
        tryCatch(
          {
            download.file(jar_url, jar_tmp, mode = "wb", quiet = quiet)
            download.file(
              checksum_url,
              checksum_tmp,
              mode = "wb",
              quiet = quiet
            )

            if (!file.exists(jar_tmp) || !file.exists(checksum_tmp)) {
              if (!quiet) {
                cli::cli_inform(
                  "Download incomplete. Removing corrupted files."
                )
              }
              cleanup_install()
            } else {
              file.rename(jar_tmp, jar_path)
              file.rename(checksum_tmp, checksum_path)
              success <- TRUE
            }
          },
          error = function(e) {
            if (!quiet) {
              cli::cli_inform(
                "Unable to download Tetrad from {jar_url}. Removing corrupted files."
              )
            }
            cleanup_install()
            success <- FALSE
          }
        )
      })

      success
    }

    if (!download_ok) {
      return(NULL)
    }

    maybe_clean_old_versions(version, dir, quiet)
  } else {
    if (!quiet) cli::cli_inform("Using cached Tetrad.")
  }

  if (!file.exists(jar_path) || !file.exists(checksum_path)) {
    if (!quiet) {
      cli::cli_inform(
        "Incomplete Tetrad installation detected. Removing corrupted files."
      )
    }
    cleanup_install()
    return(NULL)
  }

  if (!quiet) {
    cli::cli_inform("Verifying sha256 checksum...")
  }
  expected <- tryCatch(
    trimws(readLines(checksum_path, warn = FALSE)[1]),
    error = function(e) NA_character_
  )
  actual <- tryCatch(
    digest(file = jar_path, algo = "sha256"),
    error = function(e) NA_character_
  )

  if (
    is.na(expected) || is.na(actual) || tolower(expected) != tolower(actual)
  ) {
    if (!quiet) {
      cli::cli_inform(
        "Checksum verification failed. Removing corrupted installation."
      )
      cli::cli_inform("Expected: {expected}")
      cli::cli_inform("Actual:   {actual}")
    }
    cleanup_install()
    return(NULL)
  }

  if (!quiet) {
    cli::cli_inform("Checksum confirmed. Cached at: {jar_path}")
    tetrad_jar <- getOption("causalDisco.tetrad_jar")
    if (!is.null(tetrad_jar)) {
      cli::cli_inform(
        "Note: `options(causalDisco.tetrad_jar)` is set, so causalDisco loads {paste(format(tetrad_jar), collapse = ', ')} instead of this JAR. Unset it with `options(causalDisco.tetrad_jar = NULL)` to use this one."
      )
    }
    cli::cli_inform(
      "Please note: Tetrad is distributed under its own license. See license and copyright details at https://github.com/cmu-phil/tetrad"
    )
  }

  invisible(jar_path)
}
