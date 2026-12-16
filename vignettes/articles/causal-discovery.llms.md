# Causal discovery

Source: [`vignettes/articles/causal-discovery.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/articles/causal-discovery.qmd)

This page is a gentle introduction to causal discovery, which is about learning which variables cause which from data. We’ll simulate data from a causal graph that we choose ourselves, so that we always know the right answer, and see how much of it an algorithm can get back. If you just want to see the package in action, [Getting started](../causalDisco.qmd) is a faster tour.

We assume that you have met causal graphs (DAGs) before. For a more thorough introduction to causal discovery than we can give here, see Glymour et al. (2019) [Review of Causal Discovery Methods Based on Graphical Models](https://www.frontiersin.org/journals/genetics/articles/10.3389/fgene.2019.00524/full) or Zanga et al. (2022) [A Survey on Causal Discovery: Theory and Practice](https://arxiv.org/abs/2305.10032).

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

## Simulating data from a known DAG

With real observational data, we often don’t know the true causal graph. That is why we want causal discovery in the first place. So to see how well it works, we’ll start by making up a world ourselves. Here is the graph we’ll use:

``` r
cg <- caugi::caugi(
  Z %-->% X1,
  X3 %-->% X2,
  X1 %-->% Y,
  X2 %-->% Y
)
```

We fix the layout so all the graphs on this page are drawn the same way, which makes them easier to compare:

``` r
layout <- caugi::caugi_layout_sugiyama(cg)
plot(cg, layout = layout, main = "True DAG")
```

![](causal-discovery_files/figure-html/plot-dag-1.png)

`sim_data()` simulates data from a linear Gaussian model that follows this graph. Each variable is a weighted sum of its parents plus some random noise. We simulate 10,000 rows:

``` r
data_linear <- sim_data(
  cg,
  n = 10000,
  seed = 1405,
  coef_range = c(0.1, 0.9),
  error_sd = c(0.3, 2)
)
head(data_linear)
#> # A tibble: 6 × 5
#>        Z      X3     X1      X2       Y
#>    <dbl>   <dbl>  <dbl>   <dbl>   <dbl>
#> 1  0.632  0.297   0.773 -0.256  -0.730 
#> 2 -1.67  -1.10   -1.20   1.10   -0.722 
#> 3 -0.214  0.713   1.09   0.0264  0.261 
#> 4 -1.61  -0.171  -1.21  -0.0346  0.0746
#> 5  1.57   0.0517  0.402 -0.874   1.40  
#> 6 -1.08   0.178  -1.09   0.189   0.0591
```

> **NOTE:**
>
> Each edge gets a weight between 0.1 and 0.9 in absolute value (`coef_range`), with a random sign. Each variable gets Gaussian noise with a standard deviation between 0.3 and 2 (`error_sd`), drawn on a log scale. The exact R code that generated the data is stored with it:
>
> ``` r
> attr(data_linear, "generating_model")
> #> $dgp
> #> $dgp$X3
> #> rnorm(n, sd = 0.95)
> #> 
> #> $dgp$X2
> #> X3 * 0.159 + rnorm(n, sd = 0.507)
> #> 
> #> $dgp$Z
> #> rnorm(n, sd = 1.794)
> #> 
> #> $dgp$X1
> #> Z * 0.3 + rnorm(n, sd = 1.634)
> #> 
> #> $dgp$Y
> #> X1 * 0.61 + X2 * 0.31 + rnorm(n, sd = 1.216)
> ```

From here on, we pretend that we have only the data, and try to recover the graph.

## Running the PC algorithm

We’ll use the PC algorithm. PC starts with every pair of variables connected, and removes the edge between two variables if it finds a set of other variables that makes them independent. Then it orients as many of the remaining edges as the independences allow. Here we use Fisher’s Z test, which assumes the data are roughly Gaussian (ours are), at a significance level of 0.05:

``` r
pc_pcalg <- pc(engine = "pcalg", test = "fisher_z", alpha = 0.05)
pc_result_pcalg <- disco(data = data_linear, method = pc_pcalg)
plot(pc_result_pcalg, layout = layout, main = "PC (pcalg)")
```

![](causal-discovery_files/figure-html/pc-algorithm-simple-1.png)

> **IMPORTANT:**
>
> PC can only find the right graph if a few assumptions hold. The most important ones are:
>
> - **No hidden common causes** (*causal sufficiency*). Every variable that causes two or more of the measured variables is itself measured.
> - **No coincidental cancellations** (*faithfulness*). Two variables are only independent if the graph says they must be, not because two causal paths happen to cancel out exactly.
> - **The test works.** The conditional independence test gives correct answers, which needs enough data and a test that fits the type of data.
>
> In our simulation all three hold. Below we’ll see what happens when the first one doesn’t.

All four edges are there, and none that shouldn’t be. But two of them have no arrowhead. `X1 --> Y` and `X2 --> Y` are oriented correctly, while `Z --- X1` and `X3 --- X2` are left undirected. Did PC make a mistake?

## Markov equivalence

No. It’s the best that *any* method could do with this data. To see why, let’s flip the edge between `X2` and `X3`, simulate new data, and run PC again:

``` r
cg_reverse <- caugi::caugi(
  Z %-->% X1,
  X2 %-->% X3,
  X1 %-->% Y,
  X2 %-->% Y
)

data_linear_reverse <- sim_data(
  cg_reverse,
  n = 10000,
  seed = 1405,
  coef_range = c(0.1, 0.9),
  error_sd = c(0.3, 2)
)

pc_result_reverse <- disco(data = data_linear_reverse, method = pc_pcalg)
plot(pc_result_reverse, layout = layout, main = "PC (pcalg), X2 --> X3 flipped")
```

![](causal-discovery_files/figure-html/pc-algorithm-reversed-1.png)

The same graph as before. The two worlds have different causal structures, but they imply exactly the same conditional independences, so the data look alike. Graphs like this are called *Markov equivalent*, and observational data alone can never choose between them.

So why could PC orient `X1 --> Y` and `X2 --> Y`? Because together they form a *collider*, `X1 --> Y <-- X2`. `X1` and `X2` are independent, but become dependent once you condition on `Y`. No other orientation of these two edges implies that pattern, so the data pin down the direction.[^1]

The graph PC returns, with an arrow where all equivalent DAGs agree and an undirected edge where they don’t, is called a *CPDAG*.

## Evaluating the result

Since we know the truth, we can score the result. We shouldn’t compare with the true DAG, though, since we just saw that no method could have oriented `Z --- X1` or `X3 --- X2`. The fair comparison is with the true CPDAG, the best possible answer. We write it out by hand:

``` r
true_cpdag <- caugi::caugi(
  Z %---% X1,
  X3 %---% X2,
  X1 %-->% Y,
  X2 %-->% Y,
  class = "CPDAG"
)
```

`evaluate()` compares two graphs. `adj_*` metrics only ask whether the right pairs of variables are connected. `dir_*` metrics also check the edge marks, and `shd` (structural Hamming distance) counts the edges you’d have to add, remove or flip to turn one graph into the other:

``` r
metrics <- list(
  adj = c("precision", "recall"),
  dir = c("precision", "recall"),
  other = "shd"
)
evaluate(true_cpdag, pc_result_pcalg$caugi, metrics = metrics)
#>   adj_precision adj_recall dir_precision dir_recall shd
#> 1             1          1             1          1   0
```

A perfect score. But we had 10,000 rows of clean, linear, Gaussian data. Real datasets are rarely that kind. Let’s try again with only 100 rows:

``` r
data_small <- sim_data(
  cg,
  n = 100,
  seed = 1405,
  coef_range = c(0.1, 0.9),
  error_sd = c(0.3, 2)
)
pc_result_small <- disco(data = data_small, method = pc_pcalg)
#> The learned graph is not a valid CPDAG because of conflicting edge
#> orientations, which can happen due to statistical errors in finite samples,
#> violations of faithfulness, or latent confounding; it is reported as PDAG
#> instead.
plot(pc_result_small, layout = layout, main = "PC (pcalg), n = 100")
```

![](causal-discovery_files/figure-html/small-sample-1.png)

``` r
evaluate(true_cpdag, pc_result_small$caugi, metrics = metrics)
#>   adj_precision adj_recall dir_precision dir_recall shd
#> 1             1          1           0.5          1   2
```

PC still finds the right adjacencies, but now orients `Z --> X1` and `X3 --> X2`, directions the data can’t actually support. With less data, a few independence tests come out wrong, and each wrong test can lead to wrong orientations elsewhere in the graph.[^2]

> **TIP:**
>
> Orientations are usually less reliable than adjacencies. Background knowledge, such as which variables were measured first, can help a lot here. See [Incorporating knowledge](knowledge.qmd).

## Unobserved confounding

Now let’s break PC’s main assumption. We add a variable `U` that causes both `X1` and `X2`, and then hide it from the algorithm, as if we had never measured it. In the plot, `U` and its edges are red and dashed:

``` r
cg_unobserved <- caugi::caugi(
  Z %-->% X1,
  X3 %-->% X2,
  X1 %-->% Y,
  X2 %-->% Y,
  U %-->% X1 + X2
)
```

``` r
plot(
  cg_unobserved,
  edge_style = list(
    by_edge = list(
      U = list(col = "red", fill = "red", lty = "dashed")
    )
  ),
  node_style = list(
    by_node = list(
      U = list(col = "red", fill = "red")
    )
  ),
  main = "True DAG, U unobserved"
)
```

![](causal-discovery_files/figure-html/plot-dag-unobserved-confounder-1.png)

We simulate data from this graph and then drop the `U` column:

``` r
data_unobserved <- sim_data(
  cg_unobserved,
  n = 10000,
  seed = 1405,
  coef_range = c(0.1, 0.9),
  error_sd = c(0.3, 2)
)
data_unobserved <- data_unobserved[, names(data_unobserved) != "U"]
head(data_unobserved)
#> # A tibble: 6 × 5
#>         Z      X3     X1     X2       Y
#>     <dbl>   <dbl>  <dbl>  <dbl>   <dbl>
#> 1  0.608   1.42   -1.31  -1.69   1.99  
#> 2 -0.716  -0.357  -0.490 -0.561  0.955 
#> 3  1.22    1.49   -0.124 -1.48   1.52  
#> 4 -0.752  -0.188   0.877  1.35  -1.39  
#> 5 -0.0863  0.0156  1.54  -0.926 -0.0833
#> 6 -0.799  -0.929   0.802  0.253 -0.939
```

and run PC as before:

``` r
pc_result_unobserved <- disco(data = data_unobserved, method = pc_pcalg)
#> The learned graph is not a valid CPDAG because of conflicting edge
#> orientations, which can happen due to statistical errors in finite samples,
#> violations of faithfulness, or latent confounding; it is reported as PDAG
#> instead.
plot(pc_result_unobserved, layout = layout, main = "PC (pcalg)")
```

![](causal-discovery_files/figure-html/pc-algorithm-unobserved-confounder-1.png)

PC now draws an edge `X1 --> X2`. That edge isn’t in the true graph. `X1` and `X2` are dependent because they share the hidden cause `U`, and PC, which assumes there are no hidden causes, can only explain that dependence with a direct edge.

### The FCI algorithm

The FCI algorithm drops the “no hidden common causes” assumption. The price is that its output is harder to read, because it has to describe more possibilities. We run it just like PC:

``` r
fci_pcalg <- fci(engine = "pcalg", test = "fisher_z", alpha = 0.05)
fci_result_unobserved <- disco(data = data_unobserved, method = fci_pcalg)
plot(fci_result_unobserved, layout = layout, main = "FCI (pcalg)")
```

![](causal-discovery_files/figure-html/fci-algorithm-unobserved-confounder-1.png)

``` r
print(fci_result_unobserved)
#> <Disco PAG: 5 nodes | 5 edges>
#>   nodes: Z, X3, X1, X2, Y
#>   edges: X1<->X2, X1-->Y, X2-->Y, X3o->X2, Zo->X1
```

FCI returns a *PAG* (partial ancestral graph), whose edges can have three kinds of marks at each end: an arrowhead, a tail, or a circle. The edge `X1 <-> X2` has arrowheads at both ends, which says that neither `X1` nor `X2` causes the other. Instead, they must share a hidden common cause. That is exactly `U`.

> **NOTE:**
>
> Each end of an edge tells you something about the variable at that end:
>
> - An **arrowhead** at `B` (`A --> B`, `A <-> B`, `A o-> B`) means `B` does **not** cause `A`.
> - A **tail** at `A` (`A --> B`) means `A` **does** cause `B`.
> - A **circle** at `A` (`A o-> B`) means it could be either, because the data don’t tell us.
>
> So `Z o-> X1` says that `X1` doesn’t cause `Z`, while `Z` may cause `X1`, or they may share a hidden cause, or both.

FCI is not the only algorithm that allows for hidden causes. `rfci()`, `gfci()`, `boss_fci()`, `grasp_fci()`, `sp_fci()` and the temporal `tfci()` do too.

## Next steps

- [Incorporating knowledge](knowledge.qmd) shows how to tell an algorithm what you already know, which can fix many of the orientation errors we saw above.
- [Visualization](../../vignettes/articles/visualization.llms.md) shows how to style plots and export them to LaTeX.

## Footnotes

[^1]: A collider whose two parents aren’t adjacent, like this one, is called a *v-structure*. Two DAGs are Markov equivalent exactly when they have the same edges (ignoring direction) and the same v-structures.

[^2]: That is also why causalDisco reports this graph as a PDAG rather than a CPDAG. Its orientations aren’t consistent with any equivalence class of DAGs.
