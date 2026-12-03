# ==============================================================================
# 02_estimation_mptinr.R — Estymacja zagregowana w pakiecie MPTinR
# ==============================================================================
# Dopasowuje model CNI metodą największej wiarygodności (ML) do danych
# zagregowanych (zsumowanych po osobach badanych) i wyznacza:
#   - oszacowania punktowe (C, N, I)
#   - 95% przedziały ufności (lower.conf, upper.conf, ograniczone do [0, 1])
#   - czas wykonania oraz status dopasowania

library(MPTinR)
library(tibble)

#' Zwraca wymaganą przez MPTinR kolejność kategorii dla pliku .eqn
get_mptinr_category_order <- function(eqn_file = "models/cni.eqn") {
  chk <- MPTinR::check.mpt(eqn_file)
  chk$eqn.order.categories
}

#' Estymuje model CNI na zagregowanych danych w pakiecie MPTinR
#' @param agg_data Nazwany wektor zliczeń dla 8 kategorii odpowiedzi
#' @param true_params Nazwany wektor prawdziwych parametrów c(C, N, I)
#' @param eqn_file Ścieżka do pliku .eqn
#' @param cat_order Opcjonalny wektor kolejności kategorii z check.mpt()
#' @param ci Poziom przedziału ufności (domyślnie 95)
#' @param n_optim Liczba losowych punktów startowych optymalizacji
#' @return Tibble z 3 wierszami (dla C, N, I)
estimate_cni_mptinr <- function(
  agg_data,
  true_params,
  eqn_file = "models/cni.eqn",
  cat_order = get_mptinr_category_order(eqn_file),
  ci = 95,
  n_optim = 5
) {
  stopifnot(all(cat_order %in% names(agg_data)))
  # KRYTYCZNE: MPTinR oczekuje danych w alfabetycznej kolejności kategorii z .eqn!
  ordered_counts <- as.numeric(agg_data[cat_order])

  t0 <- proc.time()[["elapsed"]]
  fit_res <- tryCatch(
    {
      suppressMessages(
        capture.output(
          fit <- MPTinR::fit.mpt(
            data = ordered_counts,
            model.filename = eqn_file,
            output = "standard",
            ci = ci,
            n.optim = n_optim
          )
        )
      )
      fit
    },
    error = function(e) NULL
  )
  elapsed <- proc.time()[["elapsed"]] - t0

  params_order <- c("C", "N", "I")

  if (is.null(fit_res) || is.null(fit_res$parameters)) {
    return(tibble(
      method      = "MPTinR",
      parameter   = params_order,
      true_value  = as.numeric(true_params[params_order]),
      estimate    = NA_real_,
      ci_lower    = NA_real_,
      ci_upper    = NA_real_,
      rhat        = NA_real_,
      n_eff       = NA_real_,
      runtime_sec = elapsed,
      status      = "error"
    ))
  }

  p_mat <- fit_res$parameters
  est <- as.numeric(p_mat[params_order, "estimates"])
  lo  <- as.numeric(p_mat[params_order, "lower.conf"])
  hi  <- as.numeric(p_mat[params_order, "upper.conf"])

  # Ograniczenie przedziałów ufności Walda do dziedziny prawdopodobieństwa [0, 1]
  lo_clamped <- ifelse(is.na(lo), NA_real_, pmax(0, lo))
  hi_clamped <- ifelse(is.na(hi), NA_real_, pmin(1, hi))

  tibble(
    method      = "MPTinR",
    parameter   = params_order,
    true_value  = as.numeric(true_params[params_order]),
    estimate    = est,
    ci_lower    = lo_clamped,
    ci_upper    = hi_clamped,
    rhat        = NA_real_,
    n_eff       = NA_real_,
    runtime_sec = elapsed,
    status      = "ok"
  )
}
