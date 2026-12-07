# Kompletna rozpiska podpunktowa pracy licencjackiej (Rozdziały 1–6)

> **Tytuł pracy:** *Symulacyjne badanie wpływu liczby bodźców oraz wielkości badanej próby na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction*  
> **Docelowa objętość orientacyjna:** ok. 38–46 stron (Times New Roman 12 pt, interlinia 1,5, standard APA 7)  
> **Repozytorium Open Science:** https://github.com/nikabienkowska-svg/cni-mpt-simulation

> **Uwagi redakcyjne promotora (do pilnowania w całym tekście):**
> - Zamiast *„liczba prób na osobę”* używamy konsekwentnie **„liczba bodźców ($K$)”** (tj. liczba dylematów moralnych prezentowanych osobie badanej), a zamiast *„wielkość próby”* — **„wielkość badanej próby ($N$)”**.
> - Unikamy sformułowań potocznych (*„twarde dane”*, *„załamanie”*, *„złoty standard”*) oraz bezwzględnych (*„faktycznie odzyskuje prawdziwe wartości”*, *„eliminuje błąd”*) — w pomiarze i estymacji zawsze występuje błąd, więc piszemy o **„estymacji obarczonej najmniejszym błędem”**, **„oszacowaniach najbliższych wartościom populacyjnym”** oraz **„ograniczeniu obciążenia do wartości bliskich zeru”**.

---

## STRESZCZENIE (PL / EN) *(ok. 1 strona; piszemy na samym końcu)*
- **Cel badania:** Określenie minimalnej liczby bodźców ($K$) oraz wielkości badanej próby ($N$), przy których estymacja parametrów $C, N, I$ modelu CNI jest obarczona akceptowalnie niskim błędem, a także porównanie podejścia zagregowanego (`MPTinR`) i hierarchicznego bayesowskiego (`TreeBUGS`).
- **Metoda:** Symulacja Monte Carlo w języku R (ramy ADEMP; Morris i in., 2019), 60 warunków w profilu bazowym ($N \in \{30, 60, 100, 150\} \times K \in \{16, 24, 36, 48, 64\} \times \sigma \in \{0{,}00; 0{,}25; 0{,}50\}$) + uzupełniający profil wysokich wartości $C, N$; 500 replikacji `MPTinR` i 100 sparowanych replikacji `TreeBUGS`.
- **Główne wyniki:** Przy heterogeniczności ($\sigma = 0{,}50$) `MPTinR` nie spełnia kryteriów jakości w żadnej komórce (0/20, spadek *coverage* dla $C$ średnio do 0,675), podczas gdy `TreeBUGS` utrzymuje nominalne pokrycie (~0,95) i osiąga wysoką precyzję od $(N = 100, K = 48)$ lub $(N = 150, K = 36)$; próg malejących korzyści wypada w okolicach $K = 48$; 77% przypadków wolniejszej zbieżności MCMC ($\hat{R} \ge 1{,}05$) dotyczy parametru $I$.
- **Słowa kluczowe (5–7):** model CNI, modele drzew przetwarzania wielomianowego (MPT), symulacja Monte Carlo, odzyskiwanie parametrów, `MPTinR`, `TreeBUGS`, dylematy moralne.

---

## ROZDZIAŁ 1. WSTĘP *(ok. 3–4 strony)*

### 1.1. Wprowadzenie do problematyki
- Znaczenie dylematów moralnych (np. dylemat wagonika) w badaniach psychologii poznawczej i społecznej nad sądem moralnym.
- Krytyka klasycznego ujęcia jednowymiarowego (utylitaryzm vs. deontologia jako dwa bieguny tej samej skali) — brak możliwości oddzielenia wrażliwości na konsekwencje od wrażliwości na normy oraz ogólnej bierności (Gawronski i in., 2017).
- Rola modeli drzew przetwarzania wielomianowego (MPT) jako narzędzia formalnego modelowania poznawczego rozkładającego wybory kategoryczne na niezależne procesy ukryte (Erdfelder i in., 2009).

