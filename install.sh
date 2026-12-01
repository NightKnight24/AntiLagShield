#!/bin/sh
set -e

if [ "$(uname -s)" != "Darwin" ]; then
    echo "Error: Anti-Lag Shield requires iOS or iPadOS." >&2
    exit 1
fi

DEB_NAME="com.nightknight.antilagshield_1.0.0_iphoneos-arm64.deb"
BASE_URL="https://raw.githubusercontent.com/NightKnight24/AntiLagShield/main/dist"
DEB_URL="${BASE_URL}/${DEB_NAME}"
SUMS_URL="${BASE_URL}/SHA256SUMS.txt"
EXPECTED_SHA256="78152cf508196cd3ad91a0a7c6759d716fbed5ec6ebf13c94f4785a60927386a"
TMP_DEB="/tmp/${DEB_NAME}"
TMP_SUMS="/tmp/antilagshield_SHA256SUMS.txt"

echo "Downloading ${DEB_NAME}..."
rm -f "$TMP_DEB" "$TMP_SUMS"

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$DEB_URL" -o "$TMP_DEB"
    curl -fsSL "$SUMS_URL" -o "$TMP_SUMS"
elif command -v wget >/dev/null 2>&1; then
    wget -q "$DEB_URL" -O "$TMP_DEB"
    wget -q "$SUMS_URL" -O "$TMP_SUMS"
else
    echo "Error: curl or wget is required." >&2
    exit 1
fi

if [ ! -s "$TMP_DEB" ]; then
    echo "Error: Downloaded package is empty." >&2
    rm -f "$TMP_DEB" "$TMP_SUMS"
    exit 1
fi

if command -v shasum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(shasum -a 256 "$TMP_DEB" | awk '{print $1}')"
elif command -v sha256sum >/dev/null 2>&1; then
    ACTUAL_SHA256="$(sha256sum "$TMP_DEB" | awk '{print $1}')"
else
    echo "Error: shasum or sha256sum is required to verify package integrity." >&2
    rm -f "$TMP_DEB" "$TMP_SUMS"
    exit 1
fi

REMOTE_SHA256="$(awk -v name="$DEB_NAME" '$2 == name {print $1; exit}' "$TMP_SUMS")"
rm -f "$TMP_SUMS"

if [ -z "$REMOTE_SHA256" ] || [ "$REMOTE_SHA256" != "$EXPECTED_SHA256" ]; then
    echo "Error: SHA256SUMS.txt mismatch (expected ${EXPECTED_SHA256}, got ${REMOTE_SHA256:-missing})." >&2
    rm -f "$TMP_DEB"
    exit 1
fi

if [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
    echo "Error: SHA-256 verification failed for ${DEB_NAME}." >&2
    echo "  Expected: ${EXPECTED_SHA256}" >&2
    echo "  Actual:   ${ACTUAL_SHA256}" >&2
    rm -f "$TMP_DEB"
    exit 1
fi
echo "Verified SHA-256: ${ACTUAL_SHA256}"

echo "Installing ${DEB_NAME}..."
if [ "$(id -u)" -eq 0 ]; then
    dpkg -i "$TMP_DEB"
elif command -v sudo >/dev/null 2>&1; then
    sudo dpkg -i "$TMP_DEB"
else
    echo "Error: Run as root or with sudo to install Debian packages." >&2
    rm -f "$TMP_DEB"
    exit 1
fi

rm -f "$TMP_DEB"
echo "Anti-Lag Shield v1.0.0 installed. Run 'sbreload' to activate Control Center and Notification Center hooks."
