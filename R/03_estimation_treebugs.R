# ==============================================================================
# 03_estimation_treebugs.R — Estymacja hierarchiczna bayesowska (TreeBUGS)
# ==============================================================================
# Dopasowuje hierarchiczny model latent-trait MPT (traitMPT; Klauer, 2010;
# Heck i in., 2018; Kroneisen i Heck, 2020) do macierzy danych indywidualnych
# (N osób x 8 kategorii) i zwraca:
#   - średnią a posteriori populacyjnych parametrów grupowych (mean_C, mean_N, mean_I)
#   - 95% przedziały wiarygodności (2.5% i 97.5% kwantyle rozkładu a posteriori)
#   - diagnostykę zbieżności MCMC (Rhat Gelmana–Rubina, n.eff)

library(TreeBUGS)
library(tibble)

#' Estymuje hierarchiczny model CNI w pakiecie TreeBUGS (traitMPT)
#' @param ind_data Macierz N x 8 z nazwanymi kolumnami odpowiadającymi kategoriom w .eqn
#' @param true_params Nazwany wektor prawdziwych parametrów c(C, N, I)
#' @param eqn_file Ścieżka do pliku .eqn
#' @param n_iter Całkowita liczba iteracji MCMC na łańcuch
#' @param n_adapt Liczba iteracji adaptacyjnych JAGS
#' @param n_burnin Liczba iteracji burn-in
#' @param n_thin Interwał przerzedzania (thinning)
#' @param n_chains Liczba łańcuchów MCMC (uruchamianych równolegle przez runjags)
#' @param monitor_individual Czy monitorować indywidualne parametry uczestników (FALSE przyspiesza MC)
#' @return Tibble z 3 wierszami (dla C, N, I)
estimate_cni_treebugs <- function(
  ind_data,
  true_params,
  eqn_file = "models/cni.eqn",
  n_iter = 4000,
  n_adapt = 1000,
  n_burnin = 1500,
  n_thin = 2,
  n_chains = 3,
  monitor_individual = FALSE
) {
  t0 <- proc.time()[["elapsed"]]
  err_msg <- NA_character_

  fit_res <- tryCatch(
    {
      suppressMessages(
        suppressWarnings(
          capture.output(
            fit <- TreeBUGS::traitMPT(
              eqnfile           = eqn_file,
              data              = ind_data,
              n.iter            = n_iter,
              n.adapt           = n_adapt,
              n.burnin          = n_burnin,
              n.thin            = n_thin,
              n.chains          = n_chains,
              monitorIndividual = monitor_individual,
              ppp               = 0
            )
          )
        )
      )
      fit
    },
    error = function(e) {
      err_msg <<- conditionMessage(e)
      warning("Błąd w TreeBUGS::traitMPT: ", err_msg)
      NULL
    }
  )

  elapsed <- proc.time()[["elapsed"]] - t0
  params_order <- c("C", "N", "I")

  if (is.null(fit_res)) {
    return(tibble(
      method      = "TreeBUGS",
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

  smry <- summary(fit_res)$groupParameters$mean
  row_keys <- paste0("mean_", params_order)

  tibble(
    method      = "TreeBUGS",
    parameter   = params_order,
    true_value  = as.numeric(true_params[params_order]),
    estimate    = as.numeric(smry[row_keys, "Mean"]),
    ci_lower    = as.numeric(smry[row_keys, "2.5%"]),
    ci_upper    = as.numeric(smry[row_keys, "97.5%"]),
    rhat        = as.numeric(smry[row_keys, "Rhat"]),
    n_eff       = as.numeric(smry[row_keys, "n.eff"]),
    runtime_sec = elapsed,
    status      = "ok"
  )
}
