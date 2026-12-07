# ==============================================================================
# 05_plotting.R — Wizualizacja wyników symulacji Monte Carlo modelu CNI
# ==============================================================================

library(ggplot2)
library(dplyr)

#' Mapa cieplna RMSE w układzie (K, N) w podziale na parametry (C, N, I) i metodę
plot_rmse_heatmap <- function(summary_df, sigma_val = NULL, title_suffix = "") {
  df <- summary_df
  if (!is.null(sigma_val)) {
    df <- df %>% filter(sigma == sigma_val)
  }
  df <- df %>%
    mutate(
      parameter = factor(parameter, levels = c("C", "N", "I")),
      method = factor(method, levels = c("MPTinR", "TreeBUGS"))
    )

  mid_rmse <- mean(range(df$rmse, na.rm = TRUE))

  ggplot(df, aes(x = factor(K_dilemmas), y = factor(N_persons), fill = rmse)) +
    geom_tile(color = "white", linewidth = 0.6) +
    geom_text(
      aes(label = sprintf("%.3f", rmse), color = rmse > mid_rmse),
      fontface = "bold",
      size = 3.5,
      show.legend = FALSE
    ) +
    scale_color_manual(values = c("FALSE" = "#1a1a1a", "TRUE" = "white")) +
    scale_fill_viridis_c(option = "magma", direction = -1, name = "RMSE") +
    facet_grid(method ~ parameter) +
    labs(
      title = paste0("Błąd estymacji (RMSE) parametrów modelu CNI", title_suffix),
      subtitle = "Porównanie podejścia zagregowanego (MPTinR) i hierarchicznego bayesowskiego (TreeBUGS)",
      x = "Liczba bodźców (K)",
      y = "Wielkość badanej próby (N)"
    ) +
    theme_minimal(base_size = 12) +
    theme(
      panel.grid = element_blank(),
      strip.text = element_text(face = "bold"),
      plot.title = element_text(face = "bold")
    )
}

#' Wykres porównawczy szerokości 95% przedziałów (CI vs. CrI)
plot_ci_width_comparison <- function(summary_df) {
  n_levels     <- sort(unique(summary_df$N_persons))
  sigma_levels <- sort(unique(summary_df$sigma))

  df <- summary_df %>%
    mutate(
      parameter = factor(parameter, levels = c("C", "N", "I")),
      method    = factor(method, levels = c("MPTinR", "TreeBUGS")),
      sigma_lab = factor(sprintf("sigma = %.2f", sigma), levels = sprintf("sigma = %.2f", sigma_levels)),
      N_lab     = factor(paste0("N = ", N_persons), levels = paste0("N = ", n_levels))
    )

  ggplot(df, aes(x = K_dilemmas, y = ci_width_mean, color = method, linetype = method, group = interaction(method, N_persons))) +
    geom_line(linewidth = 0.9) +
    geom_point(size = 2.4) +
    facet_grid(sigma_lab + N_lab ~ parameter, scales = "free_y") +
    scale_x_continuous(breaks = sort(unique(df$K_dilemmas))) +
    scale_color_manual(values = c("MPTinR" = "#1f78b4", "TreeBUGS" = "#e31a1c"), name = "Metoda") +
    scale_linetype_manual(values = c("MPTinR" = "dashed", "TreeBUGS" = "solid"), name = "Metoda") +
    labs(
      title = "Średnia szerokość 95% przedziałów ufności (MPTinR) i wiarygodności (TreeBUGS)",
      x = "Liczba bodźców (K)",
      y = "Średnia szerokość 95% przedziału"
    ) +
    theme_minimal(base_size = 11) +
    theme(
      strip.text = element_text(face = "bold", size = 9),
      plot.title = element_text(face = "bold"),
      legend.position = "bottom"
    )
}

#' Wykres wskaźnika pokrycia (Coverage) z linią odniesienia 0.95
plot_coverage_comparison <- function(summary_df) {
  n_levels     <- sort(unique(summary_df$N_persons))
  sigma_levels <- sort(unique(summary_df$sigma))

  df <- summary_df %>%
    mutate(
      parameter = factor(parameter, levels = c("C", "N", "I")),
      method    = factor(method, levels = c("MPTinR", "TreeBUGS")),
      sigma_lab = factor(sprintf("sigma = %.2f", sigma), levels = sprintf("sigma = %.2f", sigma_levels)),
      N_lab     = factor(paste0("N = ", N_persons), levels = paste0("N = ", n_levels))
    )

  ggplot(df, aes(x = factor(K_dilemmas), y = coverage, fill = method)) +
    geom_col(position = position_dodge(width = 0.75), width = 0.65, alpha = 0.9) +
    geom_hline(yintercept = 0.95, linetype = "dashed", color = "black", linewidth = 0.6) +
    facet_grid(sigma_lab + N_lab ~ parameter) +
    scale_y_continuous(limits = c(0, 1.05), breaks = c(0, 0.25, 0.50, 0.75, 1.0)) +
    scale_fill_manual(values = c("MPTinR" = "#1f78b4", "TreeBUGS" = "#e31a1c"), name = "Metoda") +
    labs(
      title = "Wskaźnik pokrycia (Coverage) 95% przedziałów — MPTinR vs. TreeBUGS",
      subtitle = "Linia przerywana oznacza nominalny poziom pokrycia 95%",
      x = "Liczba bodźców (K)",
      y = "Coverage (odsetek pokryć)"
    ) +
    theme_minimal(base_size = 11) +
    theme(
      strip.text = element_text(face = "bold", size = 9),
      plot.title = element_text(face = "bold"),
      legend.position = "bottom"
    )
}
