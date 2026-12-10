# ==============================================================================
# build_advisor_pdf.R — Raport wstępnych wyników symulacji w formacie PDF dla promotora
# ==============================================================================
# Uruchomienie: Rscript scripts/build_advisor_pdf.R
# Wyjście:      thesis/Weronika_Bienkowska_Wstepne_Wyniki_Symulacji_CNI.pdf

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
<title>Wstępne wyniki symulacji modelu CNI — Weronika Bieńkowska</title>
<style>
  @page {
    size: A4 portrait;
    margin: 13mm 14mm 14mm 14mm;
  }
  :root {
    --bg: #ffffff;
    --card: #ffffff;
    --text: #1e293b;
    --muted: #64748b;
    --border: #e2e8f0;
    --blue: #2b6cb0;
    --red: #d64045;
    --green: #1b9e77;
    --accent-bg: #eff6ff;
  }
  * {
    box-sizing: border-box;
    -webkit-print-color-adjust: exact !important;
    print-color-adjust: exact !important;
  }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.5;
    font-size: 10.2pt;
    margin: 0;
    padding: 0;
  }
  header {
    background: linear-gradient(135deg, #1e3a5f 0%, #2b6cb0 100%);
    color: #fff;
    padding: 18px 22px;
    border-radius: 10px;
    margin-bottom: 14px;
  }
  header h1 { margin: 0 0 6px 0; font-size: 15.5pt; line-height: 1.25; }
  header p  { margin: 0; opacity: 0.94; font-size: 9.5pt; }
  .kpi-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 10px;
    margin-bottom: 14px;
    break-inside: avoid;
  }
  .kpi {
    background: #f8fafc;
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 10px 12px;
    text-align: center;
  }
  .kpi .num { font-size: 14.5pt; font-weight: 800; color: var(--blue); }
  .kpi .lbl { font-size: 8.2pt; color: var(--muted); margin-top: 2px; line-height: 1.25; }
  section {
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 14px 18px;
    margin-bottom: 12px;
  }
  .avoid-break { break-inside: avoid; page-break-inside: avoid; }
  .page-break  { break-before: page; page-break-before: always; }
  h2 {
    margin: 0 0 8px 0;
    font-size: 12pt;
    color: #0f172a;
    border-bottom: 1.5px solid #e2e8f0;
    padding-bottom: 5px;
  }
  h3 { font-size: 10.3pt; color: #1e3a5f; margin: 10px 0 5px; }
  p  { margin: 0 0 7px 0; text-align: justify; }
  ul { margin: 4px 0 8px 0; padding-left: 18px; }
  li { margin-bottom: 3px; }
  .two-col {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 10px;
    margin-top: 8px;
    break-inside: avoid;
  }
  .box {
    border-radius: 8px;
    padding: 10px 12px;
    border: 1px solid var(--border);
    background: #f8fafc;
    font-size: 9.3pt;
  }
  .box.mpt { border-left: 4px solid var(--blue); }
  .box.tb  { border-left: 4px solid var(--red); }
  .box.tip { border-left: 4px solid var(--green); background: #f0fdf4; margin-top: 10px; }
  .steps {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 8px;
    margin: 8px 0 10px;
    break-inside: avoid;
  }
  .step {
    background: #f1f5f9;
    border-radius: 8px;
    padding: 9px 10px;
    font-size: 8.6pt;
    line-height: 1.35;
  }
  .step strong { display: block; color: var(--blue); margin-bottom: 3px; font-size: 9pt; }
  table {
    width: 100%;
    border-collapse: collapse;
    margin: 8px 0;
    font-size: 8.9pt;
    break-inside: avoid;
  }
  th, td {
    text-align: left;
    padding: 6px 8px;
    border-bottom: 1px solid var(--border);
    vertical-align: top;
  }
  th { background: #f1f5f9; font-weight: 700; color: #0f172a; }
  .chart-card {
    margin: 0 0 14px 0;
    padding: 12px 14px;
    border: 1px solid var(--border);
    border-radius: 10px;
    background: #ffffff;
    break-inside: avoid;
    page-break-inside: avoid;
  }
  .chart-card img {
    width: 100%;
    height: auto;
    border-radius: 6px;
    display: block;
    margin: 0 0 9px 0;
  }
  .takeaway {
    background: var(--accent-bg);
    border-left: 4px solid var(--blue);
    padding: 8px 12px;
    border-radius: 0 6px 6px 0;
    font-size: 9.2pt;
    line-height: 1.45;
  }
  .badge {
    display: inline-block;
    padding: 1px 7px;
    border-radius: 999px;
    font-size: 8pt;
    font-weight: 700;
  }
  .badge.ok  { background: #dcfce7; color: #166534; }
  .badge.bad { background: #fee2e2; color: #991b1b; }
  footer {
    text-align: center;
    color: var(--muted);
    font-size: 8pt;
    margin-top: 12px;
    padding-top: 6px;
    border-top: 1px solid var(--border);
  }
</style>
</head>
<body>

<header>
  <h1>Wstępne wyniki badania symulacyjnego modelu CNI</h1>
  <p><strong>Temat pracy:</strong> Symulacyjne badanie wpływu liczby bodźców oraz wielkości badanej próby na precyzję estymacji parametrów modelu <em>Consequences, Norms, and Generalized Inaction</em><br>
  <strong>Autor:</strong> Weronika Bieńkowska &nbsp;|&nbsp; <strong>Repozytorium Open Science:</strong> github.com/nikabienkowska-svg/cni-mpt-simulation</p>
</header>

<div class="kpi-grid">
  <div class="kpi"><div class="num">108 000</div><div class="lbl">oszacowań parametrów (C, N, I)</div></div>
  <div class="kpi"><div class="num">60</div><div class="lbl">przetestowanych warunków (N × K × σ)</div></div>
  <div class="kpi"><div class="num">0</div><div class="lbl">błędów estymacji w obu pakietach</div></div>
  <div class="kpi"><div class="num">98,94%</div><div class="lbl">zbieżność MCMC w TreeBUGS (R-hat &lt; 1,05)</div></div>
</div>

<section class="avoid-break">
  <h2>1. Krótkie podsumowanie badania symulacyjnego</h2>
  <p>Model <strong>CNI</strong> rozkłada wybory w dylematach moralnych na trzy ukryte parametry: wrażliwość na konsekwencje (<strong>C</strong>), wrażliwość na normy moralne (<strong>N</strong>) oraz ogólną skłonność do bezczynności (<strong>I</strong>). Przeprowadzono badanie symulacyjne Monte Carlo na danych syntetycznych (<em>parameter recovery</em>) z zadanym profilem bazowym (<em>C = 0,30; N = 0,40; I = 0,50</em>), aby ocenić, przy jakich kombinacjach <strong>liczby bodźców (K)</strong> oraz <strong>wielkości badanej próby (N)</strong> estymacja wszystkich trzech parametrów jest obarczona najmniejszym błędem i daje oszacowania najbliższe zakładanym wartościom populacyjnym w podejściu zagregowanym (<strong>MPTinR</strong>) oraz hierarchicznym bayesowskim (<strong>TreeBUGS</strong>).</p>
</section>

<section class="avoid-break">
  <h2>2. Założenia projektu symulacyjnego</h2>
  <table>
    <thead>
      <tr><th>Element symulacji</th><th>Przyjęte wartości</th><th>Uzasadnienie metodologiczne</th></tr>
    </thead>
    <tbody>
      <tr><td><strong>Profil bazowy parametrów</strong></td><td><code>C = 0,30</code>, <code>N = 0,40</code>, <code>I = 0,50</code></td><td>Realistyczny punkt odniesienia z literatury CNI bez wartości skrajnych przy 0 lub 1.</td></tr>
      <tr><td><strong>Wielkość badanej próby (N)</strong></td><td><code>30, 60, 100, 150</code> osób</td><td>Zakres od małych prób laboratoryjnych po większe badania kwestionariuszowe.</td></tr>
      <tr><td><strong>Liczba bodźców na osobę (K)</strong></td><td><code>16, 24, 36, 48, 64</code> dylematy</td><td>Wielokrotności 4 (każdy scenariusz dylematu obejmuje 4 warianty norm × konsekwencji).</td></tr>
      <tr><td><strong>Zróżnicowanie badanych (σ)</strong></td><td><code>0,00</code>, <code>0,25</code>, <code>0,50</code> (skala probitowa)</td><td>Porównanie próby jednorodnej oraz umiarkowanej i silnej heterogeniczności międzyosobniczej.</td></tr>
      <tr><td><strong>Liczba replikacji na warunek</strong></td><td><strong>500</strong> (<code>MPTinR</code>) / <strong>100</strong> (<code>TreeBUGS</code>)</td><td>Pierwsze 100 replikacji w pełni sparowane 1:1 na identycznych zbiorach danych.</td></tr>
      <tr><td><strong>Próbkowanie MCMC (TreeBUGS)</strong></td><td>3 łańcuchy, 4000 iteracji, 1000 adapt, 1500 burn-in, thin = 2</td><td>Wysoka zbieżność łańcuchów (mediana R-hat = 1,0033) i wysoka efektywna próba (n<sub>eff</sub>).</td></tr>
      <tr><td><strong>Odtwarzalność (Open Science)</strong></td><td><code>BASE_SEED = 202601</code>, R 4.3.3, Ubuntu 24.04</td><td>Deterministyczne ziarna losowości; kod i wyniki w publicznym repozytorium GitHub.</td></tr>
    </tbody>
  </table>
</section>

<section class="avoid-break">
  <h2>3. Schemat procedury i porównanie metod estymacji</h2>
  <div class="steps">
    <div class="step"><strong>Krok 1: Równania (cni.eqn)</strong>Wspólna definicja 4 wariantów dylematów CNI dla obu pakietów.</div>
    <div class="step"><strong>Krok 2: Generowanie danych</strong>Losowanie parametrów indywidualnych (wg σ) i odpowiedzi z rozkładu dwumianowego.</div>
    <div class="step"><strong>Krok 3: Estymacja (2 metody)</strong>Te same zbiory trafiają do <code>MPTinR</code> (zagregowane) i <code>TreeBUGS</code> (indywidualne).</div>
    <div class="step"><strong>Krok 4: Ocena jakości</strong>Wyznaczenie Bias, RMSE, szerokości 95% przedziałów, Coverage oraz R-hat.</div>
  </div>
  <div class="two-col">
    <div class="box mpt">
      <h3>MPTinR — podejście zagregowane (ML)</h3>
      <ul>
        <li>Sumuje odpowiedzi wszystkich osób do jednego zbioru zagregowanego i estymuje metodą największej wiarygodności.</li>
        <li>Bardzo szybkie (~0,05 s/zbiór) i dobrze skalibrowane w próbie jednorodnej (σ = 0).</li>
        <li>Przy heterogeniczności (σ &gt; 0) zaniża niepewność estymacji, generując zbyt wąskie przedziały ufności.</li>
      </ul>
    </div>
    <div class="box tb">
      <h3>TreeBUGS — model hierarchiczny bayesowski</h3>
      <ul>
        <li>Modeluje indywidualne parametry badanych (<em>latent-trait MPT</em>) w ramach rozkładu grupowego (JAGS).</li>
        <li>Ogranicza obciążenie do wartości bliskich zeru i utrzymuje nominalne ~95% pokrycia niezależnie od σ.</li>
        <li>Większy koszt obliczeniowy (~14 s/zbiór); 77% przypadków wolniejszej zbieżności (R-hat &ge; 1,05) dotyczyło parametru I.</li>
      </ul>
    </div>
  </div>
  <h3>Definicje głównych wskaźników oceny</h3>
  <ul>
    <li><strong>Bias (obciążenie):</strong> systematyczne odchylenie średniego oszacowania od wartości populacyjnej (pożądane wartości bliskie 0).</li>
    <li><strong>RMSE:</strong> typowa wielkość błędu pojedynczego oszacowania — im niższa wartość, tym oszacowanie bliższe prawdzie (przyjęto progi: &lt; 0,04 akceptowalny, &lt; 0,03 wysoka precyzja).</li>
    <li><strong>Szerokość 95% przedziału:</strong> rozpiętość przedziału ufności (MPTinR) lub wiarygodności (TreeBUGS) — miara precyzji oszacowania.</li>
    <li><strong>Coverage (wskaźnik pokrycia):</strong> odsetek replikacji, w których 95% przedział zawierał zakładaną wartość populacyjną (poziom nominalny: 95%).</li>
  </ul>
</section>

<div class="page-break"></div>

<h2 style="margin-bottom: 10px;">4. Zestawienie głównych wykresów i wstępnych wniosków</h2>

<div class="chart-card">
  <img src="__IMG1__" alt="Wykres 1: Coverage">
  <div class="takeaway">
    <strong>Wniosek (Wykres 1):</strong> W próbie jednorodnej (σ = 0,00) obie metody osiągają pokrycie bliskie nominalnym 95%. Wraz ze wzrostem zróżnicowania międzyosobniczego (σ = 0,25 i 0,50) wskaźnik pokrycia w podejściu zagregowanym <code>MPTinR</code> wyraźnie spada (dla parametru C średnio do 68%), podczas gdy hierarchiczny <code>TreeBUGS</code> stabilnie utrzymuje poziom ok. 95% dla wszystkich trzech parametrów.
  </div>
</div>

<div class="chart-card">
  <img src="__IMG2__" alt="Wykres 2: RMSE dla C, N, I">
  <div class="takeaway">
    <strong>Wniosek (Wykres 2):</strong> Parametr <strong>C</strong> (położony na szczycie drzewa CNI) jest w każdym warunku estymowany z najmniejszym błędem RMSE. Głębsze parametry <strong>N</strong> i <strong>I</strong> są obarczone o ok. 20–40% większym błędem. Przy wielkości badanej próby <strong>N = 30</strong> nawet 64 bodźce nie pozwalają zejść poniżej progu akceptowalności (0,04) dla wszystkich parametrów łącznie.
  </div>
</div>

<div class="page-break"></div>

<div class="chart-card">
  <img src="__IMG3__" alt="Wykres 3: Efekt malejących korzyści">
  <div class="takeaway">
    <strong>Wniosek (Wykres 3):</strong> Najwyraźniejsza redukcja błędu RMSE następuje przy zwiększaniu liczby bodźców od <strong>16 do 48</strong>. Dalsze wydłużenie badania z 48 do 64 bodźców przynosi już tylko marginalną poprawę (spadek RMSE o <strong>3,5% dla C</strong> oraz <strong>4,1% dla I</strong>), co wskazuje na próg malejących korzyści w okolicach K = 48.
  </div>
</div>

<div class="chart-card">
  <img src="__IMG4__" alt="Wykres 4: Mapa cieplna RMSE">
  <div class="takeaway">
    <strong>Wniosek (Wykres 4):</strong> Mapa cieplna dla silnego zróżnicowania badanych (σ = 0,50) obrazuje wyraźny spadek błędu RMSE ku prawemu górnemu rogowi (większe N i K). Mimo zbliżonych wartości RMSE w części komórek, <code>MPTinR</code> charakteryzuje się w tym warunku niepoprawnym pokryciem przedziałowym (por. Wykres 1).
  </div>
</div>

<div class="page-break"></div>

<div class="chart-card">
  <img src="__IMG5__" alt="Wykres 5: Szerokość 95% przedziałów">
  <div class="takeaway">
    <strong>Wniosek (Wykres 5):</strong> W warunkach jednorodnych (σ = 0,00) szerokości przedziałów obu metod są zbliżone. Przy heterogeniczności (σ = 0,50) <code>MPTinR</code> generuje pozornie wąskie przedziały ufności (nieuwzględniające zmienności międzyosobniczej), natomiast <code>TreeBUGS</code> adekwatnie poszerza przedziały wiarygodności, zachowując nominalne pokrycie 95%.
  </div>
</div>

<section class="avoid-break">
  <h2>5. Wstępna tabela rekomendacji projektowych</h2>
  <table>
    <thead>
      <tr><th>Poziom zróżnicowania badanych</th><th>Rekomendowana metoda</th><th>Akceptowalny błąd (RMSE &lt; 0,04)</th><th>Wysoka precyzja (RMSE &lt; 0,03)</th></tr>
    </thead>
    <tbody>
      <tr><td>Próba jednorodna (σ = 0,00)</td><td><span class="badge ok">MPTinR lub TreeBUGS</span></td><td>N = 60, K = 24 lub N = 100, K = 16</td><td>N = 60, K = 36–48 lub N = 100, K = 24</td></tr>
      <tr><td>Umiarkowane różnice (σ = 0,25)</td><td><span class="badge ok">TreeBUGS</span></td><td>N = 60, K = 48 lub N = 100, K = 24</td><td>N = 60, K = 48 lub N = 100, K = 24</td></tr>
      <tr><td>Silne różnice (σ = 0,50)</td><td><span class="badge ok">Wyłącznie TreeBUGS</span> <span class="badge bad">MPTinR: 0/20</span></td><td>N = 100, K = 24 lub N = 60, K = 64</td><td><strong>N = 100, K = 48</strong> lub <strong>N = 150, K = 36</strong></td></tr>
    </tbody>
  </table>
  <div class="box tip">
    <strong>Główny wniosek projektowy:</strong> W realistycznych warunkach zróżnicowania indywidualnego (σ = 0,50) próba N = 30 okazuje się niewystarczająca niezależnie od liczby bodźców, a podejście zagregowane (MPTinR) prowadzi do zaniżonego pokrycia przedziałowego. Najkorzystniejszy kompromis między minimalizacją błędu estymacji a obciążeniem badanych zapewnia hierarchiczny model <strong>TreeBUGS przy N = 100 i K = 48 bodźcach</strong> (lub N = 150 przy K = 36).
  </div>
</section>

<footer>
  Weronika Bieńkowska &bull; Raport wygenerowany z <code>results/full/full_summary_metrics.csv</code> &bull; github.com/nikabienkowska-svg/cni-mpt-simulation
</footer>

</body>
</html>
'

html <- sub("__IMG1__", img1, html_tpl, fixed = TRUE)
html <- sub("__IMG2__", img2, html, fixed = TRUE)
html <- sub("__IMG3__", img3, html, fixed = TRUE)
html <- sub("__IMG4__", img4, html, fixed = TRUE)
html <- sub("__IMG5__", img5, html, fixed = TRUE)

tmp_html <- tempfile(fileext = ".html")
writeLines(html, tmp_html, useBytes = TRUE)

pdf_out <- normalizePath("thesis", mustWork = TRUE)
pdf_file <- file.path(pdf_out, "Weronika_Bienkowska_Wstepne_Wyniki_Symulacji_CNI.pdf")

chrome <- "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
cmd <- sprintf(
  '%s --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf=%s %s',
  shQuote(chrome), shQuote(pdf_file), shQuote(paste0("file://", tmp_html))
)
status <- system(cmd)
unlink(tmp_html)

if (status != 0 || !file.exists(pdf_file)) {
  stop("Nie udało się wygenerować PDF przez Google Chrome.")
}
cat("Wygenerowano PDF dla promotora:", pdf_file, "\n")