### 1.2. Problem badawczy i uzasadnienie zasadności pracy (3 luki w literaturze)
- **Luka 1 — Konflikt statystyki ze zmęczeniem badanych i rzetelność parametru $I$:**
  - Konieczność prezentowania 4 wariantów każdego dylematu wymusza długie baterie pytań.
  - Körner, Deutsch i Gawronski (2020) rozszerzyli baterię z 24 do 48 dylematów, ale przegląd *Beyond Trolleyology* (Gawronski i Ng, 2025) pokazuje, że nawet przy 48 pytaniach rzetelność parametru $I$ pozostaje niska ($\alpha \approx 0{,}37\text{–}0{,}53$; stabilność $r = 0{,}41$) przy wysokiej rzetelności $C$ i $N$ ($r > 0{,}80$).
  - Brak systematycznej symulacji rozdzielającej wpływ położenia parametru w drzewie, wielkości $(1 - C)(1 - N)$, liczby prób $K$ oraz wielkości próby $N$.
- **Luka 2 — Brak wytycznych projektowych dla podejścia hierarchicznego (`TreeBUGS`) względem zagregowanego (`MPTinR`):**
  - Kroneisen i Heck (2020) wdrożyli hierarchiczną bayesowską estymację CNI w `TreeBUGS`, lecz brakuje pełnej symulacji Monte Carlo wskazującej konkretne kombinacje $(N, K)$ i poziomy heterogeniczności $\sigma$, przy których podejście hierarchiczne realnie przewyższa zagregowane.
- **Luka 3 — Kontekst szerszej debaty metodologicznej o MPT i architekturze CNI:**
  - Doniesienia o trudności odzyskiwania głębszych parametrów w pokrewnych modelach (PDP, model Quad) oraz debata wokół sekwencyjnej struktury CNI i alternatywnego algorytmu CAN (Baron i Goodwin, 2020; Gawronski i in., 2020; Liu i Liao, 2021).

### 1.3. Cel pracy i pytania badawcze
- **Cel główny:** Określenie minimalnej liczby bodźców ($K$) oraz wielkości badanej próby ($N$), przy których estymacja parametrów $C$, $N$ i $I$ w modelu CNI jest obarczona akceptowalnie niskim błędem (prowadząc do oszacowań najbliższych wartościom populacyjnym przy zachowaniu nominalnego pokrycia przedziałowego), a następnie sformułowanie praktycznych rekomendacji projektowych.
- **Cztery pytania badawcze (P1–P4):**
  1. Jak liczba bodźców ($K$) oraz wielkość badanej próby ($N$) wpływają na `bias`, `RMSE`, szerokość 95% przedziałów i `coverage` dla $C, N, I$?
  2. Specyfika parametru $I$ względem $C$ i $N$ (czy i w jakich warunkach — w tym przy wysokim $C, N$ — wymaga większej liczby bodźców $K$, aby uzyskać oszacowania o porównywalnie niskim błędzie).
  3. Porównanie `TreeBUGS` vs. `MPTinR` w zależności od $(N, K)$ oraz heterogeniczności indywidualnej ($\sigma$).
  4. Próg opłacalności i efekt malejących korzyści przy zwiększaniu liczby bodźców ($K = 16 \to 24 \to 36 \to 48 \to 64$).

### 1.4. Struktura pracy
- Krótkie, 1-akapitowe omówienie zawartości Rozdziałów 2–6.

---

## ROZDZIAŁ 2. PODSTAWY TEORETYCZNE *(ok. 8–10 stron)*

### 2.1. Modele drzew przetwarzania wielomianowego (MPT)
- Idea i założenia statystyczne modeli MPT: mapowanie prawdopodobieństw ukrytych procesów poznawczych na obserwowane częstości kategorii w rozkładzie wielomianowym (Batchelder i Riefer, 1999; Erdfelder i in., 2009).
- Korzenie metodologiczne w psychologii poznawczej i społecznej: procedura dysocjacji procesów PDP (Jacoby, 1991) oraz model Quad (Conrey i in., 2005).
- Problem identyfikowalności i zależność wariancji estymatora od „głębokości” parametru w strukturze drzewa (warunkowanie na prawdopodobieństwach z wyższych gałęzi).

