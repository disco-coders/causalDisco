# Merge Knowledge Objects

Source: [`R/knowledge-manipulation.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-manipulation.R)

## Description

Merge Knowledge Objects

## Usage

``` r
## S3 method for class 'Knowledge'
kn1 + kn2
```

## Arguments

|       |                             |
|-------|-----------------------------|
| `kn1` | A `Knowledge` object.       |
| `kn2` | Another `Knowledge` object. |

## See Also

Other knowledge helpers: [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# Create two Knowledge objects
kn1 <- knowledge(
  tier(
    1 ~ V1,
    2 ~ V2
  ),
  V1 %-->% V2
)

kn2 <- knowledge(
  tier(3 ~ V3),
  V2 %!-->% V3
)

kn_merged <- kn1 + kn2

# Error paths
# Merging with conflicting tier information

kn1 <- knowledge(
  tier(
    1 ~ V1,
    2 ~ V2
  )
)

kn2 <- knowledge(
  tier(3 ~ V2)
)

try(kn1 + kn2)
#> Error : Tier conflict detected for 1 variable:
#> • V2: kn1: 2, kn2: 3

kn2 <- knowledge(
  tier(1 ~ V1 + V2)
)

try(kn1 + kn2)
#> Error : Tier conflict detected for 1 variable:
#> • V2: kn1: 2, kn2: 1

# Required / forbidden violations

kn1 <- knowledge(
  V1 %!-->% V2
)

kn2 <- knowledge(
  V1 %-->% V2
)

try(kn1 + kn2)
#> Error : Edge(s) appear as both forbidden and required:
#> • V1 --> V2
```
