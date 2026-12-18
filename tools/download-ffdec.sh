#!/usr/bin/env bash
# Télécharge la version de JPEXS FFDec fixée dans ffdec.env, vérifie son empreinte et l'extrait dans dist/ffdec.
# patches/apply.pl l'y trouve ensuite (dist/ffdec/ffdec-cli.jar). Demande Java 8 ou plus pour s'exécuter.
#
#   tools/download-ffdec.sh
set -euo pipefail
cd "$(dirname "$0")/.."
source ffdec.env
[ -f dist/ffdec/ffdec-cli.jar ] && [ "$(cat dist/ffdec/version 2>/dev/null)" = "$FFDEC_VERSION" ] && exit 0
rm -rf dist/ffdec && mkdir -p dist/ffdec
archive="dist/$FFDEC_ZIP"
curl -fsSL --retry 3 -o "$archive" \
  "https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version$FFDEC_VERSION/$FFDEC_ZIP"
actual=$(openssl dgst -sha256 -r "$archive" | cut -d' ' -f1)
[ "$actual" = "$FFDEC_SHA256" ] || { echo "Unexpected FFDec checksum: $actual" >&2; exit 1; }
# Git Bash, sous Windows, n'a pas unzip : jar (fourni avec Java) sait aussi extraire une archive zip.
if command -v unzip >/dev/null; then unzip -q "$archive" -d dist/ffdec
else (cd dist/ffdec && jar xf "../$FFDEC_ZIP"); fi
rm "$archive"
echo "$FFDEC_VERSION" > dist/ffdec/version
