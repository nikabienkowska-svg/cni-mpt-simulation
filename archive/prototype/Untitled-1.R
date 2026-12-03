# ==============================================================================
# SZKIELET SYMULACJI MONTE CARLO DLA MODELU CNI
# ==============================================================================

# 1. PAKIETY -------------------------------------------------------------------
# Jeśli ich nie masz, najpierw uruchom raz: install.packages(c("MPTinR", "dplyr", "ggplot2"))

library(MPTinR)   # Silnik do estymacji modeli drzew wiestymacje <- dopasowanie$parameters[, "estimates"]elomianowych (MPT)
library(dplyr)    # Wygodne operacje na tabelach z wynikami
library(ggplot2)  # Rysowanie wykresów i map cieplnych

# 2. DEFINICJA MODELU CNI (4 warianty dylematu x 2 odpowiedzi: Działanie / Bezczynność)
# Zapisujemy równania drzewa CNI jako zwykły tekst zrozumiały dla pakietu MPTinR
cni_model <- "
  # Wariant 1: Norma zakazuje, ale korzyści > koszty
  C + (1-C)*(1-N)*(1-I)
  (1-C)*N + (1-C)*(1-N)*I

  # Wariant 2: Norma zakazuje, korzyści < koszty
  (1-C)*(1-N)*(1-I)
  C + (1-C)*N + (1-C)*(1-N)*I

  # Wariant 3: Norma nakazuje, korzyści > koszty
  C + (1-C)*N + (1-C)*(1-N)*(1-I)
  (1-C)*(1-N)*I

  # Wariant 4: Norma nakazuje, korzyści < koszty
  (1-C)*N + (1-C)*(1-N)*(1-I)
  C + (1-C)*(1-N)*I
"

# 3. USTAWIENIA SYMULACJI (Tutaj badacz wpisuje swoje założenia) ---------------
set.seed(123) # Gwarantuje powtarzalność losowania (ważne w Open Science!)

# "Prawdziwe" wartości parametrów, które model będzie próbował odgadnąć
true_params <- c(C = 0.30, N = 0.40, I = 0.50)

# Siatka warunków do przetestowania:
N_osoby      <- c(30, 60, 150)          # Liczba badanych
K_pytania    <- c(16, 24, 48)           # Łączna liczba dylematów na osobę (wielokrotność 4)
n_replikacji <- 10                      # Na testy wpisujemy 10; w pracy będzie np. 500-1000

# Pusta lista, do której będziemy wrzucać wyniki z każdej pętli
wyniki_lista <- list()
licznik <- 1

# 4. GŁÓWNA PĘTLA SYMULACYJNA --------------------------------------------------
for (n in N_osoby) {
  for (k in K_pytania) {
    
    # Ile odpowiedzi przypada łącznie na JEDEN z 4 wariantów dylematu?
    # Np. 30 osób * (16 pytań / 4 warianty) = 120 odpowiedzi na każdy wariant
    prob_na_wariant <- n * (k / 4)
    
    for (rep in 1:n_replikacji) {
      
      # KROK A: Generujemy sztuczne dane (odpowiedzi wirtualnych badanych)
      sztuczne_dane <- gen.data(
        parameter.values = true_params,
        samples = 1,
        model.filename = textConnection(cni_model),
        n.per.item.type = rep(prob_na_wariant, 4)
      )
      
      # KROK B: Każemy modelowi CNI odgadnąć parametry ze sztucznych danych
      dopasowanie <- fit.mpt(
        data = as.numeric(sztuczne_dane),
        model.filename = textConnection(cni_model),
        output = "standard"
      )
      
      # KROK C: Wyciągamy oszacowane wartości C, N, I i zapisujemy do tabeli
      parametry <- dopasowanie$parameters

      wyniki_lista[[licznik]] <- data.frame(
        N_osob = n,
        K_pytan = k,
        replikacja = rep,
        C_est = parametry["C", "estimates"],
        N_est = parametry["N", "estimates"],
        I_est = parametry["I", "estimates"]
      )
      licznik <- licznik + 1
    }
  }
}

# Łączymy wszystkie wyniki w jedną tabelę
wyniki_df <- bind_rows(wyniki_lista)

# 5. PODSUMOWANIE BŁĘDÓW (BIAS i RMSE) -----------------------------------------
podsumowanie <- wyniki_df %>%
  group_by(N_osob, K_pytan) %>%
  summarise(
    Bias_C = mean(C_est) - true_params["C"],
    RMSE_C = sqrt(mean((C_est - true_params["C"])^2)),
    
    Bias_N = mean(N_est) - true_params["N"],
    RMSE_N = sqrt(mean((N_est - true_params["N"])^2)),
    
    Bias_I = mean(I_est) - true_params["I"],
    RMSE_I = sqrt(mean((I_est - true_params["I"])^2)),
    .groups = "drop"
  )

print(podsumowanie)

# 6. PROSTY WYKRES (Mapa cieplna błędu RMSE dla parametru I) -------------------
ggplot(podsumowanie, aes(x = factor(K_pytan), y = factor(N_osob), fill = RMSE_I)) +
  geom_tile() +
  geom_text(aes(label = round(RMSE_I, 3)), color = "white", fontface = "bold") +
  labs(
    title = "Błąd estymacji (RMSE) parametru I w modelu CNI",
    x = "Liczba pytań na osobę (K)",
    y = "Liczba badanych (N)",
    fill = "RMSE"
  ) +
  theme_minimal()

