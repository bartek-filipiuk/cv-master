---
name: cv-master
description: Use when the user wants to edit, fix, translate, restyle or generate a CV/resume — input can be a PDF (also scanned/"fake" PDF), a DOCX, a public link, or raw data/suggestions with no source file at all. Produces an editable HTML source + a verified one-or-N-page PDF.
---

# cv-master — edycja i generowanie CV z dowolnego wsadu

Cel: z dowolnego wsadu (PDF, skan, DOCX, link, luźne dane) powstaje **edytowalne
źródło HTML** + **zweryfikowany PDF**. Zawsze oba artefakty — HTML jest wartością
samą w sobie (user edytuje tekst i drukuje ponownie z Chrome).

Ścieżki w tym skillu są względne do katalogu skilla (`~/.claude/skills/cv-master/`).

## Faza 0 — Środowisko (ZAWSZE pierwsza)

```bash
bash scripts/check-env.sh
```

- Exit 1 (brak narzędzi krytycznych) → pokaż userowi listę MISSING z komendami
  instalacji i **zatrzymaj się** — nie improwizuj bez poppler/Chrome.
- Brak opcjonalnych → kontynuuj, ale zapamiętaj ograniczenia (np. brak qpdf
  = zaszyfrowany PDF wymaga instalacji albo odszyfrowanego pliku od usera).

## Faza 1 — Triage wsadu

**Jest PDF?**

```bash
bash scripts/analyze-pdf.sh "/ścieżka/cv.pdf" <scratchpad>
```

Kieruj się linią `VERDICT:`:

| Werdykt | Co robisz |
|---|---|
| `TEXT_PDF` | normalna ścieżka — Faza 2 |
| `SCANNED_PDF` | "fake pdf": render `pdftoppm -png -r 150` + **Read na PNG każdej strony** — treść odczytujesz WZROKIEM (wbudowany vision, żadnego zewnętrznego OCR); drobny/rozmyty tekst → render fragmentu w 300dpi (PIL crop) i Read ponownie; layout czytasz z tego samego renderu. Dane krytyczne przepisane z obrazu (telefon, mail, daty) POKAŻ userowi do potwierdzenia — vision może przekręcić cyfrę |
| `LOW_TEXT_PDF` | wyciągnij co się da + obejrzyj render każdej strony, brakującą treść odczytaj wizualnie |
| `ENCRYPTED_PDF` | `qpdf --decrypt`; z hasłem: `--password=...` (poproś usera); brak qpdf → komenda instalacji |
| `NOT_A_PDF` | DOCX/ODT → `soffice --headless --convert-to pdf --outdir <dir> plik` i wróć do triage; obraz (JPG/PNG) → PIL `Image.open(x).convert("RGB").save("cv.pdf")` i ścieżka jak `SCANNED_PDF` |

**Nie ma PDF, jest link?** → WebFetch (LinkedIn i strony za loginem NIE zadziałają —
uprzedź od razu i poproś o eksport/copy-paste). Treść z linku = dane wejściowe.

**Są tylko dane/sugestie (plik tekstowy, wiadomość)?** → pomiń ekstrakcję,
użyj `assets/template.html` jako bazy i idź do Fazy 3.

**Nie ma nic konkretnego?** → poproś o minimum: imię i nazwisko, kontakt,
doświadczenie (stanowisko+firma+daty+2-3 punkty), wykształcenie, umiejętności.
Nie generuj CV z powietrza.

## Faza 2 — Ekstrakcja (gdy jest źródłowy PDF)

Wszystko do scratchpada, oryginału NIE nadpisuj ani nie modyfikuj.

1. **Wygląd**: `Read` na PDF (widzisz strony jak obrazy) — layout, kolory, hierarchia.
2. **Tekst**: już w `<scratchpad>/triage.txt` z Fazy 1.
3. **Zdjęcie**: `pdfimages -j` (oryginalny JPEG, nie rekompresuj). Zdjęcie kopiujesz
   obok wynikowego HTML jako osobny plik.
4. **Kolory**: render `pdftoppm -png -r 100` + PIL `Counter` na kropach z tekstem
   firmowym/nagłówkiem — szukasz koloru przewodniego (hex).
5. **Fonty**: `pdffonts` + ocena wizualna (serif/slab/sans) → dobierz darmowy
   odpowiednik z `references/fonts.md`.
6. **Linki**: adnotacje `/URI` (analyze-pdf.sh już je wypisał) — mają przetrwać
   w nowym PDF jako klikalne `<a href>`.
7. **Watermarki kreatorów** (enhancv, canva, flowcv, resume.io, zety...) —
   domyślnie WYCINASZ, wspomnij o tym userowi.

## Faza 3 — Ustalenia i sugestie

Zbierz zmiany usera i przedstaw JEDNĄ listę propozycji (numerowaną, żeby mógł
odpowiedzieć "1,3,5"). Zawsze rozważ:

- **błędy językowe/literówki** — wylistuj, nie poprawiaj bez zgody (chyba że prosił o korektę);
- **1 strona** — jeśli treść się mieści albo prawie mieści, zaproponuj;
- **fonty** — tylko darmowe (`references/fonts.md`); płatny w oryginale → najbliższy darmowy odpowiednik;
- **format** — zmiana układu/kolorystyki tylko jako propozycja, domyślnie odtwarzasz oryginał 1:1;
- **RODO** — CV na rynek polski bez klauzuli → zaproponuj;
- **profesjonalizm** — infantylny e-mail, "Location" placeholder, martwe linki → zasygnalizuj.

