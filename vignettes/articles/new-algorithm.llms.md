# Extending causalDisco with new algorithms

Source: [`vignettes/articles/new-algorithm.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/articles/new-algorithm.qmd)

``` r
library(causalDisco)
#> causalDisco startup:
#>   Java heap size requested: 2 GB
#>   Tetrad version: not installed
#>   Tetrad is not installed. Run `install_tetrad()` to install it, or
#>   set `options(causalDisco.tetrad_jar)` to a Tetrad JAR you installed.
#>   To change heap size, set options(java.heap.size = 'Ng') or Sys.setenv(JAVA_HEAP_SIZE = 'Ng') *before* loading.
#>   To limit the processors Tetrad uses, set options(java.processors = N) or Sys.setenv(JAVA_PROCESSORS = N) *before* loading.
#>   Restart R to apply changes.
```

causalDisco wraps many algorithms, but not every one that bnlearn, pcalg and Tetrad offer, and you may have written your own. This page shows how to make any of them work with `disco()`, so that they take knowledge, print and plot just like the built-in ones. We go from the least to the most work:

1.  [An algorithm from bnlearn or pcalg](#bnlearn-and-pcalg) that causalDisco doesn’t wrap yet.
2.  [An algorithm you wrote yourself in R](#a-fully-custom-algorithm-implemented-in-r).
3.  [An algorithm from Tetrad](#tetrad), which needs a little more setup since Tetrad is written in Java.
4.  [A whole new engine](#a-new-engine), for algorithms from a package causalDisco doesn’t know about.

> **NOTE:**
>
> Everything here works the same inside a package of your own. If you add an algorithm that others could use, consider contributing it to causalDisco instead. Please [open an issue](https://github.com/disco-coders/causalDisco/issues) first so we can discuss it.

## bnlearn and pcalg

Suppose we want the Hybrid Parents and Children (HPC) algorithm from bnlearn. We write a function `hpc()` that, like `pc()`, describes the algorithm and returns a method for `disco()`:

- HPC is constraint-based, so it takes a `test` and a significance level `alpha`.
- It returns a PDAG, so we set `graph_class = "PDAG"`.
- `engine` picks the implementation. There is only bnlearn for now, but this makes it easy to add more later.
- `...` passes any other arguments on to bnlearn.

``` r
hpc <- function(
  engine = c("bnlearn"),
  test,
  alpha = 0.05,
  ...
) {
  engine <- match.arg(engine)

  make_method(
    method_name = "hpc",
    engine = engine,
    engine_fns = list(
      bnlearn = function(...) make_runner(engine = "bnlearn", alg = "hpc", ...)
    ),
    test = test,
    alpha = alpha,
    graph_class = "PDAG",
    ...
  )
}
```

`make_method()` and `make_runner()` do all the real work, such as translating the test name, passing on knowledge, calling bnlearn and converting the result. So `hpc()` now works like any built-in algorithm:

``` r
data(tpc_example)
hpc_bnlearn <- hpc(engine = "bnlearn", test = "fisher_z", alpha = 0.05)
hpc_bnlearn_result <- disco(tpc_example, hpc_bnlearn)
#> The learned graph is not a valid CPDAG because of conflicting edge
#> orientations, which can happen due to statistical errors in finite samples,
#> violations of faithfulness, or latent confounding; it is reported as PDAG
#> instead.
plot(hpc_bnlearn_result)
```

![](new-algorithm_files/figure-html/hpc-example-1.png)

For a **score-based** algorithm, take a `score` instead of `test` and `alpha`. For a **hybrid** one, take all three. For an algorithm from pcalg, replace `"bnlearn"` with `"pcalg"` throughout.

## A fully custom algorithm implemented in R

If you’ve written an algorithm yourself, you can run it through the causalDisco engine. You write only the search itself, and the engine takes care of the data, the knowledge and the test.

A **constraint-based** algorithm takes `data`, `knowledge` and `suff_stat`, like `tpc_run()`. A **score-based** algorithm takes a `score`, like `tges_run()`. For these, pass `type = "score"` to `set_alg()`. To keep the example short, our “algorithm” simply calls `tpc_run()` with the test the search was set up with.

We hand the function to a `CausalDiscoDiscovery` object with `set_alg()`, and wrap that in `make_method()` as we did for `hpc()`.

> **NOTE:**
>
> `search$set_test()` does two things. It turns the test name into a function, available afterwards as `search$test`. It also computes the sufficient statistic for the test, which `run_search()` then passes to your algorithm as `suff_stat`. So call `set_test()` before running the search.

``` r
my_alg <- function(test = "fisher_z", alpha = 0.05, ...) {
  make_method(
    method_name = "my_alg",
    engine = "causalDisco",
    engine_fns = list(
      causalDisco = function(test, alpha, ...) {
        search <- CausalDiscoDiscovery$new()
        search$set_test(test, alpha)

        my_search_alg <- function(data, knowledge, suff_stat) {
          tpc_run(
            data = data,
            knowledge = knowledge,
            suff_stat = suff_stat,
            test = search$test
          )
        }
        search$set_alg(my_search_alg)

        list(
          set_knowledge = function(knowledge) search$set_knowledge(knowledge),
          run = function(data) search$run_search(data)
        )
      }
    ),
    test = test,
    alpha = alpha,
    graph_class = "PDAG",
    ...
  )
}
```

`my_alg()` can now be used exactly like any built-in method:

``` r
data(tpc_example)
kn <- knowledge(
  tpc_example,
  tier(
    child ~ tidyselect::starts_with("child"),
    youth ~ tidyselect::starts_with("youth"),
    oldage ~ tidyselect::starts_with("oldage")
  )
)
result <- disco(
  data = tpc_example,
  method = my_alg(test = "fisher_z"),
  knowledge = kn
)
plot(result)
```

![](new-algorithm_files/figure-html/my-alg-example-1.png)

## Tetrad

Tetrad is a Java library, so causalDisco can’t just call an R function. Instead you first *register* the algorithm, telling causalDisco how to set it up in Java. As an example, we’ll add our own version of BOSS. (causalDisco already has `boss()`, and ours does the same with fewer safety checks.)

`register_tetrad_algorithm()` takes a name and a setup function. The setup function gets the `TetradDiscovery` object as its first argument, `self`, followed by any options of the algorithm. It should:

1.  Set the algorithm’s parameters with `self$set_params()`.
2.  Create the Java algorithm object and store it in `self$alg`.
3.  Pass on the knowledge with `self$alg$setKnowledge()`.

> **TIP:**
>
> To create the algorithm object you need the full name of its Java class, such as `edu/cmu/tetrad/algcomparison/algorithm/oracle/cpdag/Boss`. You can find it in the [Tetrad source](https://github.com/cmu-phil/tetrad), under `tetrad-lib/src/main/java`. Make sure you look at the version that `install_tetrad()` installed, since class names and parameters can change between releases.

``` r
register_tetrad_algorithm(
  "my_boss_variant",
  function(
    self,
    num_starts = 1,
    use_bes = TRUE,
    use_data_order = TRUE
  ) {
    self$set_params(
      USE_BES = use_bes,
      NUM_STARTS = num_starts,
      USE_DATA_ORDER = use_data_order,
      OUTPUT_CPDAG = TRUE
    )

    self$alg <- rJava::.jnew(
      "edu/cmu/tetrad/algcomparison/algorithm/oracle/cpdag/Boss",
      self$score
    )
    self$alg$setKnowledge(self$knowledge)
  }
)
```

`list_registered_tetrad_algorithms()` lists the algorithms you’ve registered.

From here it’s the same as for bnlearn and pcalg. BOSS is score-based, so it takes a `score`, and it returns a PDAG:

``` r
my_boss_variant <- function(
  engine = "tetrad",
  score,
  ...
) {
  engine <- match.arg(engine)

  make_method(
    method_name = "my_boss_variant",
    engine = engine,
    engine_fns = list(
      tetrad = function(...) {
        make_runner(engine = "tetrad", alg = "my_boss_variant", ...)
      }
    ),
    score = score,
    graph_class = "PDAG",
    ...
  )
}
```

and we can run it like any other algorithm:

``` r
# Ensure Tetrad is installed and Java is working before running the algorithm
if (verify_tetrad()$installed && verify_tetrad()$java_ok) {
  my_boss_variant_tetrad <- my_boss_variant(
    engine = "tetrad",
    score = "sem_bic"
  )
  my_boss_variant_tetrad_result <- disco(tpc_example, my_boss_variant_tetrad)
  plot(my_boss_variant_tetrad_result)
}
```

Registrations last until the end of the R session. To remove them earlier, call `reset_tetrad_alg_registry()`:

``` r
reset_tetrad_alg_registry()
```

## A new engine

So far we’ve added algorithms to the engines causalDisco already has. If your algorithm comes from another package, you can add a new *engine* for it with `register_engine()`.

An engine is described by a function that takes `alg` and `...` and returns a *runner*: a list of two functions.

- `set_knowledge(knowledge)` receives the `Knowledge` object passed to `disco()`.
- `run(data)` runs the search and returns the graph wrapped with `as_disco()`, so that `print()` and `plot()` work on it.

This is the same kind of list we wrote by hand for [our own algorithm](#a-fully-custom-algorithm-implemented-in-r) above. If the engine needs other packages, list them in `register_engine()` too, so that users get a helpful error when they’re missing.

To show just the mechanics, our engine is deliberately useless. It ignores the data and always returns a graph with no edges.

``` r
always_empty_runner <- function(alg, ...) {
  kn <- knowledge()
  list(
    set_knowledge = function(knowledge) {
      kn <<- knowledge
    },
    run = function(data) {
      cg <- caugi::caugi(
        from = character(0),
        edge = character(0),
        to = character(0),
        nodes = names(data),
        class = "PDAG"
      )
      as_disco(cg, kn)
    }
  )
}

register_engine("always_empty", always_empty_runner)
```

With the engine registered, we write a method for it with `make_method()` and `make_runner()`, just like `hpc()` and `my_boss_variant()` above:

``` r
empty_alg <- function(engine = "always_empty", ...) {
  engine <- match.arg(engine)

  make_method(
    method_name = "empty_alg",
    engine = engine,
    engine_fns = list(
      always_empty = function(...) {
        make_runner(engine = "always_empty", alg = "empty_alg", ...)
      }
    ),
    graph_class = "PDAG",
    ...
  )
}
```

``` r
disco(tpc_example, empty_alg())
#> <Disco CPDAG: 6 nodes | 0 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
```

`list_registered_engines()` lists the engines you’ve registered, and `reset_engine_registry()` removes them:

``` r
list_registered_engines()
#> [1] "always_empty"
reset_engine_registry()
```

If anything here was harder than it should be, please [let us know](https://github.com/disco-coders/causalDisco/issues). We’d like extending causalDisco to be easy.
