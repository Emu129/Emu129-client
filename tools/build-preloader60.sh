#!/bin/bash
# Construit client/preloader60.swf (EMU129-55) : film vide à 60 images/s, de la taille de loader.swf,
# dont l'image 1 exécute tools/preloader60/scripts/frame_1/DoAction.as (compilé par FFDec).
set -euo pipefail
cd "$(dirname "$0")/.."
ffdec="${FFDEC_JAR:-dist/ffdec/ffdec-cli.jar}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python3 tools/preloader60/make-base-swf.py client/loader.swf "$work/base.swf"
java -jar "$ffdec" -importScript "$work/base.swf" client/preloader60.swf tools/preloader60/scripts
