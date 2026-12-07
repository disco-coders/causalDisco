# Set a Maximum Tier Lag on Knowledge

Source: [`R/knowledge-verbs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-verbs.R)

## Description

Forbids every edge between variables that are more than `max_lag` tiers apart, based on the tiers currently defined on `kn`.

## Usage

``` r
set_max_lag(kn, max_lag)
```

## Arguments

|  |  |
|----|----|
| `kn` | A `Knowledge` object that already has tiers defined. |
| `max_lag` | A single positive integer: the maximum allowed tier distance between the endpoints of an edge. |

## Value

The updated `Knowledge` object, with the new forbidden edges added and `max_lag` stored on it.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
data(tpc_example)

# verb form: forbid edges that skip more than one tier
kn1 <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("oldage")
  )
) |>
  set_max_lag(1)

print(kn1)
#> <Knowledge: 3 tiers | max_lag = 1 | 6 vars | 4 forbidden>
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(old): oldage_x5, oldage_x6
#>   forbidden:
#>     child_x1!-->oldage_x5 + oldage_x6
#>     child_x2!-->oldage_x5 + oldage_x6

# DSL form: max_lag() inside tier() is equivalent
kn2 <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("oldage"),
    max_lag(1)
  )
)

print(identical(kn1, kn2))
#> [1] TRUE
```
