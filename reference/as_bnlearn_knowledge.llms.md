# Convert Knowledge to bnlearn Knowledge

Source: [`R/knowledge-conversions.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-conversions.R)

## Description

Converts a `Knowledge` object to a list of two data frames, namely `whitelist` and `blacklist`, which can be used as arguments for bnlearn algorithms. The `whitelist` contains all required edges, and the `blacklist` contains all forbidden edges. Tiers will be made into forbidden edges before running the conversion.

## Usage

``` r
as_bnlearn_knowledge(kn)
```

## Arguments

|      |                                                      |
|------|------------------------------------------------------|
| `kn` | A `Knowledge` object. Must have no tier information. |

## Value

A list with two elements, `whitelist` and `blacklist`, each a data frame containing the edges in a `from`, `to` format.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# produce whitelist/blacklist data frame for bnlearn
data(tpc_example)

kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    oldage ~ starts_with("old")
  ),
  child_x1 %-->% youth_x3
)

bnlearn_kn <- as_bnlearn_knowledge(kn)
print(bnlearn_kn)
#> $whitelist
#>       from       to
#> 1 child_x1 youth_x3
#> 
#> $blacklist
#>         from       to
#> 1  oldage_x5 child_x1
#> 2  oldage_x5 child_x2
#> 3  oldage_x5 youth_x3
#> 4  oldage_x5 youth_x4
#> 5  oldage_x6 child_x1
#> 6  oldage_x6 child_x2
#> 7  oldage_x6 youth_x3
#> 8  oldage_x6 youth_x4
#> 9   youth_x3 child_x1
#> 10  youth_x3 child_x2
#> 11  youth_x4 child_x1
#> 12  youth_x4 child_x2
```
