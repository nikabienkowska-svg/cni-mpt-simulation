# ==============================================================================
# Generator szablonu pracy licencjackiej (.docx) w standardzie APA 7
# z wbudowaną kompletną rozpiską podpunktową (Rozdziały 1–6)
# ==============================================================================
# Uruchomienie: Rscript scripts/generate_thesis_template.R
# Wyjście:      thesis/praca_licencjacka_szablon_APA7.docx

library(officer)

doc <- read_docx()

# Ustawienia strony: A4, marginesy 2.5 cm (~0.984 in)
sec_props <- prop_section(
  page_size = page_size(width = 8.27, height = 11.69, orient = "portrait"),
  page_margins = page_mar(
    top = 0.984, bottom = 0.984,
    left = 0.984, right = 0.984,
    header = 0.49, footer = 0.49
  ),
  type = "continuous"
)

# Style tekstowe (APA 7: Times New Roman 12 pt, interlinia 1.5)
fp_body        <- fp_text(font.family = "Times New Roman", font.size = 12, color = "black")
fp_body_italic <- fp_text(font.family = "Times New Roman", font.size = 12, italic = TRUE, color = "#444444")
fp_body_bold   <- fp_text(font.family = "Times New Roman", font.size = 12, bold = TRUE, color = "black")
fp_title_main  <- fp_text(font.family = "Times New Roman", font.size = 16, bold = TRUE, color = "black")
fp_title_sub   <- fp_text(font.family = "Times New Roman", font.size = 13, color = "black")
fp_note        <- fp_text(font.family = "Times New Roman", font.size = 11, italic = TRUE, color = "#555555")

par_body <- fp_par(text.align = "justify", line_spacing = 1.5, padding.bottom = 4)
par_bullet <- fp_par(text.align = "left", line_spacing = 1.35, padding.left = 18, padding.bottom = 3)
par_center <- fp_par(text.align = "center", line_spacing = 1.5, padding.bottom = 6)
par_right  <- fp_par(text.align = "right", line_spacing = 1.5, padding.bottom = 6)
par_h2     <- fp_par(text.align = "left", line_spacing = 1.5, padding.top = 10, padding.bottom = 4, keep_with_next = TRUE)

add_h1 <- function(doc, text, page_break = TRUE) {
  if (page_break) doc <- body_add_break(doc)
  body_add_par(doc, text, style = "heading 1")
}

add_h2 <- function(doc, text) {
  body_add_par(doc, text, style = "heading 2")
}

add_p <- function(doc, text, italic = FALSE) {
  fp <- if (italic) fp_body_italic else fp_body
  body_add_fpar(doc, fpar(ftext(text, prop = fp), fp_p = par_body))
}

add_bullets <- function(doc, items) {
  for (it in items) {
    doc <- body_add_fpar(
      doc,
      fpar(ftext(paste0("• ", it), prop = fp_note), fp_p = par_bullet)
    )
  }
  doc
}

# ------------------------------------------------------------------------------
# STRONA TYTUŁOWA
# ------------------------------------------------------------------------------
doc <- body_add_fpar(doc, fpar(ftext("[NAZWA UCZELNI]", prop = fp_title_sub), fp_p = par_center))
doc <- body_add_fpar(doc, fpar(ftext("[Nazwa Wydziału / Instytutu]", prop = fp_body), fp_p = par_center))
doc <- body_add_fpar(doc, fpar(ftext("Kierunek: [Nazwa kierunku studiów]", prop = fp_body), fp_p = par_center))

for (i in 1:4) doc <- body_add_par(doc, "")

doc <- body_add_fpar(doc, fpar(ftext("Weronika Bieńkowska", prop = fp_body_bold), fp_p = par_center))
doc <- body_add_fpar(doc, fpar(ftext("Nr albumu: [000000]", prop = fp_body), fp_p = par_center))

for (i in 1:2) doc <- body_add_par(doc, "")

