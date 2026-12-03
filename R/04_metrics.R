# ==============================================================================
# 04_metrics.R — Obliczanie metryk jakości estymacji (Morris i in., 2019)
# ==============================================================================
# Wyznacza dla każdej komórki projektu (metoda, sigma, N, K, parametr):
#   - Bias oraz MCSE(Bias)
#   - RMSE oraz empiryczne SD estymatorów
#   - Średnią i medianę szerokości 95% przedziału (CI dla MPTinR, CrI dla TreeBUGS)
#   - Wskaźnik pokrycia (Coverage) oraz MCSE(Coverage)
#   - Diagnostykę zbieżności MCMC (max R-hat, odsetek zbieżnych replikacji R-hat < 1.05)

library(dplyr)

#' Podsumowuje surowe wyniki replikacji Monte Carlo do tabeli metryk
#' @param raw_df Ramka danych ze wszystkimi replikacjami (po jednym wierszu na replikację x metodę x parametr)
#' @return Ramka danych z podsumowaniem metryk dla każdej komórki projektu
summarize_simulation_metrics <- function(raw_df) {
  raw_df %>%
    mutate(
      ci_width = ci_upper - ci_lower,
      covered  = !is.na(ci_lower) & !is.na(ci_upper) &
                 (true_value >= ci_lower) & (true_value <= ci_upper)
    ) %>%
    group_by(method, sigma, N_persons, K_dilemmas, parameter, true_value) %>%
    summarise(
      n_reps         = n(),
      n_valid_est    = sum(!is.na(estimate)),
      n_valid_ci     = sum(!is.na(ci_lower) & !is.na(ci_upper)),
      mean_est       = mean(estimate, na.rm = TRUE),
      bias           = mean(estimate - true_value, na.rm = TRUE),
      mcse_bias      = sd(estimate, na.rm = TRUE) / sqrt(n_valid_est),
      rmse           = sqrt(mean((estimate - true_value)^2, na.rm = TRUE)),
      emp_se         = sd(estimate, na.rm = TRUE),
      ci_width_mean  = mean(ci_width, na.rm = TRUE),
      ci_width_sd    = sd(ci_width, na.rm = TRUE),
      coverage       = ifelse(n_valid_ci > 0,
                              mean(covered[!is.na(ci_lower) & !is.na(ci_upper)]),
                              NA_real_),
      mcse_coverage  = ifelse(n_valid_ci > 0,
                              sqrt(coverage * (1 - coverage) / n_valid_ci),
                              NA_real_),
      rhat_max       = if (all(is.na(rhat))) NA_real_ else max(rhat, na.rm = TRUE),
      prop_converged = if (all(is.na(rhat))) NA_real_ else mean(rhat < 1.05, na.rm = TRUE),
      mean_runtime_s = mean(runtime_sec, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(sigma, N_persons, K_dilemmas, parameter, method)
}
