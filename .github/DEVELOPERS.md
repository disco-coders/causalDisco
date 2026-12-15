# Developer Notes

This document is intended for developers maintaining or extending this project.

If you are new to the codebase, or returning after a long break, start here.

## 1. High-Level Architecture

Each engine (i.e., an underlying R, Python, or Java package) is wrapped in its
own R6 class. The R6 class is responsible for:

- Handling engine-specific logic
- Managing parameter translation and validation
- Defining the public API exposed to users
- Housing engine-specific documentation

## 2. Tetrad Engine Information

The Tetrad integration is implemented via `rJava`. Use the Tetrad source at the
release tag matching `.default_tetrad_version` in `R/zzz.R`, not the
`development` branch:

```bash
git clone --depth 1 --branch v8.0.0 --filter=blob:none --sparse \
  https://github.com/cmu-phil/tetrad.git tetrad
cd tetrad
git sparse-checkout set tetrad-lib/src/main/java/edu/cmu/tetrad \
  tetrad-lib/src/main/resources/docs/manual
```

Tests, scores and algorithms are in `algcomparison/independence`,
`algcomparison/score` and `algcomparison/algorithm` (under
`tetrad-lib/src/main/java/edu/cmu/tetrad`). Each class's `getParameters()` lists
the parameters it reads, by their field names in `util/Params.java` (e.g.
`BGE_ALPHA_MU` for `"bgeAlphaMu"`). Descriptions, defaults and bounds of all
parameters are in `docs/manual/parameter.definitions.html`:

```bash
grep -A12 "=== bgeAlphaMu ===" \
  tetrad-lib/src/main/resources/docs/manual/parameter.definitions.html
```

Use those defaults for R arguments, even where a wrapper class falls back to a
different value in its own code.

Do not wrap classes marked `@Experimental`
(`grep -rl "@Experimental" .../algcomparison`) or hidden from Tetrad's interface
(their `@Score`, `@TestOfIndependence` or `@Algorithm` annotation is commented
out).

### Adding a new Tetrad score or test

Tests are added like scores. In `TetradDiscovery` (`R/tetrad-discovery.R`):

1. Add the name to the `score` field documentation.
2. Add a case to `set_score()`: `"my_score" = { private$use_my_score(...) },`.
3. Document its arguments under `...` of `set_score()`.
4. Add the private method:

```r
use_my_score = function(penalty_discount = 2) {
  checkmate::assert_number(penalty_discount, lower = 0, finite = TRUE)

  self$set_params(PENALTY_DISCOUNT = penalty_discount)
  self$score <- rJava::.jnew("edu/cmu/tetrad/algcomparison/score/MyScore")
  self$score <- cast_obj(self$score)
},
```

Tests use `set_tetrad_test()` instead of the last two lines and take
`use_for_mc`. Add a test in `tests/testthat/test-tetrad-args.R` and a NEWS
entry.

### Updating to a new Tetrad release

1. Go through the [release notes](https://github.com/cmu-phil/tetrad/releases)
   and record in a file like `.github/tetrad-8-candidates.md` what is new or
   changed, what was added and why the rest was not.
2. Bump `.default_tetrad_version` in `R/zzz.R` and run `install_tetrad()`.
3. Check that every field passed to `set_params()` is still read by the relevant
   wrapper class. A parameter Tetrad stops reading is silently ignored.
4. Remove workarounds in `R/alg-bugs.R` for bugs the release fixes.
5. Update NEWS.md, linking to the release notes.

## 3. Style Guide

### General R Style

We follow the [tidyverse style guide](https://style.tidyverse.org/) for general
R code.

### R6 Conventions

For R6 classes, we use **PascalCase** for class names, following the conventions
used in [mlr3](https://github.com/mlr-org/mlr3/wiki/Roxygen-Guide).

- Public methods and fields use `snake_case`
- Private methods and fields use `snake_case`
- R6 class names are nouns (e.g., `TetradDiscovery`)

This distinction helps visually separate classes from functions and emphasizes
that R6 classes represent entities rather than actions.

### Formatting

We use [Air](https://posit-dev.github.io/air/formatter.html) as the automatic
code formatter.

Code should be formatted with Air before committing. We recommend enabling
format-on-save in your editor.

### Documentation Style

- When wrapping external libraries (e.g., Tetrad), prefer concise documentation
  that mirrors upstream terminology.
- If the external library does not use `snake_case` for argument names, users
  should supply arguments in `snake_case`.
- Where feasible, also allow the underlying library's native naming conventions
  (e.g., kebab-case) for convenience.

See, for example,
[`BnlearnDiscovery`](https://disco-coders.github.io/causalDisco/reference/BnlearnDiscovery.html),
where this approach is implemented.

### File Names

We recommend using kebab-case for file names (e.g., `tetrad-discovery.R`).
