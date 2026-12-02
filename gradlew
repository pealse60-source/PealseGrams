#!/usr/bin/env bash
# PealseGram self-bootstrap Gradle launcher.
# This launcher downloads a pinned official Gradle distribution and verifies
# its SHA-256 before execution. It is not the upstream gradle-wrapper.jar.
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROPERTIES="$ROOT_DIR/gradle/wrapper/gradle-wrapper.properties"
[[ -s "$PROPERTIES" ]] || { echo "Missing $PROPERTIES" >&2; exit 2; }

property() {
  local key="$1"
  sed -n "s/^${key}=//p" "$PROPERTIES" | head -n 1 | sed 's/\\:/:/g'
}

DIST_URL="$(property distributionUrl)"
DIST_SHA="$(property distributionSha256Sum)"
[[ "$DIST_URL" == https://services.gradle.org/distributions/gradle-*-bin.zip ]] || {
  echo "Refusing unexpected Gradle distribution URL: $DIST_URL" >&2; exit 3;
}
[[ "$DIST_SHA" =~ ^[0-9a-f]{64}$ ]] || { echo "Invalid Gradle distribution SHA-256" >&2; exit 4; }

DIST_FILE="${DIST_URL##*/}"
DIST_NAME="${DIST_FILE%.zip}"
GRADLE_USER_HOME="${GRADLE_USER_HOME:-$HOME/.gradle}"
INSTALL_ROOT="$GRADLE_USER_HOME/wrapper/dists/pealsegram/$DIST_NAME"
GRADLE_HOME="$INSTALL_ROOT/$DIST_NAME"
ZIP_PATH="$INSTALL_ROOT/$DIST_FILE"

if [[ ! -x "$GRADLE_HOME/bin/gradle" ]]; then
  mkdir -p "$INSTALL_ROOT"
  if [[ ! -s "$ZIP_PATH" ]]; then
    TMP_PATH="$ZIP_PATH.part"
    rm -f "$TMP_PATH"
    if command -v curl >/dev/null 2>&1; then
      curl --fail --location --retry 3 --connect-timeout 20 "$DIST_URL" --output "$TMP_PATH"
    elif command -v wget >/dev/null 2>&1; then
      wget --tries=3 --timeout=20 -O "$TMP_PATH" "$DIST_URL"
    else
      echo "curl or wget is required to download Gradle." >&2; exit 5
    fi
    mv "$TMP_PATH" "$ZIP_PATH"
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL_SHA="$(sha256sum "$ZIP_PATH" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    ACTUAL_SHA="$(shasum -a 256 "$ZIP_PATH" | awk '{print $1}')"
  else
    echo "sha256sum or shasum is required to verify Gradle." >&2; exit 6
  fi
  if [[ "$ACTUAL_SHA" != "$DIST_SHA" ]]; then
    rm -f "$ZIP_PATH"
    echo "Gradle checksum mismatch: expected $DIST_SHA, got $ACTUAL_SHA" >&2
    exit 7
  fi
  command -v unzip >/dev/null 2>&1 || { echo "unzip is required to unpack Gradle." >&2; exit 8; }
  unzip -q -o "$ZIP_PATH" -d "$INSTALL_ROOT"
fi

[[ -x "$GRADLE_HOME/bin/gradle" ]] || { echo "Gradle installation is incomplete: $GRADLE_HOME" >&2; exit 9; }
exec "$GRADLE_HOME/bin/gradle" -p "$ROOT_DIR" "$@"
