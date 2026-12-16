# SP-FCI Algorithm for Causal Discovery

Source: [`R/sp-fci.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/sp-fci.R)

## Description

Run the Sparsest Permutation–based Fast Causal Inference algorithm for causal discovery using one of several engines. Can be computationally intensive.

## Usage

``` r
sp_fci(engine = "tetrad", score, test, alpha = 0.05, ...)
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

## See Also

Other causal discovery algorithms: [`boss()`](boss.llms.md), [`boss_fci()`](boss_fci.llms.md), [`fci()`](fci.llms.md), [`ges()`](ges.llms.md), [`gfci()`](gfci.llms.md), [`grasp()`](grasp.llms.md), [`grasp_fci()`](grasp_fci.llms.md), [`gs()`](gs.llms.md), [`iamb-family`](iamb-family.llms.md), [`pc()`](pc.llms.md), [`rfci()`](rfci.llms.md), [`tfci()`](tfci.llms.md), [`tges()`](tges.llms.md), [`tpc()`](tpc.llms.md)

## Examples

``` r
data(num_data)

# Recommended path using disco()
sp_fci_tetrad <- sp_fci(
  engine = "tetrad",
  score = "sem_bic",
  test = "fisher_z"
)
disco(tpc_example, sp_fci_tetrad)

# or using sp_fci_tetrad directly
sp_fci_tetrad(tpc_example)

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
sp_fci_tetrad <- sp_fci(
  engine = "tetrad",
  score = "sem_bic",
  test = "fisher_z"
)
disco(tpc_example, sp_fci_tetrad, knowledge = kn)

# or using sp_fci_tetrad directly
sp_fci_tetrad <- sp_fci_tetrad |> set_knowledge(kn)
sp_fci_tetrad(tpc_example)

# With all algorithm arguments specified
sp_fci_tetrad <- sp_fci(
  engine = "tetrad",
  score = "poisson_prior",
  test = "rank_independence",
  max_disc_path_length = 5,
  use_heuristic = FALSE,
  complete_rule_set_used = FALSE,
  guarantee_pag = TRUE,
  exclude_selection_bias = FALSE,
  verbose = FALSE
)
disco(num_data, sp_fci_tetrad)
```
