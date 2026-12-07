# Perform Causal Discovery

Source: [`R/disco.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/disco.R)

## Description

Apply a causal discovery method to a data frame to infer causal relationships on observational data. Supports multiple algorithms and optionally incorporates prior knowledge.

## Usage

``` r
disco(data, method, knowledge = NULL)
```

## Arguments

[TABLE]

## Details

For specific details on the supported algorithms, scores, tests, and parameters for each engine, see:

- [BnlearnSearch](BnlearnSearch.llms.md) for bnlearn,

- [CausalDiscoSearch](CausalDiscoSearch.llms.md) for causalDisco,

- [PcalgSearch](PcalgSearch.llms.md) for pcalg,

- [TetradSearch](TetradSearch.llms.md) for Tetrad.

## Value

A `Disco` object (a list) containing the following components:

- `knowledge` A `Knowledge` object with the background knowledge used in the causal discovery algorithm.

- `caugi` A [caugi::caugi](https://caugi.org/reference/caugi.html) object representing the learned causal graph from the causal discovery algorithm.

- `graph_type` A string with the semantic class of the learned graph (e.g. `"CPDAG"`, `"MPDAG"`, or `"PAG"`).

Constraint-based algorithms may output graphs that are not valid CPDAGs/MPDAGs due to statistical errors in finite samples, violations of faithfulness, or latent confounding. In that case `disco()` emits a message and downgrades `graph_type`.

## Examples

``` r
data(tpc_example)

# use pc with engine bnlearn and test fisher_z
my_pc <- pc(engine = "bnlearn", test = "fisher_z", alpha = 0.01)
pc_bnlearn <- disco(data = tpc_example, method = my_pc)
#> Warning in vstruct.apply(arcs = arcs, vs = vs, nodes = nodes, debug = debug):
#> vstructure youth_x4 -> oldage_x6 <- oldage_x5 is not applicable, because one or
#> both arcs are oriented in the opposite direction.
plot(pc_bnlearn)
```

![](disco_files/figure-html/unnamed-chunk-2-1.png)

``` r

# define tiered background knowledge
kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  )
)

# use gs with engine bnlearn and test cor and tiered background knowledge
my_pc_tiered <- pc(engine = "bnlearn", test = "cor", alpha = 0.01)
pc_tiered_bnlearn <- disco(
  data = tpc_example,
  method = my_pc_tiered,
  knowledge = kn
)
#> Warning in vstruct.apply(arcs = arcs, vs = vs, nodes = nodes, debug = debug):
#> vstructure youth_x4 -> oldage_x6 <- oldage_x5 is not applicable, because one or
#> both arcs are oriented in the opposite direction.
plot(pc_tiered_bnlearn)
```

![](disco_files/figure-html/unnamed-chunk-2-2.png)
