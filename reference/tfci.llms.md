# TFCI Algorithm for Causal Discovery

Source: [`R/tfci.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/tfci.R)

## Description

Run the temporal FCI algorithm for causal discovery using causalDisco.

## Usage

``` r
tfci(engine = c("causalDisco"), test, alpha = 0.05, ...)
```

## Arguments

[TABLE]

## Details

For specific details on the supported tests, see [CausalDiscoDiscovery](CausalDiscoDiscovery.llms.md). For additional parameters passed via `...`, see [`tfci_run()`](tfci_run.llms.md).

## Recommendation

While it is possible to call the function returned directly with a data frame, we recommend using [`disco()`](disco.llms.md). This provides a consistent interface and handles knowledge integration.

## Value

A function that takes a single argument `data` (a data frame). When called, this function returns a list containing:

- `knowledge` A `Knowledge` object with the background knowledge used in the causal discovery algorithm. See [`knowledge()`](knowledge.llms.md) for how to construct it.

- `caugi` A [`caugi::caugi`](https://caugi.org/reference/caugi.html) object representing the learned causal graph. This graph is a PAG (Partial Ancestral Graph), but since PAGs are not yet natively supported in caugi, it is currently stored with class `UNKNOWN`.

## See Also

Other causal discovery algorithms: [`boss()`](boss.llms.md), [`boss_fci()`](boss_fci.llms.md), [`fci()`](fci.llms.md), [`ges()`](ges.llms.md), [`gfci()`](gfci.llms.md), [`grasp()`](grasp.llms.md), [`grasp_fci()`](grasp_fci.llms.md), [`gs()`](gs.llms.md), [`iamb-family`](iamb-family.llms.md), [`pc()`](pc.llms.md), [`rfci()`](rfci.llms.md), [`sp_fci()`](sp_fci.llms.md), [`tges()`](tges.llms.md), [`tpc()`](tpc.llms.md)

## Examples

``` r
data(tpc_example)

kn <- knowledge(
  tpc_example,
  tier(
    child ~ tidyselect::starts_with("child"),
    youth ~ tidyselect::starts_with("youth"),
    oldage ~ tidyselect::starts_with("oldage")
  )
)

# Recommended path using disco()
my_tfci <- tfci(engine = "causalDisco", test = "fisher_z", alpha = 0.05)

disco(tpc_example, my_tfci, knowledge = kn)
#> <Disco PAG: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6

# or using my_tfci directly
my_tfci <- my_tfci |> set_knowledge(kn)
my_tfci(tpc_example)
#> <Disco UNKNOWN: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6

# Also possible: using tfci_run()
tfci_run(tpc_example, test = cor_test, knowledge = kn)
#> <Disco UNKNOWN: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6
```
