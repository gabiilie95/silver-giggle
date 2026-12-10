# Release signing and CI secrets

The **Android build** workflow (`.github/workflows/android.yml`) builds a debug APK and runs
unit tests on every pull request and push to `master`. On pushes to `master`, `v*` tags and manual
runs it also builds a signed release APK and AAB. Both are uploaded as workflow artifacts.

## Repository secrets

Add these under **Settings → Secrets and variables → Actions → New repository secret**:

| Secret | Value |
| --- | --- |
| `DONTSLEEP_KEYSTORE_BASE64` | The upload keystore (`.jks`), base64-encoded on one line |
| `DONTSLEEP_STORE_PASSWORD` | The keystore password |
| `DONTSLEEP_KEY_ALIAS` | The key alias inside the keystore |
| `DONTSLEEP_KEY_PASSWORD` | The key password (often the same as the store password) |
| `GOOGLE_SERVICES_JSON` | The full contents of `app/google-services.json` |

`google-services.json` must contain clients for both `com.ilieinc.dontsleep` and
`com.ilieinc.dontsleep.test` (the debug build's package). Add the `.test` app in the Firebase
console and download the file again if it only has one.

## Encoding the keystore

macOS / Linux:

```sh
base64 -i upload-keystore.jks | tr -d '\n' | pbcopy        # macOS: copies to clipboard
base64 -w0 upload-keystore.jks > keystore.b64              # Linux: paste the file's contents
```

Windows (PowerShell):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) | Set-Clipboard
```

To find the alias if you don't remember it:

```sh
keytool -list -v -keystore upload-keystore.jks
```

With GitHub CLI you can set them all from a terminal instead:

```sh
gh secret set DONTSLEEP_KEYSTORE_BASE64 < keystore.b64
gh secret set DONTSLEEP_STORE_PASSWORD
gh secret set DONTSLEEP_KEY_ALIAS
gh secret set DONTSLEEP_KEY_PASSWORD
gh secret set GOOGLE_SERVICES_JSON < app/google-services.json
```

## Signing locally

The release build reads the same four values from Gradle properties or environment variables.
Put them in `~/.gradle/gradle.properties` (never in the repo):

```properties
DONTSLEEP_STORE_FILE=/absolute/path/to/upload-keystore.jks
DONTSLEEP_STORE_PASSWORD=...
DONTSLEEP_KEY_ALIAS=...
DONTSLEEP_KEY_PASSWORD=...
```

Without them `assembleRelease` still works but produces an unsigned APK.
