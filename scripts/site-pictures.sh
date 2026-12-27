#!/bin/sh
# Manage the drop-in picture folders of the two customer websites.
#
# Usage:
#   ./scripts/site-pictures.sh                 # show what pictures are set / missing
#   ./scripts/site-pictures.sh optimize        # resize + compress pictures in place
#   ./scripts/site-pictures.sh optimize --build
#   ./scripts/site-pictures.sh status brasa-quente
set -eu

cd "$(dirname "$0")/.."

SITES="brasa-de-miraflores brasa-quente"
COMMAND="status"
BUILD=0
SELECTED=""

for arg in "$@"; do
  case "$arg" in
    status|optimize) COMMAND="$arg" ;;
    --build) BUILD=1 ;;
    -h|--help)
      sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    -*)
      echo "error: unknown option $arg" >&2
      exit 1
      ;;
    *)
      case " $SITES " in
        *" $arg "*) SELECTED="$SELECTED $arg" ;;
        *) echo "error: unknown site '$arg' (expected: $SITES)" >&2; exit 1 ;;
      esac
      ;;
  esac
done

[ -n "$SELECTED" ] || SELECTED="$SITES"

image_files() {
  dir="$1"
  [ -d "$dir" ] || return 0
  find "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.avif' \) \
    ! -name '.*' | sort
}

first_picture() {
  dir="$1"
  base="$2"
  for ext in jpg jpeg png webp avif; do
    for candidate in "$dir/$base.$ext" "$dir/$base.$(echo "$ext" | tr 'a-z' 'A-Z')"; do
      if [ -f "$candidate" ]; then
        echo "$candidate"
        return 0
      fi
    done
  done
  return 0
}

image_size() {
  file="$1"
  if command -v sips >/dev/null 2>&1; then
    w=$(sips -g pixelWidth "$file" 2>/dev/null | awk '/pixelWidth/ {print $2}')
    h=$(sips -g pixelHeight "$file" 2>/dev/null | awk '/pixelHeight/ {print $2}')
    [ -n "$w" ] && [ -n "$h" ] && echo "${w}x${h}"
  fi
}

file_kb() {
  bytes=$(wc -c < "$1" | tr -d ' ')
  echo "$(( (bytes + 1023) / 1024 )) KB"
}

show_status() {
  site="$1"
  root="web/$site"
  pics="$root/pictures"
  echo "== $site =="

  logo=$(first_picture "$pics" logo)
  if [ -n "$logo" ]; then
    echo "  logo        OK   ${logo#$root/} ($(image_size "$logo"), $(file_kb "$logo"))"
  else
    echo "  logo        MISSING   add pictures/logo.png (square) — a red initials badge is shown meanwhile"
  fi

  hero=$(first_picture "$pics" hero)
  if [ -n "$hero" ]; then
    echo "  hero        OK   ${hero#$root/} ($(image_size "$hero"), $(file_kb "$hero"))"
  else
    echo "  hero        MISSING   add pictures/hero.jpg (wide, landscape) — a gradient is shown meanwhile"
  fi

  gallery_count=$(image_files "$pics/gallery" | wc -l | tr -d ' ')
  echo "  gallery     $gallery_count/4   picture(s) in pictures/gallery"
  image_files "$pics/gallery" | while IFS= read -r f; do
    echo "                - ${f#$pics/}"
  done
  if [ "$gallery_count" -lt 4 ]; then
    echo "                slots: 01-grelhados, 02-sala, 03-takeaway, 04-detalhe (missing slots show placeholders)"
  fi

  products_count=$(image_files "$pics/products" | wc -l | tr -d ' ')
  echo "  products    $products_count   local product photo(s) in pictures/products"
  image_files "$pics/products" | while IFS= read -r f; do
    echo "                - ${f#$pics/}"
  done
  echo "                name each file after the dish (e.g. frango.jpg matches the product \"Frango\")"

  delivery=$(find "$root/src/assets/delivery" -maxdepth 1 -type f 2>/dev/null | sort | while IFS= read -r f; do
    printf '%s ' "$(basename "$f")"
  done)
  echo "  delivery    ${delivery:-none} (in src/assets/delivery)"
  echo
}

resize_with_sips() {
  file="$1"
  max_dim="$2"
  case "$file" in
    *.jpg|*.JPG|*.jpeg|*.JPEG)
      sips -Z "$max_dim" -s formatOptions 82 "$file" >/dev/null
      ;;
    *.png|*.PNG)
      sips -Z "$max_dim" "$file" >/dev/null
      ;;
    *)
      return 1
      ;;
  esac
}

resize_with_magick() {
  file="$1"
  max_dim="$2"
  magick "$file" -resize "${max_dim}x${max_dim}>" -quality 82 "$file"
}

optimize_file() {
  file="$1"
  max_dim="$2"
  before=$(file_kb "$file")
  if command -v sips >/dev/null 2>&1; then
    if resize_with_sips "$file" "$max_dim"; then
      echo "    ${file#web/}: $before -> $(file_kb "$file")"
    else
      echo "    ${file#web/}: skipped (only JPG/PNG are resized automatically)"
    fi
  elif command -v magick >/dev/null 2>&1; then
    resize_with_magick "$file" "$max_dim"
    echo "    ${file#web/}: $before -> $(file_kb "$file")"
  else
    echo "    ${file#web/}: skipped (install macOS sips or ImageMagick)" >&2
  fi
}

optimize_site() {
  site="$1"
  pics="web/$site/pictures"
  [ -d "$pics" ] || return 0
  echo "== $site =="

  for pair in "logo:512" "hero:1600"; do
    base=${pair%%:*}
    max_dim=${pair##*:}
    file=$(first_picture "$pics" "$base")
    [ -n "$file" ] && optimize_file "$file" "$max_dim"
  done

  image_files "$pics/gallery" | while IFS= read -r file; do
    optimize_file "$file" 1600
  done
  image_files "$pics/products" | while IFS= read -r file; do
    optimize_file "$file" 1000
  done
  echo
}

if [ "$COMMAND" = "status" ]; then
  echo
  for site in $SELECTED; do
    show_status "$site"
  done
else
  echo "Optimizing website pictures (logo 512 px, hero/gallery 1600 px, products 1000 px)..."
  for site in $SELECTED; do
    optimize_site "$site"
  done
  if [ "$BUILD" -eq 1 ]; then
    ./scripts/build-customer.sh
    echo "Done. Pictures optimized and both websites rebuilt."
  else
    echo "Done. Rebuild with ./scripts/build-customer.sh (or run with --build) to publish the changes."
  fi
fi
