# Contributing to causalDisco

Source: [`.github/CONTRIBUTING.md`](https://github.com/disco-coders/causalDisco/blob/HEAD/.github/CONTRIBUTING.md)

Contributions are very welcome, whether that’s a bug report, a fix to a typo in the docs, or a new algorithm. This page explains how the repository is set up and what a pull request needs. If anything here is unclear or out of date, that’s a bug too, so please [open an issue](https://github.com/disco-coders/causalDisco/issues)!

## Issues

If you’ve found a bug, please open an issue and include a minimal reproducible example (see [reprex](https://reprex.tidyverse.org/)) when possible.

If you’re planning to add a new feature or make a significant change, please open an issue first to discuss it before starting work. This helps ensure alignment and avoids duplicate effort.

## Getting started

Fork the [repository](https://github.com/disco-coders/causalDisco) on GitHub and clone your fork. Install the development dependencies with:

``` r
# install.packages("pak")
pak::local_install_dev_deps()
```

and load the package with `pkgload::load_all()`.

Tetrad algorithms additionally need [rJava](https://CRAN.R-project.org/package=rJava) and a Java JDK (\>= 21). The easiest way to set this up is:

``` r
rJavaEnv::java_quick_install(version = 21, distribution = "Corretto")
causalDisco::install_tetrad()
causalDisco::verify_tetrad()
```

See the [README](https://github.com/disco-coders/causalDisco#installing-java--jdk) for more details.

## Code structure

Each engine (an underlying R or Java library) is wrapped in its own R6 class, e.g. `TetradDiscovery` or `BnlearnDiscovery`, which handles argument translation, validation and engine-specific documentation. The user-facing algorithm functions such as `pc()` and `ges()` construct these and are run with `disco()`.

For more on the architecture, how to add a new Tetrad test, score or algorithm, and the style guide, see [DEVELOPERS.md](https://github.com/disco-coders/causalDisco/blob/main/.github/DEVELOPERS.md). The articles [Extending causalDisco with new algorithms](https://disco-coders.github.io/causalDisco/vignettes/articles/new-algorithm.html) and [Custom conditional independence tests](https://disco-coders.github.io/causalDisco/vignettes/articles/custom-ci-tests.html) are also useful starting points.

## Documentation, formatting and linting

The documentation site is built with [quartodown](https://bjarkehautop.github.io/quartodown/). To build the site, run:

``` r
quartodown::build_site()
```

R code is formatted with [air](https://posit-dev.github.io/air/) and linted with [jarl](https://github.com/etiennebacher/jarl), and markdown and Quarto files are formatted with [panache](https://github.com/jolars/panache). These are set up as hooks in `.pre-commit-config.yaml`, so you can run all of them with either [prek](https://github.com/j178/prek) or [pre-commit](https://pre-commit.com/):

``` bash
prek run --all-files        # or: pre-commit run --all-files
```

To run the hooks automatically on every commit, run `prek install` (or `pre-commit install`) once.
