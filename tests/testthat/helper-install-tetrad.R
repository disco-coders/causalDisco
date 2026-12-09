# Helper to reduce repetition
expect_output_list <- function(x) {
  expect_type(x, "list")
  expect_named(
    x,
    c("installed", "version", "jar", "java_ok", "java_version", "message")
  )
}

# Forget that the note about the deprecated tetrad*.jar search was shown, now
# and when the calling test ends.
local_reset_tetrad_jar_state <- function(env = parent.frame()) {
  reset <- function() rm(list = ls(tetrad_jar_state), envir = tetrad_jar_state)
  reset()
  withr::defer(reset(), envir = env)
}
