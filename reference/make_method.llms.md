# Create a Custom Causal Discovery Method

Source: [`R/runners.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/runners.R)

## Description

[![\[Experimental\]](../man/figures/lifecycle-experimental.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)

Constructs a new causal discovery method that can be used with the [`disco()`](disco.llms.md) framework. Users can provide an engine, engine-specific functions, and optional test and alpha parameters.

## Usage

``` r
make_method(
  method_name,
  engine,
  engine_fns,
  test = NULL,
  alpha = NULL,
  score = NULL,
  graph_class,
  ...
)
```

## Arguments

|  |  |
|----|----|
| `method_name` | Character. The name of the method to create. |
| `engine` | Character. The engine to use. Must be one of the names of `engine_fns`. |
| `engine_fns` | Named list of functions. Each element corresponds to an engine and is a function that implements the causal discovery algorithm. |
| `test` | Optional. A test statistic to pass to the engine function. |
| `alpha` | Optional. A significance level to pass to the engine function. |
| `score` | Optional. A score to pass to the engine function. |
| `graph_class` | Character. The graph class that this method produces. |
| `...` | Additional arguments passed to the engine function. |

## Value

A `disco_method` object with attributes `engine` and `graph_class`.

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
