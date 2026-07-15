# cv-master

**Claude Code skill: z dowolnego CV (PDF, skan, DOCX, link, luźne dane) robi edytowalne źródło HTML + zweryfikowany PDF.**
*A Claude Code skill that turns any CV input into an editable HTML source and a verified, pixel-checked PDF.*

## Problem

CV zwykle istnieje tylko jako PDF z jakiegoś kreatora: nieedytowalny, z watermarkiem,
czasem będący zwykłym skanem. Zmiana numeru telefonu = godzina walki albo abonament.

## Co robi

1. **Sprawdza środowisko** — czego brakuje, dostajesz gotowe komendy instalacji, nie kryptyczne błędy.
2. **Robi triage wsadu** — automatyczny werdykt: `TEXT_PDF` / `SCANNED_PDF` (skan → Claude czyta
   render strony własnym vision, zero zewnętrznego OCR) / `LOW_TEXT_PDF` / `ENCRYPTED_PDF` /
   `NOT_A_PDF` (DOCX/obrazek → konwersja).
3. **Ekstrahuje wszystko** — tekst, zdjęcie (oryginalny JPEG, bez rekompresji), kolor przewodni
   (próbkowanie pikseli), fonty, klikalne linki.
4. **Sugeruje, nie nadpisuje** — literówki, słabe sformułowania, infantylny e-mail, martwe linki,
   brak RODO: jedna numerowana lista, odpowiadasz „1,3,5", reszta zostaje.
5. **Odtwarza CV jako HTML** — jeden plik, komentarze jak edytować, darmowe fonty
   (z mapą zamienników: Helvetica→Inter, Calibri→Carlito…), ikony inline SVG, zdjęcie podmienialne.
6. **Weryfikuje komendami, nie na oko** — liczba stron, render każdej strony, adnotacje linków,
   polskie znaki, placeholdery, watermarki kreatorów. Checklist musi przejść, inaczej nie ma „gotowe".

## Wynik

- `cv.html` — edytujesz w notatniku, drukujesz z Chrome (Ctrl+P → Zapisz jako PDF)
- `photo.jpg` — zdjęcie wyjęte z oryginału
- `Imię Nazwisko CV.pdf` — gotowy, zweryfikowany

## Instalacja

```bash
git clone https://github.com/bartek-filipiuk/cv-master ~/.claude/skills/cv-master
```

Wymagane: `poppler-utils` (ekstrakcja tekstu/zdjęć, wykrywanie skanów, render stron)
+ Chrome/Chromium (silnik HTML→PDF). Opcjonalne: `qpdf` (szyfrowane), `libreoffice` (DOCX),
`python3-pillow` (kolory). Pełny audyt: `bash scripts/check-env.sh`.

## Użycie

W Claude Code: `/cv-master` albo po prostu poproś o edycję CV — skill wstaje sam.

```
> popraw w cv.pdf numer telefonu na 500 100 200 i zmieść wszystko na jednej stronie
> zrób mi CV z danych w notes.txt, granatowe, bez zdjęcia
> [skan-cv.pdf] wyciągnij treść i odtwórz jako edytowalne CV
```

## Odporność (fail-safe by design)

- Skan / „fake PDF" bez warstwy tekstu → wykryty heurystyką (fonty=0, znaki/stronę), treść czyta
  Claude z renderu strony; przepisane z obrazu dane krytyczne (telefon, mail) wracają do usera do potwierdzenia.
- Niemożliwe żądania („10 stron w 1", płatny font 1:1) → jedno zdanie co realne + propozycja zamiast obietnicy.
- Font nigdy poniżej 8.5pt — zamiast tego konkretne propozycje cięć treści.
- Zero fabrykowania kwalifikacji, zero danych wrażliwych (PESEL), zero wysyłania CV na zewnątrz.
- Oryginalny PDF nigdy nie jest modyfikowany.

## Struktura

```
SKILL.md                  # workflow (6 faz)
scripts/check-env.sh      # audyt narzędzi, exit 1 = brak krytycznych
scripts/analyze-pdf.sh    # triage: metadane, fonty, obrazy, linki, VERDICT
references/fonts.md       # darmowe pary fontów + zamienniki płatnych + fallback offline
assets/template.html      # szablon A4 na start, gdy nie ma źródłowego PDF
```

## Licencja

MIT
