# Getting started with causalDisco

Source: [`vignettes/causalDisco.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/causalDisco.qmd)

This page is a quick tour of causalDisco. We’ll learn a causal graph from data, swap in a different implementation and a different algorithm, and then tell the algorithm what we already know about the variables. If you haven’t met causal discovery before, start with our [introduction to causal discovery](https://disco-coders.github.io/causalDisco/vignettes/articles/causal-discovery.html) instead.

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

## Running a causal discovery algorithm

We’ll use `num_data`, a small simulated dataset that ships with the package. It has 1,000 rows and five numeric variables: `X1`, `X2`, `X3`, `Z` and `Y`.

``` r
data(num_data)
head(num_data)
#>         X1        X2       X3         Z        Y
#> 1 3.900715  7.048325 6.964806 10.272479 15.35505
#> 2 4.736112  6.236746 5.666022 10.357262 23.36749
#> 3 4.657992 12.169805 9.127046  9.138338 25.32495
#> 4 5.176469  6.392344 6.101088 10.808335 26.75643
#> 5 4.535538 10.305236 7.465185 10.612735 22.67612
#> 6 4.885914 10.018856 7.413312  9.375931 28.03132
```

Every analysis in causalDisco has the same two steps:

1.  Pick an *algorithm* and configure it, for example `pc()`.
2.  Run it on your data with `disco()`.

Here we use the PC algorithm[^1] with Fisher’s Z test, a test of conditional independence for (roughly) Gaussian data:

``` r
pc_bnlearn <- pc(
  engine = "bnlearn", # which implementation to use
  test = "fisher_z", # conditional independence test
  alpha = 0.05 # significance level for each test
)
pc_result_bnlearn <- disco(data = num_data, method = pc_bnlearn)
```

The `engine` argument picks *whose* implementation of PC to run. Here it is the one in the bnlearn package. We’ll come back to why there is a choice in a moment.

To make the graphs on this page easier to compare, we fix where each variable is drawn:

``` r
plot_layout <- data.frame(
  name = c("Z", "X3", "X1", "X2", "Y"),
  x = c(0.00, 0.50, 0.00, 0.50, 0.25),
  y = c(0.0, 0.0, 0.5, 0.5, 1.0)
)
```

and then plot the result:

``` r
plot(pc_result_bnlearn, layout = plot_layout, main = "PC Fisher Z (bnlearn)")
```

![](causalDisco_files/figure-html/pc-algorithm-fisher-z-bnlearn-plot-1.png)

Notice that some edges have an arrowhead and some don’t. An arrow, such as `X1 --> Y`, means that the data tell us the direction, here that `X1` causes `Y`. A line without arrowheads, such as the one between `X1` and `X3`, means that the data can’t tell the direction apart. Both `X1 --> X3` and `X3 --> X1` fit the data equally well.

> **NOTE:**
>
> Observational data only tell us which variables are (conditionally) independent of each other. Often, several graphs imply exactly the same independences, and then no amount of data can choose between them. The simplest example is a single edge. `A --> B` and `B --> A` both just say that `A` and `B` are dependent.
>
> An algorithm like PC therefore returns a graph that represents *all* the graphs that fit equally well, with an undirected edge wherever they disagree. For an example, see the [introduction to causal discovery](https://disco-coders.github.io/causalDisco/vignettes/articles/causal-discovery.html#markov-equivalence).

If you prefer text, `print()` shows the same graph as a list of edges:

``` r
print(pc_result_bnlearn)
#> <Disco CPDAG: 5 nodes | 6 edges>
#>   nodes: X1, X2, X3, Z, Y
#>   edges: X1-->Y, X1---Z, X2---X3, X2-->Y, X3-->Y, Z-->Y
```

## Changing the engine

Many causal discovery algorithms have been implemented more than once, in different packages, with different tests, scores and options. causalDisco wraps these implementations, the *engines*, behind one interface. To run PC from the pcalg package instead, we only change `engine`:

``` r
pc_pcalg <- pc(
  engine = "pcalg",
  test = "fisher_z",
  alpha = 0.05
)
pc_result_pcalg <- disco(data = num_data, method = pc_pcalg)
plot(pc_result_pcalg, layout = plot_layout, main = "PC Fisher Z (pcalg)")
```

![](causalDisco_files/figure-html/pc-algorithm-fisher-z-pcalg-1.png)

Here both engines give the same graph. That won’t always happen, since engines can differ in the details of the algorithm. This is one reason it’s useful to be able to compare them. The `engine` argument on each algorithm’s help page (for example `?pc`) lists the engines that implement it.

## Changing the algorithm

Switching to a different algorithm works the same way. GES is a *score-based* algorithm. Instead of running a sequence of independence tests, it searches for the graph with the best score. So we give it a `score` instead of a `test` and `alpha`. Here we use the extended BIC score (EBIC) from the Java library [Tetrad](https://github.com/cmu-phil/tetrad):

``` r
if (verify_tetrad()$installed && verify_tetrad()$java_ok) {
  ges_tetrad <- ges(
    engine = "tetrad",
    score = "ebic"
  )
  ges_result_tetrad <- disco(data = num_data, method = ges_tetrad)
  plot(ges_result_tetrad, layout = plot_layout, main = "GES EBIC (Tetrad)")
}
```

The `if()` is only there so this page still builds on machines without Java. In your own code you can leave it out.

> **TIP:**
>
> The Tetrad engine needs Java, which causalDisco talks to through the [rJava](https://github.com/s-u/rJava) package. Tetrad itself is downloaded separately the first time, since it is too large to ship with an R package. You only need to do this once.
>
> First, install a Java Development Kit (JDK), version 21 or newer. The easiest way is the [rJavaEnv](https://github.com/e-kotov/rJavaEnv) package, which installs Java and sets it up for rJava:
>
> ``` r
> rJavaEnv::java_quick_install(version = 21, distribution = "Corretto")
> ```
>
> If you’d rather install Java yourself, we recommend [Eclipse Temurin](https://adoptium.net/en-GB/temurin/releases). Make sure to tick the option to set the `JAVA_HOME` environment variable during installation, so that rJava can find Java.
>
> Then download Tetrad:
>
> ``` r
> install_tetrad()
> ```
>
> and check that everything works:
>
> ``` r
> verify_tetrad()
> #> $installed
> #> [1] FALSE
> #> 
> #> $version
> #> NULL
> #> 
> #> $jar
> #> NULL
> #> 
> #> $java_ok
> #> [1] TRUE
> #> 
> #> $java_version
> #> [1] "25.0.5.1"
> #> 
> #> $message
> #> [1] "Tetrad 8.0.0 not found (looked for tetrad-gui-8.0.0-launch.jar in /home/runner/.cache/R/causalDisco/tetrad_v8.0.0). Run install_tetrad(), or if you installed Tetrad manually, point causalDisco to the JAR with options(causalDisco.tetrad_jar = \"/path/to/tetrad-gui-8.0.0-launch.jar\")."
> ```

## Incorporating knowledge

Algorithms only see the data, but you usually know more than that. Maybe some variables were measured before others, so they can’t be caused by them. Telling the algorithm this rules out graphs that contradict it, and often lets it orient edges that the data alone would leave undirected.

To see this, we’ll use `tpc_example`, a simulated dataset with variables measured at three stages of life: childhood, youth and old age.

``` r
data(tpc_example)
head(tpc_example)
#>   child_x2   child_x1    youth_x4 youth_x3  oldage_x6  oldage_x5
#> 1        0 -0.7104066 -0.07355602        1  6.4984994  3.0740123
#> 2        0  0.2568837 -1.16865142        1  0.3254685  1.9726530
#> 3        0 -0.2466919 -0.63474826        1  4.1298927  1.9666697
#> 4        1  1.6524574  0.97115845        0 -7.9064009 -4.5160676
#> 5        0 -0.9516186  0.67069597        0  1.7089134  0.7903853
#> 6        1  1.9549723 -0.65054654        0 -6.9758928 -3.2107342
```

Something that happens in youth can’t cause something that happened in childhood. We describe this with `knowledge()`, putting the variables into ordered *tiers*. Passing the data first lets causalDisco check the variable names, and lets us select variables with [tidyselect](https://tidyselect.r-lib.org/) helpers such as `starts_with()`:

``` r
kn <- knowledge(
  tpc_example,
  tier(
    child ~ c("child_x1", "child_x2"),
    youth ~ starts_with("youth"),
    oldage ~ starts_with("oldage")
  )
)
```

To check that the knowledge says what we meant, we can print, summarize or plot it:

``` r
print(kn)
#> <Knowledge: 3 tiers | 6 vars>
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6
summary(kn)
#> Warning: `summary()` was deprecated in causalDisco 1.2.0.
#> ℹ Please use `print()` instead.
#> <Knowledge: 3 tiers | 6 vars>
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6
plot(kn, main = "Temporal knowledge")
```

![](causalDisco_files/figure-html/view-knowledge-1.png)

Each tier is drawn as a shaded column, from earliest on the left to latest on the right.

Now we pass `kn` to `disco()`. Here we use TPC, a version of PC that makes use of tiers, with a regression-based test:[^2]

``` r
tpc_method <- tpc(
  engine = "causalDisco",
  test = "reg"
)
tpc_result <- disco(data = tpc_example, method = tpc_method, knowledge = kn)
```

``` r
print(tpc_result)
#> <Disco MPDAG: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x1---child_x2, child_x2-->oldage_x5, child_x2-->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3-->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6
summary(tpc_result)
#> <Disco MPDAG: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x1---child_x2, child_x2-->oldage_x5, child_x2-->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3-->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6
plot(tpc_result, main = "TPC with temporal knowledge")
```

![](causalDisco_files/figure-html/view-tpc-results-1.png)

The plot lays out the variables by tier, so the graph is arranged in the same order as the life stages they were measured in.

> **NOTE:**
>
> Not every engine supports every kind of knowledge. [Incorporating knowledge](https://disco-coders.github.io/causalDisco/vignettes/articles/knowledge.html#engine-specific-information-about-knowledge) lists what each engine supports.

## Customizing plots

`plot()` takes extra arguments to change the look of the graph. For example, `node_style` changes the nodes:

``` r
plot(
  pc_result_bnlearn,
  layout = plot_layout,
  main = "Customized plot",
  node_style = list(
    fill = "lightblue", # fill color
    col = "darkblue", # border color
    lwd = 2, # border width
    padding = 4, # text padding (mm)
    size = 1.2 # size multiplier
  )
)
```

![](causalDisco_files/figure-html/custom-plot-1.png)

## Next steps

- The [introduction to causal discovery](https://disco-coders.github.io/causalDisco/vignettes/articles/causal-discovery.html) explains what the algorithms can and can’t learn from data, using data where we know the right answer.
- [Incorporating knowledge](https://disco-coders.github.io/causalDisco/vignettes/articles/knowledge.html) covers every kind of background knowledge you can give an algorithm.
- [Visualization](https://disco-coders.github.io/causalDisco/vignettes/articles/visualization.html) shows how to style plots and export them to TikZ for LaTeX.

## Footnotes

[^1]: Named after its inventors, Peter Spirtes and Clark Glymour.

[^2]: The test fits a regression with and without `x` and compares them with a likelihood ratio test. It handles numeric and binary variables, and uses splines so that relationships don’t have to be linear. See `?reg_test` for details.
