# Register a New Tetrad Algorithm

Source: [`R/extend-causaldisco-algs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/extend-causaldisco-algs.R)

## Description

Registers a new Tetrad algorithm by adding it to the internal registry. The `setup_fun()` should be a function that takes the same arguments as the runner function for the algorithm and sets up the Tetrad search object accordingly. This allows you to extend the set of Tetrad algorithms that can be used with causalDisco.

## Usage

``` r
register_tetrad_algorithm(name, setup_fun)
```

## Arguments

|  |  |
|----|----|
| `name` | Algorithm name (string) |
| `setup_fun` | A function that sets up the Tetrad search object for the algorithm. It should take the same arguments as the runner function for the algorithm. |

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