doc <- body_add_fpar(
  doc,
  fpar(
    ftext(
      "Symulacyjne badanie wpływu liczby bodźców oraz wielkości badanej próby na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction",
      prop = fp_title_main
    ),
    fp_p = par_center
  )
)

for (i in 1:3) doc <- body_add_par(doc, "")

doc <- body_add_fpar(doc, fpar(ftext("Praca licencjacka", prop = fp_body_bold), fp_p = par_right))
doc <- body_add_fpar(doc, fpar(ftext("napisana pod kierunkiem:", prop = fp_body), fp_p = par_right))
doc <- body_add_fpar(doc, fpar(ftext("[Tytuł naukowy, Imię i Nazwisko promotora]", prop = fp_body), fp_p = par_right))

for (i in 1:6) doc <- body_add_par(doc, "")

doc <- body_add_fpar(doc, fpar(ftext("[Miasto], 2026", prop = fp_body), fp_p = par_center))

# ------------------------------------------------------------------------------
# STRESZCZENIE (PL / EN)
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "STRESZCZENIE", page_break = TRUE)
doc <- add_bullets(doc, c(
  "[Uzupełnij na końcu, ok. 150–250 słów] Cel: wyznaczenie minimalnych kombinacji (N, K) dla modelu CNI oraz porównanie MPTinR i TreeBUGS.",
  "Metoda: symulacja Monte Carlo w R (ramy ADEMP; 60 warunków w profilu bazowym + profil wysokich C, N; 500 replikacji MPTinR, 100 sparowanych TreeBUGS).",
  "Wyniki: przy silnej heterogeniczności (sigma = 0,50) MPTinR nie spełnia kryteriów w żadnej komórce (0/20, coverage spada do 0,675), natomiast TreeBUGS utrzymuje ~0,95 i osiąga wysoką precyzję od N=100, K=48 lub N=150, K=36; efekt malejących korzyści od K=48.",
  "Wniosek praktyczny: zalecenie modelu hierarchicznego TreeBUGS oraz minimalnych progów N i K dla badaczy."
))
doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Słowa kluczowe: ", prop = fp_body_bold),
    ftext("model CNI, modele drzew przetwarzania wielomianowego (MPT), symulacja Monte Carlo, odzyskiwanie parametrów, MPTinR, TreeBUGS, dylematy moralne.", prop = fp_body),
    fp_p = par_body
  )
)

doc <- body_add_par(doc, "")
doc <- body_add_par(doc, "ABSTRACT", style = "heading 1")
doc <- add_p(
  doc,
  "[Complete at the very end (approx. 150–250 words): English translation of the Polish abstract covering research aim, ADEMP Monte Carlo design in R (MPTinR vs. TreeBUGS), main findings, and practical design recommendations.]",
  italic = TRUE
)
doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Keywords: ", prop = fp_body_bold),
    ftext("CNI model, multinomial processing tree (MPT) models, Monte Carlo simulation, parameter recovery, MPTinR, TreeBUGS, moral dilemmas.", prop = fp_body),
    fp_p = par_body
  )
)

# ------------------------------------------------------------------------------
# SPIS TREŚCI
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "SPIS TREŚCI", page_break = TRUE)
doc <- add_p(
  doc,
  "[W Microsoft Word kliknij prawym przyciskiem poniżej i wybierz „Aktualizuj pole”, aby wygenerować automatyczny spis treści.]",
  italic = TRUE
)
doc <- body_add_toc(doc, level = 3)

# ------------------------------------------------------------------------------
# ROZDZIAŁ 1: WSTĘP
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 1. WSTĘP", page_break = TRUE)

doc <- add_h2(doc, "1.1. Wprowadzenie do problematyki")
doc <- add_bullets(doc, c(
  "Znaczenie dylematów moralnych w psychologii poznawczej i społecznej.",
  "Ograniczenia klasycznego ujmowania utylitaryzmu i deontologii na jednej osi (Gawronski i in., 2017).",
  "Rola modeli drzew przetwarzania wielomianowego (MPT) w oddzielaniu ukrytych procesów poznawczych (Erdfelder i in., 2009)."
))

