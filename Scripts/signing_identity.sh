#!/bin/bash
#
# Prints the code-signing identity to use, or nothing when only an ad-hoc
# signature is available.
#
# Order:
#   1. an explicit SIGN_IDENTITY (for example from CI or `make SIGN_IDENTITY=…`)
#   2. a Developer ID Application identity in the keychain
#   3. the stable local certificate shared with the other Mac apps
#
# Set SIGNING_KEYCHAIN to search a temporary keychain (CI).

set -euo pipefail

if [ -n "${SIGN_IDENTITY:-}" ]; then
    printf '%s\n' "$SIGN_IDENTITY"
    exit 0
fi

list_identities() {
    if [ -n "${SIGNING_KEYCHAIN:-}" ]; then
        security find-identity -v -p codesigning "$SIGNING_KEYCHAIN" 2>/dev/null || true
    else
        security find-identity -v -p codesigning 2>/dev/null || true
    fi
}

IDENTITY="$(list_identities | sed -n 's/.*"\(Developer ID Application:.*\)"/\1/p' | head -1)"
if [ -z "$IDENTITY" ]; then
    IDENTITY="$(list_identities | sed -n 's/.*"\(Whisky Yaagl Local Code Signing\)"/\1/p' | head -1)"
fi
if [ -n "$IDENTITY" ]; then
    printf '%s\n' "$IDENTITY"
fi