### 2.2. Model CNI (*Consequences, Norms, and Generalized Inaction*)
- Konstrukcja eksperymentalna 2 × 2: rodzaj normy (zakazująca vs. nakazująca) × bilans konsekwencji (korzyści > koszty vs. korzyści < koszty) i binarna odpowiedź (działanie vs. bezczynność; Gawronski i in., 2017).
- Psychologiczna interpretacja parametrów $C$, $N$ i $I$.
- **Tabela 1 (w tekście):** Pełna specyfikacja równań prawdopodobieństw dla 4 wariantów dylematów i 8 kategorii odpowiedzi (zgodna z plikiem `models/cni.eqn`) + **Rycina 1:** schemat graficzny drzewa CNI.
- Współczesna debata metodologiczna:
  - Krytyka sekwencyjności i interpretacji parametrów (Baron i Goodwin, 2020) oraz odpowiedź autorów modelu (Gawronski i in., 2020).
  - Alternatywny algorytm CAN (Liu i Liao, 2021) i synteza empiryczna *Beyond Trolleyology* (Gawronski i Ng, 2025).

### 2.3. Podejście zagregowane a hierarchiczne w estymacji modeli MPT
- **Podejście zagregowane (ML, `MPTinR`; Singmann i Kellen, 2013):**
  - Sumowanie częstości po wszystkich osobach badanych; założenie pełnej jednorodności ($\sigma = 0$).
  - Ryzyko **błędu agregacji** (*aggregation bias*) oraz niedoszacowania błędów standardowych (zbyt wąskie przedziały ufności, spadek *coverage*), gdy badani różnią się między sobą.
- **Podejście hierarchiczne bayesowskie (*latent-trait MPT*, `TreeBUGS`; Heck, Arnold i Arnold, 2018; Kroneisen i Heck, 2020):**
  - Modelowanie parametrów indywidualnych na skali probitowej ($\theta_i = \Phi(\mu + \delta_i)$) z wielowymiarowym rozkładem normalnym różnic indywidualnych (Klauer, 2010).
  - Efekt „pożyczania siły” (*partial pooling / shrinkage*) i uczciwe propagowanie niepewności międzyosobniczej do przedziałów wiarygodności (CrI) — z nawiązaniem do ujęcia bayesowskiego (McElreath, 2020).

### 2.4. Symulacje Monte Carlo i odzyskiwanie parametrów (*parameter recovery*)
- Zasada działania symulacji Monte Carlo i badań *parameter recovery* w modelowaniu poznawczym (Farrell i Lewandowsky, 2018; Grolemund, 2014).
- Standard raportowania badań symulacyjnych **ADEMP** (Morris, White i Crowther, 2019): *Aims, Data-generating mechanisms, Estimands, Methods, Performance measures* + rola błędu Monte Carlo (MCSE).

---

## ROZDZIAŁ 3. METODOLOGIA BADANIA SYMULACYJNEGO *(ok. 7–9 stron; oparty na ramach ADEMP)*

### 3.1. Projekt eksperymentu symulacyjnego (*Aims & Data-Generating Mechanisms*)
- **Cel i estymandy (*Aims & Estimands*):** Odzyskiwanie populacyjnych parametrów grupowych $\theta_{\text{true}} = (C, N, I)$ na skali prawdopodobieństwa (w modelu *latent-trait*: back-transformowana średnia probitowa $\Phi(\mu)$, równoważna medianie populacyjnej).
- **Zestawy „prawdziwych” wartości parametrów (`true_params`):**
  - **Profil 1 — Bazowy (główny, zrealizowany):** $C = 0{,}30$, $N = 0{,}40$, $I = 0{,}50$ (prawdopodobieństwo dotarcia do gałęzi $I$: $(1 - C)(1 - N) = 0{,}42$). Realistyczny punkt odniesienia z typowych badań CNI bez efektów podłogowych/sufitowych.
  - **Profil 2 — Obciążeniowy / wysokie $C$ i $N$ (uzupełniający, testujący granicę Pytania 2):** $C = 0{,}40$, $N = 0{,}60$, $I = 0{,}50$ (prawdopodobieństwo dotarcia do gałęzi $I$ spada niemal dwukrotnie do $(1 - C)(1 - N) = 0{,}24$, co bezpośrednio modeluje sytuację wysokich wyników indywidualnych opisywaną przez Körnera i in., 2020).
- **Siatka czynników manipulowanych (60 warunków w profilu bazowym: $4 \times 5 \times 3$):**
  - Wielkość próby: $N \in \{30, 60, 100, 150\}$,
  - Liczba dylematów na osobę (wielokrotności 4): $K \in \{16, 24, 36, 48, 64\}$ (czyli $4, 6, 9, 12, 16$ prób na każdy z 4 wariantów),
  - Poziom heterogeniczności międzyosobniczej na skali probitowej: $\sigma \in \{0{,}00;\, 0{,}25;\, 0{,}50\}$ (próba jednorodna, umiarkowanie zróżnicowana, silnie zróżnicowana), przy założeniu zerowych korelacji między parametrami w populacji ($\rho = 0$).
