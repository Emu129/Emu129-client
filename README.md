# Client Dofus 1.29.1 pour Emu129

Client utilisé avec l'émulateur local Emu129, et son installateur Windows.

> **Ce dépôt doit rester privé.** `client/` contient des fichiers appartenant à Ankama.
> L'installateur les contient aussi : ne le redistribue pas.

## Contenu

- `client/` : client 1.29.1, avec la configuration **Local** (`127.0.0.1:450`) et 85 cartes de fin 2009 ajoutées.
- `patches/` : modifications des SWF, sous forme de scripts.
- `installer/emu129-client.iss` : script Inno Setup de l'installateur.
- `.github/workflows/installer.yml` : construction, test et publication.

## Installer

Connecté à GitHub, télécharge `Emu129-Client-Setup-<version>.exe` depuis la page Releases et lance-le.
Il contient tout le client : pas de jeton, pas de téléchargement supplémentaire, pas de droits administrateur.
L'exécutable n'est pas signé, Windows SmartScreen peut donc afficher un avertissement.

Démarre ensuite le serveur, puis le raccourci « Dofus Emu129 », et choisis la configuration **Local**.

Le serveur aligne ses cartes sur celles du client : `emu.world.client-maps` (`run\application.yml`)
doit désigner le dossier `data\maps` du client réellement lancé.

## Modifications des SWF

Un SWF est un binaire : Git ne montre rien de ce qui y change. Les SWF de `client/` restent donc ceux d'origine,
et chaque modification est un script lisible dans `patches/`. La CI les applique avant de construire l'installateur.

| Patch | Fichier | Effet |
|---|---|---|
| `core-stats-en-un-paquet.pl` | `modules/core.swf` | La fenêtre « Stats » envoie tous les points en un paquet, `AB<caractéristique>\|<points>`, au lieu d'un paquet par cran. Demande un serveur Emu129 qui connaît cette variante. |

Pour modifier un client installé, jeu fermé (l'original est gardé à côté, en `.origine`) :

```
perl patches/appliquer.pl "C:\chemin\du\client"
```

Perl est fourni avec Git pour Windows (Git Bash).

Pour ajouter un patch, crée un fichier `.pl` dans `patches/`. Il renvoie le `fichier` visé, le `md5` de l'original
et une fonction `modifier`, qui reçoit le SWF décompressé et le rend modifié, à taille égale.

## Publier une version

```
git tag v1.0.0
git push origin v1.0.0
```
