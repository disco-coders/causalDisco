# R6 Interface to Tetrad Search Algorithms

Source: [`R/tetrad-discovery.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/tetrad-discovery.R)

## Description

High-level wrapper around the Java-based Tetrad causal-discovery library. The class lets you choose independence tests, scores, and search algorithms from Tetrad, run them on an R data set, and retrieve the resulting graph or statistics.

## Public fields

`data`  
Java object that stores the (possibly converted) data set used by Tetrad.

`rdata`  
Original **R** `data.frame` supplied by the user.

`score`  
Java object holding the scoring function selected with `set_score()`. Supply one of the method strings for `set_score()`. Recognised values are:

**Continuous - Gaussian**

- `"ebic"` - Extended BIC score.

- `"gic"` - Generalized Information Criterion (GIC) score.

- `"poisson_prior"` - Poisson prior score.

- `"rank_bic"` - Rank-based BIC score.

- `"sem_bic"` - SEM BIC score.

- `"zhang_shen_bound"` - Zhang and Shen bound score.

- `"bge"` - BGe (Bayesian Gaussian equivalent) score. Requires Tetrad \>= 8.0.0.

**Discrete - categorical**

- `"bdeu"` - Bayes Dirichlet Equivalent score with uniform priors.

- `"discrete_bic"` - BIC score for discrete data.

**Mixed Discrete/Gaussian**

- `"basis_function_bic"` - BIC score for basis-function models. This is a generalization of the Degenerate Gaussian score.

- `"basis_function_blocks_bic"` - BIC score for mixed data using basis-function models.

- `"basis_function_sem_bic"` - SEM BIC score for basis-function models.

- `"conditional_gaussian"` - Conditional Gaussian BIC score.

- `"degenerate_gaussian"` - Degenerate Gaussian BIC score.

- `"mag_degenerate_gaussian_bic"` - MAG Degenerate Gaussian BIC Score.

- `"basis_function_bge"` - BGe score for basis-function models. Requires Tetrad \>= 8.0.0.

- `"degenerate_gaussian_bge"` - Degenerate Gaussian BGe score. Requires Tetrad \>= 8.0.0.

`test`  
Java object holding the independence test selected with `set_test()`. Supply one of the method strings for `set_test()`. Recognised values are:

**Continuous - Gaussian**

- `"fisher_z"` - Fisher $Z$ (partial correlation) test.

- `"poisson_prior"` - Poisson prior test.

- `"rank_independence"` - Rank-based independence test.

- `"sem_bic"` - SEM BIC test.

- `"gcm"` - Generalized Covariance Measure (GCM) test. Requires Tetrad \>= 8.0.0.

**Discrete - categorical**

- `"chi_square"` - chi-squared test

- `"g_square"` - likelihood-ratio $G^2$ test.

- `"probabilistic"` - Uses BCInference by Cooper and Bui to calculate probabilistic conditional independence judgments.

**General**

- `"gin"` - Generalized Independence Noise test.

- `"kci"` - Kernel Conditional Independence Test (KCI) by Kun Zhang.

- `"rcit"` - Randomized Conditional Independence Test (RCIT).

- `"ffci"` - Fourier features conditional independence test (FFCI), also for mixed data. Requires Tetrad \>= 8.0.0.

- `"trff_lr"` - Robust (Student-t) random Fourier features likelihood-ratio test (TRFF), also for mixed data. Requires Tetrad \>= 8.0.0.

**Mixed Discrete/Gaussian**

- `"basis_function_blocks"` - Basis-function blocks test.

- `"basis_function_lrt"` - basis-function likelihood-ratio.

- `"conditional_gaussian"` - Conditional Gaussian test as a likelihood ratio test.

- `"degenerate_gaussian"` - Degenerate Gaussian test as a likelihood ratio test.

`alg`  
Java object representing the search algorithm. Supply one of the method strings for `set_alg()`. Recognised values are:

**Constraint-based**

- `"fci"` - FCI algorithm. See [`fci()`](fci.llms.md).

- `"pc"` - Peter-Clark (PC) algorithm. See [`pc()`](pc.llms.md).

- `"rfci"` - Restricted FCI algorithm. See [`rfci()`](rfci.llms.md).

**Hybrid**

- `"boss_fci"` - BOSS-FCI algorithm. See [`boss_fci()`](boss_fci.llms.md).

- `"gfci"` - GFCI algorithm. See [`gfci()`](gfci.llms.md).

- `"grasp_fci"` - GRaSP-FCI algorithm. See [`grasp_fci()`](grasp_fci.llms.md).

- `"sp_fci"` - Sparsest Permutation using FCI. See [`sp_fci()`](sp_fci.llms.md).

**Score-based**

- `"boss"` - BOSS algorithm. See [`boss()`](boss.llms.md).

- `"ges" ("fges")` - (Fast) Greedy Equivalence Search (GES) algorithm. See [`ges()`](ges.llms.md).

- `"grasp"` - GRaSP (Greedy Relations of Sparsest Permutation) algorithm. See [`grasp()`](grasp.llms.md).

`mc_test`  
Java independence-test object used by the Markov checker.

`java`  
Java object returned by the search (typically a graph).

`result`  
Convenience alias for `java`; may store additional metadata depending on the search type.

`knowledge`  
Java `Knowledge` object carrying background constraints (required/forbidden edges).

`params`  
Java `Parameters` object holding algorithm settings.

`bootstrap_graphs`  
Java `List` of graphs produced by bootstrap resampling, if that feature was requested.

`mc_ind_results`  
Java `List` with Markov-checker test results.

## Methods

#### Public methods

- [`TetradDiscovery$new()`](#method-TetradDiscovery-initialize)

- [`TetradDiscovery$set_test()`](#method-TetradDiscovery-set_test)

- [`TetradDiscovery$set_score()`](#method-TetradDiscovery-set_score)

- [`TetradDiscovery$set_alg()`](#method-TetradDiscovery-set_alg)

- [`TetradDiscovery$set_knowledge()`](#method-TetradDiscovery-set_knowledge)

- [`TetradDiscovery$set_params()`](#method-TetradDiscovery-set_params)

- [`TetradDiscovery$get_parameters_for_function()`](#method-TetradDiscovery-get_parameters_for_function)

- [`TetradDiscovery$run_search()`](#method-TetradDiscovery-run_search)

- [`TetradDiscovery$set_bootstrapping()`](#method-TetradDiscovery-set_bootstrapping)

- [`TetradDiscovery$set_data()`](#method-TetradDiscovery-set_data)

- [`TetradDiscovery$set_verbose()`](#method-TetradDiscovery-set_verbose)

- [`TetradDiscovery$set_time_lag()`](#method-TetradDiscovery-set_time_lag)

- [`TetradDiscovery$get_data()`](#method-TetradDiscovery-get_data)

- [`TetradDiscovery$get_knowledge()`](#method-TetradDiscovery-get_knowledge)

- [`TetradDiscovery$get_java()`](#method-TetradDiscovery-get_java)

- [`TetradDiscovery$get_string()`](#method-TetradDiscovery-get_string)

- [`TetradDiscovery$get_dot()`](#method-TetradDiscovery-get_dot)

- [`TetradDiscovery$get_amat()`](#method-TetradDiscovery-get_amat)

- [`TetradDiscovery$clone()`](#method-TetradDiscovery-clone)

------------------------------------------------------------------------

#### `TetradDiscovery$new()`

Initializes the `TetradDiscovery` object, creating new Java objects for `knowledge` and `params`.

##### Usage

``` r
TetradDiscovery$new()
```

------------------------------------------------------------------------

#### `TetradDiscovery$set_test()`

Sets the independence test to use in Tetrad.

##### Usage

``` r
TetradDiscovery$set_test(method, ..., use_for_mc = FALSE)
```

##### Arguments

`method`  
(character) Name of the test method (e.g., "chi_square", "fisher_z").

- `"basis_function_blocks"` - Basis-function blocks test

- `"basis_function_lrt"` - basis-function likelihood-ratio

- `"chi_square"` - chi-squared test

- `"conditional_gaussian"` - Mixed discrete/continuous test

- `"degenerate_gaussian"` - Degenerate Gaussian test as a likelihood ratio test

- `"ffci"` - Fourier features conditional independence test (FFCI)

- `"fisher_z"` - Fisher (Z) (partial correlation) test

- `"gcm"` - Generalized Covariance Measure (GCM) test

- `"gin"` - Generalized Independence Noise test

- `"kci"` - Kernel Conditional Independence Test (KCI) by Kun Zhang

- `"poisson_prior"` - Poisson prior test

- `"probabilistic"` - Uses BCInference by Cooper and Bui to calculate probabilistic conditional independence judgments.

- `"rcit"` - Randomized Conditional Independence Test (RCIT)

- `"rank_independence"` - Rank-based independence test

- `"sem_bic"` - SEM BIC test

- `"trff_lr"` - Robust random Fourier features likelihood-ratio test (TRFF)

`"ffci"`, `"gcm"` and `"trff_lr"` require Tetrad \>= 8.0.0.

`...`  
Additional arguments passed to the private test-setting methods. For the following tests, the following parameters are available:

- `"basis_function_blocks"` - Basis-function blocks test.

  - `alpha = 0.05` - Significance level for the independence test,

  - `basis_type = "polynomial"` - The type of basis to use. Supported types are `"polynomial"`, `"legendre"`, `"hermite"`, and `"chebyshev"`,

  - `truncation_limit = 3` - Basis functions 1 through this number will be used. The Degenerate Gaussian category indicator variables for mixed data are also used.

- `"basis_function_lrt"` - basis-function likelihood-ratio

  - `truncation_limit = 3` - Basis functions 1 through this number will be used. The Degenerate Gaussian category indicator variables for mixed data are also used,

  - `alpha = 0.05` - Significance level for the likelihood-ratio test,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse. Ignored by Tetrad \>= 8.0.0.

- `"chi_square"` - chi-squared test

  - `min_count = 1` - Minimum count for the chi-squared test per cell. Increasing this can improve accuracy of the test estimates,

  - `alpha = 0.05` - Significance level for the independence test,

  - `cell_table_type = "ad"` - The type of cell table to use for optimization. Available types are: `"ad"` - AD tree, `"count"` - Count sample.

- `"conditional_gaussian"` - Mixed discrete/continuous test

  - `alpha = 0.05` - Significance level for the independence test,

  - `discretize = TRUE` - If TRUE for the conditional Gaussian likelihood, when scoring X –\> D where X is continuous and D discrete, one should simply discretize X for just those cases. If FALSE, the integration will be exact,

  - `num_categories_to_discretize = 3` - In case the exact algorithm is not used for discrete children and continuous parents is not used, this parameter gives the number of categories to use for this second (discretized) backup copy of the continuous variables,

  - `min_sample_size_per_cell = 4` - Minimum sample size per cell for the independence test.

- `"degenerate_gaussian"` - Degenerate Gaussian likelihood ratio test

  - `alpha = 0.05` - Significance level for the independence test,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"ffci"` - Fourier features conditional independence test (FFCI), for continuous and mixed data.

  - `alpha = 0.05` - Significance level for the independence test,

  - `approx = "gamma"` - Null approximation method: `"gamma"`, `"saddlepoint"`, `"davies_imhof"`, or `"permutation"` (see the `"rcit"` test),

  - `ridge = 1` - Ridge parameter (\>= 0),

  - `bandwidth_multiplier = 1` - Multiplier on the median heuristic kernel bandwidth,

  - `num_fourier_feat_xy = 10` - Number of random Fourier features for the tested variables X and Y,

  - `num_fourier_feat_z = 100` - Number of random Fourier features for the conditioning set Z,

  - `num_permutations = 500` - Number of permutations, used only when `approx = "permutation"`.

- `"fisher_z"` - Fisher (Z) (partial correlation) test

  - `alpha = 0.05` - Significance level for the independence test,

  - `shrinkage_mode = "none"` - Shrinkage of the covariance matrix: `"none"`, `"ridge"` (adds `regularization_lambda` to the diagonal), or `"ledoit_wolf"`,

  - `regularization_lambda = 1e-8` - Ridge constant used when `shrinkage_mode = "ridge"`.

- `"gcm"` - Generalized Covariance Measure (GCM) test. Continuous data only.

  - `alpha = 0.05` - Significance level for the independence test,

  - `regressor = "rff_ridge"` - Regression used for the residuals: `"rff_ridge"` (ridge regression on random Fourier features, nonlinear) or `"linear_ridge"`,

  - `ridge = 1` - Ridge penalty of the regressions,

  - `num_rff_features = 200` - Number of random Fourier features (for `regressor = "rff_ridge"`),

  - `rff_sigma = 1` - Kernel bandwidth of the random Fourier features.

- `"gin"` - Generalized Independence Noise test.

  - `alpha = 0.05` - Significance level for the independence test,

  - `gin_backend = "dcor"` - Unconditional test for residual independence. Available types are `"dcor"` - Distance correlation (for non-linear) and `"pearson"` - Pearson correlation (for linear),

  - `num_permutations = 200` - Number of permutations used for `"dcor"` backend. If `"pearson"` backend is used, this parameter is ignored.

  - `gin_ridge = 1e-8` - Ridge parameter used when computing residuals. A small number \>= 0.

- `"kci"` - Kernel Conditional Independence Test (KCI) by Kun Zhang

  - `alpha = 0.05` - Significance level for the independence test,

  - `approximate = TRUE` - If TRUE, use the approximate Gamma approximation algorithm. If FALSE, use the exact,

  - `scaling_factor = 1` - For Gaussian kernel: The scaling factor \* Silverman bandwidth.

  - `num_bootstraps = 1000` - Number of bootstrap samples to use for the KCI test. Only used if `approximate = FALSE`.

  - `epsilon = 1e-3` - Small positive number used by the test (epsilon in Proposition 5 of Zhang et al., 2012),

  - `kernel_type = "gaussian"` - The type of kernel to use. Available types are `"gaussian"`, `"linear"`, or `"polynomial"`.

  - `polyd = 5` - The degree of the polynomial kernel, if used.

  - `polyc = 1` - The constant of the polynomial kernel, if used.

- `"poisson_prior"` - Poisson prior test

  - `poisson_lambda = 1` - Lambda parameter for the Poisson distribution (\> 0),

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"probabilistic"` - Uses BCInference by Cooper and Bui to calculate probabilistic conditional independence judgments.

  - `threshold = FALSE` - Set to TRUE if using the cutoff threshold for the independence test,

  - `cutoff = 0.5` - Cutoff for the independence test,

  - `prior_ess = 10` - Prior equivalent sample size for the independence test. This number is added to the sample size for each conditional probability table in the model and is divided equally among the cells in the table.

- `"rcit"` - Randomized Conditional Independence Test (RCIT). Tetrad \< 8.0.0 only uses `alpha`.

  - `alpha = 0.05` - Significance level for the independence test,

  - `rcit_approx = "gamma"` - Null approximation method. Recognized values are: `"gamma"` - Gamma (Satterthwaite) approximation, `"saddlepoint"` - Saddlepoint (Lugannani-Rice) approximation, `"davies_imhof"` - Davies/Imhof (exact) inversion, `"permutation"` - Permutation test (computationally intensive),

  - `rcit_ridge = 1e-3` - Ridge parameter used when computing residuals. A small number \>= 0,

  - `num_fourier_feat_xy = 10` - Number of random Fourier features to use for the tested variables X and Y. Small values often suffice (e.g., 3 to 10),

  - `num_fourier_feat_z = 100` - Number of random Fourier features to use for the conditioning set Z. Values between 50 and 300 often suffice,

  - `use_rcit = TRUE` - If TRUE, use RCIT; if FALSE, use RCoT (Randomized Conditional Correlation Test),

  - `num_permutations = 500` - Number of permutations used for the independence test when `rcit_approx = "permutation"` is selected.

- `"rank_independence"` - Rank-based independence test.

  - `alpha = 0.05` - Significance level for the independence test.

- `"sem_bic"` - SEM BIC test.

  - `penalty_discount = 2` - Penalty discount factor used in BIC = 2L - ck log N, where c is the penalty. Higher c yield sparser graphs,

  - `structure_prior = 0` - The default number of parents for any conditional probability table. Higher weight is accorded to tables with about that number of parents. The prior structure weights are distributed according to a binomial distribution,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"trff_lr"` - Robust (Student-t) random Fourier features likelihood-ratio test (TRFF), for continuous and mixed data.

  - `alpha = 0.05` - Significance level for the independence test,

  - `penalty_discount = 2` - Penalty discount of the underlying TRFF BIC score,

  - `ridge = 1` - Ridge penalty of the regressions,

  - `num_ff_features = 100` - Number of Fourier features for nonlinear effects,

  - `symmetrized = TRUE` - If TRUE, test both directions and report the larger p-value, so the result does not depend on the order of the pair.

`use_for_mc`  
(logical) If TRUE, sets this test for the Markov checker `mc_test`.

##### Returns

Invisibly returns `self`, for chaining.

------------------------------------------------------------------------

#### `TetradDiscovery$set_score()`

Sets the scoring function to use in Tetrad.

##### Usage

``` r
TetradDiscovery$set_score(method, ...)
```

##### Arguments

`method`  
(character) Name of the score (e.g., "sem_bic", "ebic", "bdeu").

- `"bdeu"` - Bayes Dirichlet Equivalent score with uniform priors.

- `"basis_function_bge"` - BGe score for basis-function models.

- `"basis_function_bic"` - BIC score for basis-function models. This is a generalization of the Degenerate Gaussian score.

- `"basis_function_blocks_bic"` - BIC score for mixed data using basis-function models.

- `"basis_function_sem_bic"` - SEM BIC score for basis-function models.

- `"bge"` - BGe (Bayesian Gaussian equivalent) score.

- `"conditional_gaussian"` - Mixed discrete/continuous BIC score.

- `"degenerate_gaussian"` - Degenerate Gaussian BIC score.

- `"degenerate_gaussian_bge"` - Degenerate Gaussian BGe score.

- `"discrete_bic"` - BIC score for discrete data.

- `"ebic"` - Extended BIC score.

- `"gic"` - Generalized Information Criterion (GIC) score.

- `"mag_degenerate_gaussian_bic"` - MAG Degenerate Gaussian BIC Score.

- `"poisson_prior"` - Poisson prior score.

- `"rank_bic"` - Rank-based BIC score.

- `"sem_bic"` - SEM BIC score.

- `"zhang_shen_bound"` - Zhang and Shen bound score.

`"basis_function_bge"`, `"bge"` and `"degenerate_gaussian_bge"` require Tetrad \>= 8.0.0.

`...`  
Additional arguments passed to the private score-setting methods. For the following scores, the following parameters are available:

- `"bdeu"` - Bayes Dirichlet Equivalent score with uniform priors.

  - `sample_prior = 10` - This sets the prior equivalent sample size. This number is added to the sample size for each conditional probability table in the model and is divided equally among the cells in the table,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"basis_function_bge"` - BGe score for basis-function models.

  - `truncation_limit = 3` - Basis functions 1 through this number will be used,

  - `adaptive_basis_selection = TRUE` - If TRUE, drop higher-order basis functions that a BIC screen finds uninformative,

  - `alpha_mu = 1` - Prior precision on the mean (bnlearn’s `iss.mu`),

  - `alpha_w_offset = 2` - Degrees of freedom of the Wishart prior above the number of variables (\> 1),

  - `discrete_interaction_order = 1` - Maximum number of discrete parents whose indicators are multiplied to form interactions. 1 means no interactions.

- `"basis_function_bic"` - BIC score for basis-function models. This is a generalization of the Degenerate Gaussian score.

  - `truncation_limit = 3` - Basis functions 1 though this number will be used. The Degenerate Gaussian category indicator variables for mixed data are also used,

  - `penalty_discount = 2` - Penalty discount. Higher penalty yields sparser graphs,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse. Requires Tetrad \>= 8.0.0,

  - `do_one_equation_only = FALSE` - If TRUE, only one equation should be used when expanding the basis. Requires Tetrad \>= 8.0.0.

- `"basis_function_blocks_bic"` - BIC score for mixed data using basis-function models.

  - `basis_type = "polynomial"` - The type of basis to use. Supported types are `"polynomial"`, `"legendre"`, `"hermite"`, and `"chebyshev"`,

  - `penalty_discount = 2` - Penalty discount factor used in BIC = 2L - ck log N, where c is the penalty. Higher c yield sparser graphs,

  - `truncation_limit = 3` - Basis functions 1 through this number will be used. The Degenerate Gaussian category indicator variables for mixed data are also used.

- `"basis_function_sem_bic"` - SEM BIC score for basis-function models.

  - `penalty_discount = 2` - Penalty discount factor used in BIC = 2L - ck log N, where c is the penalty. Higher c yield sparser graphs,

  - `jitter = 1e-8` - Small non-negative constant added to the diagonal of covariance/correlation matrices for numerical stability,

  - `truncation_limit = 3` - Basis functions 1 through this number will be used. The Degenerate Gaussian category indicator variables for mixed data are also used.

- `"bge"` - BGe (Bayesian Gaussian equivalent) score.

  - `alpha_mu = 1` - Prior precision on the mean (bnlearn’s `iss.mu`),

  - `alpha_w_offset = 2` - Degrees of freedom of the Wishart prior above the number of variables (\> 1).

- `"conditional_gaussian"` - Mixed discrete/continuous BIC score.

  - `penalty_discount = 1` - Penalty discount. Higher penalty yields sparser graphs,

  - `discretize = TRUE` - If TRUE for the conditional Gaussian likelihood, when scoring X –\> D where X is continuous and D discrete, one should simply discretize X for just those cases. If FALSE, the integration will be exact,

  - `num_categories_to_discretize = 3` - In case the exact algorithm is not used for discrete children and continuous parents is not used, this parameter gives the number of categories to use for this second (discretized) backup copy of the continuous variables. Tetrad \< 8.0.0 ignores it and uses 4,

  - `structure_prior = 0` - The default number of parents for any conditional probability table. Higher weight is accorded to tables with about that number of parents. The prior structure weights are distributed according to a binomial distribution,

  - `min_sample_size_per_cell = 4` - Minimum sample size per cell. Requires Tetrad \>= 8.0.0.

- `"degenerate_gaussian"` - Degenerate Gaussian BIC score.

  - `penalty_discount = 1` - Penalty discount. Higher penalty yields sparser graphs,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"degenerate_gaussian_bge"` - Degenerate Gaussian BGe score.

  - `alpha_mu = 1` - Prior precision on the mean (bnlearn’s `iss.mu`),

  - `alpha_w_offset = 2` - Degrees of freedom of the Wishart prior above the number of variables (\> 1),

  - `discrete_interaction_order = 1` - Maximum number of discrete parents whose indicators are multiplied to form interactions. 1 means no interactions.

- `"discrete_bic"` - BIC score for discrete data.

  - `penalty_discount = 2` - Penalty discount. Higher penalty yields sparser graphs,

  - `structure_prior = 0` - The default number of parents for any conditional probability table. Higher weight is accorded to tables with about that number of parents. The prior structure weights are distributed according to a binomial distribution.

- `"ebic"` - Extended BIC score.

  - `gamma` - The gamma parameter in the EBIC score.

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"gic"` - Generalized Information Criterion (GIC) score.

  - `penalty_discount = 2` - Penalty discount. Higher penalty yields sparser graphs,

  - `sem_gic_rule = "bic"` - The following rules are available: `"bic"` - $\ln n$, `"gic2"` - $p n^{1/3}$, `"ric"` - $2 \ln(p n)$, `"ricc"` - $2(\ln(p n) + \ln\ln(p n))$, `"gic5"`, and `"gic6"` - $\ln n \ln(p n)$.

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"mag_degenerate_gaussian_bic"` - MAG Degenerate Gaussian BIC Score.

  - `penalty_discount = 1` - Penalty discount. Higher penalty yields sparser graphs.

- `"poisson_prior"` - Poisson prior score.

  - `poisson_lambda = 1` - Lambda parameter for the Poisson distribution (\> 0),

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"sem_bic"` - SEM BIC score.

  - `penalty_discount = 2` - Penalty discount factor used in BIC = 2L - ck log N, where c is the penalty. Higher c yield sparser graphs,

  - `structure_prior = 0` - The default number of parents for any conditional probability table. Higher weight is accorded to tables with about that number of parents. The prior structure weights are distributed according to a binomial distribution,

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

- `"rank_bic"` - Rank-based BIC score.

  - `gamma = 0.8` - Gamma parameter for Extended BIC (Chen and Chen, 2008). Between 0 and 1. Ignored by Tetrad \>= 8.0.0,

  - `penalty_discount = 2` - Penalty discount factor used in BIC = 2L - ck log N, where c is the penalty. Higher c yield sparser graphs.

- `"zhang_shen_bound"` - Zhang and Shen bound score.

  - `risk_bound = 0.2` - This is the probability of getting the true model if a correct model is discovered. Could underfit.

  - `singularity_lambda = 0.0` - Small number \>= 0: Add lambda to the diagonal, \< 0 Pseudoinverse.

##### Returns

Invisibly returns `self`.

------------------------------------------------------------------------

#### `TetradDiscovery$set_alg()`

Sets the causal discovery algorithm to use in Tetrad.

##### Usage

``` r
TetradDiscovery$set_alg(method, ...)
```

##### Arguments

`method`  
(character) Name of the algorithm (e.g., "fges", "pc", "fci", etc.).

`...`  
Additional parameters passed to the private algorithm-setting methods. For the following algorithms, the following parameters are available:

- `"boss"` - BOSS algorithm.

  - `num_starts = 1` - The number of times the algorithm should be started from different initializations. By default, the algorithm will be run through at least once using the initialized parameters,

  - `use_bes = TRUE` - If TRUE, the algorithm uses the backward equivalence search from the GES algorithm as one of its steps,

  - `use_data_order = TRUE` - If TRUE, the data variable order should be used for the first initial permutation,

  - `output_cpdag` - Deprecated and ignored. The output is always a CPDAG (or MPDAG with background knowledge),

  - `num_threads = 1` - Number of threads to use for the search,

  - `seed = -1` - Seed for Tetrad’s random number generator. If -1, no seed is set,

  - `use_ils_restarts = FALSE` - If TRUE, restarts after the first perturb the best order found so far (iterated local search, as in FLOP) instead of starting from a new random order. Requires Tetrad \>= 8.0.0.

- `"boss_fci"` - BOSS-FCI algorithm.

  - `depth = -1` - Maximum size of conditioning set. Set to -1 for unlimited,

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `use_bes = TRUE` - If TRUE, the algorithm uses the backward equivalence search from the GES algorithm as one of its steps,

  - `use_heuristic = FALSE` - If TRUE, use the max p heuristic version. Ignored by Tetrad \>= 8.0.0,

  - `complete_rule_set_used = TRUE` - FALSE if the (simpler) final orientation rules set due to P. Spirtes, guaranteeing arrow completeness, should be used; TRUE if the (fuller) set due to J. Zhang, should be used guaranteeing additional tail completeness,

  - `guarantee_pag = FALSE` - Ensure the output is a legal PAG (where feasible). Ignored by Tetrad \>= 8.0.0,

  - `num_starts = 1` - The number of times the algorithm should be started from different initializations,

  - `num_threads = 1` - Number of threads to use for the search. Ignored by Tetrad \>= 8.0.0, which uses all processors available to Java. To limit them, set `options(java.processors = N)` before loading causalDisco (see [causalDisco-package](causalDisco-package.llms.md)),

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `do_possible_dsep = TRUE` - If TRUE, the possible d-sep search is done. Requires Tetrad \>= 8.0.0,

  - `max_possible_dsep_path_length = -1` - Maximum length of paths searched for possible d-sep sets. Set to -1 for unlimited. Requires Tetrad \>= 8.0.0,

  - `correctness = "guarantee_imap"` - Which check guards the edge removals. `"guarantee_imap"` only accepts graphs that are an I-map of the independence test (every separation the graph implies is confirmed by a test at level `imap_alpha`). `"score_step"` requires every removal to strictly improve the score (RICF BIC on the MAG); it is a heuristic and needs the `"sem_bic"` score with `structure_prior = 0`. `"saturating_step"` runs a saturating step for stalled removals. Requires Tetrad \>= 8.0.0,

  - `imap_alpha = 0.001` - Significance level for the tests of the I-map check (`correctness = "guarantee_imap"`). Requires Tetrad \>= 8.0.0.

  In Tetrad \>= 8.0.0, BOSS-FCI is run as Tetrad’s BFCI algorithm, which Tetrad marks as experimental.

- `"fci"` - FCI algorithm.

  - `depth = -1` - Maximum size of conditioning set. Set to -1 for unlimited,

  - `stable_fas = TRUE` - If TRUE, the "stable" version of the PC adjacency search is used, which for k \> 0 fixes the graph for depth k + 1 to that of the previous depth k.

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `complete_rule_set_used = TRUE` - FALSE if the (simpler) final orientation rules set due to P. Spirtes, guaranteeing arrow completeness, should be used; TRUE if the (fuller) set due to J. Zhang, should be used guaranteeing additional tail completeness.

  - `guarantee_pag = FALSE` - Ensure the output is a legal PAG (where feasible),

  - `collider_orientation_style = "max_p"` - How unshielded colliders are oriented in the initial step. `"sepsets"` orients a collider if Z is not in the separating set of X and Y found during the adjacency search (as in the original FCI). `"conservative"` orients a collider only if Z is in none of the separating sets of X and Y, and leaves the triple unoriented if they disagree. `"max_p"` orients a collider if Z is not in the separating set with the highest p-value,

  - `do_possible_dsep = TRUE` - If TRUE, the possible d-sep search is done,

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `fdr_q = 0` - False discovery rate q value. If 0, FDR control is not used.

- `"ges" ("fges")` - Fast Greedy Equivalence Search (FGES) algorithm.

  - `symmetric_first_step = FALSE` - If TRUE, scores for both X –\> Y and X \<– Y will be calculated and the higher score used.

  - `max_degree = -1` - Maximum degree of any node in the graph. Set to -1 for unlimited,

  - `faithfulness_assumed = FALSE` - If TRUE, assume that if $X \perp\!\!\!\perp Y$ (by an independence test) then $X \perp\!\!\!\perp Y$ \| Z for nonempty Z,

  - `num_threads = 1` - Number of threads to use for the search.

- `"gfci"` - GFCI algorithm. Combines FGES and FCI.

  - `depth = -1` - Maximum size of conditioning set,

  - `max_degree = -1` - Maximum degree of any node in the graph. Set to -1 for unlimited,

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `complete_rule_set_used = TRUE` - FALSE if the (simpler) final orientation rules set due to P. Spirtes, guaranteeing arrow completeness, should be used; TRUE if the (fuller) set due to J. Zhang, should be used guaranteeing additional tail completeness,

  - `guarantee_pag = FALSE` - Ensure the output is a legal PAG (where feasible). Ignored by Tetrad \>= 8.0.0,

  - `use_heuristic = FALSE` - If TRUE, use the max p heuristic. Ignored by Tetrad \>= 8.0.0,

  - `start_complete = FALSE` - If TRUE, start from a complete graph. Ignored by Tetrad \>= 8.0.0,

  - `num_threads = 1` - Number of threads to use for the search,

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `do_possible_dsep = TRUE` - If TRUE, the possible d-sep search is done. Requires Tetrad \>= 8.0.0,

  - `max_possible_dsep_path_length = -1` - Maximum length of paths searched for possible d-sep sets. Set to -1 for unlimited. Requires Tetrad \>= 8.0.0,

  - `correctness = "guarantee_imap"` - Which check guards the edge removals. `"guarantee_imap"` only accepts graphs that are an I-map of the independence test (every separation the graph implies is confirmed by a test at level `imap_alpha`). `"score_step"` requires every removal to strictly improve the score (RICF BIC on the MAG); it is a heuristic and needs the `"sem_bic"` score with `structure_prior = 0`. `"saturating_step"` runs a saturating step for stalled removals. Requires Tetrad \>= 8.0.0,

  - `imap_alpha = 0.001` - Significance level for the tests of the I-map check (`correctness = "guarantee_imap"`). Requires Tetrad \>= 8.0.0.

- `"grasp"` - GRaSP (Greedy Relations of Sparsest Permutation) algorithm.

  - `covered_depth = 4` - The depth of recursion for first search,

  - `singular_depth = 1` - Recursion depth for singular tucks,

  - `nonsingular_depth = 1` - Recursion depth for nonsingular tucks,

  - `ordered_alg = FALSE` - If TRUE, earlier GRaSP stages should be performed before later stages,

  - `raskutti_uhler = FALSE` - If TRUE, use Raskutti and Uhler’s DAG-building method, which uses the independence test. If FALSE, use Grow-Shrink, which uses the score or the test depending on `use_score`,

  - `use_data_order = TRUE` - If TRUE, the data variable order should be used for the first initial permutation,

  - `num_starts = 1` - The number of times the algorithm should be started from different initializations. By default, the algorithm will be run through at least once using the initialized parameters,

  - `use_score = TRUE` - Only used when `raskutti_uhler = FALSE`. If TRUE, Grow-Shrink uses the score to find parents; if FALSE, it uses the independence test,

  - `allow_internal_randomness = TRUE` - If TRUE, the search shuffles variables and parents in random order. This randomness is not controlled by `set.seed()` or `seed`, so set it to FALSE for reproducible results,

  - `output_cpdag` - Deprecated and ignored. The output is always a CPDAG (or MPDAG with background knowledge),

  - `seed = -1` - Seed for Tetrad’s random number generator. If -1, no seed is set. Ignored by Tetrad \>= 8.0.0.

- `"grasp_fci"` - GRaSP-FCI algorithm. Combines GRaSP and FCI.

  - `depth = -1` - Maximum size of conditioning set. Set to -1 for unlimited,

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `complete_rule_set_used = TRUE` - FALSE if the (simpler) final orientation rules set due to P. Spirtes, guaranteeing arrow completeness, should be used; TRUE if the (fuller) set due to J. Zhang, should be used guaranteeing additional tail completeness,

  - `singular_depth = 1` - Recursion depth for singular tucks,

  - `nonsingular_depth = 1` - Recursion depth for nonsingular tucks,

  - `ordered_alg = FALSE` - If TRUE, earlier GRaSP stages should be performed before later stages,

  - `raskutti_uhler = FALSE` - If TRUE, use Raskutti and Uhler’s DAG-building method, which uses the independence test. If FALSE, use Grow-Shrink, which uses the score or the test depending on `use_score`,

  - `use_data_order = TRUE` - If TRUE, the data variable order should be used for the first initial permutation,

  - `num_starts = 1` - The number of times the algorithm should be started from different initializations. By default, the algorithm will be run through at least once using the initialized parameters,

  - `guarantee_pag = FALSE` - If TRUE, ensure the output is a legal PAG (where feasible). Ignored by Tetrad \>= 8.0.0,

  - `use_score = TRUE` - Only used when `raskutti_uhler = FALSE`. If TRUE, Grow-Shrink uses the score to find parents; if FALSE, it uses the independence test,

  - `use_heuristic = FALSE` - If TRUE, use the max p heuristic. Ignored by Tetrad \>= 8.0.0,

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `seed = -1` - Seed for Tetrad’s random number generator. If -1, no seed is set. Ignored by Tetrad \>= 8.0.0,

  - `do_possible_dsep = TRUE` - If TRUE, the possible d-sep search is done. Requires Tetrad \>= 8.0.0,

  - `max_possible_dsep_path_length = -1` - Maximum length of paths searched for possible d-sep sets. Set to -1 for unlimited. Requires Tetrad \>= 8.0.0,

  - `correctness = "guarantee_imap"` - Which check guards the edge removals. `"guarantee_imap"` only accepts graphs that are an I-map of the independence test (every separation the graph implies is confirmed by a test at level `imap_alpha`). `"score_step"` requires every removal to strictly improve the score (RICF BIC on the MAG); it is a heuristic and needs the `"sem_bic"` score with `structure_prior = 0`. `"saturating_step"` runs a saturating step for stalled removals. Requires Tetrad \>= 8.0.0,

  - `imap_alpha = 0.001` - Significance level for the tests of the I-map check (`correctness = "guarantee_imap"`). Requires Tetrad \>= 8.0.0.

- `"pc"` - Peter-Clark (PC) algorithm

  - `depth = -1` - Maximum size of conditioning set. Set to -1 for unlimited,

  - `stable_fas = TRUE` - If TRUE, the "stable" version of the PC adjacency search is used, which for k \> 0 fixes the graph for depth k + 1 to that of the previous depth k,

  - `collider_orientation_style = "max_p"` - How unshielded colliders are oriented. `"sepsets"` orients a collider if Z is not in the separating set of X and Y found during the adjacency search (as in the original PC). `"conservative"` orients a collider only if Z is in none of the separating sets of X and Y, and leaves the triple unoriented if they disagree. `"max_p"` orients a collider if Z is not in the separating set with the highest p-value,

  - `allow_bidirected = FALSE` - If TRUE, collider conflicts are shown as bidirected edges,

  - `fdr_q = 0` - False discovery rate q value. If 0, FDR control is not used,

  - `order_refinement = FALSE` - If TRUE, a causal order is read off the PC result and refined by a permutation search (GRaSP) using the same independence test, and the CPDAG of the refined order is returned. Requires Tetrad \>= 8.0.0,

  - `refinement_alpha = 0.001` - Significance level used in the order refinement step (0 uses `alpha`). Requires Tetrad \>= 8.0.0.

- `"rfci"` - Restricted FCI algorithm

  - `depth = -1` - Maximum size of conditioning set. Set to -1 for unlimited,

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `fdr_q = 0` - False discovery rate q value. If 0, FDR control is not used.

- `"sp_fci"` - Sparsest Permutation using FCI

  - `max_disc_path_length = -1` - Maximum length for any discriminating path. Set to -1 for unlimited,

  - `complete_rule_set_used = TRUE` - FALSE if the (simpler) final orientation rules set due to P. Spirtes, guaranteeing arrow completeness, should be used; TRUE if the (fuller) set due to J. Zhang, should be used guaranteeing additional tail completeness,

  - `guarantee_pag = FALSE` - Ensure the output is a legal PAG (where feasible). Ignored by Tetrad \>= 8.0.0,

  - `use_heuristic = FALSE` - If TRUE, use the max p heuristic version. Ignored by Tetrad \>= 8.0.0,

  - `exclude_selection_bias = FALSE` - If TRUE, exclude the possibility of selection bias,

  - `do_possible_dsep = TRUE` - If TRUE, the possible d-sep search is done. Requires Tetrad \>= 8.0.0,

  - `max_possible_dsep_path_length = -1` - Maximum length of paths searched for possible d-sep sets. Set to -1 for unlimited. Requires Tetrad \>= 8.0.0,

  - `correctness = "guarantee_imap"` - Which check guards the edge removals. `"guarantee_imap"` only accepts graphs that are an I-map of the independence test (every separation the graph implies is confirmed by a test at level `imap_alpha`). `"score_step"` requires every removal to strictly improve the score (RICF BIC on the MAG); it is a heuristic and needs the `"sem_bic"` score with `structure_prior = 0`. `"saturating_step"` runs a saturating step for stalled removals. Requires Tetrad \>= 8.0.0,

  - `imap_alpha = 0.001` - Significance level for the tests of the I-map check (`correctness = "guarantee_imap"`). Requires Tetrad \>= 8.0.0.

##### Returns

Invisibly returns `self`.

------------------------------------------------------------------------

#### `TetradDiscovery$set_knowledge()`

Sets the background `Knowledge` object.

##### Usage

``` r
TetradDiscovery$set_knowledge(knowledge_obj)
```

##### Arguments

`knowledge_obj`  
An object containing Tetrad knowledge.

------------------------------------------------------------------------

#### `TetradDiscovery$set_params()`

Sets parameters for the Tetrad search.

##### Usage

``` r
TetradDiscovery$set_params(...)
```

##### Arguments

`...`  
Named arguments for the parameters to set.

------------------------------------------------------------------------

#### `TetradDiscovery$get_parameters_for_function()`

Retrieves the argument names of a matching private function.

##### Usage

``` r
TetradDiscovery$get_parameters_for_function(
  fn_pattern,
  score = FALSE,
  test = FALSE,
  alg = FALSE
)
```

##### Arguments

`fn_pattern`  
(character) A pattern that should match a private method name.

`score`  
If TRUE, retrieves parameters for a scoring function.

`test`  
If TRUE, retrieves parameters for a test function.

`alg`  
If TRUE, retrieves parameters for an algorithm.

##### Returns

(character) The names of the parameters.

------------------------------------------------------------------------

#### `TetradDiscovery$run_search()`

Runs the chosen Tetrad algorithm on the data.

##### Usage

``` r
TetradDiscovery$run_search(
  data = NULL,
  bootstrap = FALSE,
  int_cols_as_cont = TRUE
)
```

##### Arguments

`data`  
(optional) If provided, overrides the previously set data.

`bootstrap`  
(logical) If TRUE, bootstrapped graphs will be generated.

`int_cols_as_cont`  
(logical) If `TRUE`, integer columns are treated as continuous, since Tetrad does not support ordinal data, but only either continuous or nominal data. Default is `TRUE.`

##### Returns

A `Disco` object (a list with a `caugi` and a `Knowledge` object). Also populates `self$java`.

------------------------------------------------------------------------

#### `TetradDiscovery$set_bootstrapping()`

Configures bootstrapping parameters for the Tetrad search.

##### Usage

``` r
TetradDiscovery$set_bootstrapping(
  number_resampling = 0,
  percent_resample_size = 100,
  add_original = TRUE,
  with_replacement = TRUE,
  resampling_ensemble = 1,
  seed = -1
)
```

##### Arguments

`number_resampling`  
(integer) Number of bootstrap samples.

`percent_resample_size`  
(numeric) Percentage of sample size for each bootstrap.

`add_original`  
(logical) If TRUE, add the original dataset to the bootstrap set.

`with_replacement`  
(logical) If TRUE, sampling is done with replacement.

`resampling_ensemble`  
(integer) How the resamples are used or aggregated.

`seed`  
(integer) Random seed, or -1 for none.

------------------------------------------------------------------------

#### `TetradDiscovery$set_data()`

Sets or overrides the data used by Tetrad.

##### Usage

``` r
TetradDiscovery$set_data(data, int_cols_as_cont = TRUE)
```

##### Arguments

`data`  
(data.frame) The new data to load.

`int_cols_as_cont`  
(logical) If `TRUE`, integer columns are treated as continuous, since Tetrad does not support ordinal data, but only either continuous or nominal data. Default is `TRUE.`

------------------------------------------------------------------------

#### `TetradDiscovery$set_verbose()`

Toggles the verbosity in Tetrad.

##### Usage

``` r
TetradDiscovery$set_verbose(verbose)
```

##### Arguments

`verbose`  
(logical) TRUE to enable verbose logging, FALSE otherwise.

------------------------------------------------------------------------

#### `TetradDiscovery$set_time_lag()`

Sets an integer time lag for time-series algorithms.

##### Usage

``` r
TetradDiscovery$set_time_lag(time_lag = 0)
```

##### Arguments

`time_lag`  
(integer) The time lag to set.

------------------------------------------------------------------------

#### `TetradDiscovery$get_data()`

Retrieves the current Java data object.

##### Usage

``` r
TetradDiscovery$get_data()
```

##### Returns

(Java object) Tetrad dataset.

------------------------------------------------------------------------

#### `TetradDiscovery$get_knowledge()`

Returns the background `Knowledge` object.

##### Usage

``` r
TetradDiscovery$get_knowledge()
```

##### Returns

(Java object) Tetrad Knowledge.

------------------------------------------------------------------------

#### `TetradDiscovery$get_java()`

Gets the main Java result object (usually a graph) from the last search.

##### Usage

``` r
TetradDiscovery$get_java()
```

##### Returns

(Java object) The Tetrad result graph or model.

------------------------------------------------------------------------

#### `TetradDiscovery$get_string()`

Returns the string representation of a given Java object or `self$java`.

##### Usage

``` r
TetradDiscovery$get_string(java_obj = NULL)
```

##### Arguments

`java_obj`  
(Java object, optional) If NULL, uses `self$java`.

##### Returns

(character) The `toString()` of that Java object.

------------------------------------------------------------------------

#### `TetradDiscovery$get_dot()`

Produces a DOT (Graphviz) representation of the graph.

##### Usage

``` r
TetradDiscovery$get_dot(java_obj = NULL)
```

##### Arguments

`java_obj`  
(Java object, optional) If NULL, uses `self$java`.

##### Returns

(character) The DOT-format string.

------------------------------------------------------------------------

#### `TetradDiscovery$get_amat()`

Produces an amat representation of the graph.

##### Usage

``` r
TetradDiscovery$get_amat(java_obj = NULL)
```

##### Arguments

`java_obj`  
(Java object, optional) If NULL, uses `self$java`.

##### Returns

(character) The adjacency matrix.

------------------------------------------------------------------------

#### `TetradDiscovery$clone()`

The objects of this class are cloneable with this method.

##### Usage

``` r
TetradDiscovery$clone(deep = FALSE)
```

##### Arguments

`deep`  
Whether to make a deep clone.

## Examples

``` r
### tetrad_search R6 class examples ###

# Generally, we do not recommend using the R6 classes directly, but rather
# use the disco() or any method function, for example pc(), instead.

data(num_data)

# Recommended:
my_pc <- pc(engine = "tetrad", test = "fisher_z")
my_pc(num_data)
#> <Disco UNKNOWN: 5 nodes | 6 edges>
#>   nodes: X1, X2, X3, Z, Y
#>   edges: X1-->Y, X1---Z, X2---X3, X2-->Y, X3-->Y, Z-->Y

# or
disco(data = num_data, method = my_pc)
#> <Disco CPDAG: 5 nodes | 6 edges>
#>   nodes: X1, X2, X3, Z, Y
#>   edges: X1-->Y, X1---Z, X2---X3, X2-->Y, X3-->Y, Z-->Y

# Example with detailed settings:
my_pc2 <- pc(
  engine = "tetrad",
  test = "sem_bic",
  penalty_discount = 1,
  structure_prior = 1,
  singularity_lambda = 0.1
)
disco(data = num_data, method = my_pc2)
#> <Disco CPDAG: 5 nodes | 4 edges>
#>   nodes: X1, X2, X3, Z, Y
#>   edges: X1-->Y, X1---Z, X2---X3, X2-->Y

# Using R6 class:
s <- TetradDiscovery$new()

s$set_data(num_data)
s$set_test(method = "fisher_z", alpha = 0.05)
s$set_alg("pc")

g <- s$run_search()

print(g)
#> <Disco UNKNOWN: 5 nodes | 6 edges>
#>   nodes: X1, X2, X3, Z, Y
#>   edges: X1-->Y, X1---Z, X2---X3, X2-->Y, X3-->Y, Z-->Y
```