- **Liczba replikacji Monte Carlo:**
  - $R = 500$ replikacji dla `MPTinR` (błąd Monte Carlo dla `coverage = 0,95`: $\text{MCSE} \approx 0{,}010$),
  - $R = 100$ replikacji dla `TreeBUGS` ($\text{MCSE}_{\text{cov}} \approx 0{,}022$), **w pełni sparowanych 1:1** z pierwszymi 100 replikacjami `MPTinR` na tych samych wygenerowanych zbiorach danych.
  - Uzasadnienie asymetrii kosztem obliczeniowym: średni czas 1 replikacji w `TreeBUGS` wyniósł `14,41 s` wobec `0,054 s` w `MPTinR` (~267× szybciej), co daje łącznie 108 000 oszacowań parametrów w profilu bazowym.
- **Tabela 2:** Zestawienie schematu symulacji w układzie ADEMP (wszystkie czynniki, poziomy, liczby replikacji i estymandy).

### 3.2. Procedura generowania danych i estymacji modeli (*Methods*)
- **Generowanie danych syntetycznych (`generate_cni_data` w `R/01_data_generation.R`):**
  - Dla $\sigma = 0{,}00$: identyczne wartości $(C, N, I)$ dla wszystkich $N$ uczestników.
  - Dla $\sigma > 0$: losowanie na skali probitowej $z_{ij} \sim \mathcal{N}(\Phi^{-1}(\theta_j), \sigma^2)$ i transformacja $\theta_{ij} = \Phi(z_{ij}) \in (0, 1)$.
  - Wyznaczenie prawdopodobieństw wyboru działania w 4 wariantach dylematów ze wzorów CNI i losowanie zliczeń z rozkładu dwumianowego $\text{Binomial}(K/4, p_{iv})$ → macierz indywidualna $N \times 8$ (`TreeBUGS`) oraz wektor zsumowany po osobach (`MPTinR`).
- **Estymacja zagregowana (`MPTinR::fit.mpt` w `R/02_estimation_mptinr.R`):**
  - Metoda największej wiarygodności (ML) na danych zagregowanych; jawne mapowanie kolejności kategorii z `check.mpt("models/cni.eqn")`; `n.optim = 5` losowych punktów startowych; 95% przedziały ufności Walda przycięte do dziedziny prawdopodobieństwa $[0, 1]$.
- **Estymacja hierarchiczna bayesowska (`TreeBUGS::traitMPT` w `R/03_estimation_treebugs.R`):**
  - Model *latent-trait MPT* z domyślnymi słabo informatywnymi rozkładami *a priori* w `TreeBUGS`: $\mu_j \sim \mathcal{N}(0, 1)$ na skali probitowej oraz skalowany rozkład odwrotny Wisharta dla macierzy kowariancji $\Sigma$ z parametrami skalującymi $\xi_j \sim \text{Uniform}(0, 10)$, $V = I_3$, $\text{df} = 4$ (Heck i in., 2018).
  - Ustawienia MCMC w JAGS: 3 niezależne łańcuchy, `n.iter = 4000`, `n.adapt = 1000`, `n.burnin = 1500`, `n.thin = 2`, `monitorIndividual = FALSE`, `ppp = 0`.
  - Oszacowanie punktowe: średnia *a posteriori* (`Mean`); 95% przedział wiarygodności (CrI): kwantyle $2{,}5\%$ i $97{,}5\%$.
  - **Diagnostyka zbieżności i analiza wrażliwości:** kryterium Gelmana–Rubina $\hat{R} < 1{,}05$ oraz efektywna wielkość próby ($n_{\text{eff}}$). Zasadnicze analizy prezentowane są na pełnym zbiorze (`500 MPTinR / 100 TreeBUGS`) wraz z jawnym raportem odsetka zbieżności oraz dwoma analizami wrażliwości: (a) po odfiltrowaniu replikacji z $\hat{R} \ge 1{,}05$, (b) na podzbiorze ściśle sparowanym `100/100`.

