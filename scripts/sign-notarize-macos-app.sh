#!/usr/bin/env bash
# Sign release macOS apps with a Developer ID Application certificate, notarize them, staple the tickets and zip them for GitHub Releases.
set -euo pipefail

cd "$(dirname "$0")/.."

usage() {
  cat <<'EOF'
Usage:
  ./scripts/sign-notarize-macos-app.sh --identity "Developer ID Application: Your Name (TEAMID)" --profile pos-notary

Signs the Release builds of POS Admin and POS Staff with a Developer ID Application
certificate (hardened runtime + Release entitlements), notarizes them with Apple's
notarytool, staples the tickets and writes macOS zip files into release-assets/.

Options:
  --identity NAME    Exact codesign identity (from: security find-identity -v -p codesigning).
                     Use "-" for an ad-hoc signing test; ad-hoc builds cannot be notarized.
  --profile NAME     notarytool keychain profile name (create it with:
                     xcrun notarytool store-credentials pos-notary --apple-id ... --team-id ... --password ...)
  --app PATH         App bundle to process (repeatable). Default: both Release apps.
  --output-dir DIR   Directory for the final zip files (default: release-assets)
  --skip-notarize    Sign and zip only (no notarization or stapling)
  -h, --help         Show this help

Prerequisites for notarization:
  - Apple Developer Program membership (paid) and a "Developer ID Application" certificate in your keychain.
  - Full Xcode selected (xcode-select -p) so xcrun notarytool and stapler are available.
  - See docs/macos-signing.md for certificate creation, credentials and CI setup.
EOF
}

die() {
  echo "error: $*" >&2
  exit 1
}

identity=""
profile=""
skip_notarize=false
output_dir="release-assets"
apps=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --identity)
      [[ $# -ge 2 ]] || die "--identity requires a value"
      identity="$2"
      shift 2
      ;;
    --identity=*)
      identity="${1#*=}"
      shift
      ;;
    --profile)
      [[ $# -ge 2 ]] || die "--profile requires a value"
      profile="$2"
      shift 2
      ;;
    --profile=*)
      profile="${1#*=}"
      shift
      ;;
    --app)
      [[ $# -ge 2 ]] || die "--app requires a path"
      apps+=("$2")
      shift 2
      ;;
    --app=*)
      apps+=("${1#*=}")
      shift
      ;;
    --output-dir)
      [[ $# -ge 2 ]] || die "--output-dir requires a path"
      output_dir="$2"
      shift 2
      ;;
    --output-dir=*)
      output_dir="${1#*=}"
      shift
      ;;
    --skip-notarize)
      skip_notarize=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

[[ -n "$identity" ]] || { usage >&2; exit 1; }
[[ "$(uname -s)" == "Darwin" ]] || die "this script must run on macOS"
for tool in codesign ditto xattr security lipo; do
  command -v "$tool" >/dev/null 2>&1 || die "required tool not found: $tool"
done

if [[ "$identity" != "-" ]]; then
  security find-identity -v -p codesigning | grep -Fq "\"$identity\"" ||
    die "codesign identity not found: $identity (list with: security find-identity -v -p codesigning)"
fi

if [[ "$skip_notarize" != true ]]; then
  [[ -n "$profile" ]] || die "--profile is required unless --skip-notarize is passed"
  [[ "$identity" == Developer\ ID\ Application:* ]] ||
    die "notarization requires a 'Developer ID Application' certificate; '$identity' cannot be notarized"
  xcrun --find notarytool >/dev/null 2>&1 || die "notarytool not found; install full Xcode and select it with xcode-select"
  xcrun --find stapler >/dev/null 2>&1 || die "stapler not found; install full Xcode and select it with xcode-select"
fi

