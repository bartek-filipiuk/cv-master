# Fonty do CV — wyłącznie darmowe

## Pary Google Fonts (wymagają internetu przy renderze)

| Klimat | Nagłówki | Body | Kiedy |
|---|---|---|---|
| klasyczny/elegancki | Bitter (slab serif) | Lato | odtwarzanie szablonów typu Enhancv, stanowiska korporacyjne |
| nowoczesny/tech | Inter | Inter | IT, startupy — jedna rodzina, waga robi hierarchię |
| wydawniczy | Merriweather | Source Sans 3 | prawo, finanse, akademia |
| neutralny | Roboto Slab | Roboto | uniwersalny bezpieczny wybór |
| kreatywny | Playfair Display | Open Sans | marketing, design (Playfair tylko do H1/H2) |

Wzorzec linku (jeden request, wszystkie wagi jawnie):
```html
<link href="https://fonts.googleapis.com/css2?family=Bitter:wght@400;600;700;800&family=Lato:ital,wght@0,400;0,700;1,400&display=swap" rel="stylesheet">
```

## Fallback offline (zawsze w font-family, po ulubionym foncie)

Sprawdź co jest lokalnie: `fc-list | grep -iE "liberation|dejavu|carlito|caladea|noto"`.

- **Liberation Sans / Liberation Serif** — metrycznie zgodne z Arial/Times, są w każdym Ubuntu.
- **Carlito / Caladea** — metrycznie zgodne z Calibri/Cambria (pakiety fonts-crosextra-*).
- **DejaVu Sans/Serif** — pełne polskie znaki, brzydsze, ale niezawodne.

Wzorzec: `font-family: "Lato", "Carlito", "Liberation Sans", sans-serif;`

## Zasady

- Maks. 2 rodziny na CV. Hierarchię buduj wagą i rozmiarem, nie kolejnymi fontami.
- Body 9–10.5pt, line-height 1.25–1.35 dla CV jednostronicowego.
- ZAWSZE sprawdź polskie znaki w wyrenderowanym PDF (ą ć ę ł ń ó ś ź ż) — `pdftotext | grep`.
- User chce font płatny (Helvetica, Proxima Nova, Calibri...)? Nie kombinuj z pirackimi TTF —
  zaproponuj darmowy odpowiednik: Helvetica→Inter/Liberation Sans, Proxima Nova→Montserrat/Lato,
  Calibri→Carlito, Cambria→Caladea, Times→Liberation Serif, Garamond→EB Garamond (darmowy!).
