# Gotowe podpisy rycin w standardzie APA 7 (Word / Overleaf)

Wszystkie 7 czystych plików PNG (300 DPI, bez wbudowanych tytułów, z polskimi przecinkami dziesiętnymi) znajduje się w folderze `figures/thesis_apa7/`.

W standardzie **APA 7**:
- **Nad ryciną** umieszczamy numer pogrubiony (**Rycina 1**) oraz w nowej linii tytuł pisany *kursywą*.
- **Pod ryciną** umieszczamy objaśnienie zaczynające się od *Uwaga.*

---

## Rycina 1 (`ryc01_coverage_wg_sigma.png`) — Rozdział 4.3
**Rycina 1**  
*Średni wskaźnik pokrycia (coverage) 95% przedziałów ufności (`MPTinR`) oraz wiarygodności (`TreeBUGS`) w zależności od poziomu zróżnicowania międzyosobniczego ($\sigma$)*

*Uwaga.* Wartości uśredniono po wszystkich 20 kombinacjach wielkości badanej próby ($N$) i liczby bodźców ($K$) w profilu bazowym ($C = 0{,}30$; $N = 0{,}40$; $I = 0{,}50$). Linia przerywana oznacza nominalny poziom pokrycia wynoszący 95%.

---

## Rycina 2 (`ryc02_rmse_parametry_CNI.png`) — Rozdział 4.1 / 4.2
**Rycina 2**  
*Błąd estymacji (RMSE) parametrów $C$, $N$ i $I$ w funkcji liczby bodźców ($K$) oraz wielkości badanej próby ($N$) dla modelu hierarchicznego (`TreeBUGS`) przy silnym zróżnicowaniu międzyosobniczym ($\sigma = 0{,}50$)*

*Uwaga.* Wyniki dla profilu bazowego ($C = 0{,}30$; $N = 0{,}40$; $I = 0{,}50$). Pozioma linia przerywana wyznacza przyjęty próg akceptowalnego błędu ($\text{RMSE} = 0{,}04$), a linia kropkowana — próg wysokiej precyzji ($\text{RMSE} = 0{,}03$).

---

## Rycina 3 (`ryc03_efekt_malejacych_korzysci.png`) — Rozdział 4.4
**Rycina 3**  
*Efekt malejących korzyści: średni błąd estymacji (RMSE) parametrów $C$, $N$ i $I$ jako funkcja liczby bodźców ($K$) dla modelu hierarchicznego (`TreeBUGS`, $\sigma = 0{,}50$)*

*Uwaga.* Wartości uśredniono po wszystkich poziomach wielkości badanej próby ($N$). W nawiasach podano względną redukcję błędu RMSE względem poprzedniego progu $K$. Zacieniowany obszar ($K > 48$) ilustruje strefę marginalnego przyrostu precyzji.

---

## Rycina 4 (`ryc04_mapa_cieplna_rmse_sigma050.png`) — Rozdział 4.1
**Rycina 4**  
*Mapa cieplna błędu estymacji (RMSE) parametrów $C$, $N$ i $I$ w układzie liczby bodźców ($K$) i wielkości badanej próby ($N$) przy silnym zróżnicowaniu międzyosobniczym ($\sigma = 0{,}50$)*

*Uwaga.* Porównanie podejścia zagregowanego (`MPTinR`, górny rząd) oraz hierarchicznego bayesowskiego (`TreeBUGS`, dolny rząd) w profilu bazowym. Jaśniejsze pola odpowiadają niższym wartościom błędu RMSE.

---

## Rycina 5 (`ryc05_szerokosc_przedzialow.png`) — Rozdział 4.3
**Rycina 5**  
*Średnia szerokość 95% przedziałów ufności (`MPTinR`) i wiarygodności (`TreeBUGS`) jako funkcja liczby bodźców ($K$) dla wybranych wielkości badanej próby ($N = 60$ i $N = 100$)*

*Uwaga.* Zestawienie próby jednorodnej ($\sigma = 0{,}00$) oraz silnie zróżnicowanej ($\sigma = 0{,}50$) w profilu bazowym. Pozioma linia kropkowana oznacza przyjęty próg szerokości przedziału ($0{,}15$).

---

## Rycina 6 (`ryc06_porownanie_profili_rmse.png`) — Rozdział 4.2
**Rycina 6**  
*Porównanie średniego błędu estymacji (RMSE) w profilu bazowym oraz w profilu wysokich wartości parametrów $C$ i $N$ dla modelu hierarchicznego (`TreeBUGS`)*

*Uwaga.* Mimo identycznej zakładanej wartości parametru bezczynności ($I = 0{,}50$) w obu profilach, zmniejszenie ułamka odpowiedzi docierających do gałęzi $I$ z $(1-C)(1-N) = 0{,}42$ (Profil 1) do $0{,}24$ (Profil 2) wiąże się ze wzrostem błędu RMSE parametru $I$ o 29–60%, przy niemal niezmienionym błędzie dla $C$ i $N$.

---

## Rycina 7 (`ryc07_parametr_I_porownanie_profili.png`) — Rozdział 4.2
**Rycina 7**  
*Błąd estymacji (RMSE) parametru $I$ w funkcji liczby bodźców ($K$) oraz wielkości badanej próby ($N$): porównanie profilu bazowego i profilu wysokich wartości $C$ i $N$ (`TreeBUGS`, $\sigma = 0{,}50$)*

*Uwaga.* Pozioma linia przerywana wyznacza próg akceptowalnego błędu ($\text{RMSE} = 0{,}04$), a linia kropkowana — próg wysokiej precyzji ($\text{RMSE} = 0{,}03$).

---

## Przykładowy kod wstawienia ryciny w Overleafie (LaTeX)

```latex
\begin{figure}[htbp]
  \centering
  \caption{Średni wskaźnik pokrycia (coverage) 95\% przedziałów ufności (\texttt{MPTinR}) oraz wiarygodności (\texttt{TreeBUGS}) w zależności od poziomu zróżnicowania międzyosobniczego ($\sigma$)}
  \label{fig:coverage}
  \includegraphics[width=\textwidth]{ryc01_coverage_wg_sigma.png}
  \vspace{0.2cm}
  \begin{flushleft}
    \footnotesize \textit{Uwaga.} Wartości uśredniono po wszystkich 20 kombinacjach $(N, K)$ w profilu bazowym. Linia przerywana oznacza nominalny poziom 95\%.
  \end{flushleft}
\end{figure}
```