doc <- add_h2(doc, "1.2. Problem badawczy i uzasadnienie zasadności pracy")
doc <- add_bullets(doc, c(
  "Luka 1: konflikt wymogów statystyki (4 warianty każdego dylematu) ze zmęczeniem badanych oraz niska rzetelność parametru I nawet przy 48 dylematach (Körner i in., 2020; Gawronski i Ng, 2025).",
  "Luka 2: brak pełnej symulacji Monte Carlo wyznaczającej minimalne (N, K) dla hierarchicznego TreeBUGS (Kroneisen i Heck, 2020) względem zagregowanego MPTinR.",
  "Luka 3: szersza debata metodologiczna o parameter recovery w MPT (PDP, Quad) oraz krytyka sekwencyjnej struktury CNI i algorytmu CAN (Baron i Goodwin, 2020; Gawronski i in., 2020; Liu i Liao, 2021)."
))

doc <- add_h2(doc, "1.3. Cel pracy i pytania badawcze")
doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Cel główny: ", prop = fp_body_bold),
    ftext("Określenie minimalnej liczby bodźców (K) oraz wielkości badanej próby (N), przy których estymacja parametrów C, N i I w modelu CNI jest obarczona akceptowalnie niskim błędem (tj. prowadzi do oszacowań najbliższych wartościom populacyjnym przy zachowaniu nominalnego pokrycia przedziałowego), a następnie sformułowanie praktycznych rekomendacji projektowych dla badaczy.", prop = fp_body),
    fp_p = par_body
  )
)
doc <- add_p(doc, "W pracy postawiono następujące pytania badawcze:")
doc <- add_p(doc, "1. Jak liczba bodźców (K) oraz wielkość badanej próby (N) wpływają na obciążenie (bias), pierwiastek błędu średniokwadratowego (RMSE), szerokość 95% przedziałów ufności/wiarygodności oraz wskaźnik pokrycia (coverage) dla parametrów C, N i I?")
doc <- add_p(doc, "2. Czy i w jakim stopniu parametr I (ze względu na swoje położenie w strukturze drzewa, gdzie aktywuje się dopiero przy braku zadziałania mechanizmów C i N) wymaga istotnie większej liczby bodźców (K) niż parametry C i N, aby uzyskać oszacowania obarczone porównywalnie niskim błędem?")
doc <- add_p(doc, "3. Przy jakich kombinacjach wielkości badanej próby i liczby bodźców (N, K) oraz jakim poziomie zróżnicowania indywidualnego hierarchiczny model bayesowski (TreeBUGS) zapewnia estymację obarczoną mniejszym błędem i lepiej skalibrowanym pokryciem niż klasyczne podejście zagregowane (MPTinR)?")
doc <- add_p(doc, "4. Czy i od jakiego progu liczby bodźców (K, np. powyżej 48 dylematów) występuje efekt malejących korzyści, powyżej którego dalsze zwiększanie liczby bodźców nie przynosi istotnej redukcji błędu estymacji?")

doc <- add_h2(doc, "1.4. Struktura pracy")
doc <- add_bullets(doc, c("Krótki opis zawartości Rozdziałów 2–6 (1 akapit)."))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 2: PODSTAWY TEORETYCZNE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 2. PODSTAWY TEORETYCZNE", page_break = TRUE)

doc <- add_h2(doc, "2.1. Modele drzew przetwarzania wielomianowego (MPT)")
doc <- add_bullets(doc, c(
  "Założenia modeli MPT: rozkład wielomianowy obserwowanych kategorii i parametry prawdopodobieństw gałęzi (Batchelder i Riefer, 1999; Erdfelder i in., 2009).",
  "Historyczne korzenie: procedura PDP (Jacoby, 1991) oraz model Quad (Conrey i in., 2005).",
  "Problem identyfikowalności i zależność precyzji estymacji od głębokości parametru w drzewie."
))

