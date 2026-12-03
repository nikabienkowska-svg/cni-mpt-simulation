# ==============================================================================
# Generator szablonu pracy licencjackiej (.docx) w standardzie APA 7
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
fp_body <- fp_text(font.family = "Times New Roman", font.size = 12, color = "black")
fp_body_italic <- fp_text(font.family = "Times New Roman", font.size = 12, italic = TRUE, color = "#444444")
fp_body_bold <- fp_text(font.family = "Times New Roman", font.size = 12, bold = TRUE, color = "black")
fp_title_main <- fp_text(font.family = "Times New Roman", font.size = 16, bold = TRUE, color = "black")
fp_title_sub <- fp_text(font.family = "Times New Roman", font.size = 13, color = "black")
fp_h1 <- fp_text(font.family = "Times New Roman", font.size = 14, bold = TRUE, color = "black")
fp_h2 <- fp_text(font.family = "Times New Roman", font.size = 12, bold = TRUE, color = "black")
fp_note <- fp_text(font.family = "Times New Roman", font.size = 11, italic = TRUE, color = "#555555")

par_body <- fp_par(
  text.align = "justify",
  line_spacing = 1.5,
  padding.bottom = 6
)

par_center <- fp_par(
  text.align = "center",
  line_spacing = 1.5,
  padding.bottom = 6
)

par_right <- fp_par(
  text.align = "right",
  line_spacing = 1.5,
  padding.bottom = 6
)

par_h1 <- fp_par(
  text.align = "left",
  line_spacing = 1.5,
  padding.top = 12,
  padding.bottom = 8,
  keep_with_next = TRUE
)

par_h2 <- fp_par(
  text.align = "left",
  line_spacing = 1.5,
  padding.top = 10,
  padding.bottom = 4,
  keep_with_next = TRUE
)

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
      "Symulacyjne badanie wpływu liczby prób na osobę oraz wielkości próby na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction",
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
doc <- add_p(
  doc,
  "[Uzupełnij na samym końcu (ok. 150–250 słów): cel badania, metoda symulacji Monte Carlo w środowisku R (porównanie zagregowanego podejścia MPTinR oraz hierarchicznego modelu bayesowskiego TreeBUGS), główne wyniki dla parametrów C, N i I (w tym minimalne progi N i K) oraz praktyczne rekomendacje projektowe dla badaczy.]",
  italic = TRUE
)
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
  "[Complete at the very end (approx. 150–250 words): research aim, Monte Carlo simulation design in R (aggregated MPTinR vs. hierarchical Bayesian TreeBUGS), main parameter recovery findings for C, N, and I (including minimum N and K thresholds), and practical design recommendations.]",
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
doc <- add_p(
  doc,
  "[Rola modeli drzew przetwarzania wielomianowego (MPT) w badaniach nad podejmowaniem decyzji w dylematach moralnych; ograniczenia klasycznego ujmowania utylitaryzmu i deontologii na jednej osi (Gawronski i in., 2017).]",
  italic = TRUE
)

doc <- add_h2(doc, "1.2. Problem badawczy i uzasadnienie zasadności pracy")
doc <- add_p(
  doc,
  "[Omów trzy luki w literaturze: (1) nierozwiązany problem niskiej rzetelności parametru I nawet przy 48 dylematach (Körner i in., 2020; Gawronski i Ng, 2025), (2) brak systematycznej symulacji Monte Carlo porównującej podejście zagregowane (MPTinR) z hierarchicznym modelem bayesowskim (TreeBUGS; Kroneisen i Heck, 2020) na siatce (N, K), (3) kontekst debaty metodologicznej o MPT i strukturze CNI vs. algorytm CAN (Baron i Goodwin, 2020; Liu i Liao, 2021).]",
  italic = TRUE
)

