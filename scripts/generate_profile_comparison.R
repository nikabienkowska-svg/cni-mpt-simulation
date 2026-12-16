# ==============================================================================
# generate_profile_comparison.R — Porównanie Profilu 1 (baseline) vs. Profilu 2 (high_cn)
# ==============================================================================
# Uruchomienie: Rscript scripts/generate_profile_comparison.R
# Wyjście:
#   - results/comparison_baseline_vs_high_cn.csv
#   - figures/clean/06_profile_comparison_rmse_width.png
#   - figures/clean/07_profile_comparison_I_by_K.png

library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(scales)

sm_b <- read_csv("results/full/full_summary_metrics.csv", show_col_types = FALSE) %>%
  mutate(profile = "baseline")
sm_h <- read_csv("results/high_cn/high_cn_summary_metrics.csv", show_col_types = FALSE) %>%
  mutate(profile = "high_cn")

sm_all <- bind_rows(sm_b, sm_h) %>%
  mutate(
    parameter = factor(parameter, levels = c("C", "N", "I")),
    method    = factor(method, levels = c("MPTinR", "TreeBUGS")),
    profile_lab = factor(
      ifelse(profile == "baseline",
             "Profil 1: bazowy\n(C=0,30; N=0,40; I=0,50)\n(1-C)(1-N) = 0,42",
             "Profil 2: wysokie C i N\n(C=0,40; N=0,60; I=0,50)\n(1-C)(1-N) = 0,24"),
      levels = c(
        "Profil 1: bazowy\n(C=0,30; N=0,40; I=0,50)\n(1-C)(1-N) = 0,42",
        "Profil 2: wysokie C i N\n(C=0,40; N=0,60; I=0,50)\n(1-C)(1-N) = 0,24"
      )
    )
  )

# 1. TABELA PORÓWNAWCZA CSV ----------------------------------------------------
comp_tbl <- sm_all %>%
  group_by(sigma, method, parameter, profile) %>%
  summarise(
    mean_abs_bias = mean(abs(bias), na.rm = TRUE),
    mean_rmse     = mean(rmse, na.rm = TRUE),
    mean_width    = mean(ci_width_mean, na.rm = TRUE),
    mean_coverage = mean(coverage, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  pivot_wider(
    names_from  = profile,
    values_from = c(mean_abs_bias, mean_rmse, mean_width, mean_coverage)
  ) %>%
  mutate(
    rmse_change_pct  = round(100 * (mean_rmse_high_cn - mean_rmse_baseline) / mean_rmse_baseline, 1),
    width_change_pct = round(100 * (mean_width_high_cn - mean_width_baseline) / mean_width_baseline, 1)
  ) %>%
  arrange(sigma, method, parameter)

write_csv(comp_tbl, "results/comparison_baseline_vs_high_cn.csv")

# Wspólny styl wykresów
col_profiles <- c(
  "Profil 1: bazowy\n(C=0,30; N=0,40; I=0,50)\n(1-C)(1-N) = 0,42" = "#3182CE",
  "Profil 2: wysokie C i N\n(C=0,40; N=0,60; I=0,50)\n(1-C)(1-N) = 0,24" = "#E53E3E"
)

theme_clean <- function(base_size = 13) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title       = element_text(face = "bold", size = base_size + 2, margin = margin(b = 4)),
      plot.subtitle    = element_text(color = "#4A5568", size = base_size - 1, margin = margin(b = 12)),
      plot.caption     = element_text(color = "#718096", size = base_size - 3, hjust = 0),
      strip.text       = element_text(face = "bold", size = base_size, color = "#1A202C"),
      strip.background = element_rect(fill = "#EDF2F7", color = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.4),
      legend.position  = "bottom",
      legend.title     = element_text(face = "bold"),
      plot.margin      = margin(14, 16, 12, 14)
    )
}

# 2. WYKRES 6: PORÓWNANIE RMSE I SZEROKOŚCI PRZEDZIAŁU (PROFIL 1 vs PROFIL 2) --
# Dla TreeBUGS w podziale na 3 poziomy sigma (wyraźnie pokazuje skok wyłącznie na I!)
bar_df <- sm_all %>%
  filter(method == "TreeBUGS") %>%
  group_by(sigma, parameter, profile_lab) %>%
  summarise(
    rmse  = mean(rmse),
    width = mean(ci_width_mean),
    .groups = "drop"
  ) %>%
  mutate(
    sigma_lab = factor(
      case_when(
        sigma == 0    ~ "Próba jednorodna\n(sigma = 0,00)",
        sigma == 0.25 ~ "Umiarkowane różnice\n(sigma = 0,25)",
        sigma == 0.50 ~ "Silne różnice\n(sigma = 0,50)"
      ),
      levels = c("Próba jednorodna\n(sigma = 0,00)",
                 "Umiarkowane różnice\n(sigma = 0,25)",
                 "Silne różnice\n(sigma = 0,50)")
    )
  )