doc <- add_h2(doc, "2.2. Model CNI (Consequences, Norms, and Generalized Inaction)")
doc <- add_bullets(doc, c(
  "Konstrukcja 2 × 2 wariantów dylematów (norma zakazująca/nakazująca × korzyści >/< koszty) i interpretacja parametrów C, N, I (Gawronski i in., 2017).",
  "[Wstaw Tabelę 1: pełne równania prawdopodobieństw 4 wariantów CNI z models/cni.eqn oraz Ryc. 1: schemat drzewa CNI.]",
  "Debata metodologiczna wokół sekwencyjnej struktury CNI i algorytmu CAN (Baron i Goodwin, 2020; Gawronski i in., 2020; Liu i Liao, 2021; Gawronski i Ng, 2025)."
))

doc <- add_h2(doc, "2.3. Podejście zagregowane a hierarchiczne w estymacji modeli MPT")
doc <- add_bullets(doc, c(
  "Podejście zagregowane ML (MPTinR; Singmann i Kellen, 2013): założenie jednorodności próby, ryzyko błędu agregacji i zaniżania błędów standardowych.",
  "Podejście hierarchiczne bayesowskie latent-trait MPT (TreeBUGS; Heck i in., 2018; Kroneisen i Heck, 2020): skala probitowa, częściowe łączenie (partial pooling) i uczciwe przedziały wiarygodności (McElreath, 2020)."
))

doc <- add_h2(doc, "2.4. Symulacje Monte Carlo i odzyskiwanie parametrów (parameter recovery)")
doc <- add_bullets(doc, c(
  "Logika badań parameter recovery w modelowaniu poznawczym (Farrell i Lewandowsky, 2018; Grolemund, 2014).",
  "Standard metodologiczny ADEMP (Morris, White i Crowther, 2019): Aims, Data-generating mechanisms, Estimands, Methods, Performance measures oraz rola MCSE."
))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 3: METODOLOGIA BADANIA SYMULACYJNEGO
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 3. METODOLOGIA BADANIA SYMULACYJNEGO", page_break = TRUE)

doc <- add_h2(doc, "3.1. Projekt eksperymentu symulacyjnego (ADEMP: Aims, Data-Generating Mechanisms, Estimands)")
doc <- add_bullets(doc, c(
  "Estymandy: populacyjne parametry grupowe C, N, I na skali prawdopodobieństwa.",
  "Profile prawdziwych parametrów: (1) Profil bazowy C = 0,30, N = 0,40, I = 0,50 [(1-C)(1-N) = 0,42]; (2) Profil obciążeniowy C = 0,40, N = 0,60, I = 0,50 [(1-C)(1-N) = 0,24].",
  "Siatka 60 warunków w profilu bazowym: N ∈ {30, 60, 100, 150} × K ∈ {16, 24, 36, 48, 64} (wielokrotności 4) × sigma ∈ {0,00; 0,25; 0,50} na skali probitowej (przy zerowych korelacjach rho = 0).",
  "Liczba replikacji: 500 dla MPTinR oraz 100 dla TreeBUGS (sparowanych 1:1 na pierwszych 100 zbiorach); uzasadnienie kosztem obliczeniowym (14,41 s vs. 0,054 s na replikację).",
  "[Wstaw Tabelę 2: pełny schemat symulacji w układzie ADEMP.]"
))

