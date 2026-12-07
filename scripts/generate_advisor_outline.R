# ==============================================================================
# Generator zwięzłego zarysu pracy licencjackiej (.docx) dla promotora
# ==============================================================================
# Uruchomienie: Rscript scripts/generate_advisor_outline.R
# Wyjście:      thesis/Weronika_Bienkowska_Zarys_Pracy_Licencjackiej.docx

library(officer)

doc <- read_docx()

sec_props <- prop_section(
  page_size = page_size(width = 8.27, height = 11.69, orient = "portrait"),
  page_margins = page_mar(
    top = 0.984, bottom = 0.984,
    left = 0.984, right = 0.984,
    header = 0.49, footer = 0.49
  ),
  type = "continuous"
)

fp_title   <- fp_text(font.family = "Times New Roman", font.size = 14, bold = TRUE, color = "black")
fp_meta    <- fp_text(font.family = "Times New Roman", font.size = 11, color = "#333333")
fp_h1      <- fp_text(font.family = "Times New Roman", font.size = 13, bold = TRUE, color = "black")
fp_h2      <- fp_text(font.family = "Times New Roman", font.size = 12, bold = TRUE, color = "black")
fp_body    <- fp_text(font.family = "Times New Roman", font.size = 12, color = "black")
fp_bold    <- fp_text(font.family = "Times New Roman", font.size = 12, bold = TRUE, color = "black")
fp_italic  <- fp_text(font.family = "Times New Roman", font.size = 12, italic = TRUE, color = "black")
fp_bib     <- fp_text(font.family = "Times New Roman", font.size = 11, color = "black")

par_title  <- fp_par(text.align = "left", line_spacing = 1.3, padding.bottom = 6)
par_body   <- fp_par(text.align = "justify", line_spacing = 1.35, padding.bottom = 5)
par_h1     <- fp_par(text.align = "left", line_spacing = 1.35, padding.top = 12, padding.bottom = 4, keep_with_next = TRUE)
par_bullet <- fp_par(text.align = "justify", line_spacing = 1.3, padding.left = 18, padding.bottom = 4)
par_bib    <- fp_par(text.align = "left", line_spacing = 1.25, padding.left = 18, padding.bottom = 4)

add_sec <- function(doc, title) {
  body_add_fpar(doc, fpar(ftext(title, prop = fp_h1), fp_p = par_h1))
}

add_p <- function(doc, text) {
  body_add_fpar(doc, fpar(ftext(text, prop = fp_body), fp_p = par_body))
}

add_labeled_bullet <- function(doc, label, text) {
  body_add_fpar(
    doc,
    fpar(
      ftext("• ", prop = fp_body),
      ftext(label, prop = fp_bold),
      ftext(text, prop = fp_body),
      fp_p = par_bullet
    )
  )
}

# ------------------------------------------------------------------------------
# NAGŁÓWEK DOKUMENTU
# ------------------------------------------------------------------------------
doc <- body_add_fpar(
  doc,
  fpar(ftext("Weronika Bieńkowska — Zarys pracy licencjackiej (wersja zaktualizowana)", prop = fp_meta), fp_p = par_title)
)
doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Temat: ", prop = fp_title),
    ftext("Symulacyjne badanie wpływu liczby bodźców oraz wielkości badanej próby na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction", prop = fp_title),
    fp_p = par_title
  )
)

# ------------------------------------------------------------------------------
# 1. PROBLEM BADAWCZY I UZASADNIENIE
# ------------------------------------------------------------------------------
doc <- add_sec(doc, "1. Problem badawczy i uzasadnienie podjęcia tematu")

doc <- add_p(
  doc,
  "W modelach drzew przetwarzania wielomianowego (MPT – Multinomial Processing Tree) kluczowe znaczenie dla jakości wnioskowania ma zarówno wielkość badanej próby (N), jak i liczba bodźców (K), czyli dylematów prezentowanych każdej osobie badanej. Problem ten jest szczególnie wyraźny w modelu CNI (Consequences, Norms, and Generalized Inaction; Gawronski i in., 2017), który rozkłada decyzje w dylematach moralnych na trzy niezależne parametry: wrażliwość na konsekwencje (C), wrażliwość na normy moralne (N) oraz ogólną skłonność do bezczynności (I). Ponieważ każdy scenariusz dylematu musi wystąpić w czterech wariantach (rodzaj normy: zakazująca vs. nakazująca × bilans konsekwencji: korzyści większe vs. mniejsze niż koszty), badacze stają przed kompromisem między wymogami precyzji statystycznej a zmęczeniem respondentów."
)

doc <- add_p(doc, "Zasadność przeprowadzenia badania symulacyjnego wynika z trzech głównych luk w literaturze:")

doc <- add_labeled_bullet(
  doc,
  "Problem rzetelności i precyzji parametru I: ",
  "Badania empiryczne (Körner i in., 2020) wykazały, że pierwotna bateria 24 bodźców (po 6 na wariant) nie zapewnia wystarczającej rzetelności na poziomie indywidualnym, co skłoniło do jej rozszerzenia do 48 dylematów. Późniejszy przegląd (Gawronski i Ng, 2025) wskazuje jednak, że nawet przy 48 bodźcach rzetelność parametru I pozostaje wyraźnie niższa niż w przypadku parametrów C i N. Brakuje systematycznej symulacji pozwalającej ocenić, w jakim stopniu wynika to z położenia parametru I w strukturze drzewa, a w jakim z liczby bodźców i wielkości próby."
)

