# ==============================================================================
# generate_clean_visuals.R — 5 super czytelnych wykresów tematycznych z wyników
# ==============================================================================
# Uruchomienie: Rscript scripts/generate_clean_visuals.R
# Wejście:      results/full/full_summary_metrics.csv
# Wyjście:      figures/clean/01_*.png ... 05_*.png

library(dplyr)
library(ggplot2)
library(readr)
library(scales)

sm <- read_csv("results/full/full_summary_metrics.csv", show_col_types = FALSE) %>%
  mutate(
    parameter = factor(parameter, levels = c("C", "N", "I")),
    method    = factor(method, levels = c("MPTinR", "TreeBUGS"))
  )

out_dir <- "figures/clean"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Wspólna, czysta paleta i styl (duże, czytelne fonty, dużo powietrza)
col_methods <- c("MPTinR" = "#2B6CB0", "TreeBUGS" = "#D64045")
col_params  <- c("C" = "#1B9E77", "N" = "#D95F02", "I" = "#7570B3")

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

# ==============================================================================
# WYKRES 1: COVERAGE (POKRYCIE 95%) — MPTinR vs. TreeBUGS wg sigma
# ==============================================================================
cov_df <- sm %>%
  group_by(sigma, method, parameter) %>%
  summarise(mean_cov = mean(coverage, na.rm = TRUE), .groups = "drop") %>%
  mutate(
    sigma_lab = factor(
      case_when(
        sigma == 0    ~ "Brak różnic między ludźmi\n(sigma = 0,00)",
        sigma == 0.25 ~ "Umiarkowane różnice\n(sigma = 0,25)",
        sigma == 0.50 ~ "Duże różnice między ludźmi\n(sigma = 0,50)"
      ),
      levels = c(
        "Brak różnic między ludźmi\n(sigma = 0,00)",
        "Umiarkowane różnice\n(sigma = 0,25)",
        "Duże różnice między ludźmi\n(sigma = 0,50)"
      )
    )
  )

p1 <- ggplot(cov_df, aes(x = parameter, y = mean_cov, fill = method)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.64, alpha = 0.92) +
  geom_text(
    aes(label = sprintf("%.0f%%", 100 * mean_cov)),
    position = position_dodge(width = 0.72),
    vjust = -0.45, size = 3.7, fontface = "bold", color = "#1A202C"
  ) +
  geom_hline(yintercept = 0.95, linetype = "dashed", color = "#1A202C", linewidth = 0.75) +
  facet_wrap(~ sigma_lab, nrow = 1) +
  scale_y_continuous(labels = percent_format(accuracy = 1), limits = c(0, 1.08), breaks = c(0, 0.25, 0.50, 0.75, 0.95, 1.0)) +
  scale_fill_manual(values = col_methods, name = "Metoda estymacji:") +
  labs(
    title    = "1. Jak często 95% przedział trafia w prawdziwą wartość? (Coverage)",
    subtitle = "Czarna przerywana linia = idealny poziom 95%. Gdy ludzie różnią się między sobą, MPTinR traci pokrycie, a TreeBUGS trzyma ~95%.",
    x        = "Parametr modelu CNI",
    y        = "Średnie pokrycie (Coverage)",
    caption  = "Średnia po wszystkich 20 kombinacjach (N, K) w ramach każdego poziomu zróżnicowania sigma."
  ) +
  theme_clean(13)

ggsave(file.path(out_dir, "01_coverage_by_sigma.png"), p1, width = 11.5, height = 5.4, dpi = 300, bg = "white")

# ==============================================================================
# WYKRES 2: PORÓWNANIE BŁĘDU (RMSE) PARAMETRÓW C, N, I (TreeBUGS, sigma = 0.50)
# ==============================================================================
rmse_cni <- sm %>%
  filter(method == "TreeBUGS", sigma == 0.50) %>%
  mutate(
    N_lab = factor(paste0("Wielkość próby N = ", N_persons),
                   levels = paste0("Wielkość próby N = ", sort(unique(N_persons))))
  )

