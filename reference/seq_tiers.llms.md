# Generate a Bundle of Tier–Variable Formulas

Source: [`R/knowledge-verbs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-verbs.R)

## Description

Quickly create a series of two‐sided formulas for use with `tier()`, where each formula maps a numeric tier index to a tidyselect specification that contains the placeholder `i`. The placeholder `i` is replaced by each element of `tiers` in turn, allowing you to write a single template rather than many nearly identical formulas.

## Usage

``` r
seq_tiers(tiers, vars)
```

## Arguments

|  |  |
|----|----|
| `tiers` | An integer vector of tier indices (each \>= 1). These will appear as the left‐hand sides of the generated formulas. |
| `vars` | A tidyselect specification (unevaluated) that *must* contain the special placeholder `i`, either as the symbol `i` or inside a string like `"…{i}…"`. For each value of `i` in `tiers`, that placeholder will be substituted and the resulting call used as the right‐hand side of a formula. |

## Value

A list of two‐sided formulas, each of class `"tier_bundle"`. You can pass this list directly to `tier()` (which will expand it automatically).

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# generate a bundle of tier formulas using a pattern with {i}
# here we create: 1 ~ matches("^child_x1$"), 2 ~ matches("^child_x2$")
data(tpc_example)

kn <- knowledge(
  tpc_example,
  tier(seq_tiers(1:2, matches("^child_x{i}$")))
)
print(kn)
#> <Knowledge: 2 tiers | 6 vars>
#>   tier(1): child_x1
#>   tier(2): child_x2
#>   vars: oldage_x5, oldage_x6, youth_x3, youth_x4
```