### 3.3. Wskaźniki oceny precyzji i kryteria decyzyjne (*Performance Measures*)
- Formalne wzory i interpretacja 4 głównych metryk (+ MCSE wg Morrisa i in., 2019):
  - **Bias:** $\frac{1}{R}\sum_{r=1}^R (\hat{\theta}_r - \theta_{\text{true}})$ oraz $\text{MCSE}_{\text{Bias}} = \text{SD}(\hat{\theta}) / \sqrt{R}$.
  - **RMSE:** $\sqrt{\frac{1}{R}\sum_{r=1}^R (\hat{\theta}_r - \theta_{\text{true}})^2}$.
  - **Szerokość 95% przedziału (CI / CrI width):** $\frac{1}{R}\sum_{r=1}^R (U_r - L_r)$.
  - **Coverage:** $\frac{1}{R}\sum_{r=1}^R \mathbb{I}(\theta_{\text{true}} \in [L_r, U_r])$ oraz $\text{MCSE}_{\text{Cov}} = \sqrt{\text{Cov}(1 - \text{Cov}) / R}$.
- **Dwupoziomowe kryteria decyzyjne akceptowalności kombinacji $(N, K)$ (dla wszystkich 3 parametrów łącznie):**
  - **Poziom 1 — Akceptowalna precyzja:** $|\text{Bias}| < 0{,}01$, $\text{RMSE} < 0{,}04$, średnia szerokość 95% przedziału $< 0{,}15$ oraz $\text{Coverage} \in [0{,}90;\, 0{,}98]$.
  - **Poziom 2 — Wysoka precyzja:** spełnienie wszystkich powyższych warunków oraz dodatkowo $\text{RMSE} < 0{,}03$.
- **Definicja progu malejących korzyści:** analiza względnego spadku RMSE ($\Delta \text{RMSE}\%$) i szerokości przedziału między kolejnymi krokami $K$ ($16 \to 24 \to 36 \to 48 \to 64$); próg uznaje się za osiągnięty, gdy kolejne wydłużenie baterii zmniejsza błąd o mniej niż ~5%.

### 3.4. Środowisko obliczeniowe i odtwarzalność (*Open Science*)
- **Wersje środowiska (z `results/full/full_session_info.txt`):** `R 4.3.3` na `Ubuntu 24.04.5 LTS` (`x86_64`), silnik JAGS 4.x; pakiety: `MPTinR 1.14.1`, `TreeBUGS 1.5.3`, `rjags 4-15`, `runjags 2.2.2-5`, `coda 0.19-4.1`, `dplyr 1.1.4`, `tidyr 1.3.1`, `purrr 1.0.2`, `tibble 3.2.1`, `readr 2.1.5`, `ggplot2 3.4.4`, `scales 1.3.0` (Wickham i in., 2023).
- **Kontrola losowości i równoległość:** deterministyczne ziarno oparte na `BASE_SEED = 202601` przypisywane indywidualnie do każdej pary (warunek, replikacja) — 100% powtarzalności niezależnie od liczby rdzeni; obliczenia rozproszone na 12 równoległych maszynach w GitHub Actions z zapisem checkpointów `.rds` i pełnych tabel `.csv`/`.rds`.
- **Otwarte repozytorium:** publiczne repozytorium GitHub (`https://github.com/nikabienkowska-svg/cni-mpt-simulation`) zawierające plik modelu `models/cni.eqn`, modułowy kod R, workflow CI oraz surowe i zagregowane wyniki.

---

## ROZDZIAŁ 4. WYNIKI SYMULACJI *(ok. 9–11 stron)*

### 4.1. Kontrola jakości obliczeń oraz ogólny wpływ $N$ i $K$ na precyzję estymacji (P1)
- **Zbieżność i kompletność:** 0 błędów estymacji i 0 oszacowań brzegowych (`0` lub `1`) na 108 000 rekordów w profilu bazowym; 98,94% replikacji `TreeBUGS` poniżej $\hat{R} < 1{,}05$ (mediana $\hat{R} = 1{,}0033$). Analiza wrażliwości potwierdza identyczność wniosków po odfiltrowaniu $\hat{R} \ge 1{,}05$ ($\max |\Delta \text{RMSE}| = 0{,}0015$) oraz na podzbiorze sparowanym `100/100`.
- **Trendy główne $N$ i $K$:** monotoniczny spadek `RMSE` i szerokości 95% przedziałów wraz ze wzrostem $N$ i $K$ w obu metodach (zgodnie z prawem $1/\sqrt{N \cdot K}$ w warunkach jednorodnych).
- **Rycina 2–4:** Mapy cieplne RMSE dla $\sigma = 0{,}00$, $\sigma = 0{,}25$ i $\sigma = 0{,}50$ (`figures/full_rmse_heatmap_sigma*.png`).
- **Tabela 3:** Zbiorcze podsumowanie metryk (Bias, RMSE, szerokość 95%, Coverage) w podziale na $\sigma$, metodę i parametr.

