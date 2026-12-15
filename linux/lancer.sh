#!/bin/sh
# Lance le client avec le lecteur Flash d'Adobe.
dossier=$(dirname "$(readlink -f "$0")")
cd "$dossier/client" || exit 1
export LD_LIBRARY_PATH="$dossier/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
manquantes=$(ldd ./dofus-emu129 | awk '/not found/ { print $1 }')
if [ -n "$manquantes" ]; then
  echo "Bibliothèques manquantes, à installer avec le gestionnaire de paquets de ta distribution :" >&2
  echo "$manquantes" >&2
  exit 1
fi
exec ./dofus-emu129 "$@"
