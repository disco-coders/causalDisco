# causalDisco: Causal Discovery in R

Source: [`R/causalDisco-package.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/causalDisco-package.R)

## Description

![logo](../man/figures/logo.png)

Tools for causal structure learning from observational data, with emphasis on temporally ordered variables. The package implements the Temporal Peter–Clark (TPC) algorithm (Petersen, Osler & Ekstrøm, 2021; [doi:10.1093/aje/kwab087](https://doi.org/10.1093/aje/kwab087)), the Temporal Greedy Equivalence Search (TGES) algorithm (Larsen, Ekstrøm & Petersen, 2025; [doi:10.48550/arXiv.2502.06232](https://doi.org/10.48550/arXiv.2502.06232)) and Temporal Fast Causal Inference (TFCI). It provides a unified framework for specifying background knowledge, which can be incorporated into the implemented algorithms from the R packages ‘bnlearn’ (Scutari, 2010; [doi:10.18637/jss.v035.i03](https://doi.org/10.18637/jss.v035.i03)) and ‘pcalg’ (Kalish et al., 2012; [doi:10.18637/jss.v047.i11](https://doi.org/10.18637/jss.v047.i11)), as well as the Java library ‘Tetrad’ (Scheines et al., 1998; [doi:10.1207/s15327906mbr3301_3](https://doi.org/10.1207/s15327906mbr3301_3)). The package further includes utilities for visualization, comparison, and evaluation of graph structures, facilitating performance evaluation and methodological studies.

## System requirements (optional)

If you want to use algorithms from the Java library Tetrad, a Java JDK (\>= 21) is required. The Tetrad `.jar` file can be downloaded using [`install_tetrad()`](install_tetrad.llms.md).

## Tetrad options

Like the Java options below, set these before loading causalDisco.

- `causalDisco.tetrad.version` - The Tetrad version to use. [`install_tetrad()`](install_tetrad.llms.md) installs it, and causalDisco loads `tetrad-gui-<version>-launch.jar` from the cache directory.

- `causalDisco.tetrad_cache` - Where [`install_tetrad()`](install_tetrad.llms.md) installs Tetrad and where causalDisco looks for it, instead of the default cache directory. Use it to keep Tetrad somewhere else, e.g. on a cluster with a small home directory: `options(causalDisco.tetrad_cache = "/scratch/tetrad")`. Each version gets its own folder in it (e.g. `/scratch/tetrad/tetrad_v8.0.0`), so switching `causalDisco.tetrad.version` still works.

- `causalDisco.tetrad_jar` - A specific Tetrad JAR to load, e.g. one you downloaded or built yourself: `options(causalDisco.tetrad_jar = "~/tetrad/my-tetrad.jar")`. It is used as given, and takes precedence over `causalDisco.tetrad.version` and the cache directory. causalDisco checks which Tetrad features are available in the loaded JAR, so `causalDisco.tetrad.version` need not match it.

## Java options

causalDisco starts Java when it is loaded, so these must be set *before* loading the package, e.g. at the top of your script or in your `.Rprofile`. To change them later, restart R.

- `java.heap.size` (or the `JAVA_HEAP_SIZE` environment variable) - Maximum memory Java may use, e.g. `options(java.heap.size = "8g")`. Default `"2g"`. In interactive sessions you are asked if neither is set.

- `java.processors` (or the `JAVA_PROCESSORS` environment variable) - Number of processors Java reports to Tetrad, which sizes its thread pools from it, e.g. `options(java.processors = 2)`. Use it to limit the cores Tetrad uses, e.g. for [`boss_fci()`](boss_fci.llms.md), which with Tetrad \>= 8.0.0 always uses all of them. By default, Java uses all processors.

- `java.parameters` - Other options passed to Java when it starts, as in rJava, e.g. `options(java.parameters = "-Xss4m")`.

The startup message shows the heap size and number of processors Java uses. If Java was already started by another package, these options have no effect.

## Author(s)

**Maintainer**: Bjarke Hautop Kristensen <bjarke.kristensen@sund.ku.dk>

Authors:

- Bjarke Hautop Kristensen <bjarke.kristensen@sund.ku.dk>

- Frederik Fabricius-Bjerre <frederik@fabriciusbjerre.dk>

- Anne Helby Petersen <ahpe@sund.ku.dk>

- Claus Thorn Ekstrøm <ekstrom@sund.ku.dk>

Other contributors:

- Tobias Ellegaard Larsen <tobias.ellegaard@sund.ku.dk> \[contributor\]

## See Also

Useful links:

- <https://github.com/disco-coders/causalDisco>

- <https://disco-coders.github.io/causalDisco/>

- Report bugs at <https://github.com/disco-coders/causalDisco/issues>
