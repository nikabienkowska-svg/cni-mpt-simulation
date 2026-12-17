# ==============================================================================
# generate_apa7_figures.R — 7 czystych rycin w standardzie APA 7 (język polski)
# ==============================================================================
# Uruchomienie: Rscript scripts/generate_apa7_figures.R
# Wyjście:      figures/thesis_apa7/ryc01_*.png ... ryc07_*.png (300 DPI)
# Cechy APA 7:
#   - Brak wbudowanych tytułów, podtytułów i uwag w pliku PNG (te trafiają do
#     tekstu pracy w Wordzie/LaTeXu)
#   - Polskie przecinki dziesiętne (0,04 zamiast 0.04)
#   - Spójna terminologia promotora: Liczba bodźców (K), Wielkość badanej próby (N)

library(dplyr)
library(readr)
library(ggplot2)
library(scales)

fmt_pl <- function(x, digits = 3) {
  gsub("\\.", ",", sprintf(paste0("%.", digits, "f"), x))
}

lab_num_pl <- function(accuracy = 0.01) {
  label_number(accuracy = accuracy, decimal.mark = ",")
}

sm_b <- read_csv("results/full/full_summary_metrics.csv", show_col_types = FALSE) %>%
  mutate(profile = "baseline")
sm_h <- read_csv("results/high_cn/high_cn_summary_metrics.csv", show_col_types = FALSE) %>%
  mutate(profile = "high_cn")

sm_b <- sm_b %>%
  mutate(
    parameter = factor(parameter, levels = c("C", "N", "I")),
    method    = factor(method, levels = c("MPTinR", "TreeBUGS"))
  )

sm_all <- bind_rows(sm_b, sm_h) %>%
  mutate(
    parameter = factor(parameter, levels = c("C", "N", "I")),
    method    = factor(method, levels = c("MPTinR", "TreeBUGS")),
    profile_lab = factor(
      ifelse(profile == "baseline",
             "Profil 1: bazowy (C = 0,30; N = 0,40; I = 0,50)",
             "Profil 2: wysokie C i N (C = 0,40; N = 0,60; I = 0,50)"),
      levels = c(
        "Profil 1: bazowy (C = 0,30; N = 0,40; I = 0,50)",
        "Profil 2: wysokie C i N (C = 0,40; N = 0,60; I = 0,50)"
      )
    )
  )

out_dir <- "figures/thesis_apa7"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

col_methods  <- c("MPTinR" = "#2B6CB0", "TreeBUGS" = "#D64045")
col_params   <- c("C" = "#1B9E77", "N" = "#D95F02", "I" = "#7570B3")
col_profiles <- c(
  "Profil 1: bazowy (C = 0,30; N = 0,40; I = 0,50)"       = "#2B6CB0",
  "Profil 2: wysokie C i N (C = 0,40; N = 0,60; I = 0,50)" = "#D64045"
)

theme_apa <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      axis.title       = element_text(face = "bold", color = "#1A202C"),
      axis.text        = element_text(color = "#1A202C"),
      strip.text       = element_text(face = "bold", size = base_size - 0.5, color = "#1A202C"),
      strip.background = element_rect(fill = "#EDF2F7", color = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.4),
      legend.position  = "bottom",
      legend.title     = element_text(face = "bold"),
      plot.margin      = margin(10, 12, 8, 10)
    )
}

# ==============================================================================
# RYCINA 1: Wskaźnik pokrycia (Coverage) 95% przedziałów wg sigma
# ==============================================================================
cov_df <- sm_b %>%
  group_by(sigma, method, parameter) %>%
  summarise(mean_cov = mean(coverage, na.rm = TRUE), .groups = "drop") %>%
  mutate(
    sigma_lab = factor(
      case_when(
        sigma == 0    ~ "Próba jednorodna (\u03C3 = 0,00)",
        sigma == 0.25 ~ "Umiarkowane zróżnicowanie (\u03C3 = 0,25)",
        sigma == 0.50 ~ "Silne zróżnicowanie (\u03C3 = 0,50)"
      ),
      levels = c(
        "Próba jednorodna (\u03C3 = 0,00)",
        "Umiarkowane zróżnicowanie (\u03C3 = 0,25)",
        "Silne zróżnicowanie (\u03C3 = 0,50)"
      )
    )
  )

