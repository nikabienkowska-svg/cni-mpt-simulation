# Konfiguracja Zotero do pracy licencjackiej (APA 7)

W tym folderze przygotowano kompletną bazę 18 kluczowych publikacji z planu pracy (teoria MPT, model CNI, debata wokół CNI/CAN, metodologia symulacji Monte Carlo, MPTinR, TreeBUGS oraz podręczniki R/modelowania):

- `references.ris` — plik do 1-klikowego importu w Zotero
- `references.bib` — plik BibTeX (również obsługiwany przez Zotero oraz Quarto/LaTeX)

## Szybki import do kolekcji `PRACA LICENCJACKA` w Zotero

1. Otwórz aplikację **Zotero** (zainstalowana w `/Applications/Zotero.app`).
2. W menu wybierz **File → Import…** (lub skrót `⇧⌘I`).
3. Wybierz opcję **A file (BibTeX, RIS, Zotero RDF, etc.)** i wskaż plik `bibliography/references.ris`.
4. Odznacz „Place imported collections and items into new collection” (albo przenieś zaimportowane pozycje do istniejącej kolekcji **PRACA LICENCJACKA**).

## Integracja Zotero z Microsoft Word (styl APA 7)

1. W Zotero wejdź w **Settings → Cite → Word Processors** i kliknij **Install Microsoft Word Add-in** (jeśli wtyczka nie jest jeszcze widoczna w Wordzie).
2. Otwórz szablon pracy `thesis/praca_licencjacka_szablon_APA7.docx` w Microsoft Word.
3. Na zakładce **Zotero** kliknij **Document Preferences**, wybierz styl **American Psychological Association 7th edition** oraz język **Polski** (wówczas „et al.” zmieni się na „i in.” zgodnie z polską konwencją cytowań, np. *Gawronski i in., 2017*).
4. W trakcie pisania wstawiaj cytowania przez **Add/Edit Citation**, a w rozdziale *Bibliografia* kliknij **Add/Edit Bibliography** — Zotero automatycznie wygeneruje i posortuje wykaz literatury.

## Rekomendowane podkolekcje w Zotero

Wewnątrz `PRACA LICENCJACKA` warto utworzyć 3 podkolekcje:
1. `01_MPT_teoria` (Batchelder & Riefer, 1999; Erdfelder i in., 2009; Jacoby, 1991; Conrey i in., 2005)
2. `02_CNI_model_i_debata` (Gawronski i in., 2017, 2020; Körner i in., 2020; Kroneisen & Heck, 2020; Baron & Goodwin, 2020; Liu & Liao, 2021; Gawronski & Ng, 2025)
3. `03_Symulacje_i_R` (Morris i in., 2019; Singmann & Kellen, 2013; Heck i in., 2018; Wickham i in., 2023; Grolemund, 2014; Farrell & Lewandowsky, 2018; McElreath, 2020)
