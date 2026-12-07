# Move a Tier Relative to Another in Knowledge

Source: [`R/knowledge-manipulation.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-manipulation.R)

## Description

Move a Tier Relative to Another in Knowledge

## Usage

``` r
reposition_tier(kn, tier, before = NULL, after = NULL, by_index = FALSE)
```

## Arguments

|  |  |
|----|----|
| `kn` | A `Knowledge` object. |
| `tier` | The tier to move (label or index, honouring `by_index`). |
| `before` | Exactly one of these must be supplied and must identify another existing tier. |
| `after` | Exactly one of these must be supplied and must identify another existing tier. |
| `by_index` | If `TRUE`, treat `order` as the positions instead of labels. Defaults to `FALSE`. |

## Value

The updated `Knowledge` object.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# Move one tier relative to another
data(tpc_example)

kn <- knowledge(
  head(tpc_example),
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    oldage ~ starts_with("old")
  )
)

kn <- reorder_tiers(kn, c("youth", "child", "oldage"))
print(kn)
#> <Knowledge: 3 tiers | 6 vars>
#>   tier(youth): youth_x3, youth_x4
#>   tier(child): child_x1, child_x2
#>   tier(oldage): oldage_x5, oldage_x6
```
