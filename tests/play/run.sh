#!/usr/bin/env bash
# Joue tests/play/journey.mjs, reconnect.mjs et widescreen.mjs : un vrai serveur Emu129 neuf, la vraie page du client Ruffle, un navigateur sans écran.
#
#   tests/play/run.sh <Emu129 (jar construit)> <Emu129-client-ruffle (dist/client et dist/ruffle prêts)> <dossier des captures>
#
# Demande Java 25, Node et Playwright avec son Chromium (npm install dans tests/play). Ports pris : 1450, 5555, 8000, 8080.
set -euo pipefail
[ $# -eq 3 ] || { echo "usage: $0 <Emu129> <Emu129-client-ruffle> <output directory>" >&2; exit 1; }
login_port=1450    # le port 450 du jeu demande d'être administrateur
here=$(cd "$(dirname "$0")" && pwd)
server=$(cd "$1" && pwd) ruffle=$(cd "$2" && pwd)
mkdir -p "$3"
output=$(cd "$3" && pwd)
work=$(mktemp -d)
pids=()
stop() {
  [ ${#pids[@]} -eq 0 ] || { kill "${pids[@]}" 2>/dev/null; wait "${pids[@]}" 2>/dev/null; } || true
  rm -rf "$work"
}
trap stop EXIT

mkdir "$work/site" "$work/server"
ln -s "$ruffle/dist/client" "$ruffle/dist/ruffle" "$work/site/"
cp "$ruffle"/web/{index.html,chat.js,chat.css} "$work/site/"
javac -d "$work/classes" "$ruffle"/web/*.java

# Lancé dans un dossier vide : la base est neuve, avec le seul compte admin (maître du jeu).
(cd "$work/server" && exec java -jar "$server/emu-bootstrap/target/emu129.jar" \
  --emu.lang.directory="$server" --emu.world.client-maps="$ruffle/dist/client/data/maps" \
  --emu.login.port="$login_port") > "$output/server.log" 2>&1 &
pids+=($!)
EMU_HOST=127.0.0.1 EMU_LOGIN_PORT=$login_port java -cp "$work/classes" web.WebServer "$work/site" > "$output/web.log" 2>&1 &
pids+=($!)

for port in $login_port 5555 8000 8080; do
  for ((i = 0; ; i++)); do
    (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && break
    kill -0 "${pids[@]}" 2>/dev/null && [ "$i" -lt 120 ] || { tail -n 30 "$output"/*.log >&2; echo "Port $port never opened" >&2; exit 1; }
    sleep 1
  done
done
node "$here/journey.mjs" http://127.0.0.1:8000/ "$output"
mkdir -p "$output/reconnect"
node "$here/reconnect.mjs" http://127.0.0.1:8000/ http://127.0.0.1:8080 "$output/reconnect"
mkdir -p "$output/widescreen"
node "$here/widescreen.mjs" http://127.0.0.1:8000/ http://127.0.0.1:8080 "$output/widescreen"
