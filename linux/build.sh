#!/usr/bin/env bash
# Assemble l'archive Linux (x86_64). À lancer sur Ubuntu 24.04, client déjà patché.
#
#   linux/build.sh <flash_player_sa_linux.x86_64.tar.gz> <version>
#
# Le lecteur demande GTK 2, que les distributions récentes ne fournissent plus (Ubuntu 26.04 par exemple) :
# GTK 2 et NSS sont donc livrés avec le client.
set -euo pipefail
player=$(readlink -f "$1") version=$2
cd "$(dirname "$0")/.."
name="Emu129-Client-Linux-$version"
output="$PWD/dist/$name"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$output/lib"
cp -R client "$output/client"
rm -f "$output/client/"{Dofus.exe,dofus.dll,Dofus.html}
tar -xzf "$player" -C "$work"
perl tools/projector.pl "$work/flashplayer" "$output/client/loader.swf" "$output/client/dofus-emu129"

mkdir "$work/packages" "$work/root"
(cd "$work/packages" && apt-get download libgtk2.0-0t64 libnss3 libnspr4)
for package in "$work/packages/"*.deb; do dpkg -x "$package" "$work/root"; done
find "$work/root/usr/lib" -regextype posix-extended \
  -regex '.*/lib(gtk-x11|gdk-x11|nss|nspr|smime|ssl|plc|plds|softokn|freebl)[^/]*\.so[^/]*' -exec cp -a {} "$output/lib/" \;
mkdir "$output/lib/licenses"
for package in libgtk2.0-0t64 libnss3 libnspr4; do
  cp -L "$work/root/usr/share/doc/$package/copyright" "$output/lib/licenses/$package.txt"
done

cp linux/launch.sh "$output/"
chmod +x "$output/launch.sh" "$output/client/dofus-emu129"
tar -czf "dist/$name.tar.gz" -C dist --owner=0 --group=0 "$name"
