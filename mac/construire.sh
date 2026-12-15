#!/usr/bin/env bash
# Assemble « Dofus Emu129 (Flash).app » et son .dmg. À lancer sur un Mac, client déjà patché.
#
#   mac/construire.sh <flashplayer_32_sa.dmg> <version>
set -euo pipefail
lecteur=$1 version=$2
cd "$(dirname "$0")/.."
app="dist/Dofus Emu129 (Flash).app"

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" dist/montage
cp mac/Info.plist "$app/Contents/"
plutil -replace CFBundleShortVersionString -string "$version" "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$version" "$app/Contents/Info.plist"
cp mac/lanceur "$app/Contents/MacOS/"
chmod +x "$app/Contents/MacOS/lanceur"
cp -R client "$app/Contents/Resources/client"
rm -f "$app/Contents/Resources/client/"{Dofus.exe,dofus.dll,Dofus.html}

hdiutil attach "$lecteur" -nobrowse -readonly -mountpoint dist/montage
cp -R "dist/montage/Flash Player.app" "$app/Contents/Resources/"
hdiutil detach dist/montage
# Vérifie que c'est bien le lecteur signé par Adobe, et qu'il n'a pas été abîmé par la copie.
codesign --verify --deep --strict -R='anchor apple generic and certificate leaf[subject.OU] = "JQ525L2MZD"' "$app/Contents/Resources/Flash Player.app"

codesign --force --sign - "$app"
mkdir dist/dmg
cp -R "$app" dist/dmg/
ln -s /Applications dist/dmg/Applications
hdiutil create -volname "Dofus Emu129 (Flash)" -srcfolder dist/dmg -format UDZO -ov "dist/Emu129-Client-Mac-$version.dmg"
rm -rf dist/dmg