doc <- add_h2(doc, "3.2. Procedura generowania danych i estymacji modeli (ADEMP: Methods)")
doc <- add_bullets(doc, c(
  "Generowanie danych (generate_cni_data): dla sigma > 0 losowanie z N(qnorm(true_params), sigma^2), transformacja pnorm(), losowanie zliczeń z rozkładu dwumianowego Binomial(K/4, p) -> macierz N × 8 i wektor zagregowany.",
  "Estymacja MPTinR (fit.mpt): ML na danych zagregowanych, jawne mapowanie kolejności kategorii .eqn, n.optim = 5, 95% przedziały ufności Walda ograniczone do [0, 1].",
  "Estymacja TreeBUGS (traitMPT): model latent-trait MPT, domyślne słabo informatywne priory (mu ~ N(0, 1), skalowany odwrotny Wishart z xi ~ U(0, 10), V = I_3, df = 4), 3 łańcuchy MCMC, n.iter = 4000, n.adapt = 1000, n.burnin = 1500, n.thin = 2.",
  "Diagnostyka zbieżności: R-hat < 1,05 oraz n_eff; główne tabele na pełnym zbiorze + analizy wrażliwości (wyłącznie zbieżne R-hat < 1,05 oraz podzbiór sparowany 100/100)."
))

doc <- add_h2(doc, "3.3. Wskaźniki oceny precyzji i kryteria decyzyjne (ADEMP: Performance Measures)")
doc <- add_bullets(doc, c(
  "Wzory i definicje: Bias (+ MCSE), RMSE, średnia szerokość 95% przedziału (CI / CrI), Coverage (+ MCSE).",
  "Dwupoziomowe kryterium akceptowalności (dla wszystkich 3 parametrów łącznie): Poziom 1 (akceptowalna precyzja): |Bias| < 0,01, RMSE < 0,04, szerokość < 0,15, Coverage ∈ [0,90; 0,98]; Poziom 2 (wysoka precyzja): dodatkowo RMSE < 0,03.",
  "Definicja progu malejących korzyści: względny spadek RMSE i szerokości przedziału między kolejnymi K (16 -> 24 -> 36 -> 48 -> 64), próg przy spadku marginalnym (< ~5%)."
))

doc <- add_h2(doc, "3.4. Środowisko obliczeniowe i odtwarzalność (Open Science)")
doc <- add_bullets(doc, c(
  "Środowisko (full_session_info.txt): R 4.3.3, Ubuntu 24.04.5 LTS (x86_64), JAGS 4.x; MPTinR 1.14.1, TreeBUGS 1.5.3, rjags 4-15, runjags 2.2.2-5, coda 0.19-4.1, dplyr 1.1.4, ggplot2 3.4.4 (Wickham i in., 2023).",
  "Kontrola losowości: deterministyczne ziarna oparte na BASE_SEED = 202601 dla każdej pary (warunek, replikacja); równoległe obliczenia w chmurze GitHub Actions (12 shardów) z checkpointami .rds/.csv.",
  "Otwarte repozytorium kodu i danych: https://github.com/nikabienkowska-svg/cni-mpt-simulation."
))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 4: WYNIKI SYMULACJI
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 4. WYNIKI SYMULACJI", page_break = TRUE)

doc <- add_h2(doc, "4.1. Wpływ N i K na bias, RMSE, szerokość przedziałów i coverage dla parametrów C, N i I")
doc <- add_bullets(doc, c(
  "Jakość obliczeń: 108 000 oszacowań, 0 błędów, 0 oszacowań brzegowych; 98,94% zbieżności TreeBUGS (mediana R-hat = 1,0033); analiza wrażliwości potwierdza stabilność wyników (max |ΔRMSE| = 0,0015).",
  "Monotoniczna poprawa RMSE i szerokości 95% przedziałów wraz ze wzrostem N i K.",
  "[Wstaw Tabelę 3 oraz Ryciny 2–4: mapy cieplne RMSE dla sigma = 0,00; 0,25; 0,50.]"
))