### 4.2. Porównanie precyzji estymacji parametrów $C$, $N$ i $I$ — specyfika parametru $I$ (P2)
- **Profil bazowy ($C = 0{,}30, N = 0{,}40, I = 0{,}50$):**
  - Parametr $C$ (na szczycie drzewa) jest zawsze estymowany najdokładniej (najniższe RMSE i najwęższe przedziały w każdej komórce).
  - Oba głębsze parametry ($N$ i $I$) cechują się o ~20–40% wyższym RMSE i szerszymi przedziałami niż $C$.
  - **Ciekawe odkrycie empiryczne:** na poziomie grupowym w profilu bazowym $N$ wykazuje minimalnie wyższe RMSE niż $I$ (np. przy $\sigma = 0{,}50$ w `TreeBUGS`: śr. RMSE $N = 0{,}041$, $I = 0{,}039$, $C = 0{,}032$), **natomiast aż 77% wszystkich problemów ze zbieżnością MCMC (146 ze 190 przypadków $\hat{R} \ge 1{,}05$) dotyczy wyłącznie parametru $I$**!
- **Profil obciążeniowy ($C = 0{,}40, N = 0{,}60, I = 0{,}50$ — po doliczeniu w chmurze):**
  - Bezpośrednie porównanie obu profili: pokazanie, jak zmniejszenie prawdopodobieństwa dotarcia do gałęzi $I$ z $0{,}42$ do $0{,}24$ gwałtownie pogarsza precyzję i szerokość przedziałów parametru $I$ względem $C$ i $N$.
- **Rycina 5:** Wykres porównawczy RMSE i szerokości przedziałów dla $C$ vs. $N$ vs. $I$ (profil bazowy vs. profil wysokich $C, N$).

### 4.3. Podejście zagregowane (`MPTinR`) a hierarchiczne (`TreeBUGS`) (P3)
- **Warunek jednorodny ($\sigma = 0{,}00$):** obie metody są nieobciążone ($|\text{Bias}| \le 0{,}004$), porównywalne pod względem RMSE i poprawnie skalibrowane (`Coverage` 0,948–0,964); `MPTinR` ma minimalnie węższe przedziały (brak kosztu szacowania wariancji międzyosobniczej).
- **Umiarkowana heterogeniczność ($\sigma = 0{,}25$):** pierwsze pęknięcie w `MPTinR` — `Coverage` spada poniżej nominału (do 0,894 dla $C$, 0,916 dla $I$, 0,924 dla $N$), podczas gdy `TreeBUGS` utrzymuje 0,946–0,958.
- **Silna heterogeniczność ($\sigma = 0{,}50$) — kluczowa przewaga `TreeBUGS`:**
  - `MPTinR` wykazuje systematyczne obciążenie agregacji ($|\text{Bias}_C| = 0{,}021$, $|\text{Bias}_N| = 0{,}011$) oraz wyraźny spadek wskaźnika pokrycia (śr. `Coverage` dla $C = 0{,}675$, a przy dużym $N = 150, K = 64$ spada poniżej 0,45 — ponieważ przedział zwęża się wokół obciążonego estymatora). **0/20 komórek** spełnia przyjęte kryterium akceptowalności w `MPTinR`.
  - `TreeBUGS` istotnie ogranicza obciążenie do wartości bliskich zeru ($|\text{Bias}| \le 0{,}004$), osiąga niższe RMSE dla $C$ (0,032 vs. 0,035) i utrzymuje nominalny `Coverage` (~0,95) w całej siatce.
- **Rycina 6:** Porównanie szerokości 95% przedziałów (`figures/full_ci_width_comparison.png` — po uporządkowaniu osi $N$ rosnąco).
- **Rycina 7:** Porównanie wskaźnika pokrycia `Coverage` (`figures/full_coverage_comparison.png` — po uporządkowaniu osi $N$ rosnąco).

