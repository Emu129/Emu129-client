#!/bin/sh
# Lance le client avec le lecteur Flash d'Adobe.
here=$(dirname "$(readlink -f "$0")")
cd "$here/client" || exit 1
export LD_LIBRARY_PATH="$here/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
missing=$(ldd ./dofus-emu129 | awk '/not found/ { print $1 }')
if [ -n "$missing" ]; then
  echo "Missing libraries, install them with the package manager of your distribution:" >&2
  echo "$missing" >&2
  exit 1
fi
exec ./dofus-emu129 "$@"