doc <- add_h2(doc, "1.3. Cel pracy i pytania badawcze")
doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Cel główny: ", prop = fp_body_bold),
    ftext("Wyznaczenie minimalnej liczby prób na osobę (K) oraz wielkości próby (N), które zapewniają nieobciążoną i precyzyjną estymację parametrów C, N i I w modelu CNI, a następnie sformułowanie praktycznych rekomendacji projektowych dla badaczy.", prop = fp_body),
    fp_p = par_body
  )
)
doc <- add_p(doc, "W pracy postawiono następujące pytania badawcze:")
doc <- add_p(doc, "1. Jak liczba prób na osobę (K) oraz wielkość próby (N) wpływają na obciążenie (bias), pierwiastek błędu średniokwadratowego (RMSE), szerokość 95% przedziałów ufności/wiarygodności oraz wskaźnik pokrycia (coverage) dla parametrów C, N i I?")
doc <- add_p(doc, "2. Czy i w jakim stopniu parametr I (ze względu na swoje położenie w drzewie, gdzie aktywuje się dopiero przy braku zadziałania mechanizmów C i N) wymaga istotnie większej liczby prób na osobę niż parametry C i N, aby osiągnąć porównywalną precyzję?")
doc <- add_p(doc, "3. Przy jakich kombinacjach (N, K) oraz jakim poziomie zróżnicowania indywidualnego hierarchiczny model bayesowski (TreeBUGS) przewyższa jakością estymacji klasyczne podejście zagregowane (MPTinR)?")
doc <- add_p(doc, "4. Czy i od jakiego progu K (np. powyżej 48 dylematów) występuje efekt malejących korzyści, przy którym dalsze wydłużanie badania nie poprawia istotnie jakości oszacowań?")

doc <- add_h2(doc, "1.4. Struktura pracy")
doc <- add_p(doc, "[Krótki opis zawartości kolejnych rozdziałów pracy.]", italic = TRUE)

# ------------------------------------------------------------------------------
# ROZDZIAŁ 2: PODSTAWY TEORETYCZNE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 2. PODSTAWY TEORETYCZNE", page_break = TRUE)

doc <- add_h2(doc, "2.1. Modele drzew przetwarzania wielomianowego (MPT)")
doc <- add_p(doc, "[Idea rozdzielania ukrytych procesów poznawczych na podstawie danych kategorycznych (Batchelder i Riefer, 1999; Erdfelder i in., 2009); odniesienie do procedury PDP (Jacoby, 1991) oraz modelu Quad (Conrey i in., 2005).]", italic = TRUE)

doc <- add_h2(doc, "2.2. Model CNI (Consequences, Norms, and Generalized Inaction)")
doc <- add_p(doc, "[Założenia Gawronskiego i in. (2017), interpretacja parametrów C, N i I, 4 warianty dylematów (norma zakazująca/nakazująca × bilans konsekwencji), równania drzewa oraz debata wokół modelu (Baron i Goodwin, 2020; Gawronski i in., 2020; Liu i Liao, 2021).]", italic = TRUE)

doc <- add_h2(doc, "2.3. Podejście zagregowane a hierarchiczne w estymacji modeli MPT")
doc <- add_p(doc, "[Różnice między klasyczną estymacją największej wiarygodności na danych zagregowanych (MPTinR; Singmann i Kellen, 2013) a hierarchicznym modelem bayesowskim latent-trait uwzględniającym heterogeniczność badanych (TreeBUGS; Heck i in., 2018; Kroneisen i Heck, 2020).]", italic = TRUE)

doc <- add_h2(doc, "2.4. Symulacje Monte Carlo i odzyskiwanie parametrów (parameter recovery)")
doc <- add_p(doc, "[Zasady projektowania badań symulacyjnych wg ram ADEMP (Morris, White i Crowther, 2019) oraz miary oceny estymacji: bias, RMSE, szerokość 95% przedziałów, coverage i błąd Monte Carlo (MCSE).]", italic = TRUE)

