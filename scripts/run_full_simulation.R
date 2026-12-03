# ==============================================================================
# run_full_simulation.R — Zoptymalizowana pełna symulacja Monte Carlo (CNI)
# ==============================================================================
# Uruchomienie: Rscript scripts/run_full_simulation.R
#   (lub w RStudio: source("scripts/run_full_simulation.R"))
#
# Optymalizacje:
#   1. Równoległe przetwarzanie replikacji (klaster PSOCK — działa na macOS,
#      Windows i Linux; automatycznie skaluje się do liczby rdzeni komputera).
#   2. Zoptymalizowane ustawienia MCMC (zweryfikowane R-hat < 1.01, n_eff > 1400).
#   3. Dwupoziomowa liczba replikacji:
#        - 100 replikacji dla TreeBUGS (sparowanych 1:1 z MPTinR),
#        - 500 replikacji łącznie dla szybkiego MPTinR (dodatkowe 400 trwa < 1 min).
#   4. Zapis checkpointów po każdym warunku w results/full/checkpoints/ —
#      przerwanie (Ctrl+C / STOP) nie traci wyników; kolejne uruchomienie wznawia
#      obliczenia od nieukończonych komórek.
#   5. Deterministyczne ziarno przypisane do pary (warunek, replikacja), więc
#      wyniki są w 100% odtwarzalne niezależnie od liczby rdzeni.

source("R/00_setup.R")
check_and_load_packages()
source("R/01_data_generation.R")
source("R/02_estimation_mptinr.R")
source("R/03_estimation_treebugs.R")
source("R/04_metrics.R")
source("R/05_plotting.R")

# 1. KONFIGURACJA SYMULACJI ----------------------------------------------------
BASE_SEED <- 202601L
eqn_file  <- "models/cni.eqn"
cat_order <- get_mptinr_category_order(eqn_file)

# Scenariusz bazowy prawdziwych parametrów (zgodny z literaturą CNI)
true_params <- c(C = 0.30, N = 0.40, I = 0.50)

# Siatka czynników:
N_grid     <- c(30, 60, 100, 150)       # Wielkość próby (N)
K_grid     <- c(16, 24, 36, 48, 64)     # Liczba dylematów na osobę (K, wielokrotność 4)
sigma_grid <- c(0.0, 0.25, 0.50)        # Zróżnicowanie indywidualne (skala probitowa)

# Liczba replikacji na komórkę:
n_reps_treebugs <- 100L                 # Bayesowski MCMC (sparowany z MPTinR dla r = 1..100)
n_reps_mptinr   <- 500L                 # Łączna liczba replikacji dla MPTinR (>= n_reps_treebugs)

# Ustawienia MCMC (zweryfikowana zbieżność R-hat < 1.01, n_eff > 1400)
mcmc_cfg <- list(
  n_iter   = 4000L,
  n_adapt  = 1000L,
  n_burnin = 1500L,
  n_thin   = 2L,
  n_chains = 3L
)

# Liczba równoległych workerów (zostawiamy 1 wątek dla systemu, żeby komputer nie mulił)
total_cores <- parallel::detectCores(logical = TRUE)
n_workers   <- max(1L, total_cores - 1L)

