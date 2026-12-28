#!/usr/bin/env bash
# Signed v10 release candidate, original store certificate and private debug symbols.
set -Eeuo pipefail
umask 077
cd "$(dirname "${BASH_SOURCE[0]}")/.."
ROOT="$(pwd -P)"
VENDOR="bazaar"
EXPECTED_SIGNER="f34f0f6ba20fc3ad188d953c0f4ba85db82cfff1ec2d5c24e3f21281f9eb067b"
MAX_BYTES=$(( 150 * 1024 * 1024 ))

# Only after version 10 has actually been prepared. No accidental v9 replacement.
grep -Eq '^version:[[:space:]]+10\.[0-9]+\.[0-9]+\+[0-9]+[[:space:]]*$' pubspec.yaml || {
  echo "Version 10 is not ready in pubspec.yaml." >&2; exit 2;
}
[[ -f android/key.properties ]] || { echo "Original owner signing configuration required." >&2; exit 2; }
[[ -f android/billing.properties ]] || { echo "Original store billing public key configuration required." >&2; exit 2; }
[[ "${FANDOQI_OWNER_SIGN_INTERMEDIATE:-false}" != true ]] || { echo "Use a separate owner-signing procedure for unsigned intermediates." >&2; exit 2; }
command -v flutter >/dev/null
command -v apksigner >/dev/null || { echo "Add the official Android SDK apksigner to PATH." >&2; exit 2; }
grep -Eq '^[[:space:]]*minifyEnabled[[:space:]]+true' android/app/build.gradle
grep -Eq '^[[:space:]]*shrinkResources[[:space:]]+true' android/app/build.gradle

# Private symbol location, not tracked, included in APK, or uploaded with APK.
SYMBOL_PARENT="${FANDOQI_PRIVATE_SYMBOLS_ROOT:-$HOME/.parsa-fandoqi-symbols}"
mkdir -p -m 700 "$SYMBOL_PARENT"
SYMBOL_PARENT="$(cd "$SYMBOL_PARENT" && pwd -P)"
case "$SYMBOL_PARENT/" in "$ROOT/"*) echo "Symbols must be stored outside the repository." >&2; exit 2;; esac
chmod 700 "$SYMBOL_PARENT"
SYMBOLS="$(mktemp -d "$SYMBOL_PARENT/v10-${VENDOR}-XXXXXX")"
chmod 700 "$SYMBOLS"

flutter pub get
flutter test
# Universal APK restricted to the two ARM architectures currently distributed.
flutter build apk --flavor "$VENDOR" --release --target-platform android-arm,android-arm64 \
  --obfuscate --split-debug-info="$SYMBOLS"
APK="build/app/outputs/flutter-apk/app-${VENDOR}-release.apk"
[[ -s "$APK" ]] || { echo "Expected store APK not found." >&2; exit 1; }
[[ "$(wc -c < "$APK")" -le "$MAX_BYTES" ]] || { echo "Store size limit exceeded." >&2; exit 1; }
[[ -n "$(find "$SYMBOLS" -type f -name '*.symbols' -print -quit)" ]] || { echo "Dart symbols missing; refusing candidate." >&2; exit 1; }
MAPPING="build/app/outputs/mapping/${VENDOR}Release/mapping.txt"
[[ -s "$MAPPING" ]] || { echo "R8 mapping missing; refusing candidate." >&2; exit 1; }
install -m 600 "$MAPPING" "$SYMBOLS/r8-mapping.txt"
# Verify exactly the original signing certificate, not merely any signature.
CERTS="$(apksigner verify --print-certs "$APK" | awk '/Signer #[0-9]+ certificate SHA-256 digest:/ {print tolower($NF)}')"
[[ "$CERTS" == "$EXPECTED_SIGNER" ]] || { echo "Original signer mismatch; refusing candidate." >&2; exit 1; }
sha256sum "$APK"
printf '%s\n' "V10 STORE CANDIDATE VERIFIED: $VENDOR" "PRIVATE SYMBOLS PRESERVED; NOT PUBLISHED"