### 4.4. Próg opłacalności i efekt malejących korzyści przy wzroście $K$ (P4)
- Ilościowa analiza spadku RMSE między kolejnymi krokami $K$ (dla `TreeBUGS`, $\sigma = 0{,}50$):
  - $16 \to 24$: spadek o 6,6–14,4%,
  - $24 \to 36$: spadek o 8,8–12,1%,
  - $36 \to 48$: spadek o 6,1–16,3%,
  - **$48 \to 64$: wyraźne wypłaszczenie** — poprawa zaledwie o **3,5% dla $C$** ($\Delta = -0{,}0010$) i **4,1% dla $I$** ($\Delta = -0{,}0014$).
- Wniosek: **próg opłacalności przypada przy $K = 36\text{–}48$ dylematach** (zwłaszcza 48 dla wysokiej precyzji), powyżej którego dodatkowe 16 dylematów obciąża respondentów przy marginalnym zysku statystycznym.
- **Rycina 8:** Krzywe malejących korzyści (RMSE i szerokość 95% przedziału jako funkcja $K$ z zaznaczonym „łokciem” przy $K = 48$).

---

## ROZDZIAŁ 5. DYSKUSJA I REKOMENDACJE PROJEKTOWE *(ok. 6–8 stron)*

### 5.1. Interpretacja wyników w świetle literatury
- **Rzetelność parametru $I$ (Körner i in., 2020; Gawronski i Ng, 2025):** pogodzenie pozornej sprzeczności — na poziomie *grupowym* przy umiarkowanych $C, N$ parametr $I$ odzyskuje się dobrze (a $K = 48$ rzeczywiście stanowi optymalny próg, potwierdzając decyzję Körnera i in., 2020), ale trudności ze zbieżnością MCMC (77% przypadków $\hat{R} \ge 1{,}05$) oraz drastyczny spadek precyzji przy wysokich $C, N$ (Profil 2) wyjaśniają, skąd bierze się niska rzetelność na poziomie *indywidualnym*.
- **Przewaga modelu hierarchicznego (Kroneisen i Heck, 2020; Heck i in., 2018):** empiryczne potwierdzenie, że ignorowanie różnic indywidualnych w `MPTinR` prowadzi do fałszywej precyzji i błędów I rodzaju przy wnioskowaniu przedziałowym — szczególnie niebezpiecznego w dużych próbach ($N \ge 100$).
- **Kontekst debaty CNI vs. CAN (Baron i Goodwin, 2020; Gawronski i in., 2020; Liu i Liao, 2021):** wyniki pokazują, w jakich granicach projektowych hierarchiczna sekwencyjna struktura CNI rzetelnie odzyskuje wszystkie 3 parametry.

### 5.2. Praktyczne rekomendacje projektowe dla badaczy
- **Tabela 4 (kluczowa tabela aplikacyjna pracy):** Zalecane minimalne kombinacje $(N, K)$ w zależności od poziomu heterogeniczności i celu badania (na podstawie naszych 2-poziomowych progów):
  - **Próba jednorodna ($\sigma = 0{,}00$):** `MPTinR` lub `TreeBUGS`; akceptowalna precyzja od $(N = 60, K = 24)$ lub $(N = 100, K = 16)$; wysoka precyzja od $(N = 60, K = 36\text{–}48)$ lub $(N = 100, K = 24)$.
  - **Umiarkowana heterogeniczność ($\sigma = 0{,}25$):** preferowany `TreeBUGS`; wysoka precyzja od $(N = 60, K = 48)$ lub $(N = 100, K = 24)$.
  - **Silna heterogeniczność ($\sigma = 0{,}50$, realistyczna w badaniach psychologicznych):** **wyłącznie `TreeBUGS`** (`MPTinR` nie spełnia kryteriów w żadnym wariancie);
    - $N = 30$ jest **niewystarczające** nawet przy $K = 64$,
    - akceptowalny poziom błędu: od **$(N = 100, K = 24)$** lub **$(N = 60, K = 64)$**,
    - wysoka precyzja (najkorzystniejszy kompromis między błędem estymacji a obciążeniem badanych): **$(N = 100, K = 48)$** lub **$(N = 150, K = 36)$**.
- Praktyczna reguła „kompromisu $N$ vs. $K$”: gdy badanie musi być krótkie ($K = 24$, mniejsze zmęczenie), należy zwiększyć liczbę badanych do $N \ge 100\text{–}150$; przy mniejszej próbie ($N = 60$) konieczna jest dłuższa bateria ($K = 48\text{–}64$).

