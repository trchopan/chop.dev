#!/usr/bin/env bash

set -euo pipefail

# Keep generated dependencies reproducible. The versions are pinned to the
# following upstream commits rather than downloading a moving branch.
REVEALJS_VERSION="5.2.1"
REVEALJS_COMMIT="25e52e26af09933a98afb24cfdd3574e9055034d"
REVEALJS_SHA256="32e0a766f0d4852fcada7582d9c058d92f931afbb80cbd5ab016008e4d21d40b"
# Upstream's Hugo 0.172.3 compatibility commit, ahead of Blowfish v3.12.0.
BLOWFISH_COMMIT="91d8864ffc0d0e4b92027d6c9da6d696f4ad5033"
BLOWFISH_SHA256="5a0a0caf2b9a46ec09d6ed8f4ccd3e85df90857e940e7b15d3b13c4b4e30cf78"

REVEALJS_DEST="static/revealjs"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

curl --fail --silent --show-error --location --retry 3 \
  --connect-timeout 10 --max-time 120 \
  "https://github.com/hakimel/reveal.js/archive/${REVEALJS_COMMIT}.zip" \
  --output "$TEMP_DIR/revealjs.zip"
echo "${REVEALJS_SHA256}  ${TEMP_DIR}/revealjs.zip" | shasum -a 256 --check --status
unzip -q "$TEMP_DIR/revealjs.zip" -d "$TEMP_DIR/revealjs"

rm -rf "$REVEALJS_DEST"
mkdir -p "$REVEALJS_DEST"
cp -R "$TEMP_DIR/revealjs/reveal.js-${REVEALJS_COMMIT}/dist" "$REVEALJS_DEST/"
cp -R "$TEMP_DIR/revealjs/reveal.js-${REVEALJS_COMMIT}/plugin" "$REVEALJS_DEST/"

curl --fail --silent --show-error --location --retry 3 \
  --connect-timeout 10 --max-time 120 \
  "https://github.com/nunocoracao/blowfish/archive/${BLOWFISH_COMMIT}.zip" \
  --output "$TEMP_DIR/blowfish.zip"
echo "${BLOWFISH_SHA256}  ${TEMP_DIR}/blowfish.zip" | shasum -a 256 --check --status
unzip -q "$TEMP_DIR/blowfish.zip" -d "$TEMP_DIR/blowfish"

BLOWFISH_SOURCE="$TEMP_DIR/blowfish/blowfish-${BLOWFISH_COMMIT}"
# Drop this patch once the pinned theme uses Hugo's metadata accessors.
patch -s -d "$BLOWFISH_SOURCE" -p1 < scripts/blowfish-hugo.patch

rm -rf themes/blowfish
mkdir -p themes
mv "$BLOWFISH_SOURCE" themes/blowfish

printf 'Prepared reveal.js %s and Blowfish %s\n' "$REVEALJS_VERSION" "$BLOWFISH_COMMIT"
