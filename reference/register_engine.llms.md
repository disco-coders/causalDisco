# Register a New Engine

Source: [`R/extend-causaldisco-algs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/extend-causaldisco-algs.R)

## Description

The built-in engines ("bnlearn", "causalDisco", "pcalg", "tetrad") are backed by R6 search classes ([BnlearnDiscovery](BnlearnDiscovery.llms.md), [CausalDiscoDiscovery](CausalDiscoDiscovery.llms.md), [PcalgDiscovery](PcalgDiscovery.llms.md), [TetradDiscovery](TetradDiscovery.llms.md)) that [`make_runner()`](make_runner.llms.md) knows how to build and configure. `register_engine()` lets you plug in a backend for a package that isn’t one of the built-ins, so that it can be selected by name from [`make_runner()`](make_runner.llms.md) the same way as a built-in engine.

## Usage

``` r
register_engine(name, make_runner_fn, pkgs = character(0))
```

## Arguments

|  |  |
|----|----|
| `name` | Engine name (string). Cannot be one of the built-in engine names ("bnlearn", "causalDisco", "pcalg", "tetrad"). |
| `make_runner_fn` | A function implementing the engine. See Details. |
| `pkgs` | Character vector of package names required by the engine. Checked, with an informative error if missing, before `make_runner_fn` is called. |

## Details

`make_runner_fn` must accept `alg` and `...`, and return a runner: a list with two elements,

- `set_knowledge`, a function that takes a single `Knowledge` object and configures background knowledge on the underlying search, and

- `run`, a function that takes a single data frame, runs the search, and returns the algorithm’s result using [`as_disco()`](as_disco.llms.md).

[`make_runner()`](make_runner.llms.md) calls `make_runner_fn` with `alg`, `test`, `alpha`, `score`, and any additional arguments it was itself called with. Pick up whichever of these your engine needs by naming them explicitly, and let `...` absorb the rest.

## See Also

Other Extending causalDisco: [`as_disco()`](as_disco.llms.md), [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