p2 <- ggplot(rmse_cni, aes(x = K_dilemmas, y = rmse, color = parameter, shape = parameter)) +
  geom_hline(yintercept = 0.04, linetype = "dashed", color = "#718096", linewidth = 0.6) +
  geom_hline(yintercept = 0.03, linetype = "dotted", color = "#2F855A", linewidth = 0.7) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 3.0) +
  facet_wrap(~ N_lab, nrow = 1) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_y_continuous(limits = c(0, 0.09), breaks = seq(0, 0.08, by = 0.02)) +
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
  labs(
    title    = "2. Błąd estymacji (RMSE) dla parametrów C, N i I (TreeBUGS, sigma = 0,50)",
    subtitle = "Linia przerywana = próg akceptowalny (0,04); linia kropkowana = wysoka precyzja (0,03). Im niżej, tym mniejszy błąd.",
    x        = "Liczba bodźców (K)",
    y        = "Błąd estymacji (RMSE)",
    caption  = "Parametr C (na szczycie drzewa) ma zawsze najniższy błąd; N i I wymagają większej liczby bodźców K lub większej próby N."
  ) +
  theme_clean(13)

ggsave(file.path(out_dir, "02_rmse_parameters_cni.png"), p2, width = 12, height = 5.2, dpi = 300, bg = "white")

# ==============================================================================
# WYKRES 3: EFEKT MALEJĄCYCH KORZYŚCI (PRÓG K = 48)
# ==============================================================================
dim_df <- sm %>%
  filter(method == "TreeBUGS", sigma == 0.50) %>%
  group_by(parameter, K_dilemmas) %>%
  summarise(mean_rmse = mean(rmse), .groups = "drop") %>%
  arrange(parameter, K_dilemmas) %>%
  group_by(parameter) %>%
  mutate(
    pct_drop = 100 * (lag(mean_rmse) - mean_rmse) / lag(mean_rmse),
    lbl = ifelse(is.na(pct_drop), sprintf("%.3f", mean_rmse),
                 sprintf("%.3f\n(-%.1f%%)", mean_rmse, pct_drop))
  ) %>%
  ungroup()

p3 <- ggplot(dim_df, aes(x = K_dilemmas, y = mean_rmse, color = parameter)) +
  annotate("rect", xmin = 48, xmax = 68, ymin = -Inf, ymax = Inf, fill = "#EDF2F7", alpha = 0.85) +
  geom_vline(xintercept = 48, linetype = "dashed", color = "#4A5568", linewidth = 0.75) +
  annotate("text", x = 58, y = 0.056, label = "Strefa malejących\nkorzyści (K > 48)",
           size = 3.1, fontface = "bold", color = "#4A5568", lineheight = 1.1) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3.2) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 16),
    aes(label = lbl),
    vjust = -0.9, size = 3.2, fontface = "bold", show.legend = FALSE
  ) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 48),
    aes(label = lbl),
    hjust = 1.15, vjust = -0.35, size = 3.1, fontface = "bold", show.legend = FALSE, lineheight = 0.95
  ) +
  geom_text(
    data = dim_df %>% filter(K_dilemmas == 64),
    aes(label = lbl),
    vjust = -0.8, size = 3.1, fontface = "bold", show.legend = FALSE, lineheight = 0.95
  ) +
  facet_wrap(~ parameter, nrow = 1, labeller = labeller(
    parameter = c("C" = "Parametr C (konsekwencje)", "N" = "Parametr N (normy)", "I" = "Parametr I (bezczynność)")
  )) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64), limits = c(12, 68)) +
  scale_y_continuous(limits = c(0.02, 0.062)) +
  scale_color_manual(values = col_params, guide = "none") +
  labs(
    title    = "3. Efekt malejących korzyści: czy warto dawać więcej niż 48 bodźców?",
    subtitle = "Średni błąd RMSE (TreeBUGS, sigma = 0,50). Wydłużenie badania z 48 do 64 bodźców zmniejsza błąd już tylko o ok. 3,5–4% dla C i I.",
    x        = "Liczba bodźców (K)",
    y        = "Średni błąd RMSE (po wszystkich N)",
    caption  = "W nawiasach podano procentowy spadek błędu względem poprzedniego progu K."
  ) +
  theme_clean(13)

ggsave(file.path(out_dir, "03_diminishing_returns_K.png"), p3, width = 12, height = 5.2, dpi = 300, bg = "white")

