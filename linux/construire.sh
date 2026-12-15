#!/usr/bin/env bash
# Assemble l'archive Linux (x86_64). À lancer sur Ubuntu 24.04, client déjà patché.
#
#   linux/construire.sh <flash_player_sa_linux.x86_64.tar.gz> <version>
#
# Le lecteur demande GTK 2, que les distributions récentes ne fournissent plus (Ubuntu 26.04 par exemple) :
# GTK 2 et NSS sont donc livrés avec le client.
set -euo pipefail
lecteur=$(readlink -f "$1") version=$2
cd "$(dirname "$0")/.."
nom="Emu129-Client-Linux-$version"
sortie="$PWD/dist/$nom"
travail=$(mktemp -d)
trap 'rm -rf "$travail"' EXIT

mkdir -p "$sortie/lib"
cp -R client "$sortie/client"
rm -f "$sortie/client/"{Dofus.exe,dofus.dll,Dofus.html}
tar -xzf "$lecteur" -C "$travail"
perl outils/projecteur.pl "$travail/flashplayer" "$sortie/client/loader.swf" "$sortie/client/dofus-emu129"

mkdir "$travail/paquets" "$travail/racine"
(cd "$travail/paquets" && apt-get download libgtk2.0-0t64 libnss3 libnspr4)
for paquet in "$travail/paquets/"*.deb; do dpkg -x "$paquet" "$travail/racine"; done
find "$travail/racine/usr/lib" -regextype posix-extended \
  -regex '.*/lib(gtk-x11|gdk-x11|nss|nspr|smime|ssl|plc|plds|softokn|freebl)[^/]*\.so[^/]*' -exec cp -a {} "$sortie/lib/" \;
mkdir "$sortie/lib/licences"
for paquet in libgtk2.0-0t64 libnss3 libnspr4; do
  cp -L "$travail/racine/usr/share/doc/$paquet/copyright" "$sortie/lib/licences/$paquet.txt"
done

cp linux/lancer.sh "$sortie/"
chmod +x "$sortie/lancer.sh" "$sortie/client/dofus-emu129"
tar -czf "dist/$nom.tar.gz" -C dist --owner=0 --group=0 "$nom"
