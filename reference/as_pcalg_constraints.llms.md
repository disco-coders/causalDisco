# Convert Knowledge to pcalg Knowledge

Source: [`R/knowledge-conversions.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-conversions.R)

## Description

pcalg only supports *undirected* (symmetric) background constraints:

- **fixed_gaps** - forbidding edges (zeros enforced)

## Usage

``` r
as_pcalg_constraints(
  kn,
  labels = kn$vars$var,
  directed_as_undirected = lifecycle::deprecated()
)
```

## Arguments

|  |  |
|----|----|
| `kn` | A `Knowledge` object. Must have no tier information. |
| `labels` | Character vector of all variable names, in the exact order of your data columns. Every variable referenced by an edge in `kn` must appear here. |
| `directed_as_undirected` | [![\[Deprecated\]](../man/figures/lifecycle-deprecated.svg)](https://lifecycle.r-lib.org/articles/stages.html#deprecated) This argument no longer has any effect and will be removed in a future release. Specify directed edges in both directions in [`knowledge()`](knowledge.llms.md) instead. |

## Details

This function takes a `Knowledge` object (with only forbidden edges, no tiers) and returns the logical constraint matrix in the exact variable order you supply.

Required edges in a `Knowledge` object are directed statements. pcalg constraints are adjacency-level only, so a required edge cannot be honored; an error is thrown if `kn` contains any required edges.

## Value

A list with one element, `fixed_gaps`: an `n × n` logical matrix corresponding to the pcalg `fixedGaps` argument.

## Errors

- If the `Knowledge` object contains tiered knowledge.

- If any forbidden edge lacks its symmetrical counterpart.

- If the `Knowledge` object contains required edges.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# pcalg supports undirected constraints; build a tierless knowledge and convert
data(tpc_example)

kn <- knowledge(
  tpc_example,
  child_x1 %!-->% youth_x3,
  youth_x3 %!-->% child_x1
)

pc_constraints <- as_pcalg_constraints(kn)
print(pc_constraints)
#> $fixed_gaps
#>           child_x1 child_x2 oldage_x5 oldage_x6 youth_x3 youth_x4
#> child_x1     FALSE    FALSE     FALSE     FALSE     TRUE    FALSE
#> child_x2     FALSE    FALSE     FALSE     FALSE    FALSE    FALSE
#> oldage_x5    FALSE    FALSE     FALSE     FALSE    FALSE    FALSE
#> oldage_x6    FALSE    FALSE     FALSE     FALSE    FALSE    FALSE
#> youth_x3      TRUE    FALSE     FALSE     FALSE    FALSE    FALSE
#> youth_x4     FALSE    FALSE     FALSE     FALSE    FALSE    FALSE

# error paths
# using tiers
kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    oldage ~ starts_with("old")
  ),
  child_x1 %-->% youth_x3
)

try(as_pcalg_constraints(kn), silent = TRUE) # fails due to tiers

# using directed knowledge
kn <- knowledge(
  tpc_example,
  child_x1 %!-->% youth_x3
)

try(as_pcalg_constraints(kn), silent = TRUE) # fails due to directed knowledge
```
