# Add Exogenous Variables to Knowledge

Source: [`R/knowledge-verbs.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-verbs.R)

## Description

Adds variables that cannot have incoming edges (exogenous nodes). Every possible incoming edge to these nodes is automatically forbidden. This is equivalent to writing `forbidden(everything() ~ vars)`.

## Usage

``` r
add_exogenous(kn, vars)

add_exo(kn, vars)
```

## Arguments

|        |                                                            |
|--------|------------------------------------------------------------|
| `kn`   | A `Knowledge` object.                                      |
| `vars` | Tidyselect specification or character vector of variables. |

## Value

Updated `Knowledge` object.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
data(tpc_example)

# create Knowledge object using verbs
kn1 <- knowledge() |>
  add_vars(names(tpc_example)) |>
  add_tier(child) |>
  add_tier(old, after = child) |>
  add_tier(youth, before = old) |>
  add_to_tier(child ~ starts_with("child")) |>
  add_to_tier(youth ~ starts_with("youth")) |>
  add_to_tier(old ~ starts_with("oldage")) |>
  require_edge(child_x1 ~ youth_x3) |>
  forbid_edge(child_x2 ~ youth_x4) |>
  add_exogenous(child_x1) # synonym: add_exo()

# set kn1 to frozen
# (meaning you cannot add variables to the Knowledge object anymore)
# this is to get a true on the identical check
kn1$frozen <- TRUE

# create identical Knowledge object using DSL
kn2 <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("oldage")
  ),
  child_x1 %-->% youth_x3,
  child_x2 %!-->% youth_x4,
  exo(child_x1) # synonym: exogenous()
)

print(identical(kn1, kn2))
#> [1] TRUE

# cannot require an edge against tier direction
try(
  kn1 |> require_edge(oldage_x6 ~ child_x1)
)
#> Error : Edge(s) violate tier ordering:
#> • oldage_x6 --> child_x1

# cannot forbid and require same edge
try(
  kn1 |> forbid_edge(child_x1 ~ youth_x3)
)
#> Error : Edge(s) appear as both forbidden and required:
#> • child_x1 --> youth_x3
```
