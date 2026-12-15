# Distribute and Validate Engine Arguments

Source: [`R/extend-causaldisco-algs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/extend-causaldisco-algs.R)

## Description

This function checks the provided arguments against the expected arguments for the specified engine and algorithm, and distributes them appropriately to the search object. It ensures that the arguments are valid for the given engine and algorithm, and then sets them on the search object.

## Usage

``` r
distribute_engine_args(search, args, engine, alg)
```

## Arguments

|  |  |
|----|----|
| `search` | R6 object, either `TetradDiscovery`, `BnlearnDiscovery`, `PcalgDiscovery`, or `CausalDiscoDiscovery`. |
| `args` | List of arguments to distribute |
| `engine` | Engine identifier, either "tetrad", "bnlearn", "pcalg", or "causalDisco" |
| `alg` | Algorithm name |

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
