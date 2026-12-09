# Tetrad 8.0.0: candidates to add

Algorithms, tests, scores and parameters that are new in Tetrad 8.0.0 and might
be worth wrapping in causalDisco, and which of them are added. Anything added
should only be offered when `tetrad_v8_or_later()` is `TRUE` (see
`R/tetrad-version.R`), so causalDisco keeps working with Tetrad 7.6.10.

"Knowledge" means the Tetrad wrapper implements `AcceptsKnowledge`.
"Experimental" means Tetrad marks it `@Experimental`.

See the [release notes](https://github.com/cmu-phil/tetrad/releases/tag/v8.0.0)
(item numbers below refer to its "New features" list).

## Algorithms

### Good candidates

- `BFCI` (`oracle/pag/Bfci`, score + test, knowledge, experimental). The
  consolidated Star-FCI algorithm; `boss_fci()` already runs it in Tetrad 8
  (`BossFci` is a stub delegating to `Bfci`). Could become `bfci()`, or
  `boss_fci()` could switch to the `Bfci` class directly. Extra parameter:
  `lvHeuristicOnly`. (Items 83, 85.)
- `CD-NOD-BOSS` (`oracle/cpdag/CdnodBoss`, score + test, knowledge). CD-NOD for
  nonstationary / heterogeneous data, using BOSS. Was already listed as
  "Implement" in `tetrad-algs.md`. Needs a context/domain variable. (Item 37.)
- `FLOP` (`oracle/cpdag/Flop`, no knowledge). BOSS-like permutation search with
  ILS restarts. (Item 54.)
- `LiNGAM` and `LiNG-D` (`continuous/dag/Lingam`, `LingD`, no knowledge). The
  new names for ICA-LiNGAM and ICA-LiNG-D; `IcaLingam` and `IcaLingD` are now
  stubs that delegate to them. If those are ever exposed, use the new classes on
  Tetrad 8. (Item 88.)

### Maybe later (experimental or niche)

- `FCIT-ZM`, `FCIT-SL` (`oracle/pag/FcitZm`, `FcitSl`, score + test, knowledge,
  experimental). FCIT variants. FCIT itself is not exposed yet (`set_fcit_alg()`
  exists but is undocumented). (Item 30.)
- `GMAS` (`oracle/pag/Gmas`, score, knowledge, experimental). Successor of
  LV-BOSS. (Item 72.)
- `BOSS-CCD` (`oracle/pag/BossCcd`, score + test, knowledge, experimental).
  Cyclic discovery; output is a cyclic PAG, like `ccd`. (Item 52.)
- `BOSS-TopK` (`oracle/cpdag/BossTopK`, score, knowledge, experimental). (Item
  36.)
- `PC-AR` (`oracle/cpdag/PcAr`, test, knowledge, experimental). (Item 36.)
- `CPW` / Cyclic Pairwise (`oracle/pag/Cpw`, test, no knowledge, experimental).
- `ICD` (`oracle/pag/Icd`, test, knowledge). Not registered in the Tetrad
  interface; release notes say its possible-collider rule needed fixes. (Items
  33, bug fix 109.)

### Probably not (need different inputs or outputs)

- `ION` (`multi/Ion`), `FASK-Pool` (`multi/FaskPool`), IMaGES-FGES
  (`multi/ImagesFges`): take several datasets. Could be interesting for multiple
  imputation, but `disco()` takes one dataset. (Items 46, 78, 89.)
- `RLCD` (`other/Rlcd`), `Trek-MIMIC` (`oracle/cpdag/TrekMimic`): search for
  structure over latent variables, so the output contains latent nodes. (Items
  21, 79, 80.)

## Independence tests

Added: `"ffci"` (`FfCi`), `"gcm"` (`Gcm`), `"basis_expanded_gcm"`
(`BasisExpandedGcm`) and `"trff_lr"` (`TRffLrTest`).

Not added:

- `Cord` - documented in the manual (bug fix 68), but looks unfinished: the
  wrapper lists `cordEngine` but never reads it (always engine 3, of 5 "engine
  versions"), and its fallback defaults (`cordSymmetric = true`,
  `cordSeed = -1`) disagree with `ParamDescriptions` (`false`, `50`). It also
  reads its alpha from `alphaDefault0.05`, not `alpha`. Revisit once settled.
- `StratifiedRank` - rank test pooled over regimes. (Item 81.) Needs a domain
  column, which Tetrad removes from the variables, so the output graph has one
  node fewer than the data. Would need special handling in `disco()`.
- `FfCiContinuous` - hidden from Tetrad's interface; `FfCi` covers continuous
  data.
- `ClKciPython`, `ClRcitPython`, `ClFisherZPython` - call causal-learn through
  Python. Probably not: need a Python environment.

## Scores

Added: `"ffml"` (`FfMl`), `"kernel_marginal_likelihood"`
(`KernelMarginalLikelihoodScore`, experimental), `"trff_bic"` (`TRffBicScore`),
`"bge"` (`BgeScore`), `"degenerate_gaussian_bge"` (`DegenerateGaussianBgeScore`)
and `"basis_function_bge"` (`BasisFunctionBgeScore`).

Not added (all hidden from Tetrad's interface):

- `FfMlContinuous`; `FfMl` covers continuous data.
- `KcvBicScore`, `RffBicScore` - general BIC scores for additive-noise DAG
  search (not for FGES/CPDAG output). (Item 6.)
- `HeavyTailSemBicScore`, `HuangMarginalLikelihoodScore`,
  `BasisFunctionBicScoreTabular`.

## New parameters for already wrapped methods

Not added yet. Already added: the Star-FCI arguments (`correctness`,
`imap_alpha`, `do_possible_dsep`, `max_possible_dsep_path_length`), `pc()`'s
`order_refinement`/`refinement_alpha`, `boss()`'s `use_ils_restarts`, `sp`'s
`output_cpdag`, the `"conditional_gaussian"` score's `min_sample_size_per_cell`,
and the `"fisher_z"` test's `shrinkage_mode` / `regularization_lambda` and
`"kci"` test's `epsilon`.

- `missingDataPolicy` (and `missingEssMode`, `missingEm*`) on almost every test
  and score: how missing values are handled ("default", "fail", "listwise",
  "testwise", "em", "pairwise", "mi"). Default "default" keeps the old
  behaviour. Might be worth exposing once, at the `disco()` / engine level,
  rather than per test. (Items 25, 93.)
- `adaptiveBasisSelection` (basis-function tests and scores),
  `basisRankTransform` (`basis_function_bic` score).
- `effectiveSampleSize`: read by most tests and scores (in both Tetrad versions:
  `fisher_z`, `chi_square`, `degenerate_gaussian`, `sem_bic`, `ebic`, `gic`,
  `poisson_prior`, `zhang_shen_bound`, `rank_bic`, `basis_function_blocks` test
  and score; only in 8.0.0: `basis_function_lrt`, `conditional_gaussian` test
  and score). Default -1 = actual sample size. Like the missing-data policy,
  probably best exposed once rather than per test/score.
- `scoreTestCalibratedPValues` (`sem_bic` test). (Item 66.)
- FCIT: `rbRadius`, `recursiveDepth`, `testTimeout`, `graspUseRaskuttiUhler`.
- `cfci`, `ccd` (not exposed): `guaranteePag`, `fdrQ`, `stableFas`, equivalence
  removal options.
- `logFinalOrientations` (Star-FCI, FCIT): logging only.

## Things noticed but not changed

- Tetrad 8.0.0 changed some defaults, but causalDisco passes its own defaults
  explicitly, so results do not change: `excludeSelectionBias` (now `true` in
  Tetrad, `FALSE` in causalDisco), `applyR1` (`false` vs `TRUE` in `ccd`),
  `faskLeftRightRule` (2 vs 1), `colliderOrientationStyle` (1 = sepsets vs
  `"max_p"`). Switching to Tetrad's defaults would be a breaking change.
- Tetrad bug, still present on `development`: the score-based FCI variants
  (`gfci`, `grasp_fci`, `sp_fci`, `boss_fci`, all `StarFci` in 8.0.0) can drop
  required edges. `StarFci.tryRemoveEdge()` and `saturatingRemoval()` remove an
  edge whenever a separating set is found, without the `knowledge.isRequired()`
  check `Fci` has. Repro: `tpc_example`, knowledge `child_x1 %-->% youth_x3`,
  `gfci(test = "fisher_z", score = "sem_bic")`. causalDisco warns
  (`R/alg-bugs.R`) and the "required works" tests are skipped; remove both once
  fixed upstream.
- In Tetrad 8.0.0, `boss_fci` uses all available processors regardless of
  `num_threads`.
- `boss_fci` in Tetrad 7.6.10 reads `seed`, which causalDisco does not expose
  (Tetrad 8.0.0 does not read it).
- Unexposed algorithms (`fcit`, `cfci`, `ccd`, `fask`) have Tetrad parameters
  causalDisco does not set; see "New parameters" above.