doc <- add_h2(doc, "4.2. Porównanie precyzji estymacji parametrów C, N i I")
doc <- add_bullets(doc, c(
  "Parametr C jest zawsze najprecyzyjniejszy; głębsze parametry N i I mają o ok. 20–40% wyższe RMSE i szersze przedziały.",
  "Kluczowy niuans w profilu bazowym: na poziomie grupowym N ma minimalnie wyższe RMSE niż I, lecz aż 77% przypadków R-hat >= 1,05 (146/190) dotyczy parametru I.",
  "Zestawienie z Profilem obciążeniowym (C = 0,40, N = 0,60, I = 0,50): spadek precyzji I przy małym (1-C)(1-N) = 0,24. [Wstaw Ryc. 5.]"
))

doc <- add_h2(doc, "4.3. Porównanie podejścia zagregowanego (MPTinR) i hierarchicznego (TreeBUGS)")
doc <- add_bullets(doc, c(
  "Przy sigma = 0,00: obie metody nieobciążone z nominalnym coverage (~0,95).",
  "Przy sigma = 0,25: spadek coverage w MPTinR (C: 0,894), stabilność w TreeBUGS (0,946–0,958).",
  "Przy sigma = 0,50: wyraźny spadek pokrycia i wzrost obciążenia w MPTinR (|Bias_C| = 0,021, śr. coverage C = 0,675, 0/20 komórek spełnia kryteria) vs. stabilność TreeBUGS (|Bias| <= 0,004, coverage ~0,95, niższe RMSE dla C).",
  "[Wstaw Ryc. 6: szerokość 95% przedziałów oraz Ryc. 7: coverage MPTinR vs. TreeBUGS.]"
))

doc <- add_h2(doc, "4.4. Próg opłacalności i efekt malejących korzyści przy wzroście K")
doc <- add_bullets(doc, c(
  "Spadek RMSE między kolejnymi K (TreeBUGS, sigma = 0,50): silny przy 16 -> 24 -> 36 -> 48 (6–16%), marginalny przy 48 -> 64 (tylko 3,5% dla C i 4,1% dla I).",
  "Wskazanie punktu K = 36–48 jako progu opłacalności. [Wstaw Ryc. 8: krzywe malejących korzyści.]"
))

# Przykładowa Tabela 3 (szablon APA 7 z prawdziwymi liczbami zbiorczymi z pełnej symulacji)
doc <- body_add_fpar(doc, fpar(ftext("Tabela 3", prop = fp_body_bold), fp_p = par_h2))
doc <- body_add_fpar(doc, fpar(ftext("Zbiorcze metryki jakości estymacji parametrów modelu CNI w profilu bazowym (średnie po N i K)", prop = fp_body_italic), fp_p = par_body))
tbl_summary <- data.frame(
  Sigma    = c("0,00", "0,00", "0,25", "0,25", "0,50", "0,50"),
  Metoda   = c("MPTinR", "TreeBUGS", "MPTinR", "TreeBUGS", "MPTinR", "TreeBUGS"),
  Bias_C   = c("0,001", "0,003", "0,006", "0,003", "0,021", "0,003"),
  RMSE_CNI = c("0,020 / 0,028 / 0,024", "0,021 / 0,030 / 0,024",
               "0,023 / 0,032 / 0,027", "0,024 / 0,034 / 0,028",
               "0,035 / 0,037 / 0,033", "0,032 / 0,041 / 0,039"),
  Cov_CNI  = c("0,948 / 0,951 / 0,951", "0,959 / 0,963 / 0,964",
               "0,894 / 0,924 / 0,916", "0,946 / 0,952 / 0,958",
               "0,675 / 0,862 / 0,840", "0,948 / 0,954 / 0,954"),
  stringsAsFactors = FALSE
)
doc <- body_add_table(doc, value = tbl_summary, style = "table_template")
doc <- body_add_fpar(doc, fpar(ftext("Uwaga. Wartości na podstawie pełnej symulacji (results/full/full_summary_metrics.csv); w kolumnach RMSE i Coverage podano kolejno wartości dla C / N / I.", prop = fp_note), fp_p = par_body))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 5: DYSKUSJA I REKOMENDACJE PROJEKTOWE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 5. DYSKUSJA I REKOMENDACJE PROJEKTOWE", page_break = TRUE)