# ------------------------------------------------------------------------------
# ROZDZIAŁ 3: METODOLOGIA BADANIA SYMULACYJNEGO
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 3. METODOLOGIA BADANIA SYMULACYJNEGO", page_break = TRUE)

doc <- add_h2(doc, "3.1. Projekt eksperymentu symulacyjnego")
doc <- add_p(doc, "[Opisz siatkę warunków (N, K jako wielokrotności 4), zestawy prawdziwych wartości parametrów C, N, I, poziomy zróżnicowania indywidualnego (sigma na skali probitowej) oraz liczbę replikacji Monte Carlo.]", italic = TRUE)

doc <- add_h2(doc, "3.2. Procedura generowania danych i estymacji modeli")
doc <- add_p(doc, "[Opisz generowanie danych na poziomie indywidualnym w modelu latent-trait, estymację zagregowaną w pakiecie MPTinR oraz estymację hierarchiczną traitMPT w pakiecie TreeBUGS wraz z ustawieniami MCMC (liczba łańcuchów, burn-in, iteracje, thinning) i kryterium zbieżności R-hat < 1,05.]", italic = TRUE)

doc <- add_h2(doc, "3.3. Wskaźniki oceny precyzji i kryteria decyzyjne")
doc <- add_p(doc, "[Podaj formalne definicje oraz wzory dla: obciążenia (bias), błędu RMSE, szerokości 95% przedziałów ufności/wiarygodności, wskaźnika pokrycia (coverage) oraz kryteriów uznania kombinacji (N, K) za akceptowalną.]", italic = TRUE)

doc <- add_h2(doc, "3.4. Środowisko obliczeniowe i odtwarzalność (Open Science)")
doc <- add_p(doc, "[Podaj wersję R, JAGS, wersji pakietów MPTinR i TreeBUGS, sposób kontroli ziarna losowości (set.seed()) oraz link do repozytorium GitHub z kodem i wynikami.]", italic = TRUE)

# ------------------------------------------------------------------------------
# ROZDZIAŁ 4: WYNIKI SYMULACJI
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 4. WYNIKI SYMULACJI", page_break = TRUE)

doc <- add_h2(doc, "4.1. Wpływ N i K na bias, RMSE, szerokość przedziałów i coverage dla parametrów C, N i I")
doc <- add_p(doc, "[Omów wyniki główne na podstawie tabel i wykresów z katalogu figures/ oraz results/full/.]", italic = TRUE)

doc <- add_h2(doc, "4.2. Porównanie precyzji estymacji parametrów C, N i I")
doc <- add_p(doc, "[Szczegółowa analiza zachowania parametru I względem C i N wynikającego z jego położenia u podstawy drzewa CNI.]", italic = TRUE)

doc <- add_h2(doc, "4.3. Porównanie podejścia zagregowanego (MPTinR) i hierarchicznego (TreeBUGS)")
doc <- add_p(doc, "[Zestawienie komórek siatki (N, K) oraz poziomów heterogeniczności sigma, w których podejście hierarchiczne przewyższa podejście zagregowane pod względem RMSE i pokrycia (coverage).]", italic = TRUE)

doc <- add_h2(doc, "4.4. Próg opłacalności i efekt malejących korzyści przy wzroście K")
doc <- add_p(doc, "[Analiza punktu (np. 24 vs. 36 vs. 48 vs. 64 dylematy), powyżej którego dalsze wydłużanie badania daje marginalny przyrost precyzji.]", italic = TRUE)

