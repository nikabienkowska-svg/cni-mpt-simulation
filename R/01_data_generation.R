# ==============================================================================
# 01_data_generation.R — Generowanie syntetycznych danych dla modelu CNI
# ==============================================================================
# Generuje macierz odpowiedzi na poziomie indywidualnym (N osób x 8 kategorii)
# zgodnie z modelem latent-trait MPT (Klauer, 2010; Heck i in., 2018):
#   - dla sigma = 0: brak różnic indywidualnych (wszyscy badani mają identyczne C, N, I)
#   - dla sigma > 0: indywidualne parametry losowane z rozkładu normalnego na skali
#     probitowej N(qnorm(true_params), diag(sigma^2)), a następnie przekształcane
#     przez pnorm() na skalę prawdopodobieństwa (0, 1).
#
# Zwraca listę zawierającą:
#   - individual_data: macierz N x 8 (wejście dla TreeBUGS::traitMPT)
#   - aggregated_data: wektor długości 8 = colSums(individual_data) (wejście dla MPTinR)
#   - individual_params: macierz N x 3 prawdziwych parametrów (C_i, N_i, I_i)

CNI_CATEGORY_ORDER <- c(
  "pro_bg_act", "pro_bg_inact",
  "pro_bs_act", "pro_bs_inact",
  "pre_bg_act", "pre_bg_inact",
  "pre_bs_act", "pre_bs_inact"
)

#' Oblicza prawdopodobieństwa kategorii odpowiedzi w modelu CNI
#' @param C Wektor lub skalar wrażliwości na konsekwencje (0, 1)
#' @param N Wektor lub skalar wrażliwości na normy (0, 1)
#' @param I Wektor lub skalar ogólnej skłonności do bezczynności (0, 1)
#' @return Macierz prawdopodobieństw (length(C) x 8) w kolejności CNI_CATEGORY_ORDER
cni_category_probs <- function(C, N, I) {
  p_pro_bg_act   <- C + (1 - C) * (1 - N) * (1 - I)
  p_pro_bg_inact <- (1 - C) * N + (1 - C) * (1 - N) * I

  p_pro_bs_act   <- (1 - C) * (1 - N) * (1 - I)
  p_pro_bs_inact <- C + (1 - C) * N + (1 - C) * (1 - N) * I

  p_pre_bg_act   <- C + (1 - C) * N + (1 - C) * (1 - N) * (1 - I)
  p_pre_bg_inact <- (1 - C) * (1 - N) * I

  p_pre_bs_act   <- (1 - C) * N + (1 - C) * (1 - N) * (1 - I)
  p_pre_bs_inact <- C + (1 - C) * (1 - N) * I

  probs <- cbind(
    pro_bg_act   = p_pro_bg_act,
    pro_bg_inact = p_pro_bg_inact,
    pro_bs_act   = p_pro_bs_act,
    pro_bs_inact = p_pro_bs_inact,
    pre_bg_act   = p_pre_bg_act,
    pre_bg_inact = p_pre_bg_inact,
    pre_bs_act   = p_pre_bs_act,
    pre_bs_inact = p_pre_bs_inact
  )
  probs
}

#' Generuje pojedynczy zbiór danych syntetycznych (N badanych x K dylematów)
#' @param n_persons Liczba badanych (N)
#' @param k_dilemmas Łączna liczba dylematów na osobę (K, musi być wielokrotnością 4)
#' @param true_params Nazwany wektor prawdziwych parametrów populacyjnych c(C = ..., N = ..., I = ...)
#' @param sigma Poziom zróżnicowania indywidualnego na skali probitowej (skalar lub wektor c(C, N, I))
#' @return Lista z polami: individual_data, aggregated_data, individual_params
generate_cni_data <- function(n_persons, k_dilemmas, true_params, sigma = 0) {
  stopifnot(
    is.numeric(n_persons), length(n_persons) == 1, n_persons >= 1,
    is.numeric(k_dilemmas), length(k_dilemmas) == 1, k_dilemmas >= 4, k_dilemmas %% 4 == 0,
    all(c("C", "N", "I") %in% names(true_params)),
    all(true_params > 0 & true_params < 1)
  )

  k_per_variant <- as.integer(k_dilemmas / 4L)
  tp <- true_params[c("C", "N", "I")]

  if (length(sigma) == 1) {
    sigma_vec <- rep(sigma, 3)
    names(sigma_vec) <- c("C", "N", "I")
  } else {
    stopifnot(all(c("C", "N", "I") %in% names(sigma)))
    sigma_vec <- sigma[c("C", "N", "I")]
  }

  # Losowanie parametrów indywidualnych na skali probitowej
  mu_probit <- stats::qnorm(tp)
  ind_params <- matrix(NA_real_, nrow = n_persons, ncol = 3, dimnames = list(NULL, c("C", "N", "I")))

  for (j in 1:3) {
    if (sigma_vec[j] > 0) {
      z <- stats::rnorm(n_persons, mean = mu_probit[j], sd = sigma_vec[j])
      ind_params[, j] <- stats::pnorm(z)
    } else {
      ind_params[, j] <- rep(tp[j], n_persons)
    }
  }

  probs <- cni_category_probs(ind_params[, "C"], ind_params[, "N"], ind_params[, "I"])

  # Dla każdego wariantu (2 kategorie: Action / Inaction) losujemy liczbę wyborów "Action" z rozkładu dwumianowego
  act_pro_bg <- stats::rbinom(n_persons, size = k_per_variant, prob = probs[, "pro_bg_act"])
  act_pro_bs <- stats::rbinom(n_persons, size = k_per_variant, prob = probs[, "pro_bs_act"])
  act_pre_bg <- stats::rbinom(n_persons, size = k_per_variant, prob = probs[, "pre_bg_act"])
  act_pre_bs <- stats::rbinom(n_persons, size = k_per_variant, prob = probs[, "pre_bs_act"])

  ind_data <- cbind(
    pro_bg_act   = act_pro_bg,
    pro_bg_inact = k_per_variant - act_pro_bg,
    pro_bs_act   = act_pro_bs,
    pro_bs_inact = k_per_variant - act_pro_bs,
    pre_bg_act   = act_pre_bg,
    pre_bg_inact = k_per_variant - act_pre_bg,
    pre_bs_act   = act_pre_bs,
    pre_bs_inact = k_per_variant - act_pre_bs
  )

  agg_data <- colSums(ind_data)

  list(
    individual_data   = ind_data,
    aggregated_data   = agg_data,
    individual_params = ind_params
  )
}
