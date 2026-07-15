#!/usr/bin/env bash
# cv-master: sprawdzenie środowiska do edycji/generowania CV z PDF.
# Wyjście: lista OK/MISSING + werdykt. Exit 0 = da się pracować, exit 1 = brak rzeczy krytycznych.
set -u

req_missing=0
opt_missing=""

check() { # check <cmd> <pakiet> <do czego>
  if command -v "$1" >/dev/null 2>&1; then
    printf "OK       %-12s %s\n" "$1" "$3"
  else
    printf "MISSING  %-12s %s  (instalacja: %s)\n" "$1" "$3" "$2"
    return 1
  fi
}

echo "== WYMAGANE (bez tego nie ma edycji PDF) =="
check pdftotext  "apt install poppler-utils" "ekstrakcja tekstu"        || req_missing=1
check pdfinfo    "apt install poppler-utils" "metadane/liczba stron"    || req_missing=1
check pdfimages  "apt install poppler-utils" "ekstrakcja zdjęć"         || req_missing=1
check pdftoppm   "apt install poppler-utils" "render stron do PNG"      || req_missing=1
check pdffonts   "apt install poppler-utils" "wykrywanie fontów/skanu"  || req_missing=1

# przeglądarka do renderu HTML->PDF (dowolna z listy)
BROWSER=""
for b in google-chrome chromium chromium-browser; do
  command -v "$b" >/dev/null 2>&1 && BROWSER="$b" && break
done
if [ -n "$BROWSER" ]; then
  printf "OK       %-12s %s\n" "$BROWSER" "render HTML -> PDF"
else
  printf "MISSING  %-12s %s  (instalacja: apt install chromium-browser)\n" "chrome" "render HTML -> PDF"
  req_missing=1
fi

echo ""
echo "== OPCJONALNE (degradacja funkcji, nie blokada) =="
check python3    "apt install python3"            "analiza kolorów/obrazów"   || opt_missing="$opt_missing python3"
python3 -c "import PIL" 2>/dev/null \
  && printf "OK       %-12s %s\n" "python3-PIL" "próbkowanie kolorów, obraz->PDF" \
  || { printf "MISSING  %-12s %s  (instalacja: pip install pillow)\n" "python3-PIL" "próbkowanie kolorów, obraz->PDF"; opt_missing="$opt_missing PIL"; }
check tesseract  "apt install tesseract-ocr tesseract-ocr-pol tesseract-ocr-eng" "OCR skanów/fake-PDF" || opt_missing="$opt_missing tesseract"
check qpdf       "apt install qpdf"               "odszyfrowywanie PDF"       || opt_missing="$opt_missing qpdf"
check soffice    "apt install libreoffice"        "konwersja DOCX/ODT -> PDF" || opt_missing="$opt_missing libreoffice"
check curl       "apt install curl"               "pobieranie danych z linków"|| opt_missing="$opt_missing curl"

if command -v tesseract >/dev/null 2>&1; then
  langs=$(tesseract --list-langs 2>/dev/null | tail -n +2 | tr '\n' ' ')
  echo "         tesseract langs: $langs"
  case "$langs" in *pol*) ;; *) echo "UWAGA: brak języka 'pol' dla tesseract (apt install tesseract-ocr-pol)";; esac
fi

# internet (Google Fonts) — informacyjnie
gf_code=$(curl -s -m 5 -o /dev/null -w "%{http_code}" "https://fonts.googleapis.com/css2?family=Lato" 2>/dev/null || echo 000)
if [ "$gf_code" = "200" ]; then
  echo "OK       internet      Google Fonts dostępne"
else
  echo "MISSING  internet      Google Fonts niedostępne (kod: $gf_code) -> używaj fontów lokalnych (fc-list, references/fonts.md)"
fi

echo ""
if [ "$req_missing" -eq 1 ]; then
  echo "WERDYKT: BRAK NARZĘDZI KRYTYCZNYCH — zainstaluj powyższe przed pracą."
  exit 1
else
  [ -n "$opt_missing" ] && echo "WERDYKT: OK (ograniczenia:$opt_missing)" || echo "WERDYKT: OK (pełne możliwości)"
  exit 0
fi
