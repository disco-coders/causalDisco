# Deparse a Knowledge Object into Knowledge DSL Code

Source: [`R/knowledge.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge.R)

## Description

Given a `Knowledge` object, return a single string containing the R code (using `knowledge()`, `tier()`, `%-->%`, and `%!-->%`. that would rebuild that same object.

## Usage

``` r
deparse_knowledge(kn, df_name = NULL)
```

## Arguments

|  |  |
|----|----|
| `kn` | A `Knowledge` object. |
| `df_name` | Optional name of the data frame you used (used as the first argument to `knowledge()`). If `NULL`, `knowledge()` is called with no data frame. |

## Value

A single string (with newlines) of R code.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# turn a Knowledge object back into DSL code
data(tpc_example)

kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  ),
  child_x1 %-->% youth_x3,
  oldage_x6 %!-->% child_x1
)

code <- deparse_knowledge(kn, df_name = "tpc_example")
cat(code)
#> knowledge(tpc_example,
#>   tier(
#>     child ~ child_x1 + child_x2,
#>     youth ~ youth_x3 + youth_x4,
#>     old ~ oldage_x5 + oldage_x6
#>   ),
#>   child_x1 %-->% youth_x3,
#>   oldage_x6 %!-->% child_x1
#> )

# Explicitly add all forbidden edges implied by tiers
kn <- convert_tiers_to_forbidden(kn)
code <- deparse_knowledge(kn, df_name = "tpc_example")
cat(code)
#> knowledge(tpc_example,
#>   child_x1 %-->% youth_x3,
#>   oldage_x5 %!-->% c(child_x1, child_x2, youth_x3, youth_x4),
#>   oldage_x6 %!-->% c(child_x1, child_x2, youth_x3, youth_x4),
#>   youth_x3 %!-->% c(child_x1, child_x2),
#>   youth_x4 %!-->% c(child_x1, child_x2)
#> )
```
