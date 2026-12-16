# Visualization

Source: [`vignettes/articles/visualization.qmd`](https://github.com/disco-coders/causalDisco/blob/HEAD/vignettes/articles/visualization.qmd)

``` r
library(causalDisco)
#> causalDisco startup:
#>   Java heap size requested: 2 GB
#>   Tetrad version: not installed
#>   Tetrad is not installed. Run `install_tetrad()` to install it, or
#>   set `options(causalDisco.tetrad_jar)` to a Tetrad JAR you installed.
#>   To change heap size, set options(java.heap.size = 'Ng') or Sys.setenv(JAVA_HEAP_SIZE = 'Ng') *before* loading.
#>   To limit the processors Tetrad uses, set options(java.processors = N) or Sys.setenv(JAVA_PROCESSORS = N) *before* loading.
#>   Restart R to apply changes.
```

This page shows how to draw knowledge and learned graphs, how to change their look, and how to export them as TikZ code for a LaTeX paper.

`plot()` works on both `Knowledge` objects and the results of `disco()`. It’s built on `caugi::plot()`, so everything described in caugi’s `vignette("visualization", "caugi")` works here too.

## Plotting knowledge

We’ll use `num_data`, which has five numeric variables: `X1`, `X2`, `X3`, `Y` and `Z`. Let’s write down some knowledge about them and plot it:

``` r
data(num_data)
kn <- knowledge(
  num_data,
  X1 %-->% X2 + X3, # Require edge from X1 to X2, and X1 to X3
  X2 %!-->% X3 + Y, # Forbid edge from X2 to X3, and X2 to Y
  Y %!-->% Z # Forbid edge from Y to Z
)

plot(kn)
```

![](visualization_files/figure-html/knowledge-plot-1.png)

Required edges are blue and forbidden edges red. `required_col` and `forbidden_col` change these colors:

``` r
plot(kn, required_col = "skyblue", forbidden_col = "orange")
```

![](visualization_files/figure-html/knowledge-plot-different-colors-1.png)

### Layouts and styles

Three arguments control most of the look:

- `layout` places the nodes, either by name of a layout algorithm or as a data frame of coordinates.
- `node_style` styles the nodes.
- `edge_style` styles the edges.

Here we use the `"fruchterman-reingold"` layout, a force-directed layout that spreads nodes out evenly, and restyle nodes and edges:

``` r
plot(
  kn,
  layout = "fruchterman-reingold",
  node_style = list(
    fill = "lightblue", # Fill color
    col = "darkblue", # Border color
    lwd = 2, # Border width
    padding = 4, # Text padding (mm)
    size = 1.2 # Size multiplier
  ),
  edge_style = list(
    lwd = 1.5, # Edge width
    arrow_size = 4 # Arrow size (mm)
  ),
  required_col = "blue", # Color for required edges
  forbidden_col = "red" # Color for forbidden edges
)
```

![](visualization_files/figure-html/knowledge-plot-custom-styles-1.png)

To style a single edge, name it in the `by_edge` list of `edge_style`, first by the node the edge starts at and then by the node it ends at. Here we make `X1 --> X2` orange and `X2 --> Y` yellow, and leave the other edges alone:

``` r
plot(
  kn,
  layout = "fruchterman-reingold",
  node_style = list(
    fill = "lightblue", # Fill color
    col = "darkblue", # Border color
    lwd = 2, # Border width
    padding = 4, # Text padding (mm)
    size = 1.2 # Size multiplier
  ),
  edge_style = list(
    lwd = 1.5, # Edge width
    arrow_size = 4, # Arrow size (mm)
    # Per-edge overrides
    by_edge = list(
      X1 = list(
        X2 = list(col = "orange", fill = "orange", lwd = 3)
      ),
      X2 = list(
        Y = list(col = "yellow", fill = "yellow", lwd = 3)
      )
    )
  ),
  required_col = "blue", # Color for required edges
  forbidden_col = "red" # Color for forbidden edges
)
```

![](visualization_files/figure-html/knowledge-plot-edge-by-edge-1.png)

For full control over where nodes go, pass a data frame with each node’s `x` and `y` coordinates as `layout`:

``` r
my_layout <- data.frame(
  name = c("X1", "X2", "X3", "Y", "Z"),
  x = c(1, 2, 3, 4, 5),
  y = c(1, 2, 1, 2, 1)
)
plot(kn, layout = my_layout)
```

![](visualization_files/figure-html/knowledge-plot-custom-layout-1.png)

### Tiered knowledge

With tiers, the plot arranges the nodes by tier. Here with `tpc_example`, whose variables were measured at three stages of life:

``` r
data(tpc_example)
kn_tiered <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"), # tidyselect helper; equivalent to c("child_x1", "child_x2")
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  ),
  child_x1 %-->% child_x2,
  child_x2 %!-->% youth_x3
)
plot(kn_tiered)
```

![](visualization_files/figure-html/tiered-knowledge-plot-1.png)

Each tier is drawn as a shaded column, earliest on the left.

## Plotting Disco objects

`disco()` returns a `Disco` object, which holds the learned graph (a `caugi::caugi` object) together with the knowledge it was learned with. Plotting it shows both:

``` r
data(num_data)
kn <- knowledge(
  num_data,
  X1 %-->% X2,
  X2 %!-->% X3 + Y,
  Y %!-->% Z
)

pc_bnlearn <- pc(engine = "bnlearn", test = "fisher_z")
pc_result <- disco(num_data, method = pc_bnlearn, knowledge = kn)
plot(pc_result)
```

![](visualization_files/figure-html/knowledgeable-caugi-plot-1.png)

Blue edges were required by the knowledge, and black edges were learned from the data. Forbidden edges aren’t drawn, since they aren’t in the graph anyway.

With tiers, the learned graph is laid out by tier:

``` r
data(tpc_example)
kn_tiered <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  )
)
cd_tges <- tges(engine = "causalDisco", score = "tbic")
disco_cd_tges <- disco(
  data = tpc_example,
  method = cd_tges,
  knowledge = kn_tiered
)
plot(disco_cd_tges)
```

![](visualization_files/figure-html/knowledgeable-caugi-tiered-plot-1.png)

## Exporting to TikZ

For a paper you’ll often want the figure in LaTeX, so that fonts and math match the rest of the text. `make_tikz()` turns a plot into [TikZ](https://tikz.dev/) code that you can paste into your document and keep editing there. Edges are attached to the nodes by name, not drawn between fixed coordinates, so you can move a node and its edges follow.

`make_tikz()` works on `Knowledge`, `Disco` and `caugi::caugi` objects, and takes the same arguments as `plot()`.

### Knowledge

``` r
data(num_data)
kn <- knowledge(
  num_data,
  X1 %-->% X2,
  X2 %!-->% X3 + Y,
  Y %!-->% Z
)

# Full standalone document
tikz_knowledge_code <- make_tikz(kn, scale = 10, full_doc = TRUE)
cat(tikz_knowledge_code)
#> %%% Generated by causalDisco (version 1.4.0)
#> \documentclass[tikz,border=2mm]{standalone}
#> \usetikzlibrary{arrows.meta, bending, backgrounds, fit, calc}
#> 
#> \begin{document}
#> \tikzset{
#>   var/.style={draw, circle, fill=lightgray},
#>   link/.style={draw=red, arrows={[scale=3]}}
#> }
#> \begin{tikzpicture}
#> \node[var] (X1) at (1.667,0) {X1};
#> \node[var] (X2) at (1.667,3.333) {X2};
#> \node[var] (X3) at (3.333,6.667) {X3};
#> \node[var] (Y) at (0,6.667) {Y};
#> \node[var] (Z) at (0,10) {Z};
#> \path (X1) edge[link, draw=blue, -Latex] (X2)
#>       (X2) edge[link, -Latex] (X3)
#>       (X2) edge[link, -Latex] (Y)
#>       (Y) edge[link, -Latex] (Z);
#> \end{tikzpicture}
#> \end{document}

# Only the tikzpicture environment
tikz_knowledge_snippet <- make_tikz(kn, scale = 10, full_doc = FALSE)
cat(tikz_knowledge_snippet)
#> %%% Generated by causalDisco (version 1.4.0)
#> \tikzset{
#>   var/.style={draw, circle, fill=lightgray},
#>   link/.style={draw=red, arrows={[scale=3]}}
#> }
#> \begin{tikzpicture}
#> \node[var] (X1) at (1.667,0) {X1};
#> \node[var] (X2) at (1.667,3.333) {X2};
#> \node[var] (X3) at (3.333,6.667) {X3};
#> \node[var] (Y) at (0,6.667) {Y};
#> \node[var] (Z) at (0,10) {Z};
#> \path (X1) edge[link, draw=blue, -Latex] (X2)
#>       (X2) edge[link, -Latex] (X3)
#>       (X2) edge[link, -Latex] (Y)
#>       (Y) edge[link, -Latex] (Z);
#> \end{tikzpicture}
```

With `full_doc = TRUE` you get a complete LaTeX document that compiles on its own. With `full_doc = FALSE` you get only the `tikzpicture`, to paste into an existing document.

> **IMPORTANT:**
>
> When you paste only the `tikzpicture`, add this line to your document’s preamble:
>
> ``` latex
> \usetikzlibrary{arrows.meta, bending, backgrounds, fit, calc}
> ```

> **TIP:**
>
> The output starts with named styles, `var` for nodes and `link` for edges. Edit those to restyle the whole figure at once. For LaTeX labels, such as `$X_1$` instead of `X1`, use `node_labels` and `tier_labels`, as in the [classic style](#classic-style) example below.

### Edge routing

As in `plot()`, an edge that would pass through another node is bent around it. Here `child_x1 --> oldage_x5` bends around `youth_x3`:

``` r
data(tpc_example)
kn_tiered <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  ),
  child_x1 %-->% oldage_x5
)

plot(kn_tiered)
```

![](visualization_files/figure-html/tikz-bend-edges-1.png)

``` r

tikz_tiered <- make_tikz(kn_tiered, scale = 10, full_doc = FALSE)
cat(tikz_tiered)
#> %%% Generated by causalDisco (version 1.4.0)
#> \tikzset{
#>   var/.style={draw, circle, fill=lightgray},
#>   link/.style={draw=blue, arrows={[scale=3]}},
#>   tier/.style={draw, rectangle, fill=blue!20, rounded corners, inner sep=0.5cm},
#>   tier label/.style={}
#> }
#> \begin{tikzpicture}
#> \node[var] (child_x1) at (0,0) {child\_x1};
#> \node[var] (child_x2) at (0,10) {child\_x2};
#> \node[var] (youth_x3) at (5,0) {youth\_x3};
#> \node[var] (youth_x4) at (5,10) {youth\_x4};
#> \node[var] (oldage_x5) at (10,0) {oldage\_x5};
#> \node[var] (oldage_x6) at (10,10) {oldage\_x6};
#> \begin{scope}[on background layer]
#> \node[tier, fit=(child_x1)(child_x2)] (child) {};
#> \node[tier, fit=(oldage_x5)(oldage_x6)] (old) {};
#> \node[tier, fit=(youth_x3)(youth_x4)] (youth) {};
#> \end{scope}
#> \node[tier label, anchor=south] at ($(child.north)+(0cm,0.2cm)$) {child};
#> \node[tier label, anchor=south] at ($(old.north)+(0cm,0.2cm)$) {old};
#> \node[tier label, anchor=south] at ($(youth.north)+(0cm,0.2cm)$) {youth};
#> \path (child_x1) edge[link, bend left=18, -Latex] (oldage_x5);
#> \end{tikzpicture}
```

Use `edge_style = list(route = FALSE)` to draw straight edges instead. Compiled with LaTeX, the TikZ code looks like this:

![](tikz-tier-plot.png)

### Disco objects

The result of `disco()` exports the same way:

``` r
data(tpc_example)
kn_tiered <- knowledge(
  tpc_example,
  tier(
    child ~ starts_with("child"),
    youth ~ starts_with("youth"),
    old ~ starts_with("old")
  )
)

cd_tges <- tges(engine = "causalDisco", score = "tbic")
disco_cd_tges <- disco(
  data = tpc_example,
  method = cd_tges,
  knowledge = kn_tiered
)

tikz_snippet <- make_tikz(
  disco_cd_tges,
  scale = 10,
  full_doc = FALSE
)
cat(tikz_snippet)
#> %%% Generated by causalDisco (version 1.4.0)
#> \tikzset{
#>   var/.style={draw, circle, fill=lightgray},
#>   link/.style={arrows={[scale=3]}},
#>   tier/.style={draw, rectangle, fill=blue!20, rounded corners, inner sep=0.5cm},
#>   tier label/.style={}
#> }
#> \begin{tikzpicture}
#> \node[var] (child_x2) at (0,0) {child\_x2};
#> \node[var] (child_x1) at (0,10) {child\_x1};
#> \node[var] (youth_x4) at (5,0) {youth\_x4};
#> \node[var] (youth_x3) at (5,10) {youth\_x3};
#> \node[var] (oldage_x6) at (10,0) {oldage\_x6};
#> \node[var] (oldage_x5) at (10,10) {oldage\_x5};
#> \begin{scope}[on background layer]
#> \node[tier, fit=(child_x1)(child_x2)] (child) {};
#> \node[tier, fit=(oldage_x5)(oldage_x6)] (old) {};
#> \node[tier, fit=(youth_x3)(youth_x4)] (youth) {};
#> \end{scope}
#> \node[tier label, anchor=south] at ($(child.north)+(0cm,0.2cm)$) {child};
#> \node[tier label, anchor=south] at ($(old.north)+(0cm,0.2cm)$) {old};
#> \node[tier label, anchor=south] at ($(youth.north)+(0cm,0.2cm)$) {youth};
#> \path (child_x1) edge[link, -] (child_x2)
#>       (child_x2) edge[link, -Latex] (oldage_x5)
#>       (child_x2) edge[link, -Latex] (youth_x4)
#>       (oldage_x5) edge[link, -Latex] (oldage_x6)
#>       (youth_x3) edge[link, -Latex] (oldage_x5)
#>       (youth_x4) edge[link, -Latex] (oldage_x6);
#> \end{tikzpicture}
```

### Classic style

`style = "classic"` gives a more minimal look: plain-text nodes, gray tier bands and a time axis. Here for a PAG learned with `tfci()`, with LaTeX labels for the nodes and tiers:

``` r
cd_tfci <- tfci(engine = "causalDisco", test = "fisher_z", alpha = 0.05)
disco_cd_tfci <- disco(
  data = tpc_example,
  method = cd_tfci,
  knowledge = kn_tiered
)

tikz_classic <- make_tikz(
  disco_cd_tfci,
  style = "classic",
  node_labels = c(
    child_x1 = "$X_1$",
    child_x2 = "$X_2$",
    youth_x3 = "$X_3$",
    youth_x4 = "$X_4$",
    oldage_x5 = "$X_5$",
    oldage_x6 = "$X_6$"
  ),
  tier_labels = c(child = "Childhood", youth = "Youth", old = "Old age"),
  full_doc = FALSE
)
cat(tikz_classic)
#> %%% Generated by causalDisco (version 1.4.0)
#> \tikzset{
#>   >={Stealth[length=2.2mm, width=1.7mm]},
#>   o/.tip={Circle[open, length=1.6mm]},
#>   var/.style={inner sep=2pt},
#>   link/.style={semithick},
#>   tier/.style={fill=black!8, inner sep=4pt},
#>   tier label/.style={font=\small},
#>   time axis/.style={semithick, -{Stealth[length=2mm]}}
#> }
#> \begin{tikzpicture}[x=3.5cm, y=1.5cm]
#> \node[var] (child_x2) at (-0.15,0) {$X_2$};
#> \node[var] (child_x1) at (0.15,1) {$X_1$};
#> \node[var] (youth_x4) at (0.85,0) {$X_4$};
#> \node[var] (youth_x3) at (1.15,1) {$X_3$};
#> \node[var] (oldage_x6) at (1.85,0) {$X_6$};
#> \node[var] (oldage_x5) at (2.15,1) {$X_5$};
#> \path[link] (child_x2) edge[o-o, bend left=10] (child_x1)
#>       (child_x2) edge[o->, bend left=6] (oldage_x5)
#>       (child_x2) edge[o->, bend right=20] (youth_x4)
#>       (oldage_x5) edge[->, bend right=10] (oldage_x6)
#>       (youth_x3) edge[o->, bend left=30] (oldage_x5)
#>       (youth_x4) edge[->, bend right=10] (oldage_x6);
#> \begin{scope}[on background layer]
#> \node[tier, fit={(child_x2)(child_x1)(0,-0.5)(0,1.5)}] (tier-1) {};
#> \node[tier, fit={(youth_x4)(youth_x3)(1,-0.5)(1,1.5)}] (tier-2) {};
#> \node[tier, fit={(oldage_x6)(oldage_x5)(2,-0.5)(2,1.5)}] (tier-3) {};
#> \end{scope}
#> \draw[time axis] ([xshift=-3mm]tier-1.south west) -- ([xshift=5mm]tier-3.south east);
#> \node[tier label, below=3pt] at (tier-1.south) {Childhood};
#> \node[tier label, below=3pt] at (tier-2.south) {Youth};
#> \node[tier label, below=3pt] at (tier-3.south) {Old age};
#> \end{tikzpicture}
```

![](tikz-classic-plot.png)

### caugi objects

Any `caugi::caugi` graph can be exported too, for example one you drew yourself. Here we first plot it, and then export the plot:

``` r
cg <- caugi::caugi(
  A %-->% B + C
)
plot_obj <- plot(cg, node_style = list(fill = "red"))
tikz_caugi_snippet <- make_tikz(plot_obj, scale = 10, full_doc = FALSE)
```

![](visualization_files/figure-html/tikz-export-caugi-1.png)

``` r
cat(tikz_caugi_snippet)
#> %%% Generated by causalDisco (version 1.4.0)
#> \tikzset{
#>   var/.style={draw, circle, fill=red},
#>   link/.style={arrows={[scale=3]}}
#> }
#> \begin{tikzpicture}
#> \node[var] (A) at (5,0) {A};
#> \node[var] (B) at (10,10) {B};
#> \node[var] (C) at (0,10) {C};
#> \path (A) edge[link, -Latex] (B)
#>       (A) edge[link, -Latex] (C);
#> \end{tikzpicture}
```
