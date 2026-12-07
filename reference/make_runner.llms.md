# Create a Custom Runner for a Causal Discovery Algorithm

Source: [`R/runners.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/runners.R)

## Description

[![\[Experimental\]](../man/figures/lifecycle-experimental.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)

Constructs a runner function for a specific causal discovery engine and algorithm. This allows users to support new algorithms.

## Usage

``` r
make_runner(engine, alg, test = NULL, alpha = NULL, score = NULL, ...)
```

## Arguments

|  |  |
|----|----|
| `engine` | Character. The engine to use. Options include `"causalDisco"`, `"pcalg"`, `"bnlearn"`, `"tetrad"`, or the name of any engine added via [`register_engine()`](register_engine.llms.md). |
| `alg` | Character. The algorithm name. |
| `test` | Optional. A test statistic to pass to the engine. |
| `alpha` | Optional. Significance level to pass to the engine. |
| `score` | Optional. A scoring function for score-based methods. |
| `...` | Additional arguments passed to the engine-specific runner. |

## Value

An object representing a configured runner for the chosen engine. The type depends on the engine.

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
