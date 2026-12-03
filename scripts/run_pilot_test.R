# ==============================================================================
# run_pilot_test.R — Pilotażowy test symulacji CNI (MPTinR vs. TreeBUGS)
# ==============================================================================
# Uruchomienie: Rscript scripts/run_pilot_test.R
# Cel: weryfikacja pełnego potoku (generowanie danych -> MPTinR + TreeBUGS ->
#      metryki Bias, RMSE, szerokość 95% przedziałów, Coverage, R-hat -> wykresy)
#      na małej liczbie replikacji przed odpaleniem pełnej symulacji.

source("R/00_setup.R")
check_and_load_packages()
source("R/01_data_generation.R")
source("R/02_estimation_mptinr.R")
source("R/03_estimation_treebugs.R")
source("R/04_metrics.R")
source("R/05_plotting.R")

# 1. KONFIGURACJA TESTU PILOTAŻOWEGO -------------------------------------------
set.seed(2026)

eqn_file    <- "models/cni.eqn"
cat_order   <- get_mptinr_category_order(eqn_file)
true_params <- c(C = 0.30, N = 0.40, I = 0.50)

# Siatka pilotażowa: 2 wielkości próby x 3 długości baterii x 2 poziomy heterogeniczności
N_grid       <- c(30, 60)
K_grid       <- c(16, 24, 48)
sigma_grid   <- c(0.0, 0.40) # 0.0 = próba jednorodna, 0.40 = zróżnicowanie indywidualne
n_reps       <- 3            # Mała liczba replikacji na potrzeby szybkiej weryfikacji

# Ustawienia MCMC dla TreeBUGS (w pełnej symulacji zwiększone dla wyższego n_eff)
mcmc_cfg <- list(
  n_iter   = 3000,
  n_adapt  = 800,
  n_burnin = 1000,
  n_thin   = 2,
  n_chains = 3
)

conditions <- expand.grid(
  sigma      = sigma_grid,
  N_persons  = N_grid,
  K_dilemmas = K_grid,
  stringsAsFactors = FALSE
)

cat(sprintf(
  "=== TEST PILOTAŻOWY CNI (MPTinR vs. TreeBUGS) ===\nWarunków: %d | Replikacji na warunek: %d | Łącznie zbiorów: %d\n\n",
  nrow(conditions), n_reps, nrow(conditions) * n_reps
))

t_start <- proc.time()[["elapsed"]]
results_list <- vector("list", nrow(conditions) * n_reps * 2L)
idx <- 1L

for (c_i in seq_len(nrow(conditions))) {
  sig <- conditions$sigma[c_i]
  n_p <- conditions$N_persons[c_i]
  k_d <- conditions$K_dilemmas[c_i]

  cat(sprintf(
    "[%02d/%02d] sigma = %.2f | N = %3d | K = %2d ... ",
    c_i, nrow(conditions), sig, n_p, k_d
  ))
  t_cond <- proc.time()[["elapsed"]]

  for (r in seq_len(n_reps)) {
    # Ten sam wygenerowany zbiór danych trafia do obu metod (porównanie sparowane)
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
        replication = r
      )

    res_tb <- estimate_cni_treebugs(
      ind_data    = sim_dat$individual_data,
      true_params = true_params,
      eqn_file    = eqn_file,
      n_iter      = mcmc_cfg$n_iter,
      n_adapt     = mcmc_cfg$n_adapt,
      n_burnin    = mcmc_cfg$n_burnin,
      n_thin      = mcmc_cfg$n_thin,
      n_chains    = mcmc_cfg$n_chains
    ) %>%
      mutate(
        sigma       = sig,
        N_persons   = n_p,
        K_dilemmas  = k_d,
        replication = r
      )

    results_list[[idx]]      <- res_mpt
    results_list[[idx + 1L]] <- res_tb
    idx <- idx + 2L
  }

  cat(sprintf("gotowe (%.1f s)\n", proc.time()[["elapsed"]] - t_cond))
}

total_sec <- proc.time()[["elapsed"]] - t_start
cat(sprintf("\nZakończono test pilotażowy w %.1f s (%.2f min).\n", total_sec, total_sec / 60))

# 2. AGREGACJA I ZAPIS WYNIKÓW -------------------------------------------------
raw_results <- bind_rows(results_list) %>%
  select(method, sigma, N_persons, K_dilemmas, replication, parameter, true_value,
         estimate, ci_lower, ci_upper, rhat, n_eff, runtime_sec, status)

summary_metrics <- summarize_simulation_metrics(raw_results)

dir.create("results/pilot", recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

saveRDS(raw_results, "results/pilot/pilot_raw_results.rds")
readr::write_csv(raw_results, "results/pilot/pilot_raw_results.csv")
saveRDS(summary_metrics, "results/pilot/pilot_summary_metrics.rds")
readr::write_csv(summary_metrics, "results/pilot/pilot_summary_metrics.csv")
save_session_metadata("results/pilot/session_info.txt")

cat("\n=== PODSUMOWANIE METRYK (TEST PILOTAŻOWY) ===\n")
print(
  summary_metrics %>%
    select(method, sigma, N_persons, K_dilemmas, parameter, bias, rmse, ci_width_mean, coverage, rhat_max),
  n = Inf,
  width = Inf
)

# 3. WYKRESY PILOTAŻOWE --------------------------------------------------------
p_heat_0 <- plot_rmse_heatmap(summary_metrics, sigma_val = 0.0, title_suffix = " (pilotaż, sigma = 0.00)")
p_heat_4 <- plot_rmse_heatmap(summary_metrics, sigma_val = 0.40, title_suffix = " (pilotaż, sigma = 0.40)")
p_width  <- plot_ci_width_comparison(summary_metrics)
p_cov    <- plot_coverage_comparison(summary_metrics)

ggsave("figures/pilot_rmse_heatmap_sigma0.png", p_heat_0, width = 9, height = 5.5, dpi = 300, bg = "white")
ggsave("figures/pilot_rmse_heatmap_sigma04.png", p_heat_4, width = 9, height = 5.5, dpi = 300, bg = "white")
ggsave("figures/pilot_ci_width_comparison.png", p_width, width = 9.5, height = 7.5, dpi = 300, bg = "white")
ggsave("figures/pilot_coverage_comparison.png", p_cov, width = 9.5, height = 7.5, dpi = 300, bg = "white")

cat("\nZapisano wyniki w results/pilot/ oraz wykresy w figures/.\n")
