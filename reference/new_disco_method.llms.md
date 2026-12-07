# Add a New causalDisco Method

Source: [`R/extend-causaldisco-algs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/extend-causaldisco-algs.R)

## Description

This function allows you to create a new causal discovery method that can be used with the [`disco()`](disco.llms.md) function. You provide a builder function that constructs a runner object, along with metadata about the algorithm, and it returns a closure that can be called with a data frame to perform causal discovery and return a [caugi::caugi](https://caugi.org/reference/caugi.html) object.

## Usage

``` r
new_disco_method(builder, name, engine, graph_class)
```

## Arguments

|               |                               |
|---------------|-------------------------------|
| `builder`     | A function returning a runner |
| `name`        | Algorithm name                |
| `engine`      | Engine identifier             |
| `graph_class` | Output graph class            |

## Value

A function of class `"disco_method"` that takes a single argument `data` (a data frame) and returns a [caugi::caugi](https://caugi.org/reference/caugi.html) object.

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
