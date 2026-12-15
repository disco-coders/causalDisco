# BOSS-FCI Algorithm for Causal Discovery

Source: [`R/boss-fci.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/boss-fci.R)

## Description

Run the Best Order Score Search Fast Causal Inference algorithm for causal discovery using one of several engines.

## Usage

``` r
boss_fci(engine = "tetrad", score, test, alpha = 0.05, ...)
```

## Arguments

[TABLE]

## Details

For specific details on the supported scores, and parameters for each engine, see:

- [TetradDiscovery](TetradDiscovery.llms.md) for Tetrad.

## Recommendation

While it is possible to call the function returned directly with a data frame, we recommend using [`disco()`](disco.llms.md). This provides a consistent interface and handles knowledge integration.

## Value

A function that takes a single argument `data` (a data frame). When called, this function returns a list containing:

- `knowledge` A `Knowledge` object with the background knowledge used in the causal discovery algorithm. See [`knowledge()`](knowledge.llms.md) for how to construct it.

- `caugi` A [`caugi::caugi`](https://caugi.org/reference/caugi.html) object representing the learned causal graph. This graph is a PAG (Partial Ancestral Graph), but since PAGs are not yet natively supported in caugi, it is currently stored with class `UNKNOWN`.

## References

Ramsej, J., Andrews, B., Sprites, P. (2025). Efficient Latent Variable Causal Discovery: Combining Score Search and Targeted Testing. <https://doi.org/10.48550/arXiv.2510.04263>.

## See Also

Other causal discovery algorithms: [`boss()`](boss.llms.md), [`fci()`](fci.llms.md), [`ges()`](ges.llms.md), [`gfci()`](gfci.llms.md), [`grasp()`](grasp.llms.md), [`grasp_fci()`](grasp_fci.llms.md), [`gs()`](gs.llms.md), [`iamb-family`](iamb-family.llms.md), [`pc()`](pc.llms.md), [`rfci()`](rfci.llms.md), [`sp_fci()`](sp_fci.llms.md), [`tfci()`](tfci.llms.md), [`tges()`](tges.llms.md), [`tpc()`](tpc.llms.md)

## Examples

``` r
data(tpc_example)

# Recommended path using disco()
boss_fci_tetrad <- boss_fci(
  engine = "tetrad",
  score = "sem_bic",
  test = "fisher_z"
)
disco(tpc_example, boss_fci_tetrad)
#> <Disco PAG: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o-oyouth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

# or using boss_fci_tetrad directly
boss_fci_tetrad(tpc_example)
#> <Disco UNKNOWN: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o-oyouth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

#### With tier knowledge ####
kn <- knowledge(
  tpc_example,
  tier(
    child ~ tidyselect::starts_with("child"),
    youth ~ tidyselect::starts_with("youth"),
    oldage ~ tidyselect::starts_with("oldage")
  )
)

# Recommended path using disco()
boss_fci_tetrad <- boss_fci(
  engine = "tetrad",
  score = "sem_bic",
  test = "fisher_z"
)
disco(tpc_example, boss_fci_tetrad, knowledge = kn)
#> <Disco PAG: 6 nodes | 6 edges | Knowledge: 3 tiers>
#> Learned graph:
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6
#> Knowledge:
#>   tier(child): child_x1, child_x2
#>   tier(youth): youth_x3, youth_x4
#>   tier(oldage): oldage_x5, oldage_x6

# or using boss_fci_tetrad directly
boss_fci_tetrad <- boss_fci_tetrad |> set_knowledge(kn)
boss_fci_tetrad(tpc_example)
#> <Disco UNKNOWN: 6 nodes | 6 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: child_x2o-ochild_x1, child_x2o->oldage_x5, child_x2o->youth_x4
#>          oldage_x5-->oldage_x6, youth_x3o->oldage_x5, youth_x4-->oldage_x6

# With all algorithm arguments specified
boss_fci_tetrad <- boss_fci(
  engine = "tetrad",
  score = "poisson_prior",
  test = "rank_independence",
  depth = 3,
  max_disc_path_length = 5,
  use_bes = FALSE,
  use_heuristic = FALSE,
  complete_rule_set_used = FALSE,
  guarantee_pag = TRUE,
  num_starts = 2,
  num_threads = 1,
  exclude_selection_bias = FALSE
)
disco(tpc_example, boss_fci_tetrad)
#> Warning: `guarantee_pag` in `boss_fci()` is ignored by Tetrad >= 8.0.0, which no longer
#> supports it.
#> <Disco PAG: 6 nodes | 1 edges>
#>   nodes: child_x2, child_x1, youth_x4, youth_x3, oldage_x6, oldage_x5
#>   edges: oldage_x6o-ooldage_x5
```