# Obliczamy etykiety % zmiany do pokazania nad słupkami Profilu 2
delta_df <- bar_df %>%
  group_by(sigma_lab, parameter) %>%
  summarise(
    y_max = max(rmse),
    pct   = 100 * (rmse[2] - rmse[1]) / rmse[1],
    lbl   = sprintf("%+.0f%%", pct),
    .groups = "drop"
  )

p6 <- ggplot(bar_df, aes(x = parameter, y = rmse, fill = profile_lab)) +
  geom_col(position = position_dodge(width = 0.74), width = 0.65, alpha = 0.92) +
  geom_text(
    aes(label = sprintf("%.3f", rmse)),
    position = position_dodge(width = 0.74),
    vjust = -0.45, size = 3.2, fontface = "bold", color = "#1A202C"
  ) +
  geom_label(
    data = delta_df %>% filter(parameter == "I"),
    aes(x = parameter, y = y_max + 0.0085, label = paste0("Zmiana dla I: ", lbl)),
    inherit.aes = FALSE,
    fill = "#FFF5F5", color = "#C53030", fontface = "bold", size = 3.2, label.size = 0.4
  ) +
  facet_wrap(~ sigma_lab, nrow = 1) +
  scale_y_continuous(limits = c(0, 0.066), breaks = seq(0, 0.06, by = 0.01)) +
  scale_fill_manual(values = col_profiles, name = "Profil parametrów:") +
  labs(
    title    = "6. Wpływ wysokich wartości C i N na błąd estymacji (RMSE) — TreeBUGS",
    subtitle = "Prawdziwe I = 0,50 nie zmieniło się, ale spadek (1-C)(1-N) z 0,42 do 0,24 podnosi błąd RMSE parametru I o +29% do +60%.",
    x        = "Parametr modelu CNI",
    y        = "Średni błąd RMSE (po wszystkich N i K)",
    caption  = "Dla parametrów C i N błąd RMSE niemal nie ulega zmianie; cały koszt strukturalnego 'wąskiego gardła' drzewa ponosi parametr I."
  ) +
  theme_clean(13)

ggsave("figures/clean/06_profile_comparison_rmse_width.png", p6, width = 12, height = 5.8, dpi = 300, bg = "white")

# 3. WYKRES 7: PARAMETR I W FUNKCJI K (PROFIL 1 vs PROFIL 2, sigma = 0.50) -----
i_df <- sm_all %>%
  filter(method == "TreeBUGS", sigma == 0.50, parameter == "I") %>%
  mutate(
    N_lab = factor(paste0("Wielkość próby N = ", N_persons),
                   levels = paste0("Wielkość próby N = ", sort(unique(N_persons))))
  )

p7 <- ggplot(i_df, aes(x = K_dilemmas, y = rmse, color = profile_lab, linetype = profile_lab)) +
  geom_hline(yintercept = 0.04, linetype = "dashed", color = "#718096", linewidth = 0.6) +
  geom_hline(yintercept = 0.03, linetype = "dotted", color = "#2F855A", linewidth = 0.7) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3.0) +
  facet_wrap(~ N_lab, nrow = 1) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_y_continuous(limits = c(0.015, 0.095), breaks = seq(0.02, 0.09, by = 0.02)) +
  scale_color_manual(values = col_profiles, name = "Profil parametrów:") +
  scale_linetype_manual(values = c("solid", "solid"), guide = "none") +
  labs(
    title    = "7. Parametr I (bezczynność): ile więcej bodźców (K) potrzeba przy wysokich C i N?",
    subtitle = "TreeBUGS, sigma = 0,50. Linia przerywana = próg 0,04; kropkowana = wysoka precyzja 0,03.",
    x        = "Liczba bodźców (K)",
    y        = "Błąd estymacji parametru I (RMSE)",
    caption  = "Przy wysokich C i N (czerwona linia) nawet N = 60, K = 64 nie schodzi poniżej 0,04; wysoką precyzję (< 0,03) daje dopiero N = 100–150 przy K = 64."
  ) +
  theme_clean(13)

ggsave("figures/clean/07_profile_comparison_I_by_K.png", p7, width = 12, height = 5.5, dpi = 300, bg = "white")

cat("Zapisano tabelę comparison_baseline_vs_high_cn.csv oraz wykresy 06 i 07!\n")
