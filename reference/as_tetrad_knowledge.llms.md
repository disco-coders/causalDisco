# Convert Knowledge to Tetrad Knowledge

Source: [`R/knowledge-conversions.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/knowledge-conversions.R)

## Description

Converts a `Knowledge` object to a Tetrad `edu.cmu.tetrad.data.Knowledge`. This requires `rJava`. This is used internally, when setting knowledge with [`set_knowledge()`](set_knowledge.llms.md) for methods using the Tetrad engine. [`set_knowledge()`](set_knowledge.llms.md) is used internally, when using the [`disco()`](disco.llms.md) function with knowledge given.

## Usage

``` r
as_tetrad_knowledge(kn)
```

## Arguments

|      |                       |
|------|-----------------------|
| `kn` | A `Knowledge` object. |

## Value

A Java `edu.cmu.tetrad.data.Knowledge` object.

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_knowledge()`](set_knowledge.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)

## Examples

``` r
# convert to Tetrad Knowledge via rJava
data(tpc_example)

kn <- knowledge(
  head(tpc_example),
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    oldage ~ starts_with("old")
  ),
  child_x1 %-->% youth_x3
)

jk <- try(as_tetrad_knowledge(kn)) # will run only if rJava/JVM available
try(print(jk)) # prints a Java reference if successful
#> [1] "Java-Object{/knowledge\naddtemporal\n\n1  child_x1 child_x2\n2  youth_x3 youth_x4\n3  oldage_x5 oldage_x6\n\nforbiddirect\n\nrequiredirect\nchild_x1 youth_x3}"
```
