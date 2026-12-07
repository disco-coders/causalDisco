# List Registered Engines

Source: [`R/extend-causaldisco-algs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/extend-causaldisco-algs.R)

## Description

Returns the names of all custom engines registered via [`register_engine()`](register_engine.llms.md) (in addition to the built-in engines "bnlearn", "causalDisco", "pcalg", and "tetrad", which are always available).

## Usage

``` r
list_registered_engines()
```

## Value

Character vector of engine names.

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