# ==============================================================================
# WYKRES 4: CZYTELNA MAPA CIEPLNA RMSE (sigma = 0.50, MPTinR vs. TreeBUGS)
# ==============================================================================
heat_df <- sm %>% filter(sigma == 0.50)
mid_rmse <- mean(range(heat_df$rmse))

p4 <- ggplot(heat_df, aes(x = factor(K_dilemmas), y = factor(N_persons), fill = rmse)) +
  geom_tile(color = "white", linewidth = 0.9) +
  geom_text(
    aes(label = sprintf("%.3f", rmse), color = rmse > mid_rmse),
    fontface = "bold", size = 3.9, show.legend = FALSE
  ) +
  scale_color_manual(values = c("FALSE" = "#1A202C", "TRUE" = "white")) +
  scale_fill_viridis_c(option = "magma", direction = -1, name = "RMSE\n(jaśniej = lepiej)") +
  facet_grid(method ~ parameter, labeller = labeller(
    parameter = c("C" = "Parametr C", "N" = "Parametr N", "I" = "Parametr I")
  )) +
  labs(
    title    = "4. Mapa błędu estymacji (RMSE) dla realistycznej próby zróżnicowanej (sigma = 0,50)",
    subtitle = "Prawy górny róg (duże N i duże K) = najmniejszy błąd. Lewy dolny róg (N = 30, K = 16) = największy błąd.",
    x        = "Liczba bodźców (K)",
    y        = "Wielkość badanej próby (N)",
    caption  = "Uwaga: choć w niektórych komórkach MPTinR ma zbliżone RMSE, jego pokrycie 95% przedziałów spada wtedy poniżej 70% (por. Wykres 1)."
  ) +
  theme_clean(13) +
  theme(panel.grid = element_blank(), legend.position = "right")

ggsave(file.path(out_dir, "04_rmse_heatmap_sigma050.png"), p4, width = 11.5, height = 6.2, dpi = 300, bg = "white")

# ==============================================================================
# WYKRES 5: SZEROKOŚĆ 95% PRZEDZIAŁÓW — PRZEJRZYSTE PORÓWNANIE (N = 60 i N = 100)
# ==============================================================================
wid_df <- sm %>%
  filter(sigma %in% c(0.00, 0.50), N_persons %in% c(60, 100)) %>%
  mutate(
    panel_row = factor(
      sprintf("sigma = %.2f\nN = %d", sigma, N_persons),
      levels = c("sigma = 0.00\nN = 60", "sigma = 0.00\nN = 100",
                 "sigma = 0.50\nN = 60", "sigma = 0.50\nN = 100")
    )
  )

p5 <- ggplot(wid_df, aes(x = K_dilemmas, y = ci_width_mean, color = method, linetype = method)) +
  geom_hline(yintercept = 0.15, linetype = "dotted", color = "#718096", linewidth = 0.65) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.8) +
  facet_grid(panel_row ~ parameter, labeller = labeller(
    parameter = c("C" = "Parametr C", "N" = "Parametr N", "I" = "Parametr I")
  )) +
  scale_x_continuous(breaks = c(16, 24, 36, 48, 64)) +
  scale_color_manual(values = col_methods, name = "Metoda estymacji:") +
  scale_linetype_manual(values = c("MPTinR" = "dashed", "TreeBUGS" = "solid"), name = "Metoda estymacji:") +
  labs(
    title    = "5. Średnia szerokość 95% przedziału ufności (MPTinR) vs. wiarygodności (TreeBUGS)",
    subtitle = "Linia kropkowana = próg 0,15. Przy sigma = 0,50 przedział MPTinR jest sztucznie wąski (stąd słabe pokrycie), a TreeBUGS uczciwie szerszy.",
    x        = "Liczba bodźców (K)",
    y        = "Średnia szerokość 95% przedziału",
    caption  = "Pokazano dwa typowe rozmiary próby (N = 60 i N = 100) dla przejrzystości."
  ) +
  theme_clean(12.5) +
  theme(strip.text.y = element_text(angle = 0, size = 10, face = "bold"))

ggsave(file.path(out_dir, "05_ci_width_comparison.png"), p5, width = 11.5, height = 7.6, dpi = 300, bg = "white")

cat("Wygenerowano wszystkie 5 czytelnych wykresów w:", out_dir, "\n")
