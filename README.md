# Symulacyjne badanie precyzji estymacji parametrów modelu CNI (`MPTinR` vs. `TreeBUGS`)

Repozytorium kodu, szablonu pracy i materiałów do pracy licencjackiej:

> **Temat:** *Symulacyjne badanie wpływu liczby bodźców oraz wielkości badanej próby na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction.*

## Struktura projektu

```text
.
├── cni-mpt-simulation.Rproj           # Plik projektu RStudio
├── models/
│   └── cni.eqn                        # Równania drzewa CNI w formacie EQN (MPTinR & TreeBUGS)
├── R/
│   ├── 00_setup.R                     # Instalacja i weryfikacja pakietów R + JAGS + sessionInfo
│   ├── 01_data_generation.R           # Generowanie danych (jednorodne i hierarchiczne latent-trait)
│   ├── 02_estimation_mptinr.R         # Estymacja zagregowana (MPTinR) + 95% przedziały ufności (CI)
│   ├── 03_estimation_treebugs.R       # Estymacja hierarchiczna bayesowska (TreeBUGS / traitMPT) + 95% CrI i R-hat
│   ├── 04_metrics.R                   # Obliczanie Bias, RMSE, szerokości 95% CI/CrI, Coverage oraz zbieżności
│   └── 05_plotting.R                  # Wykresy (mapy cieplne RMSE, porównania MPTinR vs TreeBUGS, coverage)
├── scripts/
│   ├── run_pilot_test.R               # Szybki test pilotażowy (mała liczba replikacji)
│   └── run_full_simulation.R          # Pełna symulacja Monte Carlo (do rozdziałów Metodologia i Wyniki)
├── results/
│   ├── pilot/                         # Wyniki testu pilotażowego (.rds, .csv)
│   └── full/                          # Wyniki pełnej symulacji (.rds, .csv)
├── figures/                           # Wygenerowane wykresy (PNG)
├── thesis/
│   └── praca_licencjacka_szablon_APA7.docx  # Szablon pracy licencjackiej (APA 7, Times New Roman 12 pt)
├── bibliography/
│   ├── references.bib                 # Bibliografia BibTeX (do Zotero / Quarto)
│   ├── references.ris                 # Bibliografia RIS (1-klikowy import do Zotero)
│   └── ZOTERO_INSTRUKCJA.md           # Krótka instrukcja konfiguracji Zotero + Word
└── archive/
    └── prototype/                     # Pierwotny prototyp skryptu R
```

## Wymagania środowiskowe

1. **R** (zalecane >= 4.3)
2. **JAGS** (wymagany przez `rjags` i `TreeBUGS`):
   - macOS (Homebrew): `brew install jags`
   - Windows: instalator z [sourceforge.net/projects/mcmc-jags](https://sourceforge.net/projects/mcmc-jags/)
3. **Pakiety R**: `MPTinR`, `TreeBUGS`, `rjags`, `runjags`, `coda`, `dplyr`, `tidyr`, `purrr`, `tibble`, `ggplot2`, `readr`, `scales`

## Uruchomienie

### 1. Weryfikacja środowiska
```r
source("R/00_setup.R")
```

### 2. Test pilotażowy (mała liczba replikacji)
```bash
Rscript scripts/run_pilot_test.R
```
Wyniki zapisywane są w `results/pilot/` (`pilot_raw_results.rds`, `pilot_raw_results.csv`, `pilot_summary_metrics.csv`), a wykresy w `figures/`.

### 3. Pełna symulacja (kolejny etap pracy)
```bash
Rscript scripts/run_full_simulation.R
```

## Metryki oceny estymacji

Dla każdego parametru modelu CNI ($C$, $N$, $I$), metody estymacji (`MPTinR` vs. `TreeBUGS`), kombinacji $(N, K)$ oraz poziomu heterogeniczności indywidualnej ($\sigma$ na skali probitowej) wyznaczane są:
- **Bias** (obciążenie): $\frac{1}{R}\sum_{r=1}^R (\hat{\theta}_r - \theta)$
- **RMSE** (pierwiastek błędu średniokwadratowego): $\sqrt{\frac{1}{R}\sum_{r=1}^R (\hat{\theta}_r - \theta)^2}$
- **Szerokość 95% przedziału** (95% CI w `MPTinR`, 95% CrI w `TreeBUGS`): $\frac{1}{R}\sum_{r=1}^R (U_r - L_r)$
- **Coverage** (wskaźnik pokrycia): odsetek replikacji, w których prawdziwa wartość $\theta \in [L_r, U_r]$
- **Zbieżność MCMC** (dla `TreeBUGS`): maksymalny wskaźnik Gelmana–Rubina ($\hat{R}$) oraz odsetek replikacji ze zbieżnością ($\hat{R} < 1.05$)

## Odtwarzalność (Open Science)

Wszystkie symulacje korzystają z jawnie ustawionego ziarna losowości (`set.seed()`), wspólnego pliku modelu `models/cni.eqn` oraz zapisu metadanych środowiska (`sessionInfo()`).
