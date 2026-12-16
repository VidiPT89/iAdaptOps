#!/bin/sh
# Build phase: adds the URL scheme Google Sign-In comes back on to the built
# Info.plist, read from GoogleService-Info.plist (REVERSED_CLIENT_ID) so it
# never goes stale.
set -eu
CONFIG="$SRCROOT/iAdaptOps/Config/GoogleService-Info.plist"
PLIST="$TARGET_BUILD_DIR/$INFOPLIST_PATH"
BUDDY=/usr/libexec/PlistBuddy

[ -f "$CONFIG" ] || { echo "warning: GoogleService-Info.plist missing, sign-in URL scheme not registered"; exit 0; }
REVERSED=$($BUDDY -c "Print :REVERSED_CLIENT_ID" "$CONFIG" 2>/dev/null || true)
[ -n "$REVERSED" ] || { echo "warning: Google sign-in is not enabled in GoogleService-Info.plist"; exit 0; }

$BUDDY -c "Delete :CFBundleURLTypes" "$PLIST" 2>/dev/null || true
$BUDDY -c "Add :CFBundleURLTypes array" "$PLIST"
$BUDDY -c "Add :CFBundleURLTypes:0 dict" "$PLIST"
$BUDDY -c "Add :CFBundleURLTypes:0:CFBundleURLName string SignIn" "$PLIST"
$BUDDY -c "Add :CFBundleURLTypes:0:CFBundleURLSchemes array" "$PLIST"
$BUDDY -c "Add :CFBundleURLTypes:0:CFBundleURLSchemes:0 string $REVERSED" "$PLIST"
