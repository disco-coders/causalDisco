# Custom conditional independence tests

Source: [`vignettes/articles/custom-ci-tests.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/articles/custom-ci-tests.qmd)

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

Constraint-based algorithms such as PC are built on conditional independence (CI) tests. The built-in tests cover the common cases, but your data may need something else, for example a test for a particular kind of non-linearity, or one that accounts for how your data were collected. This page shows how to plug in a test you wrote yourself.

> **WARNING:**
>
> Custom tests are experimental, and the interface may change as we make it more consistent across engines. Feedback is very welcome, so please [open an issue](https://github.com/disco-coders/causalDisco/issues).

Custom tests work with the causalDisco, pcalg and bnlearn engines, but not yet with Tetrad. Custom scores, for score-based algorithms, aren’t supported yet.

## causalDisco and pcalg

A test is a function with the arguments `x`, `y`, `conditioning_set` and `suff_stat`. It should return the p-value for the hypothesis that `x` and `y` are independent given the variables in `conditioning_set`.

`suff_stat` holds whatever the test needs from the data. An algorithm runs many tests on the same data, so it pays to compute the expensive parts once. For a test based on correlations, that’s the correlation matrix and the number of rows. You compute it in a second function, which takes the data and returns `suff_stat`.

As an example, here is our own version of the Fisher Z test, which tests whether the partial correlation of `x` and `y` given `conditioning_set` is zero:

``` r
my_test <- function(x, y, conditioning_set, suff_stat) {
  C <- suff_stat$C
  n <- suff_stat$n

  vars <- c(x, y, conditioning_set)
  C_sub <- C[vars, vars, drop = FALSE]
  K <- solve(C_sub)
  r <- -K[1, 2] / sqrt(K[1, 1] * K[2, 2])
  z <- 0.5 * log((1 + r) / (1 - r))

  stat <- sqrt(n - length(conditioning_set) - 3) * abs(z)

  pval <- 2 * (1 - pnorm(stat))

  pval
}

my_suff_stat <- function(data) {
  list(
    C = cor(data),
    n = nrow(data)
  )
}
```

Pass the test as `test` and the second function as `suff_stat_fun`. Here with TPC from the causalDisco engine:

``` r
data(num_data)

my_tpc <- tpc(
  engine = "causalDisco",
  test = my_test,
  alpha = 0.05,
  suff_stat_fun = my_suff_stat
)
result <- disco(data = num_data, method = my_tpc)
#> The learned graph is not a valid CPDAG because of conflicting edge
#> orientations, which can happen due to statistical errors in finite samples,
#> violations of faithfulness, or latent confounding; it is reported as PDAG
#> instead.
plot(result)
```

![](custom-ci-tests_files/figure-html/using-my-custom-test-causalDisco-1.png)

and with PC from the pcalg engine:

``` r
my_pc <- pc(
  engine = "pcalg",
  test = my_test,
  alpha = 0.05,
  suff_stat_fun = my_suff_stat
)
result <- disco(data = num_data, method = my_pc)
plot(result)
```

![](custom-ci-tests_files/figure-html/using-my-custom-test-pcalg-1.png)

> **TIP:**
>
> If your test needs extra settings, give it a fifth argument `args`, and pass a list as `args` when you create the method. The bnlearn example below shows how.

## bnlearn

bnlearn can’t precompute anything for the test, so `suff_stat` is simply the data, and the test has to compute what it needs each time. (If you prefer bnlearn’s own argument names, you can call the arguments `z` and `data` instead of `conditioning_set` and `suff_stat`.)

The test can return the p-value, as before.[^1]

``` r
my_test_bnlearn <- function(x, y, conditioning_set, suff_stat, args = list()) {
  not_used <- args$not_used
  C <- cor(suff_stat)
  n <- nrow(suff_stat)

  vars <- c(x, y, conditioning_set)
  C_sub <- C[vars, vars, drop = FALSE]
  K <- solve(C_sub)
  r <- -K[1, 2] / sqrt(K[1, 1] * K[2, 2])
  z <- 0.5 * log((1 + r) / (1 - r))

  stat <- sqrt(n - length(conditioning_set) - 3) * abs(z)

  pval <- 2 * (1 - pnorm(stat))

  pval
}

my_pc <- pc(
  engine = "bnlearn",
  test = my_test_bnlearn,
  alpha = 0.05,
  args = list(not_used = "Example of passing additional arguments")
)
result <- disco(data = num_data, method = my_pc)
plot(result)
```

![](custom-ci-tests_files/figure-html/my-custom-test-bnlearn-1.png)

## Footnotes

[^1]: bnlearn itself expects a test to return both a test statistic and a p-value. You can return `c(statistic, p_value)` if you like, but the statistic isn’t used, so returning only the p-value is enough. causalDisco then adds a placeholder statistic for you.
