# Recall

Source: [`R/metrics.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/metrics.R)

## Description

Computes recall from two PDAG [caugi::caugi](https://caugi.org/reference/caugi.html) objects. It converts the [caugi::caugi](https://caugi.org/reference/caugi.html) objects to adjacency matrices and computes recall as `TP/(TP + FN)`, where `TP` are true positives and `FN` are false negatives. If `TP + FN = 0`, `1` is returned.

Only supports [caugi::caugi](https://caugi.org/reference/caugi.html) objects whose edges are restricted to `-->`, `<->`, `---`, or absence of an edge.

## Usage

``` r
recall(truth, est, type = c("adj", "dir"))
```

## Arguments

[TABLE]

## Value

A numeric in `[0,1]`.

## See Also

Other metrics: [`confusion()`](confusion.llms.md), [`evaluate()`](evaluate.llms.md), [`f1_score()`](f1_score.llms.md), [`false_omission_rate()`](false_omission_rate.llms.md), [`fdr()`](fdr.llms.md), [`g1_score()`](g1_score.llms.md), [`npv()`](npv.llms.md), [`precision()`](precision.llms.md), [`reexports`](reexports.llms.md), [`specificity()`](specificity.llms.md)

## Examples

``` r
cg1 <- caugi::caugi(A %-->% B + C)
cg2 <- caugi::caugi(B %-->% A + C)
recall(cg1, cg2, type = "adj")
#> [1] 0.5
recall(cg1, cg2, type = "dir")
#> [1] 0
```