Jeśli user z góry powiedział "rób bez pytań" → wybierz bezpieczne opcje sam
i wypunktuj decyzje w podsumowaniu.

### Niesforni userzy — twarde zasady

- **Niemożliwe żądania techniczne** ("identyczny 1:1 z płatnym fontem", "10 stron
  w 1", "popraw zdjęcie żebym wyglądał młodziej") → jedno zdanie co jest realne,
  co proponujesz zamiast; nie obiecuj, potem dowoź mniej.
- **Dużo treści → 1 strona**: nie zmniejszaj fontu poniżej 8.5pt. Zamiast tego
  zaproponuj konkretne cięcia (najstarsze stanowiska skracaj do 1-2 punktów).
- **Fabrykowanie kwalifikacji** (dyplomy/certyfikaty/stanowiska, których nie było
  w źródle ani w danych od usera) → dopisujesz TYLKO to, co user jawnie podał
  jako swoje; przy prośbie "wymyśl mi doświadczenie" odmów i zaproponuj
  przeformułowanie prawdziwego.
- **Dane wrażliwe** (PESEL, nr dowodu, pełny adres) → odradź, to nie należy do CV.
- **Scope creep** ("zrób mi jeszcze stronę www / list motywacyjny") → to osobne
  zadanie, powiedz to wprost i dokończ CV.
- **Sprzeczne polecenia** → ostatnie wygrywa, ale nazwij sprzeczność jednym zdaniem.

## Faza 4 — Budowa HTML

Baza: `assets/template.html` (albo struktura odtworzona z oryginału). Wymagania twarde:

- `@page { size: A4; margin: 0 }`, `.page { width/height: 210/297mm; overflow: hidden }`
- `print-color-adjust: exact` (+ `-webkit-`) — inaczej Chrome zje tła;
- komentarz na górze pliku: jak edytować i jak wygenerować PDF (po polsku);
- fonty: Google Fonts link + fallback lokalny (`references/fonts.md`);
- ikony jako inline SVG (zero zewnętrznych zależności poza fontami);
- zdjęcie jako osobny plik obok HTML (łatwa podmiana), `border-radius: 50%` gdy okrągłe;
- linki jako `<a href>` → Chrome zrobi z nich klikalne adnotacje;
- wielostronicowe CV: usuń `height`/`overflow` z `.page`, strony podzielą się same;
  kontroluj `break-inside: avoid` na `.job`/`.edu`.

## Faza 5 — Render i weryfikacja (checklist OBOWIĄZKOWY)

```bash
google-chrome --headless --disable-gpu --print-to-pdf="OUT.pdf" \
  --no-pdf-header-footer --virtual-time-budget=8000 cv.html
```

Weryfikuj — każdy punkt komendą, nie na oko:

1. `pdfinfo OUT.pdf | grep Pages` — dokładnie tyle stron, ile ustalono;
2. `pdftoppm -png -r 100` + **Read na KAŻDEJ stronie** — layout, nic nie ucięte
   (overflow:hidden tnie po cichu!), zdjęcie jest, kolory są;
3. linki: `python3 -c` z regexem `/URI\s*\((.*?)\)` na surowym PDF — wszystkie obecne;
4. polskie znaki: `pdftotext OUT.pdf - | grep -c "[ąćęłńóśźż]"` > 0 (jeśli treść polska);
5. placeholdery: `pdftotext OUT.pdf - | grep -iE "lorem|TODO|IMIĘ NAZWISKO|example\.com|\{\{"` — pusto
   (`{{` MUSI być eskejpowane — goły `{{` wywala grep/ugrep, a `|| echo` zamaskuje błąd;
   trafienie w `example.com` oceń: placeholder czy prawdziwa domena z treści);
6. watermarki: `pdftotext OUT.pdf - | grep -iE "enhancv|canva|flowcv|resume.io|powered by"` — pusto.

Coś nie gra → popraw HTML i wróć do renderu. Iteruj, aż checklist przechodzi.

## Faza 6 — Dostarczenie

1. Pliki wynikowe do katalogu usera (nie scratchpad): `cv.html`, `photo.jpg`, `Imię Nazwisko CV.pdf`.
2. `SendUserFile` z PDF + HTML.
3. Podsumowanie: co zmienione, co odrzucone/niemożliwe i dlaczego, sugestie na przyszłość,
   instrukcja jednym zdaniem: "edytuj cv.html → Chrome → Ctrl+P → Zapisz jako PDF
   (marginesy: brak, grafika tła: włączona)".

## Anty-wzorce (nie rób)

- Nie edytuj PDF-a binarnie/in-place — zawsze odtwarzasz źródło HTML.
- Nie instaluj pakietów bez zgody usera — podawaj komendy do akceptacji.
- Nie wysyłaj CV nigdzie (mail, upload, publikacja) — to dane osobowe; wyjątek: user wprost prosi.
- Nie deklaruj "gotowe" przed przejściem checklisty z Fazy 5.
- Nie zostawiaj scratchpadowych ścieżek w plikach wynikowych.
