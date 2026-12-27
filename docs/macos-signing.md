# Signing and notarizing macOS apps with an Apple ID

## Short answer

| Setup | What you get | Can remove the Gatekeeper warning for downloaded builds? |
|-------|--------------|-----------------------------------------------------------|
| **Apple ID with a free Personal Team** | "Apple Development" certificate for running your own builds on your own Mac | No |
| **Paid Apple Developer Program** | "Developer ID Application" certificate + notarization | Yes |
| **Current GitHub Releases** | Ad-hoc signed (no Apple certificate) | Use `scripts/macos-open-pos-app.sh` for now |

An Apple ID by itself (free account in Xcode) only issues **Apple Development** certificates. Those are for running and debugging on devices you register. Personal-team provisioning profiles expire after 7 days, apps cannot be distributed to customers, and Apple's notary service rejects them. Clean "download and double-click" distribution for macOS requires a paid **Apple Developer Program** membership, a **Developer ID Application** certificate, hardened runtime, notarization and stapling.

On this Mac the codesigning keychain currently has only an `Apple Development` identity, so the releases remain ad-hoc signed and `docs/macos-app-install.md` (helper script) stays the workaround until the paid Developer ID setup below is completed.

## Option 1 — Free Apple ID (testing on your own Mac only)

Use this to run the apps from Xcode/Flutter on your own machines without paying. Do not upload these builds to GitHub Releases.

1. Open **Xcode → Settings → Accounts**, click **+**, choose **Apple ID** and sign in.
2. Select the Personal Team and click **Manage Certificates → + → Apple Development** (Xcode usually creates it automatically).
3. Open the macOS workspace and pick the team for the Runner target:
   - `apps/pos_admin/macos/Runner.xcworkspace`
   - `apps/pos_staff/macos/Runner.xcworkspace`
4. In **Signing & Capabilities**, enable **Automatically manage signing** and select your Personal Team. If Xcode reports that `com.posplatform.posAdmin` or `com.posplatform.posStaff` is unavailable, change the bundle identifier to something unique under your name.
5. Run locally instead of distributing:
   ```sh
   cd apps/pos_admin && flutter run -d macos
   cd apps/pos_staff && flutter run -d macos
   ```
   Or press Run in Xcode. The profile is tied to your Mac, expires in about 7 days, and the app cannot be opened cleanly on other people's Macs.

For the Staff iOS build the same free Apple ID works for the simulator and your own device only; TestFlight/App Store distribution needs the paid program as well.

## Option 2 — Paid Apple Developer Program (clean distribution)

### 1. Enroll and find your Team ID

