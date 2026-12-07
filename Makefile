.PHONY: build app dmg run clean engine icon

# Single source of truth for the version shown in the DMG file name.
VERSION := $(shell /usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Scripts/Info.plist)

# Use the same stable certificate as the other Mac apps when one is available
# (an explicit SIGN_IDENTITY wins; otherwise a Developer ID, then the shared
# local certificate). Empty means an ad-hoc signature.
SIGN_IDENTITY ?= $(shell Scripts/signing_identity.sh)
export SIGN_IDENTITY

# Compile the Swift package (debug).
build:
	swift build

# Assemble build/Mac7zip.app (release) with the bundled 7-Zip engine.
app:
	Scripts/build_app.sh release

# Assemble the .app and wrap it in a distributable DMG.
dmg: app
	Scripts/make_dmg.sh $(VERSION)
	if [ -n "$${SIGN_IDENTITY:-}" ]; then \
		echo "==> Signing build/Mac7zip-$(VERSION).dmg"; \
		codesign --force --timestamp --sign "$${SIGN_IDENTITY}" "build/Mac7zip-$(VERSION).dmg"; \
		codesign --verify --verbose=2 "build/Mac7zip-$(VERSION).dmg"; \
	fi

# Run from source (uses Vendor/7zz).
run:
	swift run Mac7zip

# Re-download the official 7-Zip macOS engine into Vendor/.
engine:
	Scripts/fetch_engine.sh

# Regenerate Resources/AppIcon.icns from the official 7-Zip program icon.
icon:
	swift Scripts/make_icon.swift Resources/7-Zip-Icon.svg Resources/AppIcon.icns

clean:
	rm -rf .build build