doc <- add_labeled_bullet(
  doc,
  "Brak systematycznych rekomendacji dla podejścia hierarchicznego: ",
  "Mimo wdrożenia hierarchicznej estymacji bayesowskiej modelu CNI w pakiecie TreeBUGS (Kroneisen i Heck, 2020), dotychczas nie przeprowadzono pełnego porównania symulacyjnego określającego minimalne kombinacje wielkości badanej próby (N) i liczby bodźców (K), przy których metoda hierarchiczna zapewnia mniejszy błąd estymacji i poprawniejsze pokrycie przedziałowe niż klasyczne podejście zagregowane (MPTinR)."
)

doc <- add_labeled_bullet(
  doc,
  "Kontekst szerszej debaty metodologicznej o modelach MPT: ",
  "Badania nad odzyskiwaniem parametrów (parameter recovery) w innych modelach MPT (np. PDP, model Quad) sugerują, że parametry położone głębiej w strukturze drzewa są systematycznie bardziej podatne na błąd estymacji. Równolegle toczy się debata nad sekwencyjną architekturą modelu CNI (Baron i Goodwin, 2020; algorytm CAN – Liu i Liao, 2021). Planowana symulacja dostarczy systematycznych danych metodologicznych wskazujących, w jakich warunkach projektowych estymacja wszystkich trzech parametrów modelu CNI jest obarczona najmniejszym błędem i daje oszacowania najbliższe wartościom populacyjnym."
)

# ------------------------------------------------------------------------------
# 2. CEL PRACY I PYTANIA BADAWCZE
# ------------------------------------------------------------------------------
doc <- add_sec(doc, "2. Cel pracy i pytania badawcze")

doc <- body_add_fpar(
  doc,
  fpar(
    ftext("Cel główny: ", prop = fp_bold),
    ftext("Określenie minimalnej liczby bodźców (K) oraz wielkości badanej próby (N), przy których estymacja parametrów C, N i I w modelu CNI jest obarczona akceptowalnie niskim błędem (tj. prowadzi do oszacowań najbliższych zakładanym wartościom populacyjnym przy zachowaniu nominalnego pokrycia przedziałowego), a następnie sformułowanie praktycznych rekomendacji projektowych dla badaczy.", prop = fp_body),
    fp_p = par_body
  )
)

doc <- add_p(doc, "Pytania badawcze:")
doc <- add_p(doc, "1. Jak liczba bodźców (K) oraz wielkość badanej próby (N) wpływają na obciążenie (bias), pierwiastek błędu średniokwadratowego (RMSE), szerokość 95% przedziałów ufności/wiarygodności oraz wskaźnik pokrycia (coverage) dla parametrów C, N i I?")
doc <- add_p(doc, "2. Czy i w jakim stopniu parametr I (ze względu na swoje położenie w strukturze drzewa, gdzie aktywuje się dopiero przy braku zadziałania mechanizmów C i N) wymaga istotnie większej liczby bodźców (K) niż parametry C i N, aby uzyskać oszacowania obarczone porównywalnie niskim błędem?")
doc <- add_p(doc, "3. Przy jakich kombinacjach wielkości badanej próby i liczby bodźców (N, K) oraz jakim poziomie zróżnicowania indywidualnego hierarchiczny model bayesowski (TreeBUGS) zapewnia estymację obarczoną mniejszym błędem i lepiej skalibrowanym pokryciem niż klasyczne podejście zagregowane (MPTinR)?")
doc <- add_p(doc, "4. Czy i od jakiego progu liczby bodźców (K, np. powyżej 48 dylematów) występuje efekt malejących korzyści, powyżej którego dalsze zwiększanie liczby bodźców nie przynosi istotnej redukcji błędu estymacji?")

# ------------------------------------------------------------------------------
# 3. OGÓLNY ZARYS PLANU PRACY
# ------------------------------------------------------------------------------
doc <- add_sec(doc, "3. Ogólny zarys struktury pracy")

