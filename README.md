# Client Dofus 1.29.1 pour Emu129

Client utilisé avec l'émulateur local Emu129, et ses versions Windows, Mac et Linux avec le lecteur Flash 32 d'Adobe.

> **Ce dépôt doit rester privé.** `client/` contient des fichiers appartenant à Ankama.
> Les versions publiées les contiennent aussi : ne les redistribue pas.

## Contenu

- `client/` : client 1.29.1, avec le serveur **Perso**, **Local** (`127.0.0.1:450`) et 85 cartes de fin 2009 ajoutées.
- `patches/` : modifications des SWF, sous forme de scripts.
- `icons/` : œuf Dofus, l'icône de `Dofus.exe` en grand format, tirée de `client/clips/items/23/2.swf`.
- `installer/`, `mac/`, `linux/` : assemblage de chaque version.
- `adobe.env` : lecteur Flash téléchargé par la CI, avec ses empreintes.
- `.github/workflows/build.yml` : construction, test et publication.

## Installer

Connecté à GitHub, télécharge la version voulue depuis la page Releases. Chacune contient tout le client.

- **Windows** : lance `Emu129-Client-Setup-<version>.exe`, sans droits administrateur. Il n'est pas signé,
  SmartScreen peut avertir.
- **Mac** : ouvre `Emu129-Client-Mac-<version>.dmg` et glisse l'application dans Applications. Elle n'est pas signée
  par Apple : au premier lancement, autorise-la dans Réglages Système, Confidentialité et sécurité, « Ouvrir quand même ».
  Le lecteur d'Adobe est un programme Intel : une puce M a besoin de Rosetta 2 (`softwareupdate --install-rosetta`).
- **Linux** (x86_64) : extrais `Emu129-Client-Linux-<version>.tar.gz` et lance `./launch.sh`.

Démarre d'abord le serveur, puis le client, et choisis **Perso**, puis **Local**. Ce choix vise `127.0.0.1` :
le serveur doit tourner sur la même machine.

Adobe ne corrige plus Flash Player depuis fin 2020 : n'ouvre avec ce lecteur que ce client.

Le serveur aligne ses cartes sur celles du client : `emu.world.client-maps` (`run\application.yml`)
doit désigner le dossier `data\maps` du client réellement lancé.

## Viser un serveur maison

Pour jouer sur un serveur qui tourne sur une autre machine, crée la variable `SERVER_ADDRESS` dans ce dépôt :
Settings, Secrets and variables, Actions, onglet Variables. Valeur : l'adresse IPv4 fixe de cette machine, par exemple
`192.168.1.50`. Les versions publiées ensuite proposent deux serveurs dans **Perso** : **En ligne** (cette adresse) et **Local**.
Les ports attendus sont 450, 5555 et 8080.

## Modifications des SWF

Un SWF est un binaire : Git ne montre rien de ce qui y change. Les SWF de `client/` restent donc ceux d'origine,
et chaque modification est un script lisible dans `patches/`. La CI les applique avant de construire l'installateur.

| Patch | Fichier | Effet |
|---|---|---|
| `core-stats-single-packet.pl` | `modules/core.swf` | La fenêtre « Stats » envoie tous les points en un paquet, `AB<caractéristique>\|<points>`, au lieu d'un paquet par cran. Demande un serveur Emu129 qui connaît cette variante. |
| `loader-admin-selectors.pl` | `loader.swf` | Panel admin (Maj + clic) : les sélecteurs d'objets et de monstres restent ouverts après « Sélectionner », pour enchaîner les choix. Chaque choix relance la commande de l'entrée du menu qui a ouvert le sélecteur. « Annuler » ferme sans rien envoyer (avant, il envoyait aussi l'objet sélectionné). |
| `loader-french.pl` | `loader.swf` | Le jeu est toujours en français, même sur un appareil dans une autre langue. Les drapeaux de l'écran de connexion n'ont plus d'effet. |

Pour modifier un client installé, jeu fermé (l'original est gardé à côté, en `.orig`) :

```
perl patches/apply.pl "C:\chemin\du\client"
```

Perl est fourni avec Git pour Windows (Git Bash).

Pour ajouter un patch, crée un fichier `.pl` dans `patches/`. Il renvoie le `file` visé, le `md5` de l'original
et une fonction `apply`, qui reçoit le SWF décompressé et le rend modifié, à taille égale.

## Publier une version

```
git tag v1.1.0
git push origin v1.1.0
```
