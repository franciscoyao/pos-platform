# Opening POS apps on macOS

The downloadable macOS builds in GitHub Releases are ad-hoc signed, not notarized with an Apple Developer ID. On first launch macOS may show:

> "pos_admin" Not Opened — Apple could not verify "pos_admin" is free of malware that may harm your Mac or compromise your privacy.

This is expected for an unsigned/notarized build. The app has not been modified; remove the download quarantine flag locally with the helper script.

## One-command fix

Unzip the downloaded archive first, then from the repository root:

```sh
bash scripts/macos-open-pos-app.sh pos_admin
# or
bash scripts/macos-open-pos-app.sh pos_staff
# or both
bash scripts/macos-open-pos-app.sh all
```

You can also pass the downloaded archive or app directly:

```sh
bash scripts/macos-open-pos-app.sh ~/Downloads/pos-admin-macos-universal.zip
bash scripts/macos-open-pos-app.sh ~/Downloads/pos_admin.app
```

The script searches `Downloads`, `Desktop`, `Applications` and the current directory, extracts the matching macOS zip automatically when needed, removes `com.apple.quarantine` from the app bundle, and opens it. It does not disable Gatekeeper and does not use `sudo`.

## Manual alternative

```sh
# If the archive is still zipped, unzip it first
unzip -q ~/Downloads/pos-admin-macos-universal.zip -d ~/Downloads

# Remove the quarantine flag from the .app bundle
xattr -dr com.apple.quarantine ~/Downloads/pos_admin.app

# Open it
open ~/Downloads/pos_admin.app
```

For POS Staff, use `pos-staff-macos-universal.zip` and `pos_staff.app`.

## If macOS still blocks it

1. Click **Done** (do not click **Move to Bin**).
2. Open **System Settings → Privacy & Security**.
3. Scroll to the Security section and click **Open Anyway** for `pos_admin` or `pos_staff`.
4. Confirm **Open**.

If you already clicked **Move to Bin**, restore the app from the Bin (right-click → **Put Back**) or download it again, then run the script.

## Why this happens

The release builds do not have an Apple Developer ID signature or notarization ticket, so Gatekeeper treats a freshly downloaded copy as untrusted. Removing the quarantine flag tells macOS this copy was explicitly approved by you. A future release can avoid this prompt by signing with a Developer ID certificate and notarizing the apps with Apple.

A free Apple ID / Personal Team cannot remove this prompt for distributed builds. Clean signed and notarized releases require the paid Apple Developer Program, a **Developer ID Application** certificate, hardened runtime, notarization and stapling — see [macOS app signing](macos-signing.md) for the full steps, helper script (`scripts/sign-notarize-macos-app.sh`) and GitHub Actions secrets.
