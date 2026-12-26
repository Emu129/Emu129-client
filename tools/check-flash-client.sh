#!/usr/bin/env bash
# Essaie le client patché dans le lecteur Flash d'Adobe, sans serveur de jeu : il doit atteindre l'écran de connexion,
# et le clic droit y ouvrir le menu du client.
#
#   bash tools/check-flash-client.sh <lecteur> <dossier du client> <dossier des textes> <dossier des captures>
#
# Le dossier des textes, écrit par CompileLang.java, est servi au client à la place du serveur : le config.xml du client
# est modifié, donc à lancer sur une copie. Il faut Python 3, Xvfb, xdotool et ImageMagick.
set -euo pipefail

player=$(realpath "$1") client=$(realpath "$2")
mkdir -p "$4"
texts=$(realpath "$3") shots=$(realpath "$4")
PORT=8129
export DISPLAY=:9 HOME
HOME=$(mktemp -d)

# Un SWF ouvert comme simple fichier n'a droit au réseau que si le lecteur le sait de confiance, et le client refuse
# de démarrer sans ce droit.
trust="$HOME/.macromedia/Flash_Player/#Security/FlashPlayerTrust"
mkdir -p "$trust"
echo "$client" > "$trust/emu129.cfg"

sed -i "s#http://127.0.0.1:8080/dofus/#http://127.0.0.1:$PORT/#" "$client/config.xml"
grep -q "http://127.0.0.1:$PORT/" "$client/config.xml"
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$texts" >/dev/null 2>&1 &
web_pid=$!
Xvfb "$DISPLAY" -screen 0 1024x768x24 >/dev/null 2>&1 &
display_pid=$!
trap 'kill $player_pid $web_pid $display_pid 2>/dev/null || true' EXIT
player_pid=
sleep 2

start_client() {
  "$player" "file://$client/loader.swf" > "$shots/player.log" 2>&1 &
  player_pid=$!
  # La fenêtre s'ouvre à 192,124 ; la scène du jeu commence à 192,178.
  wait_color "choice of the server" 60 840 341 ff6100
  click 761 252
  sleep 0.5
  click 872 340
}

capture() { import -window root "$shots/$1.png"; }
click() { xdotool mousemove "$1" "$2" sleep 0.4 click "${3:-1}"; }

# Même couleur, à peu de chose près : le rendu varie un peu d'une machine à l'autre
same_color() {
  local shift difference
  for shift in 16 8 0; do
    difference=$(((0x$1 >> shift & 255) - (0x$2 >> shift & 255)))
    [ "${difference#-}" -le 24 ] || return 1
  done
}

# Attend une couleur en un point de l'écran :  wait_color <étape> <secondes> <x> <y> <rrvvbb>
wait_color() {
  local step=$1 deadline=$((SECONDS + $2)) color
  while true; do
    kill -0 "$player_pid" || { echo "::error::The player stopped before: $step"; exit 1; }
    color=$(import -window root -crop "1x1+$3+$4" -depth 8 txt:- | grep -oiE '#[0-9a-f]{6}' | head -1 | tr -d '#')
    if same_color "$color" "$5"; then
      echo "ok: $step"
      return
    fi
    if [ $SECONDS -ge $deadline ]; then
      capture failure
      echo "::error::Not reached: $step (color $color at $3,$4 instead of $5)"
      exit 1
    fi
    sleep 0.5
  done
}

# Au premier lancement, le lecteur demande s'il peut garder les données du jeu (options, cache), écran assombri. Une fois
# la réponse donnée, il n'avance plus : on le relance, la réponse est retenue.
start_client
wait_color "question about the local storage" 90 740 490 b3b3b3
sleep 2
click 545 507
wait_color "answer to the question" 10 740 490 ffffff
kill "$player_pid"

start_client
wait_color "login screen" 90 740 490 ffffff
capture login
click 700 480 3
wait_color "client menu opened by the right click" 10 841 502 514a3c
capture right-click
