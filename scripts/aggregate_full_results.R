# ==============================================================================
# aggregate_full_results.R — Scalenie checkpointów z shardów i generacja wykresów
# ==============================================================================
# Użycie: Rscript scripts/aggregate_full_results.R [--in-dir=results/full/checkpoints] [--out-dir=results/full] [--fig-dir=figures]

source("R/00_setup.R")
check_and_load_packages()
source("R/04_metrics.R")
source("R/05_plotting.R")

parse_arg <- function(args, name, default) {
  prefix <- paste0("--", name, "=")
  hit <- grep(paste0("^", prefix), args, value = TRUE)
  if (length(hit) == 0) return(default)
  sub(prefix, "", hit[1])
}

cli_args <- commandArgs(trailingOnly = TRUE)
in_dir   <- parse_arg(cli_args, "in-dir", "results/full/checkpoints")
out_dir  <- parse_arg(cli_args, "out-dir", "results/full")
fig_dir  <- parse_arg(cli_args, "fig-dir", "figures")
prefix   <- parse_arg(cli_args, "prefix", "full")

ckpt_files <- sort(list.files(in_dir, pattern = "\\.rds$", full.names = TRUE, recursive = TRUE))
if (length(ckpt_files) == 0) {
  stop("Nie znaleziono żadnych plików checkpoint (.rds) w katalogu: ", in_dir)
}

cat(sprintf("Scalanie %d plików checkpoint z %s ...\n", length(ckpt_files), in_dir))

raw_results <- bind_rows(lapply(ckpt_files, readRDS))
if (!("profile" %in% names(raw_results))) {
  raw_results$profile <- "baseline"
}
raw_results <- raw_results %>%
  select(profile, method, sigma, N_persons, K_dilemmas, replication, paired_tb, parameter, true_value,
         estimate, ci_lower, ci_upper, rhat, n_eff, runtime_sec, status)

summary_metrics <- summarize_simulation_metrics(raw_results)
summary_paired  <- summarize_simulation_metrics(raw_results %>% filter(paired_tb))

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

saveRDS(raw_results, file.path(out_dir, paste0(prefix, "_raw_results.rds")))
readr::write_csv(raw_results, file.path(out_dir, paste0(prefix, "_raw_results.csv")))
saveRDS(summary_metrics, file.path(out_dir, paste0(prefix, "_summary_metrics.rds")))
readr::write_csv(summary_metrics, file.path(out_dir, paste0(prefix, "_summary_metrics.csv")))
saveRDS(summary_paired, file.path(out_dir, paste0(prefix, "_summary_paired.rds")))
readr::write_csv(summary_paired, file.path(out_dir, paste0(prefix, "_summary_paired.csv")))
save_session_metadata(file.path(out_dir, paste0(prefix, "_session_info.txt")))

sigma_vals <- sort(unique(summary_metrics$sigma))
for (s_val in sigma_vals) {
  p <- plot_rmse_heatmap(
    summary_metrics,
    sigma_val = s_val,
    title_suffix = sprintf(" (sigma = %.2f)", s_val)
  )
  ggsave(
    file.path(fig_dir, sprintf("%s_rmse_heatmap_sigma%03d.png", prefix, round(s_val * 100))),
    p, width = 10, height = 6, dpi = 300, bg = "white"
  )
}

ggsave(
  file.path(fig_dir, paste0(prefix, "_ci_width_comparison.png")),
  plot_ci_width_comparison(summary_metrics),
  width = 11, height = 9, dpi = 300, bg = "white"
)
ggsave(
  file.path(fig_dir, paste0(prefix, "_coverage_comparison.png")),
  plot_coverage_comparison(summary_metrics),
  width = 11, height = 9, dpi = 300, bg = "white"
)

cat(sprintf(
  "Gotowe! Łącznie wierszy surowych: %d | Komórek podsumowania: %d | Błędy: %d | Max Rhat: %.3f\n",
  nrow(raw_results),
  nrow(summary_metrics),
  sum(raw_results$status != "ok", na.rm = TRUE),
  max(summary_metrics$rhat_max, na.rm = TRUE)
))
