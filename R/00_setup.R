# ==============================================================================
# 00_setup.R — Konfiguracja środowiska obliczeniowego (Open Science)
# ==============================================================================

required_packages <- c(
  "MPTinR",
  "TreeBUGS",
  "rjags",
  "runjags",
  "coda",
  "dplyr",
  "tidyr",
  "purrr",
  "tibble",
  "ggplot2",
  "readr",
  "scales"
)

check_and_load_packages <- function(pkgs = required_packages, auto_install = FALSE) {
  missing <- pkgs[!(pkgs %in% rownames(installed.packages()))]
  if (length(missing) > 0) {
    if (auto_install) {
      message("Instalacja brakujących pakietów: ", paste(missing, collapse = ", "))
      install.packages(missing, repos = "https://cloud.r-project.org")
    } else {
      stop(
        "Brakujące pakiety R: ", paste(missing, collapse = ", "),
        "\nUruchom check_and_load_packages(auto_install = TRUE) lub zainstaluj je ręcznie."
      )
    }
  }

  invisible(lapply(pkgs, function(p) {
    suppressPackageStartupMessages(library(p, character.only = TRUE))
  }))
}

save_session_metadata <- function(path = "results/session_info.txt") {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  sink(path)
  cat("Data zapisu:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), "\n\n")
  print(sessionInfo())
  sink()
  invisible(path)
}