doc <- add_labeled_bullet(
  doc,
  "Rozdział 1. Wstęp: ",
  "Wprowadzenie do problematyki badań nad dylematami moralnymi, uzasadnienie wyboru tematu (luki w literaturze), cel pracy, pytania badawcze oraz omówienie układu pracy."
)
doc <- add_labeled_bullet(
  doc,
  "Rozdział 2. Podstawy teoretyczne: ",
  "Charakterystyka modeli drzew przetwarzania wielomianowego (MPT; w tym odniesienie do procedury PDP i modelu Quad), szczegółowe omówienie modelu CNI i współczesnej debaty metodologicznej (CNI vs. CAN), porównanie podejścia zagregowanego (MPTinR) i hierarchicznego bayesowskiego (TreeBUGS) oraz podstawy symulacji Monte Carlo i oceny odzyskiwania parametrów (ramy ADEMP)."
)
doc <- add_labeled_bullet(
  doc,
  "Rozdział 3. Metodologia badania symulacyjnego: ",
  "Opis projektu eksperymentu symulacyjnego (siatka kombinacji N i K jako wielokrotności 4, poziomy heterogeniczności międzyosobniczej oraz zestawy zakładanych wartości parametrów C, N, I), procedura generowania danych syntetycznych i estymacji w MPTinR oraz TreeBUGS, definicje wskaźników jakości estymacji (bias, RMSE, szerokość 95% przedziałów, coverage) i kryteriów oceny, a także opis środowiska obliczeniowego i odtwarzalności (Open Science, repozytorium GitHub)."
)
doc <- add_labeled_bullet(
  doc,
  "Rozdział 4. Wyniki symulacji: ",
  "Analiza wpływu N i K na wszystkie cztery metryki jakości estymacji, porównanie precyzji odzyskiwania parametrów C, N i I, zestawienie podejścia zagregowanego (MPTinR) z hierarchicznym (TreeBUGS) przy różnych poziomach zróżnicowania badanych oraz analiza progu malejących korzyści przy wzroście liczby bodźców K."
)
doc <- add_labeled_bullet(
  doc,
  "Rozdział 5. Dyskusja i rekomendacje projektowe: ",
  "Interpretacja uzyskanych wyników w kontekście dotychczasowej literatury, tabela praktycznych rekomendacji dotyczących minimalnych kombinacji (N, K) dla badaczy oraz omówienie ograniczeń symulacji i kierunków dalszych badań."
)
doc <- add_labeled_bullet(
  doc,
  "Rozdział 6. Zakończenie: ",
  "Syntetyczne odpowiedzi na cztery postawione pytania badawcze oraz podsumowanie wniosków metodologicznych."
)
doc <- add_labeled_bullet(
  doc,
  "Bibliografia i Załączniki: ",
  "Wykaz literatury (styl APA 7), równania modelu CNI oraz link do otwartego repozytorium kodu źródłowego w R."
)

# ------------------------------------------------------------------------------
# 4. PODSTAWOWA BIBLIOGRAFIA ROBOCZA (WYBÓR)
# ------------------------------------------------------------------------------
doc <- add_sec(doc, "4. Podstawowa literatura przedmiotu (wybór)")

refs <- c(
  "Baron, J., & Goodwin, G. P. (2020). Consequences, norms, and inaction: A critical analysis. Judgment and Decision Making, 15(3), 421–442.",
  "Batchelder, W. H., & Riefer, D. M. (1999). Theoretical and empirical review of multinomial process tree modeling. Psychonomic Bulletin & Review, 6(1), 57–86.",
  "Erdfelder, E., Auer, T.-S., Hilbig, B. E., Aßfalg, A., Moshagen, M., & Nadarevic, L. (2009). Multinomial processing tree models: A review of the literature. Zeitschrift für Psychologie / Journal of Psychology, 217(3), 108–124.",
  "Gawronski, B., Armstrong, J., Conway, P., Friesdorf, R., & Hütter, M. (2017). Consequences, norms, and generalized inaction in moral dilemmas: The CNI model of moral decision-making. Journal of Personality and Social Psychology, 113(3), 343–376.",
  "Gawronski, B., & Ng, N. L. (2025). Beyond trolleyology: The CNI model of moral-dilemma responses. Personality and Social Psychology Review, 29(1), 32–80.",
  "Heck, D. W., Arnold, N. R., & Arnold, D. (2018). TreeBUGS: An R package for hierarchical multinomial-processing-tree modeling. Behavior Research Methods, 50(1), 264–284.",
  "Körner, A., Deutsch, R., & Gawronski, B. (2020). Using the CNI model to investigate individual differences in moral dilemma judgments. Personality and Social Psychology Bulletin, 46(9), 1392–1407.",
  "Kroneisen, M., & Heck, D. W. (2020). Interindividual differences in the sensitivity for consequences, moral norms, and preferences for inaction: Relating basic personality traits to the CNI model. Personality and Social Psychology Bulletin, 46(7), 1013–1026.",
  "Liu, C., & Liao, J. (2021). CAN algorithm: An individual level approach to identify consequence and norm sensitivities and overall action/inaction preferences in moral decision-making. Frontiers in Psychology, 11, 547916.",
  "Morris, T. P., White, I. R., & Crowther, M. J. (2019). Using simulation studies to evaluate statistical methods. Statistics in Medicine, 38(11), 2074–2102.",
  "Singmann, H., & Kellen, D. (2013). MPTinR: Analysis of multinomial processing tree models in R. Behavior Research Methods, 45(2), 560–575."
)

for (r in refs) {
  doc <- body_add_fpar(doc, fpar(ftext(r, prop = fp_bib), fp_p = par_bib))
}

doc <- body_set_default_section(doc, value = sec_props)
output_path <- "thesis/Weronika_Bienkowska_Zarys_Pracy_Licencjackiej.docx"
print(doc, target = output_path)
cat("Wygenerowano zarys dla promotora:", output_path, "\n")