if [[ ${#apps[@]} -eq 0 ]]; then
  apps=(
    apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app
    apps/pos_staff/build/macos/Build/Products/Release/pos_staff.app
  )
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

for app in "${apps[@]}"; do
  [[ -d "$app" ]] || die "app bundle not found: $app (build it first with flutter build macos --release)"
  app_name="$(basename "$app")"
  bundle="${app_name%.app}"

  case "$app_name" in
    pos_admin.app)
      entitlements="apps/pos_admin/macos/Runner/Release.entitlements"
      ;;
    pos_staff.app)
      entitlements="apps/pos_staff/macos/Runner/Release.entitlements"
      ;;
    *)
      die "unsupported app bundle: $app_name (expected pos_admin.app or pos_staff.app)"
      ;;
  esac
  [[ -f "$entitlements" ]] || die "entitlements file not found: $entitlements"

  echo "== Signing $app_name"
  xattr -cr "$app"

  timestamp=(--timestamp)
  [[ "$identity" == "-" ]] && timestamp=(--timestamp=none)

  while IFS= read -r -d '' framework; do
    echo "  framework: ${framework#"$app"/Contents/Frameworks/}"
    codesign --force --options runtime "${timestamp[@]}" --sign "$identity" "$framework"
  done < <(find "$app/Contents/Frameworks" -type d -name '*.framework' -depth -print0 2>/dev/null || true)

  while IFS= read -r -d '' library; do
    echo "  library: ${library#"$app"/}"
    codesign --force --options runtime "${timestamp[@]}" --sign "$identity" "$library"
  done < <(find "$app/Contents/Frameworks" -type f \( -name '*.dylib' -o -name '*.so' \) -print0 2>/dev/null || true)

  codesign --force --options runtime "${timestamp[@]}" --sign "$identity" --entitlements "$entitlements" "$app"
  codesign --verify --deep --strict --verbose=2 "$app"

  if [[ "$skip_notarize" != true ]]; then
    echo "== Notarizing $app_name"
    submit_zip="$work_dir/$bundle.zip"
    notary_json="$work_dir/$bundle-notary.json"
    ditto -c -k --sequesterRsrc --keepParent "$app" "$submit_zip"

    if ! xcrun notarytool submit "$submit_zip" --keychain-profile "$profile" --wait --output-format json > "$notary_json"; then
      echo "error: notarization request failed for $app_name" >&2
      cat "$notary_json" >&2 || true
      exit 1
    fi

    status="$(sed -n 's/.*"status"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$notary_json" | head -n 1 | tr -d '\r')"
    submission_id="$(sed -n 's/.*"id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$notary_json" | head -n 1 | tr -d '\r')"
    echo "  status: ${status:-unknown}"

    if [[ "$status" != "Accepted" ]]; then
      echo "error: notarization did not succeed for $app_name" >&2
      if [[ -n "$submission_id" ]]; then
        xcrun notarytool log "$submission_id" --keychain-profile "$profile" || true
      fi
      cat "$notary_json" >&2 || true
      exit 1
    fi

    xcrun stapler staple "$app"
    xcrun stapler validate "$app"
    spctl --assess --type execute --verbose=2 "$app"
    echo "  stapled and accepted by Gatekeeper"
  fi

  archs="$(lipo -archs "$app/Contents/MacOS/$bundle")"
  if [[ "$archs" == *arm64* && "$archs" == *x86_64* ]]; then
    arch_label="universal"
  elif [[ "$archs" == *arm64* ]]; then
    arch_label="arm64"
  elif [[ "$archs" == *x86_64* ]]; then
    arch_label="x86_64"
  else
    die "unrecognized architecture for $app_name: $archs"
  fi

  mkdir -p "$output_dir"
  zip_path="$output_dir/${bundle//_/-}-macos-${arch_label}.zip"
  ditto -c -k --sequesterRsrc --keepParent "$app" "$zip_path"
  echo "  wrote $zip_path"
done

echo
echo "Done. Upload the zip files to a GitHub release with: gh release upload <tag> \"$output_dir\"/*.zip --clobber"
