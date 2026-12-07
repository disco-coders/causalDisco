# Convert Tiered Knowledge to Forbidden Knowledge

Source: [`R/knowledge-verbs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-verbs.R)

## Description

Converts tier assignments into forbidden edges, and drops tiers in the output.

## Usage

``` r
convert_tiers_to_forbidden(kn)
```

## Arguments

|      |                       |
|------|-----------------------|
| `kn` | A `Knowledge` object. |

## Value

A `Knowledge` object with forbidden edges added, tiers removed.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
kn <- knowledge(
 tpc_example,
 tier(
  child ~ starts_with("child"),
  youth ~ starts_with("youth"),
  old ~ starts_with("old")
 )
)
kn_converted <- convert_tiers_to_forbidden(kn)
print(kn_converted)
#> <Knowledge: 6 vars | 12 forbidden>
#>   vars: child_x1, child_x2, youth_x3, youth_x4, oldage_x5, oldage_x6
#>   forbidden:
#>     oldage_x5!-->child_x1 + child_x2 + youth_x3 + youth_x4
#>     oldage_x6!-->child_x1 + child_x2 + youth_x3 + youth_x4
#>     youth_x3!-->child_x1 + child_x2
#>     youth_x4!-->child_x1 + child_x2
plot(kn_converted)
```

![](convert_tiers_to_forbidden_files/figure-html/unnamed-chunk-2-1.png)
