#!/bin/bash
#
# Assembles Mac7zip.app from the SwiftPM build product and bundles the
# official 7-Zip engine (Vendor/7zz) into Contents/Resources.
#
# Usage: Scripts/build_app.sh [debug|release]   (default: release)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="${1:-release}"
APP_NAME="Mac7zip"
BUILD_DIR="$ROOT/build"
APP="$BUILD_DIR/$APP_NAME.app"

cd "$ROOT"

echo "==> Building ($CONFIG)…"
swift build -c "$CONFIG" --product "$APP_NAME"
BIN_DIR="$(swift build -c "$CONFIG" --show-bin-path)"

echo "==> Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"

if [ ! -f "$ROOT/Vendor/7zz" ]; then
    echo "error: Vendor/7zz is missing. Run Scripts/fetch_engine.sh first." >&2
    exit 1
fi
cp "$ROOT/Vendor/7zz" "$APP/Contents/Resources/7zz"
chmod +x "$APP/Contents/Resources/7zz"

# App icon + localization tables.
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp -R "$ROOT/Resources/en.lproj" "$APP/Contents/Resources/"
cp -R "$ROOT/Resources/zh-Hans.lproj" "$APP/Contents/Resources/"

cp "$ROOT/Scripts/Info.plist" "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

# Sign with the shared stable certificate when one is available, so macOS
# keeps permissions across updates and every app shows the same signer;
# otherwise fall back to an ad-hoc signature.
IDENTITY="$(Scripts/signing_identity.sh)"
if [ -z "$IDENTITY" ]; then
    IDENTITY="-"
fi

EXTRA=""
if [ -n "${SIGNING_KEYCHAIN:-}" ]; then
    EXTRA="--keychain $SIGNING_KEYCHAIN"
fi

if [ "$IDENTITY" = "-" ]; then
    echo "==> Signing (ad-hoc)…"
    codesign --force --sign - "$APP/Contents/Resources/7zz"
    codesign --force --deep --sign - "$APP"
else
    echo "==> Signing ($IDENTITY)…"
    case "$IDENTITY" in
        "Developer ID Application"*) EXTRA="$EXTRA --timestamp" ;;
    esac
    # Sign the bundled engine first: --deep does not reliably cover a bare
    # executable in Resources, and the app seal must include its signature.
    # shellcheck disable=SC2086
    codesign --force --options runtime $EXTRA --sign "$IDENTITY" "$APP/Contents/Resources/7zz"
    # shellcheck disable=SC2086
    codesign --force --deep --options runtime $EXTRA --sign "$IDENTITY" "$APP"
fi

codesign --verify --deep --strict --verbose=2 "$APP"

echo "==> Done: $APP"
