# Generate Synthetic Data from a Linear Gaussian DAG

Source: [`R/simulation.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/simulation.R)

## Description

[![\[Deprecated\]](../man/figures/lifecycle-deprecated.svg)](https://lifecycle.r-lib.org/articles/stages.html#deprecated)

This function has been renamed to [`sim_data()`](sim_data.llms.md) instead.

## Usage

``` r
generate_dag_data(
  cg,
  n,
  ...,
  standardize = TRUE,
  coef_range = c(0.1, 0.9),
  error_sd = c(0.3, 2),
  seed = NULL
)
```