p1 <- ggplot(cov_df, aes(x = parameter, y = mean_cov, fill = method)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.64, alpha = 0.92) +
  geom_text(
    aes(label = paste0(fmt_pl(100 * mean_cov, 0), "%")),
    position = position_dodge(width = 0.72),
    vjust = -0.45, size = 3.5, fontface = "bold", color = "#1A202C"
  ) +
  geom_hline(yintercept = 0.95, linetype = "dashed", color = "#1A202C", linewidth = 0.7) +
  facet_wrap(~ sigma_lab, nrow = 1) +
  scale_y_continuous(
    labels = label_percent(accuracy = 1, decimal.mark = ","),
    limits = c(0, 1.08),
    breaks = c(0, 0.25, 0.50, 0.75, 0.95, 1.0)
  ) +
  scale_fill_manual(values = col_methods, name = "Metoda estymacji:") +
  labs(x = "Parametr modelu CNI", y = "Średni wskaźnik pokrycia (Coverage)") +
  theme_apa(12)

ggsave(file.path(out_dir, "ryc01_coverage_wg_sigma.png"), p1, width = 11, height = 4.6, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 2: Błąd estymacji (RMSE) dla C, N i I (TreeBUGS, sigma = 0,50)
# ==============================================================================
rmse_cni <- sm_b %>%
  filter(method == "TreeBUGS", sigma == 0.50) %>%
  mutate(
    N_lab = factor(paste0("N = ", N_persons), levels = paste0("N = ", sort(unique(N_persons))))
  )

p2 <- ggplot(rmse_cni, aes(x = K_dilemmas, y = rmse, color = parameter, shape = parameter)) +
  geom_hline(yintercept = 0.04, linetype = "dashed", color = "#718096", linewidth = 0.6) +
  geom_hline(yintercept = 0.03, linetype = "dotted", color = "#2F855A", linewidth = 0.7) +
  geom_line(linewidth = 1.05) +
  geom_point(size = 2.8) +
  facet_wrap(~ N_lab, nrow = 1) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_y_continuous(labels = lab_num_pl(0.01), limits = c(0, 0.09), breaks = seq(0, 0.08, by = 0.02)) +
  scale_color_manual(
    values = col_params,
    name   = "Parametr:",
    labels = c("C" = "C (konsekwencje)", "N" = "N (normy)", "I" = "I (bezczynność)")
  ) +
  scale_shape_manual(
    values = c("C" = 16, "N" = 17, "I" = 15),
    name   = "Parametr:",
    labels = c("C" = "C (konsekwencje)", "N" = "N (normy)", "I" = "I (bezczynność)")
  ) +
  labs(x = "Liczba bodźców (K)", y = "Błąd estymacji (RMSE)") +
  theme_apa(12)

ggsave(file.path(out_dir, "ryc02_rmse_parametry_CNI.png"), p2, width = 11.5, height = 4.4, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 3: Efekt malejących korzyści (próg K = 48, poprawione etykiety)
# ==============================================================================
dim_df <- sm_b %>%
  filter(method == "TreeBUGS", sigma == 0.50) %>%
  group_by(parameter, K_dilemmas) %>%
  summarise(mean_rmse = mean(rmse), .groups = "drop") %>%
  arrange(parameter, K_dilemmas) %>%
  group_by(parameter) %>%
  mutate(
    pct_drop = 100 * (lag(mean_rmse) - mean_rmse) / lag(mean_rmse),
    lbl = ifelse(is.na(pct_drop), fmt_pl(mean_rmse, 3),
                 paste0(fmt_pl(mean_rmse, 3), "\n(\u2212", fmt_pl(pct_drop, 1), "%)"))
  ) %>%
  ungroup()

p3 <- ggplot(dim_df, aes(x = K_dilemmas, y = mean_rmse, color = parameter)) +
  annotate("rect", xmin = 48, xmax = 68, ymin = -Inf, ymax = Inf, fill = "#EDF2F7", alpha = 0.85) +
  geom_vline(xintercept = 48, linetype = "dashed", color = "#4A5568", linewidth = 0.7) +
  annotate("text", x = 58, y = 0.0565, label = "Strefa malejących\nkorzyści (K > 48)",
           size = 3.1, fontface = "bold", color = "#4A5568", lineheight = 1.1) +
  geom_line(linewidth = 1.15) +
  geom_point(size = 3.0) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 16),
    aes(label = lbl),
    vjust = -0.9, size = 3.2, fontface = "bold", show.legend = FALSE
  ) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 48),
    aes(label = lbl),
    vjust = 1.45, hjust = 0.5, size = 3.0, fontface = "bold", show.legend = FALSE, lineheight = 0.95
  ) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 64),
    aes(label = lbl),
    vjust = -0.8, size = 3.0, fontface = "bold", show.legend = FALSE, lineheight = 0.95
  ) +
  facet_wrap(~ parameter, nrow = 1, labeller = labeller(
    parameter = c("C" = "Parametr C (konsekwencje)", "N" = "Parametr N (normy)", "I" = "Parametr I (bezczynność)")
  )) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64), limits = c(12, 69)) +
  scale_y_continuous(labels = lab_num_pl(0.01), limits = c(0.018, 0.062)) +
  scale_color_manual(values = col_params, guide = "none") +
  labs(x = "Liczba bodźców (K)", y = "Średni błąd RMSE (po wszystkich N)") +
  theme_apa(12)

