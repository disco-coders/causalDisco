# Check Tetrad Installation

Source: [`R/install-tetrad.R`](https://github.com/disco-coders/causalDisco/blob/HEAD/R/install-tetrad.R)

## Description

Checks that Java \>= 21 is available and finds the Tetrad JAR: the file in `getOption("causalDisco.tetrad_jar")` if set, otherwise `tetrad-gui-<version>-launch.jar` in the directory [`install_tetrad()`](install_tetrad.llms.md) installs it in. See the Tetrad options in [causalDisco-package](causalDisco-package.llms.md).

## Usage

``` r
verify_tetrad(version = getOption("causalDisco.tetrad.version"))
```

## Arguments

|  |  |
|----|----|
| `version` | Character. The version of Tetrad to check. Default is the value of `getOption("causalDisco.tetrad.version")`. Not used when `causalDisco.tetrad_jar` is set. |

## Value

A list with elements:

- `installed`: Logical, whether Tetrad is installed.

- `version`: Character or NULL, the installed version if found. When `causalDisco.tetrad_jar` is set, this is `version` as given, which need not match the JAR.

- `jar`: Character or NULL, the path of the Tetrad JAR if found.

- `java_ok`: Logical, whether Java \>= 21.

- `java_version`: Character, the installed Java version.

- `message`: Character, a message describing the status.

## Examples

``` r
verify_tetrad()
#> $installed
#> [1] FALSE
#> 
#> $version
#> NULL
#> 
#> $jar
#> NULL
#> 
#> $java_ok
#> [1] TRUE
#> 
#> $java_version
#> [1] "25.0.5.1"
#> 
#> $message
#> [1] "Tetrad 8.0.0 not found (looked for tetrad-gui-8.0.0-launch.jar in /home/runner/.cache/R/causalDisco/tetrad_v8.0.0). Run install_tetrad(), or if you installed Tetrad manually, point causalDisco to the JAR with options(causalDisco.tetrad_jar = \"/path/to/tetrad-gui-8.0.0-launch.jar\")."
```
