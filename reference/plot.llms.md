# Plot Method for causalDisco Objects

Source: [`R/plot.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/plot.R)

## Description

This is the generic `plot()` function for objects of class `Knowledge` or `Disco`. It dispatches to the class-specific plotting methods [`plot.Knowledge()`](plot.Knowledge.llms.md) and [`plot.Disco()`](plot.Disco.llms.md).

## Value

Invisibly returns the input object. The primary effect is the generated plot.

## See Also

Other plot: [`plot.Disco()`](plot.Disco.llms.md), [`plot.Knowledge()`](plot.Knowledge.llms.md)

## Examples

``` r
data(tpc_example)
kn <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  )
)
plot(kn)
```

![](plot_files/figure-html/unnamed-chunk-2-1.png)

``` r

cd_tges <- tges(engine = "causalDisco", score = "tbic")
disco_cd_tges <- disco(data = tpc_example, method = cd_tges, knowledge = kn)
plot(disco_cd_tges)
```

![](plot_files/figure-html/unnamed-chunk-2-2.png)