checkpoint_dir <- "results/full/checkpoints"
dir.create(checkpoint_dir, recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

conditions <- expand.grid(
  sigma      = sigma_grid,
  N_persons  = N_grid,
  K_dilemmas = K_grid,
  stringsAsFactors = FALSE
)

# Sortujemy od najmniejszego N, żeby najszybciej pojawiały się pierwsze checkpointy
conditions <- conditions[order(conditions$N_persons, conditions$K_dilemmas, conditions$sigma), ]
rownames(conditions) <- NULL

cat(sprintf(
  "=== ZOPTYMALIZOWANA PEŁNA SYMULACJA CNI ===\nRdzenie CPU: %d (aktywne workery: %d)\nWarunków: %d | Replikacje: TreeBUGS = %d, MPTinR = %d\n\n",
  total_cores, n_workers, nrow(conditions), n_reps_treebugs, n_reps_mptinr
))

# 2. URUCHOMIENIE KLASTRA RÓWNOLEGŁEGO (macOS / Windows / Linux) ---------------
cl <- parallel::makeCluster(n_workers)
on.exit(try(parallel::stopCluster(cl), silent = TRUE), add = TRUE)

parallel::clusterExport(
  cl,
  varlist = c(
    "CNI_CATEGORY_ORDER", "cni_category_probs", "generate_cni_data",
    "get_mptinr_category_order", "estimate_cni_mptinr", "estimate_cni_treebugs",
    "eqn_file", "cat_order", "true_params", "mcmc_cfg", "n_reps_treebugs"
  ),
  envir = environment()
)

invisible(parallel::clusterEvalQ(cl, {
  suppressPackageStartupMessages({
    library(MPTinR)
    library(TreeBUGS)
    library(dplyr)
    library(tibble)
  })
  NULL
}))

# Funkcja wykonująca 1 replikację (odtwarzalne ziarno na podstawie rep_seed)
run_single_replication <- function(r, sig, n_p, k_d, rep_seed) {
  set.seed(rep_seed)

  sim_dat <- generate_cni_data(
    n_persons   = n_p,
    k_dilemmas  = k_d,
    true_params = true_params,
    sigma       = sig
  )

  res_mpt <- estimate_cni_mptinr(
    agg_data    = sim_dat$aggregated_data,
    true_params = true_params,
    eqn_file    = eqn_file,
    cat_order   = cat_order
  ) %>%
    mutate(
      sigma       = sig,
      N_persons   = n_p,
      K_dilemmas  = k_d,
      replication = r,
      paired_tb   = (r <= n_reps_treebugs)
    )

  if (r <= n_reps_treebugs) {
    res_tb <- estimate_cni_treebugs(
      ind_data           = sim_dat$individual_data,
      true_params        = true_params,
      eqn_file           = eqn_file,
      n_iter             = mcmc_cfg$n_iter,
      n_adapt            = mcmc_cfg$n_adapt,
      n_burnin           = mcmc_cfg$n_burnin,
      n_thin             = mcmc_cfg$n_thin,
      n_chains           = mcmc_cfg$n_chains,
      monitor_individual = FALSE
    ) %>%
      mutate(
        sigma       = sig,
        N_persons   = n_p,
        K_dilemmas  = k_d,
        replication = r,
        paired_tb   = TRUE
      )
    return(bind_rows(res_mpt, res_tb))
  }

  res_mpt
}

parallel::clusterExport(cl, varlist = "run_single_replication", envir = environment())

# 3. PĘTLA PO WARUNKACH Z CHECKPOINTAMI I PROGNOZĄ CZASU (ETA) -----------------
t_global_start <- proc.time()[["elapsed"]]
done_this_run  <- 0L
remaining_init <- sum(!file.exists(file.path(
  checkpoint_dir,
  sprintf("cond_sig%03d_N%03d_K%02d.rds",
          round(conditions$sigma * 100), conditions$N_persons, conditions$K_dilemmas)
)))

for (c_i in seq_len(nrow(conditions))) {
  sig <- conditions$sigma[c_i]
  n_p <- conditions$N_persons[c_i]
  k_d <- conditions$K_dilemmas[c_i]

  ckpt_file <- file.path(
    checkpoint_dir,
    sprintf("cond_sig%03d_N%03d_K%02d.rds", round(sig * 100), n_p, k_d)
  )

  if (file.exists(ckpt_file)) {
    cat(sprintf("[%02d/%02d] POMINIĘTO (istnieje checkpoint): %s\n", c_i, nrow(conditions), basename(ckpt_file)))
    next
  }

  cat(sprintf(
    "[%02d/%02d] Start: sigma = %.2f | N = %3d | K = %2d (TreeBUGS: %d, MPTinR: %d) ... ",
    c_i, nrow(conditions), sig, n_p, k_d, n_reps_treebugs, n_reps_mptinr
  ))
  flush.console()
  t_cond <- proc.time()[["elapsed"]]

  # Ziarna deterministyczne dla każdej replikacji (niezależne od kolejności workerów)
  cond_seed_base <- BASE_SEED + as.integer(round(sig * 100)) * 100000L + n_p * 1000L + k_d * 10L
  rep_indices <- seq_len(n_reps_mptinr)

  rep_results <- parallel::parLapplyLB(
    cl,
    rep_indices,
    function(r, sig_, n_p_, k_d_, seed_base_) {
      run_single_replication(r, sig_, n_p_, k_d_, seed_base_ + r)
    },
    sig_       = sig,
    n_p_       = n_p,
    k_d_       = k_d,
    seed_base_ = cond_seed_base
  )

  cond_df <- bind_rows(rep_results)
  saveRDS(cond_df, ckpt_file)

  cond_min <- (proc.time()[["elapsed"]] - t_cond) / 60
  done_this_run <- done_this_run + 1L
  avg_min <- ((proc.time()[["elapsed"]] - t_global_start) / 60) / done_this_run
  eta_hrs <- avg_min * (remaining_init - done_this_run) / 60

  cat(sprintf("zapisano (%.1f min | szac. pozostało: %.1f h)\n", cond_min, eta_hrs))
  flush.console()
}

parallel::stopCluster(cl)

# 4. SCALENIE CHECKPOINTÓW I GENERACJA FINALNYCH TABEL / WYKRESÓW --------------
ckpt_files <- list.files(checkpoint_dir, pattern = "\\.rds$", full.names = TRUE)
raw_results <- bind_rows(lapply(ckpt_files, readRDS)) %>%
  select(method, sigma, N_persons, K_dilemmas, replication, paired_tb, parameter, true_value,
         estimate, ci_lower, ci_upper, rhat, n_eff, runtime_sec, status)

# Podsumowanie główne (wszystkie replikacje: 100 TreeBUGS, 500 MPTinR)
summary_metrics <- summarize_simulation_metrics(raw_results)

# Podsumowanie ściśle sparowane (te same 100 zbiorów dla MPTinR i TreeBUGS)
summary_paired <- summarize_simulation_metrics(raw_results %>% filter(paired_tb))

saveRDS(raw_results, "results/full/full_raw_results.rds")
readr::write_csv(raw_results, "results/full/full_raw_results.csv")
saveRDS(summary_metrics, "results/full/full_summary_metrics.rds")
readr::write_csv(summary_metrics, "results/full/full_summary_metrics.csv")
saveRDS(summary_paired, "results/full/full_summary_paired_100.rds")
readr::write_csv(summary_paired, "results/full/full_summary_paired_100.csv")
save_session_metadata("results/full/session_info.txt")

for (s_val in sigma_grid) {
  p <- plot_rmse_heatmap(summary_metrics, sigma_val = s_val,
                         title_suffix = sprintf(" (sigma = %.2f)", s_val))
  ggsave(
    sprintf("figures/full_rmse_heatmap_sigma%03d.png", round(s_val * 100)),
    p, width = 10, height = 6, dpi = 300, bg = "white"
  )
}

ggsave("figures/full_ci_width_comparison.png", plot_ci_width_comparison(summary_metrics),
       width = 11, height = 9, dpi = 300, bg = "white")
ggsave("figures/full_coverage_comparison.png", plot_coverage_comparison(summary_metrics),
       width = 11, height = 9, dpi = 300, bg = "white")

total_hrs <- (proc.time()[["elapsed"]] - t_global_start) / 3600
cat(sprintf("\nPełna symulacja zakończona w %.2f h! Wyniki zapisano w results/full/ oraz figures/.\n", total_hrs))
