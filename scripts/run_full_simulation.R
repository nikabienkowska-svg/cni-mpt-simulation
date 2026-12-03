# ==============================================================================
# run_full_simulation.R — Pełna symulacja Monte Carlo dla pracy licencjackiej
# ==============================================================================
# Uruchomienie: Rscript scripts/run_full_simulation.R
# Cechy:
#   - Pełna siatka projektowa (N, K jako wielokrotności 4, sigma)
#   - Zapis częściowy (checkpoint) po każdym warunku w results/full/checkpoints/
#     — w razie przerwania skrypt wznawia obliczenia od nieukończonych komórek
#   - Rejestracja pełnych metadanych środowiska (Open Science)

source("R/00_setup.R")
check_and_load_packages()
source("R/01_data_generation.R")
source("R/02_estimation_mptinr.R")
source("R/03_estimation_treebugs.R")
source("R/04_metrics.R")
source("R/05_plotting.R")

# 1. PARAMETRY PEŁNEJ SYMULACJI (do ostatecznego zatwierdzenia przed uruchomieniem)
BASE_SEED <- 202601L
eqn_file  <- "models/cni.eqn"
cat_order <- get_mptinr_category_order(eqn_file)

# Scenariusz bazowy prawdziwych parametrów (zgodny z typowymi wartościami w literaturze CNI)
true_params <- c(C = 0.30, N = 0.40, I = 0.50)

# Siatka czynników:
N_grid     <- c(30, 60, 100, 150)       # Wielkość próby (N)
K_grid     <- c(16, 24, 36, 48, 64)     # Liczba dylematów na osobę (K, wielokrotność 4)
sigma_grid <- c(0.0, 0.25, 0.50)        # Zróżnicowanie indywidualne (skala probitowa)
n_reps     <- 200L                      # Liczba replikacji na komórkę (dostosuj wg czasu obliczeń)

# Ustawienia MCMC (Kroneisen & Heck, 2020; Heck i in., 2018)
mcmc_cfg <- list(
  n_iter   = 6000,
  n_adapt  = 1500,
  n_burnin = 2000,
  n_thin   = 2,
  n_chains = 3
)

checkpoint_dir <- "results/full/checkpoints"
dir.create(checkpoint_dir, recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

conditions <- expand.grid(
  sigma      = sigma_grid,
  N_persons  = N_grid,
  K_dilemmas = K_grid,
  stringsAsFactors = FALSE
)

cat(sprintf(
  "=== PEŁNA SYMULACJA CNI ===\nWarunków: %d | Replikacji/warunek: %d | Łącznie zbiorów: %d\n\n",
  nrow(conditions), n_reps, nrow(conditions) * n_reps
))

# 2. PĘTLA PO WARUNKACH Z ZAPISYWAŃ CHECKPOINTÓW -------------------------------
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

  # Deterministyczne ziarno przypisane do konkretnej komórki (powtarzalność przy wznawianiu)
  set.seed(BASE_SEED + c_i * 1000L)

  cat(sprintf("[%02d/%02d] Start: sigma = %.2f | N = %3d | K = %2d ... ", c_i, nrow(conditions), sig, n_p, k_d))
  t_cond <- proc.time()[["elapsed"]]

  cond_rows <- vector("list", n_reps * 2L)
  idx <- 1L

  for (r in seq_len(n_reps)) {
    sim_dat <- generate_cni_data(
      n_persons   = n_p,
      k_dilemmas  = k_d,
      true_params = true_params,
      sigma       = sig
    )

    cond_rows[[idx]] <- estimate_cni_mptinr(
      agg_data    = sim_dat$aggregated_data,
      true_params = true_params,
      eqn_file    = eqn_file,
      cat_order   = cat_order
    ) %>%
      mutate(sigma = sig, N_persons = n_p, K_dilemmas = k_d, replication = r)

    cond_rows[[idx + 1L]] <- estimate_cni_treebugs(
      ind_data    = sim_dat$individual_data,
      true_params = true_params,
      eqn_file    = eqn_file,
      n_iter      = mcmc_cfg$n_iter,
      n_adapt     = mcmc_cfg$n_adapt,
      n_burnin    = mcmc_cfg$n_burnin,
      n_thin      = mcmc_cfg$n_thin,
      n_chains    = mcmc_cfg$n_chains
    ) %>%
      mutate(sigma = sig, N_persons = n_p, K_dilemmas = k_d, replication = r)

    idx <- idx + 2L
  }

  cond_df <- bind_rows(cond_rows)
  saveRDS(cond_df, ckpt_file)
  cat(sprintf("zapisano (%.1f min)\n", (proc.time()[["elapsed"]] - t_cond) / 60))
}

# 3. SCALENIE CHECKPOINTÓW I GENERACJA FINALNYCH TABEL / WYKRESÓW --------------
ckpt_files <- list.files(checkpoint_dir, pattern = "\\.rds$", full.names = TRUE)
raw_results <- bind_rows(lapply(ckpt_files, readRDS)) %>%
  select(method, sigma, N_persons, K_dilemmas, replication, parameter, true_value,
         estimate, ci_lower, ci_upper, rhat, n_eff, runtime_sec, status)

summary_metrics <- summarize_simulation_metrics(raw_results)

saveRDS(raw_results, "results/full/full_raw_results.rds")
readr::write_csv(raw_results, "results/full/full_raw_results.csv")
saveRDS(summary_metrics, "results/full/full_summary_metrics.rds")
readr::write_csv(summary_metrics, "results/full/full_summary_metrics.csv")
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

cat("\nPełna symulacja zakończona! Wyniki zapisano w results/full/ oraz figures/.\n")
