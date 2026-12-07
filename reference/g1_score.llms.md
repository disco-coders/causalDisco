# G1 score

Source: [`R/metrics.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/metrics.R)

## Description

Computes G1 score from two [caugi::caugi](https://caugi.org/reference/caugi.html) objects. It converts the [caugi::caugi](https://caugi.org/reference/caugi.html) objects to adjacency matrices and computes G1 score defined as $2 \cdot TN/(2 \cdot TN + FN + FP)$, where `TN` are true negatives, `FP` are false positives, and FN are false negatives. If `TN + FN + FP = 0`, `1` is returned.

Only supports [caugi::caugi](https://caugi.org/reference/caugi.html) objects whose edges are restricted to `-->`, `<->`, `---`, or absence of an edge.

## Usage

``` r
g1_score(truth, est, type = c("adj", "dir"))
```

## Arguments

[TABLE]

## Value

A numeric in \[0,1\].

## References

Petersen, Anne Helby, et al. "Causal discovery for observational sciences using supervised machine learning." arXiv preprint arXiv:2202.12813 (2022).

## See Also

Other metrics: [`confusion()`](confusion.llms.md), [`evaluate()`](evaluate.llms.md), [`f1_score()`](f1_score.llms.md), [`false_omission_rate()`](false_omission_rate.llms.md), [`fdr()`](fdr.llms.md), [`npv()`](npv.llms.md), [`precision()`](precision.llms.md), [`recall()`](recall.llms.md), [`reexports`](reexports.llms.md), [`specificity()`](specificity.llms.md)

## Examples

``` r
cg1 <- caugi::caugi(A %-->% B + C)
cg2 <- caugi::caugi(B %-->% A + C)
g1_score(cg1, cg2, type = "adj")
#> [1] 0
g1_score(cg1, cg2, type = "dir")
#> [1] 0
```
