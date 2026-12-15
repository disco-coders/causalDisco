# Deprecated `*Search` R6 classes

Source: [`R/deprecated-search-classes.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/deprecated-search-classes.R)

## Description

[![\[Deprecated\]](../man/figures/lifecycle-deprecated.svg)](https://lifecycle.r-lib.org/articles/stages.html#deprecated)

The `*Search` R6 classes have been renamed to `*Discovery`:

- `BnlearnSearch` is now [BnlearnDiscovery](BnlearnDiscovery.llms.md).

- `CausalDiscoSearch` is now [CausalDiscoDiscovery](CausalDiscoDiscovery.llms.md).

- `PcalgSearch` is now [PcalgDiscovery](PcalgDiscovery.llms.md).

- `TetradSearch` is now [TetradDiscovery](TetradDiscovery.llms.md).

The old names still work, but warn when `$new()` is called. Objects created with them inherit from the new classes.
