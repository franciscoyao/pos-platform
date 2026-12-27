# Brasa de Miraflores website pictures

Drop pictures in this folder, then rebuild the site — no code changes needed.

```
pictures/
  logo.(png|jpg|webp)      square logo (shown in header, footer, contact card)
  hero.(jpg|png|webp)      wide landscape photo (homepage hero banner)
  gallery/                 up to 4 photos, sorted by filename, shown in the homepage gallery
    01-grelhados.jpg       large slot  (grill / main dish)
    02-sala.jpg            small slot  (dining room)
    03-takeaway.jpg        small slot  (takeaway)
    04-detalhe.jpg         wide slot   (house flavour / detail)
  products/                one photo per menu dish, named after the dish
    frango.jpg             matches the product "Frango"
    mista.jpg              matches the product "mista"
```

Notes:

- Supported formats: JPG, JPEG, PNG, WebP, AVIF. Any extension works for `logo`/`hero`; JPG/JPEG/PNG/WebP are recommended.
- Missing files are fine: a red initials badge is shown for a missing logo, a warm gradient for a missing hero, the labelled placeholder for a missing gallery slot, and the dish initial for a missing product photo.
- Product files match the dish name with spaces, accents and punctuation ignored (`Frango Assado` → `frango-assado.jpg`). A photo uploaded in Flutter Admin always wins; the local file is used when the dish has no uploaded photo.
- Local product photos are bundled only into this customer website (Admin/kiosk continue to use uploaded photos).
- Recommended sizes: logo 512×512, hero ~1600×900 (landscape, subject centred), gallery ~1600×1200, products ~1000×750. Keep files under ~500 KB for fast loads.

Commands (run from the repository root):

```sh
./scripts/site-pictures.sh              # show what is set / missing
./scripts/site-pictures.sh optimize     # resize + compress pictures in place
./scripts/site-pictures.sh optimize --build   # optimize, then rebuild both sites
```
