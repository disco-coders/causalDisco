# Set Background Knowledge to Disco Method

Source: [`R/disco-method.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/disco-method.R)

## Description

Set Background Knowledge to Disco Method

## Usage

``` r
set_knowledge(method, knowledge)

## S3 method for class 'disco_method'
set_knowledge(method, knowledge)
```

## Arguments

|             |                                                  |
|-------------|--------------------------------------------------|
| `method`    | A `"disco_method"` function.                     |
| `knowledge` | A `Knowledge` object appropriate for the engine. |

## See Also

Other knowledge helpers: [`+.Knowledge()`](plus-.Knowledge.llms.md), [`add_exogenous()`](add_exogenous.llms.md), [`add_tier()`](add_tier.llms.md), [`add_to_tier()`](add_to_tier.llms.md), [`add_vars()`](add_vars.llms.md), [`as_bnlearn_knowledge()`](as_bnlearn_knowledge.llms.md), [`as_pcalg_constraints()`](as_pcalg_constraints.llms.md), [`as_tetrad_knowledge()`](as_tetrad_knowledge.llms.md), [`convert_tiers_to_forbidden()`](convert_tiers_to_forbidden.llms.md), [`deparse_knowledge()`](deparse_knowledge.llms.md), [`forbid_edge()`](forbid_edge.llms.md), [`get_tiers()`](get_tiers.llms.md), [`knowledge()`](knowledge.llms.md), [`knowledge_to_caugi()`](knowledge_to_caugi.llms.md), [`remove_edge()`](remove_edge.llms.md), [`remove_tiers()`](remove_tiers.llms.md), [`remove_vars()`](remove_vars.llms.md), [`reorder_tiers()`](reorder_tiers.llms.md), [`reposition_tier()`](reposition_tier.llms.md), [`require_edge()`](require_edge.llms.md), [`seq_tiers()`](seq_tiers.llms.md), [`set_max_lag()`](set_max_lag.llms.md), [`unfreeze()`](unfreeze.llms.md)