# Przykładowa tabela APA 7 (placeholder)
doc <- body_add_fpar(doc, fpar(ftext("Tabela 1", prop = fp_body_bold), fp_p = par_h2))
doc <- body_add_fpar(doc, fpar(ftext("Zestawienie metryk precyzji estymacji parametrów modelu CNI (szablon APA 7)", prop = fp_body_italic), fp_p = par_body))
tbl_placeholder <- data.frame(
  Metoda = c("MPTinR", "TreeBUGS"),
  N = c(30, 30),
  K = c(24, 24),
  Parametr = c("I", "I"),
  Bias = c("[0.000]", "[0.000]"),
  RMSE = c("[0.000]", "[0.000]"),
  Szerokosc_95 = c("[0.000]", "[0.000]"),
  Coverage = c("[0.950]", "[0.950]"),
  stringsAsFactors = FALSE
)
doc <- body_add_table(doc, value = tbl_placeholder, style = "table_template")
doc <- body_add_fpar(doc, fpar(ftext("Uwaga. Wartości zastępcze — uzupełnić wynikami pełnej symulacji z pliku results/full/summary_metrics.csv.", prop = fp_note), fp_p = par_body))

# ------------------------------------------------------------------------------
# ROZDZIAŁ 5: DYSKUSJA I REKOMENDACJE PROJEKTOWE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 5. DYSKUSJA I REKOMENDACJE PROJEKTOWE", page_break = TRUE)

doc <- add_h2(doc, "5.1. Interpretacja wyników w świetle literatury")
doc <- add_p(doc, "[Odniesienie do wyników Körnera i in. (2020), Gawronskiego i Ng (2025), Kroneisen i Hecka (2020) oraz debaty nad CNI i algorytmem CAN (Baron i Goodwin, 2020; Liu i Liao, 2021).]", italic = TRUE)

doc <- add_h2(doc, "5.2. Praktyczne rekomendacje projektowe dla badaczy")
doc <- add_p(doc, "[Tabela zalecanych minimalnych kombinacji liczby badanych (N) i liczby dylematów na osobę (K) dla różnych celów badawczych i poziomów heterogeniczności próby.]", italic = TRUE)

doc <- add_h2(doc, "5.3. Ograniczenia symulacji i kierunki dalszych badań")
doc <- add_p(doc, "[Omówienie założeń symulacji (np. brak efektu zmęczenia/losowego odpowiadania, wybór rozkładu latent-trait, brak korelacji między parametrami w scenariuszu bazowym) i propozycje rozszerzeń.]", italic = TRUE)

# ------------------------------------------------------------------------------
# ROZDZIAŁ 6: ZAKOŃCZENIE
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "ROZDZIAŁ 6. ZAKOŃCZENIE", page_break = TRUE)
doc <- add_p(doc, "[Syntetyczne, punktowe odpowiedzi na wszystkie 4 pytania badawcze oraz końcowe podsumowanie wkładu pracy.]", italic = TRUE)

# ------------------------------------------------------------------------------
# BIBLIOGRAFIA I ZAŁĄCZNIKI
# ------------------------------------------------------------------------------
doc <- add_h1(doc, "BIBLIOGRAFIA", page_break = TRUE)
doc <- add_p(
  doc,
  "[W tym miejscu wstaw automatyczną bibliografię z Zotero: zakładka Zotero → Add/Edit Bibliography (styl: American Psychological Association 7th edition, język: Polski). Gotowy plik do importu znajduje się w bibliography/references.ris.]",
  italic = TRUE
)

doc <- add_h1(doc, "ZAŁĄCZNIKI", page_break = TRUE)
doc <- add_h2(doc, "Załącznik A. Specyfikacja równań modelu CNI (format EQN)")
doc <- add_p(doc, "[Wklej zawartość pliku models/cni.eqn.]", italic = TRUE)
doc <- add_h2(doc, "Załącznik B. Repozytorium kodu źródłowego w R")
doc <- add_p(doc, "[Link do repozytorium GitHub oraz lista skryptów odtwarzających wyniki.]", italic = TRUE)

# Zastosuj ustawienia strony i zapisz plik
doc <- body_set_default_section(doc, value = sec_props)
output_path <- "thesis/praca_licencjacka_szablon_APA7.docx"
print(doc, target = output_path)
cat("Wygenerowano szablon pracy:", output_path, "\n")