Enroll at [developer.apple.com/programs](https://developer.apple.com/programs/) using your Apple ID. Individual enrollment is the simplest; Organization enrollment requires a legal entity, D-U-N-S number and the Account Holder role. After activation, your **Team ID** (10 characters, for example `ABCDE12345`) appears under **Membership details** at [developer.apple.com/account](https://developer.apple.com/account).

Only the Account Holder or an Admin can create Developer ID certificates. If the certificate option is missing in your account, your role is too limited.

### 2. Create a "Developer ID Application" certificate

In **Keychain Access** on the Mac:

1. Menu **Keychain Access → Certificate Assistant → Request a Certificate from a Certificate Authority…**
2. Enter the Apple ID email, choose **Saved to disk**, save the `.certSigningRequest` file.
3. At [developer.apple.com/account](https://developer.apple.com/account) open **Certificates, Identifiers & Profiles → Certificates**, click **+**, choose **Developer ID Application** (not "Apple Development", not "Developer ID Installer" — Installer is only for `.pkg` installers).
4. Upload the CSR, download the `.cer` file, double-click it to add it to the login keychain.
5. Confirm it is visible:
   ```sh
   security find-identity -v -p codesigning
   ```
   Expected line:
   ```text
   1) XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX "Developer ID Application: Your Name (ABCDE12345)"
     1 valid identities found
   ```
   Note the exact quoted name plus Team ID — that is the `--identity` value used below.

### 3. Store notarization credentials in the keychain

Notarization needs an **app-specific password** (not your Apple ID account password). Create one at [account.apple.com](https://account.apple.com) under **Sign-In and Security → App-Specific Passwords** (label it, for example, "POS Platform notarization").

Store it in the macOS keychain with a profile name so the password never has to be passed on future commands:

```sh
xcrun notarytool store-credentials pos-notary \
  --apple-id "you@example.com" \
  --team-id "ABCDE12345" \
  --password "xxxx-xxxx-xxxx-xxxx"
```

`pos-notary` is the profile name; `--password` is the app-specific password from Apple. The credentials are saved in your login keychain for this Mac user. Do not put this password in the repository, `.env`, shell history or documentation.

### 4. Build the Release apps

Make sure full Xcode is selected (`sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`) because `notarytool` and `stapler` come with Xcode.

```sh
# Example: build both macOS apps against your API URL
(cd apps/pos_admin && flutter pub get && flutter build macos --release --dart-define=API_BASE_URL=https://pos.example.com)
(cd apps/pos_staff && flutter pub get && flutter build macos --release --dart-define=API_BASE_URL=https://pos.example.com)
```

The bundles are written to:

- `apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app`
- `apps/pos_staff/build/macos/Build/Products/Release/pos_staff.app`

Flutter's default macOS build is ad-hoc signed; the next step replaces that signature with a Developer ID signature and adds the hardened runtime. Flutter's Release entitlements are already in place (`apps/pos_admin/macos/Runner/Release.entitlements`, `apps/pos_staff/macos/Runner/Release.entitlements`: App Sandbox + network client, plus print for Staff).

### 5. Sign, notarize, staple and zip with the helper script

The repository provides `scripts/sign-notarize-macos-app.sh`, which processes both apps:

```sh
./scripts/sign-notarize-macos-app.sh \
  --identity "Developer ID Application: Your Name (ABCDE12345)" \
  --profile pos-notary
```

For each app the script:

1. clears extended attributes (`xattr -cr`);
2. signs the embedded frameworks inside-out with `codesign --force --options runtime --timestamp`, then signs the `.app` with the matching Release entitlements and the same hardened-runtime/timestamp options;
3. verifies the signature with `codesign --verify --deep --strict`;
4. zips the app in a temporary folder and submits it with `xcrun notarytool submit --wait`; if the status is not `Accepted`, it prints the notarization log and exits non-zero;
5. staples the ticket to the app (`xcrun stapler staple`) and validates it (`stapler validate`, `spctl --assess`);
6. zips the stapled app into `release-assets/pos-admin-macos-<arch>.zip` and `release-assets/pos-staff-macos-<arch>.zip` (typically `universal`).

Useful variants:

```sh
# Sign without notarizing (for local checks; does not remove Gatekeeper warnings for other Macs)
./scripts/sign-notarize-macos-app.sh --identity "Developer ID Application: Your Name (ABCDE12345)" --skip-notarize

# Ad-hoc signing smoke test on a build machine
./scripts/sign-notarize-macos-app.sh --identity - --skip-notarize --app /tmp/pos_admin.app --output-dir /tmp/out
```

### 6. Verify the result

```sh
codesign --verify --deep --strict --verbose=2 apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app
codesign -dv --verbose=4 apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app 2>&1 | grep -E 'Authority|TeamIdentifier|flags'
xcrun stapler validate apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app
spctl --assess --type execute --verbose=2 apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app
```

Expected:

- `Authority=Developer ID Application: Your Name (ABCDE12345)` and `flags=0x10000(runtime)`
- `stapler validate` reports **The validate action worked!**
- `spctl` reports `source=Notarized Developer ID` and `accepted`

To verify what customers will experience, upload the zip to a GitHub release (or copy it through a browser/another Mac), download it fresh, unzip and open the app. A fresh download carries `com.apple.quarantine`; a properly notarized and stapled app opens without the "Apple could not verify" dialog.

### 7. Upload the signed macOS zips to a release

```sh
gh release upload v0.2.0 \
  release-assets/pos-admin-macos-universal.zip \
  release-assets/pos-staff-macos-universal.zip \
  --clobber
```

If you upload manually to a release created by the workflow, the existing `SHA256SUMS` becomes stale. Either regenerate and upload it too, or (recommended) add signing to the workflow as described below so checksums always match.

## Manual signing commands (reference)

The helper script performs the same steps; this is what they look like by hand for POS Admin:

```sh
APP=apps/pos_admin/build/macos/Build/Products/Release/pos_admin.app
IDENTITY="Developer ID Application: Your Name (ABCDE12345)"
ENTITLEMENTS=apps/pos_admin/macos/Runner/Release.entitlements

xattr -cr "$APP"
for fw in "$APP"/Contents/Frameworks/*.framework; do
  codesign --force --options runtime --timestamp --sign "$IDENTITY" "$fw"
done
codesign --force --options runtime --timestamp --sign "$IDENTITY" \
  --entitlements "$ENTITLEMENTS" "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

# zip -> notarize -> staple -> final zip
ditto -c -k --sequesterRsrc --keepParent "$APP" /tmp/pos_admin-notarize.zip
xcrun notarytool submit /tmp/pos_admin-notarize.zip --keychain-profile pos-notary --wait
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"
spctl --assess --type execute --verbose=2 "$APP"
mkdir -p release-assets
ditto -c -k --sequesterRsrc --keepParent "$APP" release-assets/pos-admin-macos-universal.zip
```

`--options runtime` enables the hardened runtime that notarization requires; `--timestamp` embeds a trusted timestamp from Apple's servers. Sign embedded frameworks before the outer app bundle, because the outer signature seals the nested code.

For POS Staff, use `apps/pos_staff/build/macos/Build/Products/Release/pos_staff.app`, its `Release.entitlements`, and `pos-staff-macos-universal.zip`.

## Using an App Store Connect API key instead of an Apple ID password

If you prefer not to use an Apple ID app-specific password (common in CI), create a **Team API key** under App Store Connect → Users and Access → Integrations → App Store Connect API (role: Developer) and store credentials with:

```sh
xcrun notarytool store-credentials pos-notary \
  --key /path/to/AuthKey_XXXXXXXXXX.p8 \
  --key-id XXXXXXXXXX \
  --issuer 00000000-0000-0000-0000-000000000000
```

The rest of the commands and the helper script are unchanged. Keep the `.p8` key private.

## Automating signed releases in GitHub Actions

The current `.github/workflows/release-apps.yml` produces ad-hoc signed macOS builds. To make the macOS job sign and notarize automatically, add these repository **Settings → Secrets and variables → Actions** secrets:

| Secret | Value |
|--------|-------|
| `MACOS_DEVELOPER_ID_P12_BASE64` | Base64 of a `.p12` exported from Keychain Access containing the Developer ID Application certificate **and** its private key |
| `MACOS_DEVELOPER_ID_P12_PASSWORD` | Password chosen when exporting the `.p12` |
| `MACOS_KEYCHAIN_PASSWORD` | Any long random password for the temporary CI keychain |
| `MACOS_SIGNING_IDENTITY` | Exact identity name, e.g. `Developer ID Application: Your Name (ABCDE12345)` |
| `MACOS_APPLE_ID` | Apple ID email used for notarization |
| `MACOS_TEAM_ID` | Apple Developer Team ID (10 characters) |
| `MACOS_APP_SPECIFIC_PASSWORD` | App-specific password from account.apple.com |

Export the `.p12`: Keychain Access → **My Certificates** → right-click `Developer ID Application: ...` → **Export…** → format **Personal Information Exchange (.p12)**, set a password, save; then encode it:

```sh
base64 -i DeveloperIDApplication.p12 | pbcopy   # paste into MACOS_DEVELOPER_ID_P12_BASE64
```

In the `macos` job, set a job-level environment variable using the secret:

```yaml
    env:
      SIGNING_P12: ${{ secrets.MACOS_DEVELOPER_ID_P12_BASE64 }}
```

Then add these steps after the **Build macOS apps** step and before the packaging step:

```yaml
      - name: Import Developer ID certificate
        if: env.SIGNING_P12 != ''
        env:
          P12_PASSWORD: ${{ secrets.MACOS_DEVELOPER_ID_P12_PASSWORD }}
          KEYCHAIN_PASSWORD: ${{ secrets.MACOS_KEYCHAIN_PASSWORD }}
        run: |
          set -euo pipefail
          KEYCHAIN="$RUNNER_TEMP/pos-signing.keychain-db"
          echo "$SIGNING_P12" | base64 --decode > "$RUNNER_TEMP/cert.p12"
          security create-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
          security set-keychain-settings -lut 21600 "$KEYCHAIN"
          security unlock-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
          security import "$RUNNER_TEMP/cert.p12" -P "$P12_PASSWORD" -A -t cert -f pkcs12 -k "$KEYCHAIN"
          security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASSWORD" "$KEYCHAIN" >/dev/null
          security list-keychain -d user -s "$KEYCHAIN"
          rm -f "$RUNNER_TEMP/cert.p12"

      - name: Store notarization credentials
        if: env.SIGNING_P12 != ''
        env:
          APPLE_ID: ${{ secrets.MACOS_APPLE_ID }}
          TEAM_ID: ${{ secrets.MACOS_TEAM_ID }}
          APP_PASSWORD: ${{ secrets.MACOS_APP_SPECIFIC_PASSWORD }}
        run: |
          set -euo pipefail
          xcrun notarytool store-credentials pos-notary \
            --apple-id "$APPLE_ID" \
            --team-id "$TEAM_ID" \
            --password "$APP_PASSWORD"

      - name: Sign, notarize and staple apps
        if: env.SIGNING_P12 != ''
        env:
          SIGNING_IDENTITY: ${{ secrets.MACOS_SIGNING_IDENTITY }}
        run: |
          set -euo pipefail
          ./scripts/sign-notarize-macos-app.sh --identity "$SIGNING_IDENTITY" --profile pos-notary
```

Notes:

- When `MACOS_DEVELOPER_ID_P12_BASE64` is empty, these steps are skipped and the workflow behaves exactly as it does today (ad-hoc signed builds).
- The existing **Package macOS apps** step still runs; it re-zips the now-stapled apps into the same asset names, so the published zips stay notarized. If you prefer to avoid the duplicate zip work, give that step `if: env.SIGNING_P12 == ''` since the script already writes `release-assets/*.zip`.
- Notarization takes several minutes; keep the macOS job timeout at 45–60 minutes.
- Secrets are only exposed to the macOS job via environment variables and are masked in logs. Never echo the `.p12`, its password or the app-specific password.
- If any required notary secret is missing while the `.p12` is present, `notarytool store-credentials` fails the job instead of silently publishing an un-notarized build.
- After signing is working, you can keep `scripts/macos-open-pos-app.sh` and `docs/macos-app-install.md` as a fallback for older releases and update release notes to say the macOS builds are signed and notarized.

## Signing the other platforms

- **iOS (POS Staff):** needs the paid Apple Developer Program too. Use an Apple Distribution certificate + App Store provisioning profile and distribute through TestFlight/App Store (or Ad Hoc/Enterprise for registered devices). A direct-download iOS build is not practical because Apple requires signing/provisioning; the release workflow therefore ships Android APK for mobile staff.
- **Android (POS Staff APK):** Apple signing is irrelevant. The release APK is currently signed with the Flutter debug key for sideloading. For Play Store or trusted updates, create a release keystore, configure `signingConfigs` in `apps/pos_staff/android/app/build.gradle.kts`, and store the keystore/passwords in GitHub secrets.
- **Windows/Linux:** Authenticode/code signing for Windows and Linux packaging are separate; unsigned Windows/Linux builds are normal for internal distribution though Windows SmartScreen may warn until a code-signing certificate is used.

## Troubleshooting

| Symptom | Cause / fix |
|---------|-------------|
| `security find-identity -v -p codesigning` shows only `Apple Development` | Free Personal Team or only a development cert. Enroll in the paid program and create a **Developer ID Application** certificate. |
| `error: codesign identity not found` from the helper script | The `--identity` string must match the quoted Common Name exactly, including Team ID in parentheses. Re-run `security find-identity -v -p codesigning`. |
| `notarization requires a 'Developer ID Application' certificate` | You passed an Apple Development or ad-hoc identity. Create/use the Developer ID Application cert. |
| notarytool status `Invalid` | Run `xcrun notarytool log <submission-id> --keychain-profile pos-notary` to see issues. Common causes: a nested framework not signed, missing `--options runtime`, missing `--timestamp`, or signing the app before the frameworks. The helper script handles these. |
| `errSecInternalComponent` during codesign/security import | The login keychain is locked (common over SSH or in CI). Unlock it first: `security unlock-keychain ~/Library/Keychains/login.keychain-db`, or in CI use the temporary keychain steps above. |
| `stapler: The validate action failed` | Staple after notarization succeeds, then zip the app; do not build the uploaded zip before stapling. |
| Gatekeeper still warns after signing | Check `spctl --assess --type execute --verbose=2 <app>`: it must say `Notarized Developer ID`. Ad-hoc or only-signed-without-notarization builds still warn. |
| Xcode only offers Personal Team / "not eligible" | The Apple ID is not the Account Holder/Admin of a paid team, or enrollment is still pending. |
| Profile expires after 7 days | Free Personal Team provisioning. Paid Developer ID builds do not use 7-day profiles. |
| Need to revoke a lost key or credential | Revoke the Developer ID certificate at developer.apple.com/account and regenerate; revoke the app-specific password at account.apple.com; delete/rotate GitHub secrets. |

## See also

- [Opening POS apps on macOS](macos-app-install.md) — helper script and manual workaround for ad-hoc signed releases
- [Apple Developer Program](https://developer.apple.com/programs/) — enrollment
- [Apple Developer account](https://developer.apple.com/account) — certificates, identifiers and profiles
- [Apple ID account](https://account.apple.com) — app-specific passwords
