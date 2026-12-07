# Wrap a Graph as a Disco Object

Source: [`R/disco-class.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/disco-class.R)

## Description

Wraps a causal graph object (e.g. a [caugi::caugi](https://caugi.org/reference/caugi.html) graph, or a graph object from pcalg or bnlearn) and a `Knowledge` object into a `Disco` object, which is the output object of causal discovery methods used in causalDisco.

## Usage

``` r
as_disco(graph, kn = knowledge(), class = "PDAG")
```

## Arguments

|         |                                                               |
|---------|---------------------------------------------------------------|
| `graph` | A causal graph object                                         |
| `kn`    | A `Knowledge` object. Default is an empty `Knowledge` object. |
| `class` | A string describing the graph class.                          |

## Details

The conversion from any graph type to a [caugi::caugi](https://caugi.org/reference/caugi.html) is handled by the caugi package.

## Value

A `Disco` object containing a [caugi::caugi](https://caugi.org/reference/caugi.html) and a `Knowledge` object in a list.

## See Also

[`caugi::caugi()`](https://caugi.org/reference/caugi.html)

Other Extending causalDisco: [`distribute_engine_args()`](distribute_engine_args.llms.md), [`list_registered_engines()`](list_registered_engines.llms.md), [`list_registered_tetrad_algorithms()`](list_registered_tetrad_algorithms.llms.md), [`make_method()`](make_method.llms.md), [`make_runner()`](make_runner.llms.md), [`new_disco_method()`](new_disco_method.llms.md), [`register_engine()`](register_engine.llms.md), [`register_tetrad_algorithm()`](register_tetrad_algorithm.llms.md), [`reset_engine_registry()`](reset_engine_registry.llms.md), [`reset_tetrad_alg_registry()`](reset_tetrad_alg_registry.llms.md)