doc <- add_h2(doc, "5.1. Interpretacja wyników w świetle literatury")
doc <- add_bullets(doc, c(
  "Wyjaśnienie problemu rzetelności I (Körner i in., 2020; Gawronski i Ng, 2025): grupowe odzyskiwanie vs. mieszanie łańcuchów MCMC (77% R-hat >= 1,05) i wpływ wysokich C, N (Profil 2).",
  "Potwierdzenie znaczenia estymacji hierarchicznej (Kroneisen i Heck, 2020): dlaczego MPTinR zawodzi w dużych heterogenicznych próbach.",
  "Odniesienie do debaty nad architekturą CNI i algorytmem CAN (Baron i Goodwin, 2020; Liu i Liao, 2021)."
))

doc <- add_h2(doc, "5.2. Praktyczne rekomendacje projektowe dla badaczy")
doc <- add_bullets(doc, c(
  "[Wstaw Tabelę 4: minimalne zalecane kombinacje (N, K) wg poziomu sigma i progu precyzji.]",
  "Przy silnej heterogeniczności (sigma = 0,50): wyłącznie TreeBUGS; N = 30 jest niewystarczające; akceptowalny poziom błędu od (N = 100, K = 24) lub (N = 60, K = 64); najkorzystniejszy kompromis (wysoka precyzja): (N = 100, K = 48) lub (N = 150, K = 36).",
  "Praktyczna reguła kompromisu między długością badania (K) a wielkością próby (N)."
))

doc <- add_h2(doc, "5.3. Ograniczenia symulacji i kierunki dalszych badań")
doc <- add_bullets(doc, c(
  "Brak modelowania zmęczenia badanych i nieuważnego odpowiadania przy dużym K.",
  "Założenie zerowych korelacji między parametrami (rho = 0) oraz jeden model hierarchiczny (latent-trait vs. Beta-MPT).",
  "Fokus na parametrach grupowych — przyszłe badania: odzyskiwanie parametrów indywidualnych i bezpośrednie porównanie z algorytmem CAN."
))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 6: ZAKOŃCZENIE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 6. ZAKOŃCZENIE", page_break = TRUE)
doc <- add_bullets(doc, c(
  "Syntetyczne, punktowe odpowiedzi na pytania badawcze P1–P4 poparte wynikami liczbowymi.",
  "Końcowe podsumowanie wkładu metodologicznego pracy i wartości otwartego repozytorium Open Science."
))

# ------------------------------------------------------------------------------
# BIBLIOGRAFIA I ZAŁĄCZNIKI
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "BIBLIOGRAFIA", page_break = TRUE)
doc <- add_p(
  doc,
  "[Wstaw automatyczną bibliografię z Zotero: Zotero → Add/Edit Bibliography (styl: APA 7th edition, język: Polski). Plik importu: bibliography/references.ris.]",
  italic = TRUE
)

doc <- add_h1(doc, "ZAŁĄCZNIKI", page_break = TRUE)
doc <- add_h2(doc, "Załącznik A. Specyfikacja równań modelu CNI (format EQN)")
doc <- add_p(doc, "[Wklej zawartość pliku models/cni.eqn.]", italic = TRUE)
doc <- add_h2(doc, "Załącznik B. Repozytorium kodu źródłowego, pełne tabele wyników i sessionInfo()")
doc <- add_p(doc, "Kod źródłowy, workflow obliczeń w chmurze oraz pełne tabele wyników dostępne są w otwartym repozytorium: https://github.com/nikabienkowska-svg/cni-mpt-simulation", italic = FALSE)

# Zastosuj ustawienia strony i zapisz plik
doc <- body_set_default_section(doc, value = sec_props)
output_path <- "thesis/praca_licencjacka_szablon_APA7.docx"
print(doc, target = output_path)
cat("Zaktualizowano szablon pracy:", output_path, "\n")
