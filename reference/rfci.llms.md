# RFCI Algorithm for Causal Discovery

Source: [`R/rfci.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/rfci.R)

## Description

Run the Really Fast Causal Inference algorithm for causal discovery using one of several engines.

## Usage

``` r
rfci(engine = c("tetrad", "pcalg"), test, alpha = 0.05, ...)
```

## Arguments

[TABLE]

## Details

For specific details on the supported tests and parameters for each engine, see:

- [TetradDiscovery](TetradDiscovery.llms.md) for Tetrad,

- [PcalgDiscovery](PcalgDiscovery.llms.md) for pcalg.

## Recommendation

While it is possible to call the function returned directly with a data frame, we recommend using [`disco()`](disco.llms.md). This provides a consistent interface and handles knowledge integration.

## Value

A function that takes a single argument `data` (a data frame). When called, this function returns a list containing:

- `knowledge` A `Knowledge` object with the background knowledge used in the causal discovery algorithm. See [`knowledge()`](knowledge.llms.md) for how to construct it.

- `caugi` A [`caugi::caugi`](https://caugi.org/reference/caugi.html) object representing the learned causal graph. This graph is an RFCI-PAG (RFCI Partial Ancestral Graph), but since RFCI-PAGs are not yet natively supported in caugi, it is currently stored with class `UNKNOWN`.

Please see the definition 3.2 of the paper referenced for definition of an RFCI-PAG, and it’s differences from a standard PAG.

## References

Colombo, D., Maathuis, M. H., Kalisch, M., & Richardson, T. S. (2012). Learning high-dimensional directed acyclic graphs with latent and selection variables. The Annals of Statistics, 294-321.

## See Also

Other causal discovery algorithms: [`boss()`](boss.llms.md), [`boss_fci()`](boss_fci.llms.md), [`fci()`](fci.llms.md), [`ges()`](ges.llms.md), [`gfci()`](gfci.llms.md), [`grasp()`](grasp.llms.md), [`grasp_fci()`](grasp_fci.llms.md), [`gs()`](gs.llms.md), [`iamb-family`](iamb-family.llms.md), [`pc()`](pc.llms.md), [`sp_fci()`](sp_fci.llms.md), [`tfci()`](tfci.llms.md), [`tges()`](tges.llms.md), [`tpc()`](tpc.llms.md)

## Examples

``` r
data(tpc_example)

# Recommended path using disco()
rfci_pcalg <- rfci(engine = "pcalg", test = "fisher_z", alpha = 0.05)
disco(tpc_example, rfci_pcalg)
#> <Disco RFCI-PAG: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o-oyouth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

# or using rfci_pcalg directly
rfci_pcalg(tpc_example)
#> <Disco UNKNOWN: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o-oyouth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

# With all algorithm arguments specified
rfci_pcalg <- rfci(
  engine = "pcalg",
  test = "fisher_z",
  alpha = 0.05,
  skel.method = "original",
  fixedGaps = NULL,
  fixedEdges = NULL,
  NAdelete = FALSE,
  m.max = 10,
  rules = c(rep(TRUE, 9), FALSE),
  conservative = TRUE,
  maj.rule = FALSE,
  numCores = 1,
  verbose = FALSE
)
disco(tpc_example, rfci_pcalg)
#> <Disco RFCI-PAG: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o-oyouth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

#### Using tetrad engine with tier knowledge ####
# Requires Tetrad to be installed
if (verify_tetrad()$installed && verify_tetrad()$java_ok) {
  kn <- knowledge(
    tpc_example,
    tier(
      child ~ tidyselect::starts_with("child"),
      youth ~ tidyselect::starts_with("youth"),
      oldage ~ tidyselect::starts_with("oldage")
    )
  )

  # Recommended path using disco()
  rfci_tetrad <- rfci(engine = "tetrad", test = "fisher_z", alpha = 0.05)
  disco(tpc_example, rfci_tetrad, knowledge = kn)

  # or using rfci_tetrad directly
  rfci_tetrad <- rfci_tetrad |> set_knowledge(kn)
  rfci_tetrad(tpc_example)
}
#> <Disco UNKNOWN: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

# With all algorithm arguments specified
if (verify_tetrad()$installed && verify_tetrad()$java_ok) {
  rfci_tetrad <- rfci(
    engine = "tetrad",
    test = "fisher_z",
    alpha = 0.05,
    depth = 10,
    max_disc_path_length = 2,
    exclude_selection_bias = FALSE,
    fdr_q = 0.05
  )
  disco(tpc_example, rfci_tetrad)
}
#> <Disco RFCI-PAG: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x6<->oldage_x5, youth_x3o->oldage_x5, youth_x4<->oldage_x6
```