### 5.3. Ograniczenia badania i kierunki dalszych badań
- Brak modelowania efektu zmęczenia badanych i nieuważnego odpowiadania (*careless responding*) rosnącego wraz z $K$ (w rzeczywistości koszt $K = 64$ jest jeszcze wyższy niż w czystej symulacji).
- Założenie zerowych korelacji między parametrami $C, N, I$ ($\rho = 0$) w generowaniu danych oraz użycie wyłącznie modelu *latent-trait* (warto porównać w przyszłości z modelem Beta-MPT i niezerowymi korelacjami).
- Koncentracja na estymacji parametrów *grupowych* — naturalnym rozszerzeniem jest systematyczna symulacja odzyskiwania i rzetelności parametrów *indywidualnych* ($\theta_i$) dla korelacji z cechami osobowości (jak u Kroneisen i Hecka, 2020) oraz bezpośrednie porównanie CNI z algorytmem CAN (Liu i Liao, 2021).

---

## ROZDZIAŁ 6. ZAKOŃCZENIE *(ok. 1,5–2 strony)*
- Cztery zwięzłe, jednoznaczne odpowiedzi punktowe na pytania badawcze P1–P4 (oparte na twardych liczbach z Rozdziału 4).
- Końcowe podsumowanie wkładu metodologicznego i praktycznego pracy (oraz wartość otwartego, w pełni odtwarzalnego kodu w R na GitHubie).

---

## BIBLIOGRAFIA I ZAŁĄCZNIKI *(ok. 3–4 strony)*
- **Bibliografia (APA 7, Zotero):** 18 zweryfikowanych pozycji z `bibliography/references.ris` (+ ewentualnie Klauer, 2010 dla modelu *latent-trait MPT* — warto dopisać do Zotero!).
- **Załącznik A:** Specyfikacja modelu CNI w formacie EQN (`models/cni.eqn`).
- **Załącznik B:** Dokumentacja repozytorium GitHub, pełna tabela metryk (360 komórek profilu bazowego + profil obciążeniowy) oraz `sessionInfo()`.

---

## Zbiorcza mapa tabel i rycin w pracy

| Numer | Typ | Lokalizacja | Zawartość / plik źródłowy |
| :--- | :--- | :---: | :--- |
| **Tabela 1** | Tabela APA 7 | 2.2 | Równania prawdopodobieństw 4 wariantów dylematów CNI (`models/cni.eqn`) |
| **Tabela 2** | Tabela APA 7 | 3.1 | Projekt eksperymentu symulacyjnego w strukturze ADEMP (Morris i in., 2019) |
| **Tabela 3** | Tabela APA 7 | 4.1 | Zbiorcze metryki jakości estymacji (`Bias`, `RMSE`, szerokość 95%, `Coverage`) wg $\sigma$, metody i parametru |
| **Tabela 4** | Tabela APA 7 | 5.2 | Praktyczne rekomendacje minimalnych kombinacji $(N, K)$ dla badaczy (akceptowalna vs. wysoka precyzja) |
| **Rycina 1** | Schemat | 2.2 | Diagram drzewa przetwarzania wielomianowego CNI (4 warianty × 3 parametry) |
| **Rycina 2–4** | Mapa cieplna | 4.1 | Mapy cieplne RMSE w układzie $(K, N)$ dla $\sigma = 0{,}00$, $0{,}25$, $0{,}50$ (`full_rmse_heatmap_*.png`) |
| **Rycina 5** | Wykres liniowy | 4.2 | Porównanie precyzji $C, N, I$: Profil bazowy vs. Profil wysokich $C, N$ |
| **Rycina 6** | Wykres liniowy | 4.3 | Średnia szerokość 95% przedziałów: `MPTinR` vs. `TreeBUGS` (`full_ci_width_comparison.png`) |
| **Rycina 7** | Wykres słupkowy | 4.3 | Wskaźnik pokrycia (`Coverage`) z linią 95%: `MPTinR` vs. `TreeBUGS` (`full_coverage_comparison.png`) |
| **Rycina 8** | Wykres liniowy | 4.4 | Krzywe efektu malejących korzyści ($\Delta \text{RMSE}$ przy wzroście $K$ z progiem przy $K = 48$) |
