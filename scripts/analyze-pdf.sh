#!/usr/bin/env bash
# cv-master: triage wsadowego PDF-a.
# Użycie: analyze-pdf.sh "/ścieżka/do/cv.pdf" [katalog_roboczy]
# Wypisuje raport + końcową linię "VERDICT: ..." :
#   TEXT_PDF      — tekst da się wyciągnąć, normalna ścieżka
#   SCANNED_PDF   — brak warstwy tekstowej (skan / "fake pdf") -> OCR
#   LOW_TEXT_PDF  — podejrzanie mało tekstu -> obejrzyj render, możliwy częściowy skan
#   ENCRYPTED_PDF — zaszyfrowany -> qpdf --decrypt lub hasło od usera
#   NOT_A_PDF     — to nie jest PDF (sprawdź rozszerzenie/konwersję)
set -u

PDF="${1:?Użycie: analyze-pdf.sh plik.pdf [workdir]}"
WORK="${2:-$(mktemp -d)}"
mkdir -p "$WORK"

if [ ! -f "$PDF" ]; then echo "Plik nie istnieje: $PDF"; echo "VERDICT: NOT_A_PDF"; exit 2; fi

# 1. Czy to w ogóle PDF?
if ! head -c 1024 "$PDF" | grep -q "%PDF-"; then
  mime=$(file -b --mime-type "$PDF" 2>/dev/null || echo "?")
  echo "Nagłówek %PDF- nie znaleziony. MIME: $mime"
  echo "Podpowiedź: DOCX/ODT -> 'soffice --headless --convert-to pdf', obraz -> PIL Image.save(..., 'PDF')"
  echo "VERDICT: NOT_A_PDF"; exit 2
fi

# 2. Szyfrowanie
if pdfinfo "$PDF" 2>/dev/null | grep -q "Encrypted:.*yes"; then
  echo "$(pdfinfo "$PDF" 2>/dev/null | grep Encrypted)"
  echo "Podpowiedź: qpdf --decrypt [--password=...] wejście.pdf odszyfrowany.pdf"
  echo "VERDICT: ENCRYPTED_PDF"; exit 3
fi

echo "== METADANE =="
pdfinfo "$PDF" | grep -E "Pages|Page size|Producer|Creator" || true
PAGES=$(pdfinfo "$PDF" | awk '/^Pages:/{print $2}')
case "$PAGES" in ''|*[!0-9]*|0) PAGES=1;; esac

echo ""
echo "== FONTY (0 fontów = brak warstwy tekstowej) =="
pdffonts "$PDF" | sed -n '1,12p'
NFONTS=$(pdffonts "$PDF" 2>/dev/null | tail -n +3 | grep -c . || true)

echo ""
echo "== OBRAZY =="
pdfimages -list "$PDF" 2>/dev/null | sed -n '1,12p'
NIMG=$(pdfimages -list "$PDF" 2>/dev/null | tail -n +3 | grep -c . || true)

echo ""
echo "== TEKST =="
pdftotext -layout "$PDF" "$WORK/triage.txt" 2>/dev/null
NCHARS=$(tr -d '[:space:]\f' < "$WORK/triage.txt" | wc -c)
echo "Znaków tekstu (bez białych): $NCHARS w $PAGES str. (pełny tekst: $WORK/triage.txt)"

echo ""
echo "== LINKI (adnotacje URI) =="
python3 - "$PDF" <<'EOF' 2>/dev/null || strings "$PDF" | grep -o "/URI *([^)]*)" | head
import re,sys
raw=open(sys.argv[1],'rb').read()
uris=sorted(set(m.decode('utf-8','replace') for m in re.findall(rb'/URI\s*\((.*?)\)',raw)))
print('\n'.join(uris) if uris else '(brak)')
EOF

echo ""
PER_PAGE=$(( NCHARS / PAGES ))
if [ "$NFONTS" -eq 0 ] || [ "$PER_PAGE" -lt 50 ]; then
  echo "Warstwa tekstowa: BRAK/śladowa (fontów: $NFONTS, znaków/stronę: $PER_PAGE) — to skan lub 'fake pdf'."
  echo "Ścieżka: pdftoppm -png -r 150 + Read na PNG (Claude czyta treść wzrokiem); layout z tego samego renderu."
  echo "VERDICT: SCANNED_PDF"; exit 0
elif [ "$PER_PAGE" -lt 400 ]; then
  echo "Warstwa tekstowa: uboga ($PER_PAGE znaków/stronę) — obejrzyj render, część treści może być obrazem."
  echo "VERDICT: LOW_TEXT_PDF"; exit 0
else
  echo "Warstwa tekstowa: pełnowartościowa ($PER_PAGE znaków/stronę)."
  echo "VERDICT: TEXT_PDF"; exit 0
fi
