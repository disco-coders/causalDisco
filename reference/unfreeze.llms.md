# Unfreeze a Knowledge Object.

Source: [`R/knowledge-verbs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-verbs.R)

## Description

This allows you to add new variables to the `Knowledge` object, even though it was frozen earlier by adding a data frame to the knowledge constructor `knowledge()`.

## Usage

``` r
unfreeze(kn)
```

## Arguments

|      |                       |
|------|-----------------------|
| `kn` | A `Knowledge` object. |

## Value

The same `Knowledge` object with the `frozen` attribute set to `FALSE`.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md)

## Examples

``` r
# unfreeze allows adding variables beyond the original data frame columns
data(tpc_example)

kn <- knowledge(tpc_example)

# this would error while frozen
try(add_vars(kn, "new_var"))
#> Error : Unknown variable(s): [new_var]
#> ℹ They are not present in the data frame provided to this Knowledge object.

# unfreeze and add the new variable successfully
kn <- unfreeze(kn)
kn <- add_vars(kn, "new_var")

print(kn)
#> <Knowledge: 7 vars>
#>   vars: child_x1, child_x2, oldage_x5, oldage_x6, youth_x3, youth_x4, new_var
```
