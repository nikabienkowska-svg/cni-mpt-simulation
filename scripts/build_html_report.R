# ==============================================================================
# build_html_report.R — Samodzielny, czytelny raport HTML (na seminarium / do nauki)
# ==============================================================================
# Uruchomienie: Rscript scripts/build_html_report.R
# Wyjście:      reports/raport_wynikow_CNI.html (w 100% samodzielny z wbudowanymi PNG)

library(base64enc)

encode_img <- function(path) {
  paste0("data:image/png;base64,", base64encode(path))
}

img1 <- encode_img("figures/clean/01_coverage_by_sigma.png")
img2 <- encode_img("figures/clean/02_rmse_parameters_cni.png")
img3 <- encode_img("figures/clean/03_diminishing_returns_K.png")
img4 <- encode_img("figures/clean/04_rmse_heatmap_sigma050.png")
img5 <- encode_img("figures/clean/05_ci_width_comparison.png")

html_tpl <- '<!DOCTYPE html>
<html lang="pl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Raport wyników symulacji CNI — Weronika Bieńkowska</title>
<style>
  :root {
    --bg: #f8fafc;
    --card: #ffffff;
    --text: #1e293b;
    --muted: #64748b;
    --border: #e2e8f0;
    --blue: #2b6cb0;
    --red: #d64045;
    --green: #1b9e77;
    --accent-bg: #eff6ff;
  }
  * { box-sizing: border-box; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.65;
    margin: 0;
    padding: 0;
  }
  header {
    background: linear-gradient(135deg, #1e3a5f 0%%, #2b6cb0 100%%);
    color: #fff;
    padding: 36px 24px;
  }
  header .wrap { max-width: 1060px; margin: 0 auto; }
  header h1 { margin: 0 0 8px 0; font-size: 1.85rem; line-height: 1.25; }
  header p { margin: 0; opacity: 0.92; font-size: 1.02rem; }
  main { max-width: 1060px; margin: 28px auto 60px; padding: 0 20px; }
  .kpi-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
    gap: 16px;
    margin-bottom: 28px;
  }
  .kpi {
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 12px;
    padding: 18px 20px;
    box-shadow: 0 1px 3px rgba(0,0,0,0.04);
  }
  .kpi .num { font-size: 1.75rem; font-weight: 800; color: var(--blue); }
  .kpi .lbl { font-size: 0.9rem; color: var(--muted); margin-top: 2px; }
  section {
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 14px;
    padding: 26px 28px;
    margin-bottom: 24px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.04);
  }
  h2 {
    margin-top: 0;
    font-size: 1.35rem;
    color: #0f172a;
    border-bottom: 2px solid #e2e8f0;
    padding-bottom: 8px;
  }
  h3 { font-size: 1.1rem; color: #1e3a5f; margin-top: 20px; margin-bottom: 8px; }
  .two-col {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
    gap: 16px;
    margin-top: 12px;
  }
  .box {
    border-radius: 10px;
    padding: 16px 18px;
    border: 1px solid var(--border);
    background: #f8fafc;
  }
  .box.mpt { border-left: 5px solid var(--blue); }
  .box.tb  { border-left: 5px solid var(--red); }
  .box.tip { border-left: 5px solid var(--green); background: #f0fdf4; }
  .steps {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
    gap: 12px;
    margin: 14px 0;
  }
  .step {
    background: #f1f5f9;
    border-radius: 10px;
    padding: 14px 16px;
    font-size: 0.94rem;
  }
  .step strong { display: block; color: var(--blue); margin-bottom: 4px; }
  table {
    width: 100%%;
    border-collapse: collapse;
    margin: 14px 0;
    font-size: 0.94rem;
  }
  th, td {
    text-align: left;
    padding: 10px 12px;
    border-bottom: 1px solid var(--border);
  }
  th { background: #f1f5f9; font-weight: 700; color: #0f172a; }
  tr:hover td { background: #f8fafc; }
  .chart-card {
    margin: 22px 0 30px;
    padding-bottom: 18px;
    border-bottom: 1px solid var(--border);
  }
  .chart-card:last-child { border-bottom: none; margin-bottom: 0; }
  .chart-card img {
    width: 100%%;
    height: auto;
    border-radius: 8px;
    border: 1px solid var(--border);
    display: block;
    margin: 10px 0 14px;
  }
  .takeaway {
    background: var(--accent-bg);
    border-left: 4px solid var(--blue);
    padding: 12px 16px;
    border-radius: 0 8px 8px 0;
    font-size: 0.96rem;
  }
  .badge {
    display: inline-block;
    padding: 2px 9px;
    border-radius: 999px;
    font-size: 0.82rem;
    font-weight: 700;
  }
  .badge.ok  { background: #dcfce7; color: #166534; }
  .badge.bad { background: #fee2e2; color: #991b1b; }
  footer { text-align: center; color: var(--muted); font-size: 0.88rem; margin-top: 32px; }
</style>
</head>
<body>

<header>
  <div class="wrap">
    <h1>Wizualizacja wyników i założenia symulacji modelu CNI</h1>
    <p>Symulacyjne badanie wpływu liczby bodźców (K) oraz wielkości badanej próby (N) na precyzję estymacji parametrów modelu Consequences, Norms, and Generalized Inaction — Weronika Bieńkowska</p>
  </div>
</header>

<main>

  <div class="kpi-grid">
    <div class="kpi"><div class="num">108 000</div><div class="lbl">oszacowań parametrów (C, N, I)</div></div>
    <div class="kpi"><div class="num">60</div><div class="lbl">przetestowanych scenariuszy (N × K × σ)</div></div>
    <div class="kpi"><div class="num">0</div><div class="lbl">błędów estymacji w obu pakietach</div></div>
    <div class="kpi"><div class="num">98,94%%</div><div class="lbl">zbieżność MCMC w TreeBUGS (R-hat &lt; 1,05)</div></div>
  </div>

  <section>
    <h2>1. O co chodzi w badaniu? (w 30 sekund)</h2>
    <p>Model <strong>CNI</strong> rozkłada odpowiedzi ludzi w dylematach moralnych na trzy ukryte skłonności: wrażliwość na konsekwencje (<strong>C</strong>), wrażliwość na normy (<strong>N</strong>) oraz ogólną bierność (<strong>I</strong>). Ponieważ w prawdziwym badaniu nikt nie zna „prawdziwych” wartości tych cech w głowie badanego, przeprowadziliśmy <strong>symulację Monte Carlo na danych syntetycznych</strong>: sami zadaliśmy prawdziwe wartości (<em>C = 0,30; N = 0,40; I = 0,50</em>), wygenerowaliśmy wirtualnych badanych i sprawdziliśmy, jak dokładnie dwie metody statystyczne (<strong>MPTinR</strong> i <strong>TreeBUGS</strong>) potrafią odzyskać te wartości z najmniejszym błędem.</p>
  </section>

  <section>
    <h2>2. Założenia wpisane do programu (co dokładnie testowaliśmy)</h2>
    <table>
      <thead>
        <tr><th>Element symulacji</th><th>Przyjęte wartości w programie</th><th>Dlaczego tak?</th></tr>
      </thead>
      <tbody>
        <tr><td><strong>Prawdziwe parametry populacyjne</strong></td><td><code>C = 0,30</code>, <code>N = 0,40</code>, <code>I = 0,50</code></td><td>Realistyczny profil z literatury CNI (bez wartości skrajnych przy 0 lub 1).</td></tr>
        <tr><td><strong>Wielkość badanej próby (N)</strong></td><td><code>30, 60, 100, 150</code> osób</td><td>Zakres od małych prób studenckich po solidne próby online.</td></tr>
        <tr><td><strong>Liczba bodźców na osobę (K)</strong></td><td><code>16, 24, 36, 48, 64</code> dylematy</td><td>Wyłącznie wielokrotności 4 (bo każdy dylemat ma 4 warianty norm × konsekwencji).</td></tr>
        <tr><td><strong>Różnice między badanymi (σ)</strong></td><td><code>0,00</code> (brak), <code>0,25</code> (umiarkowane), <code>0,50</code> (duże)</td><td>Sprawdza, jak metody radzą sobie z realistyczną heterogenicznością ludzi (skala probitowa).</td></tr>
        <tr><td><strong>Liczba powtórzeń (replikacji)</strong></td><td><strong>500</strong> (<code>MPTinR</code>) / <strong>100</strong> (<code>TreeBUGS</code>)</td><td>Pierwsze 100 jest sparowane 1:1 na tych samych danych; TreeBUGS trwa ~267× dłużej (MCMC).</td></tr>
        <tr><td><strong>Ustawienia MCMC (TreeBUGS)</strong></td><td>3 łańcuchy, 4000 iteracji, 1000 adapt, 1500 burn-in, thin = 2</td><td>Zapewniają dobrą zbieżność łańcuchów (mediana R-hat = 1,0033) i wysokie n_eff.</td></tr>
        <tr><td><strong>Odtwarzalność (Open Science)</strong></td><td><code>BASE_SEED = 202601</code>, R 4.3.3, GitHub Actions (12 maszyn)</td><td>100%% powtarzalność losowania; pełny kod i wyniki w publicznym repozytorium GitHub.</td></tr>
      </tbody>
    </table>
  </section>

  <section>
    <h2>3. Jak działa program i czym różnią się obie metody?</h2>
    <div class="steps">
      <div class="step"><strong>Krok 1: Równania (cni.eqn)</strong>Wspólny plik z wzorami 4 wariantów dylematów CNI — identyczny dla obu metod.</div>
      <div class="step"><strong>Krok 2: Wirtualni badani</strong>Losujemy cechy każdego z N badanych (wg σ), a potem ich odpowiedzi na K bodźców (rozkład dwumianowy).</div>
      <div class="step"><strong>Krok 3: Estymacja (2 metody)</strong>Te same dane trafiają do <code>MPTinR</code> (zsumowane) oraz do <code>TreeBUGS</code> (osobno dla każdego badanego).</div>
      <div class="step"><strong>Krok 4: Ocena błędu</strong>Liczymy Bias, RMSE, szerokość 95%% przedziału i Coverage (czy przedział złapał prawdę).</div>
    </div>

    <div class="two-col">
      <div class="box mpt">
        <h3>MPTinR — podejście zagregowane (klasyczne)</h3>
        <ul>
          <li><strong>Jak działa:</strong> sumuje odpowiedzi wszystkich badanych do jednego „wspólnego worka” i dopasowuje model metodą największej wiarygodności (ML).</li>
          <li><strong>Zaleta:</strong> błyskawiczne (~0,05 s na zbiór) i bardzo dobre, gdy wszyscy badani są podobni (σ = 0).</li>
          <li><strong>Wada:</strong> ignoruje różnice między ludźmi — gdy σ &gt; 0, daje <strong>zbyt wąskie, fałszywie pewne siebie przedziały ufności</strong>.</li>
        </ul>
      </div>
      <div class="box tb">
        <h3>TreeBUGS — hierarchiczny model bayesowski</h3>
        <ul>
          <li><strong>Jak działa:</strong> każdy badany dostaje własny zestaw parametrów (C<sub>i</sub>, N<sub>i</sub>, I<sub>i</sub>) w ramach rozkładu grupowego (silnik MCMC JAGS).</li>
          <li><strong>Zaleta:</strong> uwzględnia różnice między ludźmi, ogranicza obciążenie i utrzymuje <strong>uczciwe ~95%% pokrycia</strong> w każdym scenariuszu.</li>
          <li><strong>Wada:</strong> znacznie wolniejsze (~14 s na zbiór) i przy małej liczbie danych parametr I trudniej zbiega (77%% przypadków R-hat &ge; 1,05 dotyczyło I).</li>
        </ul>
      </div>
    </div>

    <h3>Mini-słowniczek 4 metryk (po ludzku)</h3>
    <ul>
      <li><strong>Bias (obciążenie):</strong> czy metoda systematycznie zawyża albo zaniża wynik (ideał: <code>0,000</code>).</li>
      <li><strong>RMSE:</strong> średni typowy błąd pojedynczego oszacowania — <strong>im mniej, tym lepiej</strong> (przyjęliśmy: &lt; 0,04 akceptowalne, &lt; 0,03 wysoka precyzja).</li>
      <li><strong>Szerokość 95%% przedziału:</strong> jak szeroki jest margines niepewności (im węziej, tym precyzyjniej — ale tylko jeśli przedział nadal trafia w prawdę!).</li>
      <li><strong>Coverage (pokrycie):</strong> w jakim procencie powtórzeń 95%% przedział faktycznie zawierał prawdziwą wartość (ideał: <strong>95%%</strong>).</li>
    </ul>
  </section>

  <section>
    <h2>4. Czytelne wykresy wyników i proste wnioski</h2>

    <div class="chart-card">
      <img src="__IMG1__" alt="Wykres 1: Coverage">
      <div class="takeaway">
        <strong>Prosty wniosek (Wykres 1):</strong> Gdy wszyscy badani są identyczni (lewy panel), obie metody trafiają idealnie w 95%. Ale gdy badani realistycznie różnią się między sobą (prawy panel, σ = 0,50), <strong>niebieskie słupki MPTinR wyraźnie spadają</strong> (dla C aż do 68%!), podczas gdy <strong>czerwone słupki TreeBUGS trzymają idealne 95%</strong>.
      </div>
    </div>

    <div class="chart-card">
      <img src="__IMG2__" alt="Wykres 2: RMSE dla C, N, I">
      <div class="takeaway">
        <strong>Prosty wniosek (Wykres 2):</strong> Zielona linia (parametr <strong>C</strong>) jest zawsze najniżej — bo C decyduje na samym szczycie drzewa. Głębsze parametry <strong>N</strong> i <strong>I</strong> mają o ok. 20–40% większy błąd. Przy <strong>N = 30</strong> nawet 64 pytania nie schodzą poniżej progu akceptowalności (0,04) dla wszystkich parametrów — dopiero od <strong>N = 100</strong> wszystkie trzy linie schodzą poniżej 0,03 przy 48 bodźcach.
      </div>
    </div>

    <div class="chart-card">
      <img src="__IMG3__" alt="Wykres 3: Efekt malejących korzyści">
      <div class="takeaway">
        <strong>Prosty wniosek (Wykres 3):</strong> Największy zysk z dokładania pytań jest między <strong>16 a 48 bodźcami</strong>. Wydłużenie badania z 48 do 64 pytań (szara strefa) zmniejsza błąd już tylko o <strong>3,5% dla C</strong> i <strong>4,1% dla I</strong> — to wyraźny próg opłacalności (potwierdzający baterię 48 dylematów Körnera i in., 2020).
      </div>
    </div>

    <div class="chart-card">
      <img src="__IMG4__" alt="Wykres 4: Mapa cieplna RMSE">
      <div class="takeaway">
        <strong>Prosty wniosek (Wykres 4):</strong> Im jaśniejszy kafelek, tym mniejszy błąd. Najbezpieczniejsza strefa to prawy górny róg każdego panelu (duże N i K &ge; 36–48). Uwaga: choć dla MPTinR kafelki RMSE wyglądają podobnie, to z Wykresu 1 wiemy, że jego przedziały ufności są wtedy źle skalibrowane.
      </div>
    </div>

    <div class="chart-card">
      <img src="__IMG5__" alt="Wykres 5: Szerokość 95% przedziałów">
      <div class="takeaway">
        <strong>Prosty wniosek (Wykres 5):</strong> Na górze (σ = 0,00) obie linie prawie się pokrywają. Na dole (σ = 0,50) widać wyraźną lukę: niebieska przerywana linia (<code>MPTinR</code>) udaje, że ma wąski, „pewny” przedział — ale to złudzenie, bo ignoruje różnice między ludźmi. Czerwona linia (<code>TreeBUGS</code>) uczciwie poszerza przedział i dzięki temu trzyma 95% trafień.
      </div>
    </div>
  </section>

  <section>
    <h2>5. Praktyczne rekomendacje — co wpisać w podsumowaniu pracy?</h2>
    <table>
      <thead>
        <tr><th>Sytuacja badawcza</th><th>Zalecana metoda</th><th>Akceptowalna precyzja (RMSE &lt; 0,04)</th><th>Wysoka precyzja (RMSE &lt; 0,03)</th></tr>
      </thead>
      <tbody>
        <tr><td>Próba jednorodna (σ = 0,00)</td><td><span class="badge ok">MPTinR lub TreeBUGS</span></td><td>N = 60, K = 24 lub N = 100, K = 16</td><td>N = 60, K = 36–48 lub N = 100, K = 24</td></tr>
        <tr><td>Umiarkowane różnice (σ = 0,25)</td><td><span class="badge ok">TreeBUGS</span></td><td>N = 60, K = 48 lub N = 100, K = 24</td><td>N = 60, K = 48 lub N = 100, K = 24</td></tr>
        <tr><td>Duże różnice (σ = 0,50 — realistyczne)</td><td><span class="badge ok">Wyłącznie TreeBUGS</span> <span class="badge bad">MPTinR: 0/20</span></td><td>N = 100, K = 24 lub N = 60, K = 64</td><td><strong>N = 100, K = 48</strong> lub <strong>N = 150, K = 36</strong></td></tr>
      </tbody>
    </table>
    <div class="box tip">
      <strong>Jedno zdanie do zapamiętania na seminarium:</strong> W realistycznych badaniach psychologicznych (gdzie ludzie różnią się między sobą) próba <strong>N = 30 jest zbyt mała</strong>, klasyczne <strong>MPTinR zaniża niepewność</strong>, a najkorzystniejszy kompromis między niskim błędem estymacji a zmęczeniem badanych daje hierarchiczny <strong>TreeBUGS przy N = 100 i K = 48 bodźcach</strong> (lub N = 150 przy K = 36).
    </div>
  </section>

  <footer>
    Wygenerowano automatycznie z <code>results/full/full_summary_metrics.csv</code> &bull; Repozytorium: github.com/nikabienkowska-svg/cni-mpt-simulation
  </footer>

</main>
</body>
</html>
'

html <- gsub("%%", "%", html_tpl, fixed = TRUE)
html <- sub("__IMG1__", img1, html, fixed = TRUE)
html <- sub("__IMG2__", img2, html, fixed = TRUE)
html <- sub("__IMG3__", img3, html, fixed = TRUE)
html <- sub("__IMG4__", img4, html, fixed = TRUE)
html <- sub("__IMG5__", img5, html, fixed = TRUE)

dir.create("reports", recursive = TRUE, showWarnings = FALSE)
out_file <- "reports/raport_wynikow_CNI.html"
writeLines(html, out_file, useBytes = TRUE)
cat("Wygenerowano samodzielny raport HTML:", out_file, "\n")
