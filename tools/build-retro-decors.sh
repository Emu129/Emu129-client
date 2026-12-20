#!/bin/bash
# Fabrique les décors HD (clips/gfx/g*.swf, o*.swf) à partir de ceux de Dofus Retro 1.50.2 (EMU129-54).
# Les décors animés listés dans tools/retro-decors-keep-ours.json gardent notre version : le Retro les a
# refaits pour 60 images/s et ils tourneraient 1,5 à 4,5 fois trop lentement dans notre client.
# Usage : tools/build-retro-decors.sh <clips/gfx du Retro> <clips/gfx du 1.29, avant EMU129-54> <sortie>
set -euo pipefail
retro=$1; ours=$2; out=$3
here=$(cd "$(dirname "$0")" && pwd)
ffdec="java -jar $here/../dist/ffdec/ffdec-cli.jar"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$out"
for f in g1 g2 o1 o2 o3 o4 o5 o6 o7 o8 o9 o10 o11; do
  keep=$(python3 -I -c "import json,sys;print(' '.join(json.load(open(sys.argv[1])).get(sys.argv[2],[])))" "$here/retro-decors-keep-ours.json" "$f.swf")
  if [ -z "$keep" ] || [ "$f" = g2 ]; then
    # g2 : le seul décor listé (636) n'existe pas chez nous, on garde celui du Retro
    cp "$retro/$f.swf" "$out/$f.swf"; continue
  fi
  $ffdec -swf2xml "$ours/$f.swf" "$work/ours.xml" >/dev/null
  $ffdec -swf2xml "$retro/$f.swf" "$work/retro.xml" >/dev/null
  python3 -I "$here/transplant-decor-symbols.py" "$work/ours.xml" "$work/retro.xml" "$work/mix.xml" $keep
  $ffdec -xml2swf "$work/mix.xml" "$out/$f.swf" >/dev/null
done
