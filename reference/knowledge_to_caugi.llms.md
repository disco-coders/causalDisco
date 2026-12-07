# Convert Knowledge to Caugi

Source: [`R/knowledge-conversions.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-conversions.R)

## Description

Converts a `Knowledge` object to a [caugi::caugi](https://caugi.org/reference/caugi.html) object used for plotting.

## Usage

``` r
knowledge_to_caugi(kn)
```

## Arguments

|      |                       |
|------|-----------------------|
| `kn` | A `Knowledge` object. |

## Value

A list with the [caugi::caugi](https://caugi.org/reference/caugi.html) object alongside information about the knowledge (tiers, required and forbidden edges) that can be used for plotting.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
data(tpc_example)
kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  ),
  child_x1 %-->% youth_x3,
  child_x2 %!-->% youth_x3
)
cg <- knowledge_to_caugi(kn)
```
