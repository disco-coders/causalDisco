source("R/zzz.R")
source("R/install-tetrad.R")

# Copy pasted from .onLoad in R/zzz.R.
# ---------------------------------
# Default Tetrad version
# ---------------------------------
if (is.null(getOption("causalDisco.tetrad.version"))) {
  options(causalDisco.tetrad.version = .default_tetrad_version)
}
# Lets CI test other Tetrad versions (see R-CMD-check.yaml)
if (nzchar(Sys.getenv("CAUSALDISCO_TETRAD_VERSION"))) {
  options(causalDisco.tetrad.version = Sys.getenv("CAUSALDISCO_TETRAD_VERSION"))
}

# install_tetrad() installs in the versioned cache directory used by the
# package (see tetrad_cache_dir()).
library(digest)

install_tetrad()
verify_tetrad()
