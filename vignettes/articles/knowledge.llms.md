# Incorporating Knowledge

Source: [`vignettes/articles/knowledge.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/articles/knowledge.qmd)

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

An algorithm only sees your data, but you usually know more than that. You may know that a patient’s age can’t be caused by the treatment they received, or that one variable was measured years before another. This page shows how to write such knowledge down with `knowledge()`, and how to give it to an algorithm.

Knowledge helps in two ways. It rules out graphs that contradict what you know, and it often lets the algorithm orient edges that the data alone would leave undirected (see the [introduction to causal discovery](causal-discovery.qmd)).

Everything you can write down ends up as a list of *required* and *forbidden* directed edges. The other kinds of knowledge, tiers and exogenous variables, are shorthands for common patterns of these. You can combine them freely, since every statement adds to the same `Knowledge` object.

## Required and forbidden edges

The most basic statements are about single edges:

- `A %-->% B` *requires* the edge `A --> B`, so the algorithm must include it.
- `A %!-->% B` *forbids* the edge `A --> B`, meaning that `A` doesn’t cause `B` directly.[^1]

Forbidding `A --> B` says nothing about `B --> A`. To rule out a direct edge between `A` and `B` altogether, forbid both directions.

### Specifying required and forbidden edges

Here we require `A --> B` and `A --> C`, and forbid `B --> C`. The `+` on the right of an operator is a short way to write several edges at once:

``` r
kn_1 <- knowledge(
  A %-->% B + C, # Require edges from A to B and A to C
  B %!-->% C # Forbid edge from B to C
)
```

`plot()` draws the knowledge:

``` r
plot(kn_1)
```

![](knowledge_files/figure-html/plot-required-and-forbidden-knowledge-1.png)

Required edges are blue and forbidden edges are red.

Changed your mind? `remove_edge()` removes a required or forbidden edge again:

``` r
kn_1_removed <- remove_edge(kn_1, from = A, to = B)
plot(kn_1_removed)
```

![](knowledge_files/figure-html/remove-required-edge-1.png)

### Knowledge for a dataset

In practice your knowledge is about the variables in a dataset. We’ll use `tpc_example`, a simulated dataset with variables measured in childhood, youth and old age:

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

Pass the data as the first argument to `knowledge()`. causalDisco then checks that every variable you mention exists, so a typo gives an error instead of silently creating a new variable:

``` r
kn_2 <- knowledge(
  tpc_example,
  child_x1 %-->% youth_x3, # Require edge from child_x1 to youth_x3
  child_x2 %!-->% oldage_x5 # Forbid edge from child_x2 to oldage_x5
)
```

The plot now shows every variable in the data, including those without any knowledge. We nudge one node in the automatic layout to make it easier to read:

``` r
cg <- knowledge_to_caugi(kn_2)$caugi
layout <- caugi::caugi_layout_sugiyama(cg)
layout[6, 2] <- layout[4, 2]

plot(kn_2, layout = layout)
```

![](knowledge_files/figure-html/plot-required-and-forbidden-knowledge-with-data-1.png)

### Using tidyselect helpers

Writing out every edge gets tedious with many variables. Once you’ve passed the data, you can select variables with [tidyselect](https://tidyselect.r-lib.org/) helpers such as `starts_with()`, as in `dplyr::select()`:

``` r
kn_3 <- knowledge(
  tpc_example,
  starts_with("child") %-->% starts_with("youth"),
  starts_with("oldage") %!-->% starts_with("youth")
)
```

This requires an edge from every “child” variable to every “youth” variable, and forbids every edge from an “oldage” variable to a “youth” variable:

``` r
plot(kn_3)
```

![](knowledge_files/figure-html/plot-required-and-forbidden-knowledge-with-tidyselect-1.png)

You can also combine selections with `!` (not), `&` (and) and `|` (or). Here we forbid edges from `child_x1` to every variable that is *not* a “child” variable:

``` r
kn_4 <- knowledge(
  tpc_example,
  child_x1 %!-->% !starts_with("child")
)
```

The [tidyselect reference](https://tidyselect.r-lib.org/reference/index.html) lists all the helpers.

## Tiered knowledge

The most common kind of knowledge is an ordering. Variables measured in childhood can’t be caused by variables measured in old age, because causes don’t act backwards in time. Writing this down edge by edge would take many forbidden edges, so causalDisco lets you say it directly with *tiers*.

You put the variables into ordered groups with `tier()`. Edges may then point from an earlier tier to a later one, but never back. Edges within a tier are unrestricted, unless you add other knowledge about them.

### Specifying tiered knowledge

Suppose we first measure `A1` and `A2`, then `B1` and `B2`, and finally `C1` and `C2`:

``` r
kn <- knowledge(
  tier(
    1 ~ c(A1, A2),
    2 ~ c(B1, B2),
    3 ~ c(C1, C2)
  )
)
```

> **NOTE:**
>
> If all tier names are numbers, tiers are ordered by number, lowest first. Otherwise, tiers are ordered as you write them. All of these describe the same ordering:
>
> ``` r
> # Same object, since tiers are ordered numerically
> kn_same <- knowledge(
>   tier(
>     1 ~ c(A1, A2),
>     3 ~ c(C1, C2),
>     2 ~ c(B1, B2)
>   )
> )
>
> # Same ordering, though the tier names differ
> kn_almost <- knowledge(
>   tier(
>     10 ~ c(A1, A2),
>     30 ~ c(C1, C2),
>     20 ~ c(B1, B2)
>   )
> )
>
> # Same ordering with named tiers, ordered as written
> kn_also_almost <- knowledge(
>   tier(
>     A ~ c(A1, A2),
>     B ~ c(B1, B2),
>     C ~ c(C1, C2)
>   )
> )
>
> # One name isn't a number, so all tiers are ordered as written
> kn_mixed <- knowledge(
>   tier(
>     3 ~ c(A1, A2),
>     B ~ c(B1, B2),
>     1 ~ c(C1, C2)
>   )
> )
> ```

The plot shows the tiers as shaded columns, earliest on the left:

``` r
plot(kn)
```

![](knowledge_files/figure-html/plot-tier-knowledge-1.png)

Tiers are only a shorthand for forbidden edges. To see exactly which edges they forbid, use `convert_tiers_to_forbidden()`:

``` r
kn_converted <- convert_tiers_to_forbidden(kn)
print(kn_converted)
#> <Knowledge: 6 vars | 12 forbidden>
#>   vars: A1, A2, B1, B2, C1, C2
#>   forbidden:
#>     B1!-->A1 + A2
#>     B2!-->A1 + A2
#>     C1!-->A1 + A2 + B1 + B2
#>     C2!-->A1 + A2 + B1 + B2
plot(kn_converted)
```

![](knowledge_files/figure-html/convert-tiers-to-forbidden-1.png)

Twelve forbidden edges from three short lines. With data, tidyselect helpers work in tiers too, and you can combine several selections in one tier with `+`. Here we put the “child” variables and the variables ending in 3 or 4 into one tier, “young”:

``` r
kn_tier_tidyselect <- knowledge(
  tpc_example,
  tier(
    young ~ starts_with("child") + ends_with(c("3", "4")),
    old ~ starts_with("old")
  )
)
plot(kn_tier_tidyselect)
```

![](knowledge_files/figure-html/tier-knowledge-with-tidyselect-1.png)

## Exogenous variables

An *exogenous* variable isn’t caused by any of the other variables, so no edge points into it. Typical examples are age, sex or a randomized treatment. `exogenous()` marks variables as exogenous, which forbids every edge into them:

``` r
kn_exo_1 <- knowledge(
  tpc_example,
  exogenous("child_x1")
)
```

`exo()` is a shorter name for the same function.

``` r
plot(kn_exo_1)
```

![](knowledge_files/figure-html/plot-exogenous-knowledge-1.png)

Tidyselect helpers work here too:

``` r
kn_exo_2 <- knowledge(
  tpc_example,
  exo(starts_with("child"))
)
plot(kn_exo_2, layout = "bipartite", orientation = "columns")
```

![](knowledge_files/figure-html/exogenous-knowledge-with-tidyselect-1.png)

## Combining knowledge types

All kinds of knowledge can go into the same `Knowledge` object. Here we combine tiers with a required and a forbidden edge:

``` r
kn_combined <- knowledge(
  tpc_example,
  tier(
    1 ~ starts_with("child"),
    2 ~ starts_with("youth"),
    3 ~ starts_with("oldage")
  ),
  child_x1 %-->% youth_x3,
  child_x1 %!-->% child_x2
)

plot(kn_combined)
```

![](knowledge_files/figure-html/combined-knowledge-1.png)

## Using knowledge with causal discovery

To use the knowledge, pass it to `disco()` with the `knowledge` argument. Here we run temporal GES, `tges()`, a version of GES built for tiered knowledge, with its temporal BIC score:

``` r
kn <- knowledge(
  tpc_example,
  tier(
    1 ~ starts_with("child"),
    2 ~ starts_with("youth"),
    3 ~ starts_with("oldage")
  )
)

cd_tges <- tges(engine = "causalDisco", score = "tbic")
disco_cd_tges <- disco(data = tpc_example, method = cd_tges, knowledge = kn)
```

The algorithm learns the graph from the data, but only considers graphs that agree with the knowledge:

``` r
plot(disco_cd_tges)
```

![](knowledge_files/figure-html/plot-causal-discovery-with-tier-knowledge-1.png)

The plot lays out the variables by tier, in the same order as the life stages they were measured in.

## Engine specific information about knowledge

Not every engine (the `engine` argument of an algorithm, such as `pc(engine = "bnlearn")`) supports every kind of knowledge. [Table 1](#tbl-backend-knowledge) shows what each one supports.

| Engine        | Forbidden edges | Required edges | Tiered knowledge |
|:--------------|:---------------:|:--------------:|:----------------:|
| `causalDisco` |       ✓\*       |                |        ✓         |
| `pcalg`       |       ✓\*       |                |                  |
| `bnlearn`     |        ✓        |       ✓        |        ✓         |
| `Tetrad`      |        ✓        |       ✓        |        ✓         |

Table 1: Support for background knowledge by engine.

\* Only *symmetric* forbidden edges, where an edge is forbidden in both directions. The causalDisco engine also accepts one-directional forbidden edges if together they amount to a tier ordering, and then treats them as tiers.

### bnlearn

With required edges, bnlearn may give a warning during the search. This happens when the data suggest a collider whose orientation conflicts with an edge that is already oriented, for example by the knowledge:

``` r
data(tpc_example)

kn <- knowledge(
  tpc_example,
  child_x1 %-->% youth_x3
)

bnlearn_pc <- pc(engine = "bnlearn", test = "fisher_z", alpha = 0.05)
output <- disco(data = tpc_example, method = bnlearn_pc, knowledge = kn)
#> Warning in vstruct.apply(arcs = arcs, vs = vs, nodes = nodes, debug = debug):
#> vstructure child_x2 -> oldage_x5 <- youth_x3 is not applicable, because one or
#> both arcs are oriented in the opposite direction.
```

The resulting graph still respects the knowledge:

``` r
plot(output)
```

![](knowledge_files/figure-html/plot-bnlearn-1.png)

### pcalg

pcalg only supports forbidden edges, and only in both directions:

``` r
data(tpc_example)
kn <- knowledge(
  tpc_example,
  child_x1 %!-->% youth_x3,
  youth_x3 %!-->% child_x1
)
pc_pcalg <- pc(engine = "pcalg", test = "fisher_z", alpha = 0.05)
output <- disco(data = tpc_example, method = pc_pcalg, knowledge = kn)
```

### causalDisco

Like pcalg, the causalDisco engine supports forbidden edges in both directions. It also accepts one-directional forbidden edges, as long as they amount to a tier ordering. Here, forbidding edges from “oldage” to “child” and “youth” variables, on top of the youth/oldage tiers, amounts to putting the “child” variables in the first tier together with the “youth” ones:

``` r
data(tpc_example)
kn <- knowledge(
  tpc_example,
  starts_with("oldage") %!-->% starts_with("child"),
  starts_with("oldage") %!-->% starts_with("youth"),
  tier(
    1 ~ starts_with("youth"),
    2 ~ starts_with("oldage")
  )
)
my_tpc <- tpc(test = "fisher_z", alpha = 0.05)
output <- disco(data = tpc_example, method = my_tpc, knowledge = kn)
#> The directed forbidden edges in `knowledge` place 2 untiered variable(s) in the
#> temporal order; assigning them to tiers.
```

If the forbidden edges don’t amount to a tier ordering, you get an error.

## Footnotes

[^1]: Read the `!` as “not”, as elsewhere in R, so `%!-->%` is “not `-->`”.