ggsave(file.path(out_dir, "ryc03_efekt_malejacych_korzysci.png"), p3, width = 11.5, height = 4.6, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 4: Mapa cieplna RMSE (profil bazowy, sigma = 0,50)
# ==============================================================================
heat_df <- sm_b %>% filter(sigma == 0.50)
mid_rmse <- mean(range(heat_df$rmse))

p4 <- ggplot(heat_df, aes(x = factor(K_dilemmas), y = factor(N_persons), fill = rmse)) +
  geom_tile(color = "white", linewidth = 0.85) +
  geom_text(
    aes(label = fmt_pl(rmse, 3), color = rmse > mid_rmse),
    fontface = "bold", size = 3.7, show.legend = FALSE
  ) +
  scale_color_manual(values = c("FALSE" = "#1A202C", "TRUE" = "white")) +
  scale_fill_viridis_c(option = "magma", direction = -1, labels = lab_num_pl(0.01), name = "RMSE") +
  facet_grid(method ~ parameter, labeller = labeller(
    parameter = c("C" = "Parametr C", "N" = "Parametr N", "I" = "Parametr I")
  )) +
  labs(x = "Liczba bodźców (K)", y = "Wielkość badanej próby (N)") +
  theme_apa(12) +
  theme(panel.grid = element_blank(), legend.position = "right")

ggsave(file.path(out_dir, "ryc04_mapa_cieplna_rmse_sigma050.png"), p4, width = 11, height = 5.4, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 5: Średnia szerokość 95% przedziałów (MPTinR vs. TreeBUGS)
# ==============================================================================
wid_df <- sm_b %>%
  filter(sigma %in% c(0.00, 0.50), N_persons %in% c(60, 100)) %>%
  mutate(
    panel_row = factor(
      paste0("\u03C3 = ", fmt_pl(sigma, 2), "\nN = ", N_persons),
      levels = c("\u03C3 = 0,00\nN = 60", "\u03C3 = 0,00\nN = 100",
                 "\u03C3 = 0,50\nN = 60", "\u03C3 = 0,50\nN = 100")
    )
  )

p5 <- ggplot(wid_df, aes(x = K_dilemmas, y = ci_width_mean, color = method, linetype = method)) +
  geom_hline(yintercept = 0.15, linetype = "dotted", color = "#718096", linewidth = 0.65) +
  geom_line(linewidth = 1.05) +
  geom_point(size = 2.6) +
  facet_grid(panel_row ~ parameter, labeller = labeller(
    parameter = c("C" = "Parametr C", "N" = "Parametr N", "I" = "Parametr I")
  )) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_y_continuous(labels = lab_num_pl(0.05)) +
  scale_color_manual(values = col_methods, name = "Metoda estymacji:") +
  scale_linetype_manual(values = c("MPTinR" = "dashed", "TreeBUGS" = "solid"), name = "Metoda estymacji:") +
  labs(x = "Liczba bodźców (K)", y = "Średnia szerokość 95% przedziału") +
  theme_apa(12) +
  theme(strip.text.y = element_text(angle = 0, size = 10, face = "bold"))

ggsave(file.path(out_dir, "ryc05_szerokosc_przedzialow.png"), p5, width = 11, height = 6.8, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 6: Porównanie Profilu 1 (bazowy) vs. Profilu 2 (wysokie C i N) — RMSE
# ==============================================================================
bar_df <- sm_all %>%
  filter(method == "TreeBUGS") %>%
  group_by(sigma, parameter, profile_lab) %>%
  summarise(rmse = mean(rmse), .groups = "drop") %>%
  mutate(
    sigma_lab = factor(
      case_when(
        sigma == 0    ~ "Próba jednorodna (\u03C3 = 0,00)",
        sigma == 0.25 ~ "Umiarkowane zróżnicowanie (\u03C3 = 0,25)",
        sigma == 0.50 ~ "Silne zróżnicowanie (\u03C3 = 0,50)"
      ),
      levels = c(
        "Próba jednorodna (\u03C3 = 0,00)",
        "Umiarkowane zróżnicowanie (\u03C3 = 0,25)",
        "Silne zróżnicowanie (\u03C3 = 0,50)"
      )
    )
  )

delta_df <- bar_df %>%
  group_by(sigma_lab, parameter) %>%
  summarise(
    y_max = max(rmse),
    pct   = 100 * (rmse[2] - rmse[1]) / rmse[1],
    lbl   = paste0("Zmiana dla I: +", fmt_pl(pct, 0), "%"),
    .groups = "drop"
  )

p6 <- ggplot(bar_df, aes(x = parameter, y = rmse, fill = profile_lab)) +
  geom_col(position = position_dodge(width = 0.74), width = 0.65, alpha = 0.92) +
  geom_text(
    aes(label = fmt_pl(rmse, 3)),
    position = position_dodge(width = 0.74),
    vjust = -0.45, size = 3.1, fontface = "bold", color = "#1A202C"
  ) +
  geom_label(
    data = delta_df %>% filter(parameter == "I"),
    aes(x = parameter, y = y_max + 0.0085, label = lbl),
    inherit.aes = FALSE,
    fill = "#FFF5F5", color = "#C53030", fontface = "bold", size = 3.1, linewidth = 0.4
  ) +
  facet_wrap(~ sigma_lab, nrow = 1) +
  scale_y_continuous(labels = lab_num_pl(0.01), limits = c(0, 0.066), breaks = seq(0, 0.06, by = 0.01)) +
  scale_fill_manual(values = col_profiles, name = "Profil parametrów:") +
  labs(x = "Parametr modelu CNI", y = "Średni błąd RMSE (po wszystkich N i K)") +
  theme_apa(12)

ggsave(file.path(out_dir, "ryc06_porownanie_profili_rmse.png"), p6, width = 11.5, height = 4.9, dpi = 300, bg = "white")

# ==============================================================================
# RYCINA 7: Parametr I w funkcji K — Profil 1 vs. Profil 2 (TreeBUGS, sigma = 0,50)
# ==============================================================================
i_df <- sm_all %>%
  filter(method == "TreeBUGS", sigma == 0.50, parameter == "I") %>%
  mutate(
    N_lab = factor(paste0("N = ", N_persons), levels = paste0("N = ", sort(unique(N_persons))))
  )

p7 <- ggplot(i_df, aes(x = K_dilemmas, y = rmse, color = profile_lab)) +
  geom_hline(yintercept = 0.04, linetype = "dashed", color = "#718096", linewidth = 0.6) +
  geom_hline(yintercept = 0.03, linetype = "dotted", color = "#2F855A", linewidth = 0.7) +
  geom_line(linewidth = 1.15) +
  geom_point(size = 2.8) +
  facet_wrap(~ N_lab, nrow = 1) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_y_continuous(labels = lab_num_pl(0.02), limits = c(0.015, 0.095), breaks = seq(0.02, 0.09, by = 0.02)) +
  scale_color_manual(values = col_profiles, name = "Profil parametrów:") +
  labs(x = "Liczba bodźców (K)", y = "Błąd estymacji parametru I (RMSE)") +
  theme_apa(12)

ggsave(file.path(out_dir, "ryc07_parametr_I_porownanie_profili.png"), p7, width = 11.5, height = 4.6, dpi = 300, bg = "white")

cat("Wygenerowano wszystkie 7 czystych rycin APA 7 w:", out_dir, "\n")
