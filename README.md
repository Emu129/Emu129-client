# Client Dofus 1.29.1 pour Emu129

Client utilisé avec l'émulateur local Emu129, et son installateur Windows.

> **Ce dépôt doit rester privé.** `client/` contient des fichiers appartenant à Ankama.
> L'installateur les contient aussi : ne le redistribue pas.

## Contenu

- `client/` : client 1.29.1, avec la configuration **Local** (`127.0.0.1:450`) et 85 cartes de fin 2009 ajoutées.
- `installer/emu129-client.iss` : script Inno Setup de l'installateur.
- `.github/workflows/installer.yml` : construction, test et publication.

## Installer

Connecté à GitHub, télécharge `Emu129-Client-Setup-<version>.exe` depuis la page Releases et lance-le.
Il contient tout le client : pas de jeton, pas de téléchargement supplémentaire, pas de droits administrateur.
L'exécutable n'est pas signé, Windows SmartScreen peut donc afficher un avertissement.

Démarre ensuite le serveur, puis le raccourci « Dofus Emu129 », et choisis la configuration **Local**.

Le serveur aligne ses cartes sur celles du client : `emu.world.client-maps` (`run\application.yml`)
doit désigner le dossier `data\maps` du client réellement lancé.

## Modifications du client

`client/modules/core.swf` : la fenêtre « Stats » envoie tous les points en un seul paquet, `AB<caractéristique>|<points>`,
au lieu d'un `AB<caractéristique>` par cran toutes les 200 ms. Il faut un serveur Emu129 qui connaît cette variante.
Le fichier est obtenu par `perl tools/patch-bonusstats.pl <origine> <sortie>` à partir de l'original (commit `f6fef290`),
que l'on retrouve avec `git show f6fef290:client/modules/core.swf > core-origine.swf`.

## Publier une version

```
git tag v1.0.0
git push origin v1.0.0
```
