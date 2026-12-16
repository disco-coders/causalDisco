# GRaSP-FCI Algorithm for Causal Discovery

Source: [`R/grasp-fci.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/grasp-fci.R)

## Description

Run the Greedy Relaxations of the Sparsest Permutation Fast Causal Inference algorithm for causal discovery using one of several engines.

## Usage

``` r
grasp_fci(engine = "tetrad", score, test, alpha = 0.05, ...)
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

Other causal discovery algorithms: [`boss()`](boss.llms.md), [`boss_fci()`](boss_fci.llms.md), [`fci()`](fci.llms.md), [`ges()`](ges.llms.md), [`gfci()`](gfci.llms.md), [`grasp()`](grasp.llms.md), [`gs()`](gs.llms.md), [`iamb-family`](iamb-family.llms.md), [`pc()`](pc.llms.md), [`rfci()`](rfci.llms.md), [`sp_fci()`](sp_fci.llms.md), [`tfci()`](tfci.llms.md), [`tges()`](tges.llms.md), [`tpc()`](tpc.llms.md)

## Examples

``` r
data(tpc_example)

# Recommended path using disco()
grasp_fci_tetrad <- grasp_fci(
  engine = "tetrad",
  test = "fisher_z",
  score = "sem_bic",
  alpha = 0.05
)
disco(tpc_example, grasp_fci_tetrad)

# or using grasp_fci_tetrad directly
grasp_fci_tetrad(tpc_example)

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
grasp_fci_tetrad <- grasp_fci(
  engine = "tetrad",
  test = "fisher_z",
  score = "sem_bic",
  alpha = 0.05
)
disco(tpc_example, grasp_fci_tetrad, knowledge = kn)

# or using grasp_fci_tetrad directly
grasp_fci_tetrad <- grasp_fci_tetrad |> set_knowledge(kn)
grasp_fci_tetrad(tpc_example)

# With all algorithm arguments specified
grasp_fci_tetrad <- grasp_fci(
  engine = "tetrad",
  test = "poisson_prior",
  score = "rank_bic",
  alpha = 0.05,
  depth = 3,
  max_disc_path_length = 5,
  singular_depth = 2,
  nonsingular_depth = 2,
  ordered_alg = TRUE,
  raskutti_uhler = TRUE,
  use_data_order = FALSE,
  num_starts = 3,
  guarantee_pag = TRUE,
  use_score = TRUE,
  use_heuristic = FALSE,
  exclude_selection_bias = FALSE,
  seed = 1405
)
disco(tpc_example, grasp_fci_tetrad)
```
