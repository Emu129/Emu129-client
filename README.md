# Client Dofus 1.29.1 pour Emu129

Client utilisé avec l'émulateur Emu129 : les fichiers d'origine et leurs modifications. Les joueurs le reçoivent par
[Emu129-client-ruffle](https://github.com/Emu129/Emu129-client-ruffle), dans le navigateur ou avec
l'[Uplauncher](https://github.com/Emu129/Emu129-Uplauncher).

> **Ce dépôt doit rester privé.** `client/` contient des fichiers appartenant à Ankama.
> Les versions encore présentes dans Releases les contiennent aussi : ne les redistribue pas.

## Contenu

- `client/` : client 1.29.1, avec le serveur **Perso**, **Local** (`127.0.0.1:450`) et 85 cartes de fin 2009 ajoutées.
- `client/menuadmin.xml` : panel admin (Maj + clic ou Ctrl + clic sur un personnage, Cmd + clic sur Mac dans le navigateur ; compte maître du jeu). Chaque entrée envoie une
  commande de la console du serveur Emu129.
- `patches/` : modifications des SWF, sous forme de scripts.
- `icons/` : œuf Dofus, l'icône de `Dofus.exe` en grand format, tirée de `client/clips/items/23/2.swf`.
- `adobe.env` : lecteur Flash téléchargé par la CI pour son essai, avec son empreinte.
- `tools/check-flash-client.sh` : essai du client dans ce lecteur, jusqu'à l'écran de connexion et au menu du clic droit.
- `.github/workflows/build.yml` : essai des patchs et du client sous Flash, puis construction d'Emu129-client-ruffle.

## Installer

Avec l'[Uplauncher](https://github.com/Emu129/Emu129-Uplauncher), à télécharger sur la page « Télécharger » du site. Il
propose Ruffle ou le lecteur Flash d'Adobe. Depuis EMU129-110, ce dépôt ne publie plus d'installateur : les anciens
restent dans Releases, avec le client de leur date.

Adobe ne corrige plus Flash Player depuis fin 2020 : n'ouvre avec ce lecteur que ce client.

Le serveur aligne ses cartes sur celles du client : `emu.world.client-maps` (`run\application.yml`)
doit désigner le dossier `data\maps` du client réellement lancé.

## Viser un serveur maison

`tools/home-server.pl` ajoute au client le serveur **En ligne**, à l'adresse donnée. Emu129-client-ruffle s'en sert avec sa
variable `SERVER_ADDRESS` (voir son README).

## Modifications des SWF

Un SWF est un binaire : Git ne montre rien de ce qui y change. Les SWF de `client/` restent donc ceux d'origine,
et chaque modification est lisible dans `patches/`. Emu129-client-ruffle les applique en construisant le jeu.
Il y en a deux sortes :

- les scripts `patches/*.pl`, qui réécrivent quelques octets de bytecode sur place, sans changer la taille ;
- les classes ActionScript 2 de `patches/sources/<fichier SWF>/__Packages/`, recompilées dans le SWF par
  [JPEXS FFDec](https://github.com/jindrapetrik/jpexs-decompiler) après les scripts. Chacune remplace la classe du
  même nom : c'est la classe décompilée, puis modifiée. Le premier commit de chaque classe est la version
  décompilée telle quelle, l'historique Git montre donc chaque changement en ActionScript.

| Patch | Fichier | Effet |
|---|---|---|
| `core-stats-single-packet.pl` | `modules/core.swf` | La fenêtre « Stats » envoie tous les points en un paquet, `AB<caractéristique>\|<points>`, au lieu d'un paquet par cran, puis se ferme une fois la fiche à jour : on revient à la fenêtre des caractéristiques. Demande un serveur Emu129 qui connaît cette variante. |
| `loader-french.pl` | `loader.swf` | Le jeu est toujours en français, même sur un appareil dans une autre langue. Les drapeaux de l'écran de connexion n'ont plus d'effet. |
| `sources/loader.swf/…/ItemSelector.as` | `loader.swf` | Panel admin (Maj + clic) : le sélecteur d'objets reste ouvert après « Sélectionner », pour enchaîner les choix. Il sert aussi de sélecteur de panoplies (`#itemset` dans `menuadmin.xml`), avec recherche par nom. « Annuler » ferme sans rien envoyer (avant, il envoyait aussi l'objet surligné). |
| `sources/loader.swf/…/MonsterAndLookSelector.as` | `loader.swf` | Le sélecteur de monstres et d'apparences reste ouvert après un choix. |
| `core-news-title.pl` | `modules/core.swf` | Le titre « News » de l'écran de connexion est placé comme dans Dofus Retro : centré verticalement avec une marge à gauche (il dépassait en haut, déjà dans Flash). |
| `sources/loader.swf/…/Label.as` | `loader.swf` | Un label d'une ligne a de la marge sous son texte : Ruffle coupait le bas des lettres quand le champ était plus bas que la ligne (« Niveau 1 » dans les sorts). Flash affiche la ligne de toute façon, rien n'y change. |
| `sources/loader.swf/…/DofusLoader.as`, `…/ChatConsoleParser.as` | `loader.swf` | Au démarrage et avec `/version`, le client affiche sa version Emu129 (`dev <commit>` hors publication) puis la version Dofus 1.29.1 et le build d'Ankama. `apply.pl` remplace `@CLIENT_VERSION@` par la variable `CLIENT_VERSION`. |
| `sources/loader.swf/…/DofusLoader.as` (liens d'aide) | `loader.swf` | Les messages d'erreur du démarrage renvoient à l'aide du site d'Alaxar (`https://dofus.rawz06.fr/wiki/clients/`) au lieu du support d'Ankama. Les autres liens et le nom du serveur (« Compte Alaxar ») viennent des fichiers lang du serveur (EMU129-91). |
| `sources/loader.swf/…/DofusLoader.as` (choix du serveur) | `loader.swf` | Jeu navigateur connecté avec la session du site : quand la page passe un compte et un jeton (`htmlLogin`, `htmlPassword`, lus d'origine par l'écran de connexion) et le serveur à viser (`htmlConfiguration`, `htmlServer`, par exemple `Perso` et `En ligne`), le loader choisit ce serveur sans afficher le choix, puis l'écran de connexion se valide tout seul. Sans ces paramètres (client de bureau, joueur non connecté sur le site), rien ne change. |
| `sources/loader.swf/…/AdminManager.as` | `loader.swf` | Gère `#itemset`. Chaque choix d'un sélecteur relance l'entrée du menu qui l'a ouvert, même si une autre a servi entre-temps (avant, seul le premier choix faisait quelque chose). |
| `sources/loader.swf/…/KeyManager.as`, `…/AskCustomShortcut.as` | `loader.swf` | Raccourcis des sorts sous Ruffle avec un clavier français : `&` `é` `"` `'` `(` `-` `è` pour les cases 1 à 7 de la barre, Ctrl + les mêmes touches pour les cases 8 à 14, `²` pour le corps-à-corps. Ruffle déduit le code de la touche du caractère tapé (`&` donnait le code du 7, `é` 233…) : avec le jeu de raccourcis « Clavier français - France », le code est retrouvé d'après le caractère. Sous Flash, rien ne change. |
| `sources/loader.swf/…/MouseShortcuts.as`, `…/DofusCore.as` | `loader.swf` | Placer un sort sur une case déjà prise échange les deux sorts (avant, l'autre sort quittait la barre), dans les onglets S1 et S2. Les sorts se déplacent avec le livre de sorts ouvert, ou Maj enfoncée. `core.swf` redéfinit au chargement les gestes de la barre : les nôtres s'écrivent `emuClick`, `emuDrop`… et `DofusCore.registerEmuClasses` les remet en place (EMU129-128). |
| `sources/loader.swf/…/MouseShortcuts.as`, `…/datacenter/InventoryShortcutItem.as`, `…/datacenter/LocalPlayer.as`, `…/aks/Items.as`, `…/DataProcessor.as`, `…/Inventory.as`, `…/Banner.as` | `loader.swf` | Barre d'objets de Dofus Retro 1.50.2 (EMU129-129) : tout objet du sac se glisse dans l'onglet « Obj. », équipement, consommable ou ressource. La case est un raccourci (modèle et effets) : l'objet reste dans le sac, sa quantité s'affiche, « Eq » s'il est porté, 0 s'il n'y en a plus. Double-clic ou touche : équiper, déséquiper, utiliser. Glisser un raccourci sur une autre case le déplace, dans le sac l'enlève. Messages `OrA`, `OrM`, `OrR` et textes `SHORTCUT_EQUIPPED`, `HELP_SHORTCUT_DBLCLICK_EQUIP` et `HELP_SHORTCUT_DBLCLICK_UNEQUIP` du serveur Emu129. |
| `sources/loader.swf/…/Gapi.as` | `loader.swf` | Glisser-déposer sous Ruffle : un sort, un objet posé sur une case (barre de sorts, inventaire…) y arrive. Flash prévient la case visée du relâchement grâce à `trackAsMenu`, que Ruffle ne gère pas sur un MovieClip : la case ne recevait jamais le dépôt. Au relâchement, le client cherche la case sous la souris (`_droptarget`) et lui envoie le dépôt, sauf si elle l'a déjà reçu (Flash). Un geste rapide (moins de 250 ms) arrive aussi, un objet refusé par la case est oublié au lieu d'être lâché à chaque clic, et une case recouverte par un autre clip sous Ruffle (masque du sac, bouton « Obj. » sur la dernière colonne de la barre) est trouvée d'après la souris (EMU129-128). |
| `sources/loader.swf/…/Item.as`, `…/DofusStylePackage.as` | `loader.swf` | Les objets d'apparat (`ce: true` dans la lang des objets, envoyée par le serveur Emu129) ont leur nom en mauve, comme dans Dofus Retro : fiche de l'objet, infobulle et listes. Mêmes couleurs que Retro (styles `Ceremonial…`). |
| `sources/loader.swf/…/Inventory.as` | `loader.swf` | Inventaire repris de Dofus Retro 1.50.2 : boutons de filtre sur deux rangées, aux positions de son `UI_Inventory`. Rangée 1 : Équipement, Divers, Ressources, (Favoris), Quête ; rangée 2 : (Âmes), Runes, (Cartes), Apparats, (Ensembles) ; les filtres entre parenthèses n'existent pas encore et leur place reste vide. « Rune de forgemagie » liste les runes (type 78), qui quittent Ressources ; « Objet d'apparat » liste les objets d'apparat, qui quittent Équipement. Icônes `FilterIcon10` et `FilterIcon11` extraites du `loader.swf` du Retro, textes de sa lang. Le filtre choisi est retenu à la réouverture. |
| `sources/loader.swf/…/Options.as`, `…/OptionsManager.as`, `client/clips/spells/icons/<style>/` | `loader.swf` | Icônes de sorts de Dofus Retro 1.50.2, avec son réglage « Icônes de sorts » (Options > Affichage, sous « Qualité Flash ») : « Par défaut », « Contrasté » ou « Classique (Noir et blanc) ». Chaque icône est la superposition Retro d'un fond, d'un cadre et d'un dessin recoloriés selon le style (`iconProperties` des sorts de la lang Retro), assemblée d'avance en un SWF par sort dans `remastered/` (« Par défaut ») et `classic/`. « Contrasté » affiche les icônes d'origine du client 1.29, restées à la racine de `icons/` (EMU129-82). Le client lit l'icône dans le dossier du style choisi (`SPELLS_ICONS_PATH`) ; la barre de sorts se met à jour tout de suite. Les icônes 1.29 servent aussi de secours aux sorts que le Retro n'a pas. |
| `core60-ui-animations.pl`, `sources/loader.swf/…/DofusLoader.as` | `modules/core60.swf`, `loader.swf` | Animations d'interface 1.29 à leur vitesse d'origine en Remastered (EMU129-84). `apply.pl` écrit `modules/core60.swf`, une copie de `core.swf` où chaque image des clips animés (flèche du tutoriel, flèches et voyants clignotants, Boune, sabliers, sélection du personnage, lancement d'un combat, etc.) dure trois fois plus longtemps. Le jeu à 60 images/s charge cette copie ; Classique garde `core.swf`. |
| `sources/loader.swf/…/Api.as`, `…/OptionsManager.as`, `…/Options.as`, `client/clips/classic/`, `client/clips/gfx/classic/`, `client/audio/classic/` | `loader.swf` | Réglage « Pack graphique et sonore » (Options > Affichage, sous « Icônes de sorts ») : « Remastered » (par défaut, décors et sons HD de Dofus Retro 1.50.2) ou « Classique » (décors, musiques et bruitages du client 1.29, gardés dans les dossiers `classic/`). Le choix est lu dans les options enregistrées au démarrage (`Api.initialize` appelle `OptionsManager.applyAssetsPack`), avant le chargement des sons et des décors ; il s'applique donc au prochain lancement, ce que le jeu annonce par un message. `clips/classic/ground.swf` et `objects.swf` sont les originaux dont les imports pointent vers `clips/gfx/classic/` (`cell.swf` reste partagé) (EMU129-83). |
| `client/clips/{items,artworks,emblems,achievements,titles,points}/` (ajouts) | `clips/` | Visuels de Dofus Retro 1.50.2 absents du client 1.29 : 1 983 icônes d'objets, 313 illustrations (`artworks/` : grandes illustrations, `faces`, miniatures, `illu`), 67 emblèmes de guilde, 249 icônes de succès, 3 icônes de titre et 10 styles de chiffres de dégâts (`points/`). Fichiers copiés tels quels, sans écraser ceux qui existaient. Ils servent dès que le serveur envoie l'objet ou l'illustration correspondante. Les 168 apparences de monstres et PNJ du Retro (`sprites/`) ne sont pas encore reprises : elles tournent à 40-60 images/s et attendent le passage du client à 60 images/s (EMU129-55, EMU129-56). |
| `client/audio/musics.swf`, `client/audio/effects.swf`, `tools/reencode-retro-musics.py` | `audio/` | Musiques et bruitages de Dofus Retro 1.50.2 à la place de ceux du 1.29 (11 kHz mono). Bruitages repris tels quels (905, mêmes noms d'export). Musiques : les 48 du Retro (nos 36 plus 12 que nos cartes ne demandent pas encore), en MP3 44,1 kHz stéréo, réencodées de 160 à 128 kb/s par `tools/reencode-retro-musics.py` pour passer sous la limite de 100 Mo par fichier de GitHub (110 Mo → 88 Mo). |
| `client/clips/gfx/g*.swf`, `o*.swf` | `clips/gfx/` | Décors HD de Dofus Retro 1.50.2 (sols `g1`-`g2`, objets `o1`-`o11`), repris tels quels : mêmes numéros que les nôtres, redessinés plus fins, décors animés compris (faits pour 60 images/s, voir EMU129-55). `o12.swf` (décors récents) du Retro n'est pas repris : aucune de nos cartes ne l'utilise. |
| `sources/loader.swf/…/DofusLoader.as`, `client/preloader60.swf` (`tools/build-preloader60.sh`), `tools/import-retro-animations.py`, `client/clips/classic/`, `…/OptionsManager.as` et 14 classes qui avancent d'un pas par image | `loader.swf`, `clips/` | Pack Remastered à 60 images/s (EMU129-55). Sprites, montures, sorts, auras, cinématiques, cartes et quelques effets sont ceux du Retro, refaits pour 60 images/s ; leurs versions 1.29 sont gardées dans `clips/classic/` pour le pack Classique. La cadence est celle du film racine : en Remastered, `loader.swf` relance le jeu depuis `preloader60.swf` (notre film vide à 60 images/s), qui recharge `loader.swf` dans un clip (`_lockroot`), ce qui garde les réglages enregistrés au même endroit. Classique reste à 20 images/s. Le client de bureau aussi (EMU129-85) : relancé depuis `preloader60.swf`, il ouvrirait le jeu comme fichier local et le contrôle de sécurité échouerait ; en Remastered, il garde donc les animations 1.29 et les décors HD dont les décors animés restent en 1.29 (`clips/gfx/hd20/`, lus par `clips/hd20/objects.swf`, fait par `tools/make-import-variant.py`). Les icônes de défis restent celles du 1.29 : celles du Retro n'ont pas le fond orange. Les classes qui avancent d'un pas par image (timeline, sélection de classe, projectiles, fondus, etc.) n'avancent qu'une image sur trois à 60 images/s. |
| `sources/loader.swf/…/Banner.as`, `…/TitleAndOrnament.as`, `…/title/TitleItem.as`, `…/DofusCore.as`, `…/DataProcessor.as`, `symbols/modules/core.swf/retro-windows.swf` (`tools/transplant-retro-ui.py`, `tools/retro-ui/windows.json`) | `loader.swf`, `modules/core.swf` | Bouton « + » de Dofus Retro 1.50.2 à la dernière place de la barre d'icônes (EMU129-87) : il déplie la colonne du Retro, avec les boutons Métiers, Titres et Alignement (l'alignement y passe, comme dans le Retro). Titres ouvre la fenêtre Titres du Retro (EMU129-43) : liste des titres du personnage (paquet `nT` du serveur), recherche, aperçu du personnage avec le titre choisi et, si on veut, ses ailes d'alignement ; « Sauvegarder » fait porter le titre (`nt<numéro>`, `nt0` pour aucun), « Réinitialiser » revient au titre porté. Les visuels (fenêtre, ligne de liste, icônes, cases de la colonne) sont copiés du `loader.swf` du Retro sans son code, le comportement est réécrit. `core.swf` redéfinit `Banner.addListeners`, `click` et `over` ainsi que `DofusCore.registerAllClasses` : les boutons du « + » ont leur propre écouteur et les nouvelles classes sont enregistrées par `DofusCore.registerEmuClasses`. |
| `sources/loader.swf/…/JobViewer.as`, `…/jobs/JobViewerJobItem.as`, `…/Banner.as`, `symbols/modules/core.swf/retro-windows.swf` | `loader.swf`, `modules/core.swf` | Fenêtre « Mes métiers » de Dofus Retro 1.50.2 (EMU129-44), ouverte par le bouton Métiers du « + » : tous les métiers, ceux du personnage d'abord (niveau et anneau d'expérience), les autres grisés avec « Métier non appris » (texte `UNKNOW_JOB` de la lang du serveur Emu129). La recherche ignore les accents. Choisir un métier appris ouvre à côté sa fiche du 1.29 (compétences, recettes, options), sans limite de trois métiers affichés. |
| `sources/loader.swf/…/customset/CustomSet.as`, `…/customset/CustomSetEdit.as`, `…/Inventory.as`, `…/DataProcessor.as`, `…/DofusCore.as`, `symbols/modules/core.swf/retro-windows.swf` | `loader.swf`, `modules/core.swf` | Équipement rapide de Dofus Retro 1.50.2 (EMU129-60), ouvert par le cœur de l'inventaire : 24 ensembles avec un nom et une icône, enregistrés par le serveur. Un clic choisit l'ensemble et montre ses caractéristiques, un double-clic équipe tout d'un coup. Messages `x…` et textes `CUSTOM_SET_*` du serveur Emu129. Un ensemble ne se glisse pas dans la barre de raccourcis. |
| `sources/loader.swf/…/Options.as`, `…/OptionsManager.as`, `…/GameActions.as`, `…/Game.as`, `…/DataProcessor.as`, `…/DofusBattlefield.as`, `…/HealthBarOverHead.as`, `…/BannerSpriteInfos.as`, `…/MouseShortcuts.as` | `loader.swf` | Options de combat de Dofus Retro (EMU129-61), à la fin de la partie « Combat » de l'onglet Général : dégâts regroupés en une seule valeur au-dessus du combattant, dégâts du chat à la couleur de leur élément, vitalité en barre de vie animée au survol, résistances fixes des personnages sous les pourcentages, clic droit sur un sort pour le lancer sur soi. L'élément (`GA;100;…,<élément>`) et les résistances fixes (27e champ d'un personnage dans `GM`) viennent du serveur Emu129 ; avec un autre serveur, ces deux options restent sans effet. `core.swf` redéfinit `GameActions.onActions`, `Game.onMovement`, `DofusBattlefield.onSpriteRollOver` et `MouseShortcuts.addListeners`, `over` et `out` : les ajouts passent par d'autres méthodes. |
| `sources/loader.swf/…/Sprite.as`, `…/Points.as`, `…/NightManager.as`, `…/DofusBattlefield.as`, `…/Game.as`, `…/Options.as`, `…/OptionsManager.as` | `loader.swf` | Options de confort de Dofus Retro (EMU129-61) : cycle jour/nuit et marchands masqués (partie « Carte ») ; style des valeurs « Avancé », sélection par case, aura du joueur dont c'est le tour, mode tactique aux couleurs de la zone, modèles masqués, animations de sort, de dégâts, de coup critique et de mort masquées (partie « Combat »). Les textes viennent de la lang d'Emu129. Mode tactique : voir la ligne suivante. Les clips des valeurs sont ceux de `clips/points/1`. |
| `sources/loader.swf/…/RightClick.as`, `…/itemviewer/ItemActionMenu.as`, `…/ItemViewer.as`, `…/PopupMenu.as`, `…/Container.as`, `…/SelectableRow.as`, `…/Gapi.as`, `…/Api.as`, `…/MouseShortcuts.as`, `…/DofusBattlefield.as`, `…/Sprite.as`, `…/NonPlayableCharacter.as`, `…/AdminManager.as`, `…/aks/Spells.as`, `…/DataProcessor.as` | `loader.swf` | Clic droit de Dofus Retro (EMU129-132), partout dans le jeu : menu d'un objet (fenêtres, listes, recettes), ses recettes avec Ctrl ; dans la barre de raccourcis, « Retirer ce raccourci » hors combat et sort lancé sur soi en combat ; sur la carte, action directe d'un PNJ, d'un objet, d'un groupe de monstres (comme Maj + clic) ; ailleurs, menu du client (version, qualité, options, barre déplaçable), précédé du panel admin pour un maître du jeu. Le retrait d'un sort (`SR<case>`) demande le serveur d'EMU129-132. Le lecteur Flash d'Adobe montre en plus son propre menu. |
| `sources/loader.swf/…/Characteristics.as`, `…/PopupQuantityWithDescription.as`, `…/SquareEmblem.as`, `…/Banner.as`, `…/Label.as`, `…/LocalPlayer.as`, `…/DataProcessor.as`, `…/DofusCore.as`, `symbols/modules/core.swf/retro-windows.swf` | `loader.swf`, `modules/core.swf` | Fiche de caractéristiques de Dofus Retro 1.50.2 (EMU129-133), à la place de celle du 1.29 : sans les métiers, avec le portrait, l'emblème de guilde, la portée et les invocations. Une infobulle sur chaque ligne : aide sur le nom, détail sur la valeur, coût sur le « + », expérience et énergie sur les barres. Ctrl ou Maj + clic sur « + » demande combien de fois monter la caractéristique (`AB<numéro>\|<crans>`). Le cadenas verrouille l'expérience (`Au1`, `Au0`), que le serveur enregistre. Dans la barre du bas, le bouton des caractéristiques donne l'avancée dans le niveau et l'expérience qui manque, celui de l'inventaire les pods. Demande le serveur d'EMU129-133. `core.swf` redéfinit `Banner.click` et `over` : `Banner.installHandlers` garde les siennes, sauf pour ces deux boutons. |
| `sources/loader.swf/…/banner/BannerButtons.as`, `…/banner/BannerGauge.as`, `…/Banner.as`, `…/PopupMenu.as`, `…/RightClick.as`, `…/OptionsManager.as`, `…/LocalPlayer.as` | `loader.swf` | Barre du bas de Dofus Retro 1.50.2 (EMU129-134) : boutons ronds qu'on échange en les glissant (huit dans la barre, les autres sous « + »), et jauge au choix autour de l'illustration (XP, métier, monture, pods, énergie), par clic droit. L'ordre et la jauge sont gardés dans les options du client |
| `sources/loader.swf/…/inventory/ItemFilter.as`, `…/inventory/FilterButton.as`, `…/inventory/ItemSearch.as`, `…/utils/TextSearch.as`, `…/InventoryViewer.as`, `…/GridInventoryViewer.as`, `…/ListInventoryViewer.as`, `…/InventoryViewerWithAllFilter.as`, `…/Storage.as`, `…/Inventory.as`, `…/Item.as`, `…/Items.as`, `…/Container.as`, `…/ItemViewer.as`, `…/itemviewer/ItemActionMenu.as`, `symbols/modules/core.swf/retro-windows.swf` | `loader.swf`, `modules/core.swf` | Objets comme dans Dofus Retro 1.50.2 (EMU129-135) : les mêmes filtres partout (`ItemFilter`), recherche à la place de la liste des types, favoris, petite image au coin des objets particuliers, dépôt groupé dans le coffre, utilisation multiple. Le filtre « Cartes » du Retro n'est pas repris : ces objets n'existent pas en 1.29. |
| `sources/loader.swf/…/MapHandler.as`, `…/DofusBattlefield.as`, `client/clips/gfx/tactic.swf`, `client/clips/objects.swf` et ses variantes `hd20/`, `classic/` (`tools/add-library-import.py`) | `loader.swf`, `clips/` | Mode tactique de Dofus Retro 1.50.2 (EMU129-127), à la place de celui de `core.swf` qui laissait le décor de la carte derrière des losanges. Le fond, les sols et les objets disparaissent ; chaque case devient un bloc en relief de `tactic.swf` (repris tel quel), en damier, avec ses pentes ; une case qui bloque la vue est un bloc plus haut, une case où l'on ne marche pas est un vide. Restent les soleils de changement de carte. `objects.swf` importe `tactic.swf`, comme `o1` à `o11`. Avec l'option « Utiliser le mode tactique coloré », les blocs prennent les couleurs de la sous-zone (champ `tc` de la lang d'Emu129) et quelques obstacles portent un décor de son thème (champ `tt` : forêt, temple, ville…) ; sans elle, ou avec une autre lang, ils sont gris. |
| `item-icon-113-*.pl`, `item-icon-1-139.pl`, `item-icon-9-161.pl`, `item-icon-16-211.pl` | `clips/items/113/*.swf`, `clips/items/{1,9,16}/*.swf` | Les icônes des Obvijevans gardent une seule apparence : celle de leur niveau dans l'inventaire, celle du niveau 1 à la vente. Ces quatre icônes avaient été réexportées en ActionScript 3 : le client 1.29 ne pouvait pas les arrêter sur une apparence, et elles passaient par toutes en boucle, sous Flash comme sous Ruffle. Le patch en refait des SWF AS1/2, sans toucher aux dessins, et met un `stop()` sur chaque apparence : sans ordre du client (objet à l'étal d'un marchand, sans humeur ni apparence), l'icône reste sur le niveau 1. Dans le sac, le client cherche l'icône d'un Obvijevan dans le dossier du type d'objet qu'il affectionne (`1` amulette, `9` anneau, `16` chapeau) : ces copies identiques reçoivent la même conversion (EMU129-77). La copie de la cape (`17/149.swf`) est déjà en ActionScript 2 et obéit au client. |

Pour modifier un client installé, jeu fermé (l'original est gardé à côté, en `.orig`) :

```
perl patches/apply.pl "C:\chemin\du\client"
```

Perl est fourni avec Git pour Windows (Git Bash). Les classes de `patches/sources` demandent aussi Java (8 ou plus)
et FFDec, que `bash tools/download-ffdec.sh` télécharge une fois dans `dist/ffdec` (version et empreinte dans
`ffdec.env`). Pour utiliser un FFDec déjà installé : variable `FFDEC_JAR`, chemin de son `ffdec-cli.jar`.

Pour ajouter un patch, crée un fichier `.pl` dans `patches/`. Il renvoie le `file` visé, le `md5` de l'original
et une fonction `apply`, qui reçoit le SWF décompressé et le rend modifié, à taille égale.

Pour modifier une classe, exporte-la avec FFDec, en ActionScript, depuis le SWF d'origine :

```
java -jar dist/ffdec/ffdec-cli.jar -selectclass dofus.graphics.gapi.ui.ItemSelector -export script export client/loader.swf
```

puis copie `export/scripts/__Packages/...` dans `patches/sources/loader.swf/__Packages/...`, en fins de ligne LF.
Commite-la d'abord telle quelle, puis modifie-la. Pour un autre SWF, ajoute `patches/sources/<fichier>.md5`
avec l'empreinte de l'original. `apply.pl` remplace la classe du même nom ; une nouvelle classe (absente du SWF) y est d'abord créée, vide, puis compilée. Une classe de `loader.swf` attachée à un symbole de `core.swf` s'enregistre dans `DofusCore.registerEmuClasses`.

Pour lire une fenêtre de Dofus Retro avant de la refaire, exporte ses classes et ses symboles dans un dossier hors du dépôt (quelques secondes ; sans nom, les fenêtres Titres, Mes métiers et Équipement rapide) :

```
python3 tools/export-retro.py <loader.swf du Retro> /tmp/retro "JobViewer*" UI_JobViewer
```

`index.txt` y donne le numéro de chaque symbole, la clé `source` des fichiers `tools/retro-ui/*.json`. Les textes du Retro se convertissent avec `tools/RetroLangToText.java` du dépôt Emu129.

Les noms de classes, de méthodes et de variables du Retro y sont remplacés par des codes. `tools/retro-names/table.tsv` donne ceux que nous avons retrouvés en comparant ses classes à celles du 1.29 (code, rang, nom, origine : `vote` et `manual` sont sûrs, `weak`, `gap` et `guess` sont déduits de l'ordre alphabétique). Pour obtenir des classes lisibles, toujours hors du dépôt :

```
python3 -I tools/retro-names/render_sources.py tools/retro-names/table.tsv <scripts exportés>/__Packages /tmp/retro-readable
python3 -I tools/retro-names/diff_classes.py --retro /tmp/retro-readable --v129 <scripts du loader.swf 1.29> show dofus/graphics/gapi/ui/StatsJob.as
python3 -I tools/read-window-layout.py <loader.swf du Retro> UI_StatsJob --names tools/retro-names/table.tsv
```

La première commande écrit les vrais noms (un nom inconnu devient `u_<code>`, avec ses deux voisins connus en tête du fichier), la deuxième compare une classe à la nôtre (`summary` : toutes les classes ; `method` : une méthode), la troisième donne la position, la taille, le nom et les réglages de chaque élément d'une fenêtre, du Retro ou du 1.29. Pour ajouter un nom trouvé en lisant le code, écris-le dans `manual.tsv`, puis lance `add_manual_names.py table.tsv manual.tsv table.tsv`, qui refuse un nom hors de l'ordre alphabétique. Pour refaire la table avec une autre version du Retro : `align_names.py`, puis `refine_names.py`, deux ou trois fois de suite. La CI vérifie ces outils sur un client inventé (`test_tools.py`).

Pour reprendre des symboles (fenêtres, icônes) d'un autre SWF, comme le `loader.swf` de Dofus Retro, décris-les dans `tools/retro-ui/<nom>.json` (symboles à copier, nom et paramètres des composants placés), puis fabrique le paquet :

```
python3 tools/transplant-retro-ui.py <loader.swf du Retro> client/modules/core.swf tools/retro-ui/windows.json patches/symbols/modules/core.swf/retro-windows.swf
```

Dans la description, `omit` liste les profondeurs à ne pas reprendre d'un symbole. Le paquet ne garde aucun script : seulement les dessins, les images et les placements, avec les composants du client 1.29 à la place de ceux du Retro. `apply.pl` ajoute ses symboles et leurs noms exportés au SWF visé, qui doit déjà avoir un patch `.pl` ou des classes (pour son empreinte).

## Publier une version

Chaque push sur `main` relance la construction d'Emu129-client-ruffle, qui publie une version : le site et l'Uplauncher
la prennent tout seuls. Il faut pour cela le secret `RUFFLE_BUILD_TOKEN`, décrit dans le README d'Emu129-client-ruffle.

Chaque pull request vérifie que les patchs s'appliquent, et que le client atteint l'écran de connexion et ouvre son menu
au clic droit dans le lecteur Flash (`tools/check-flash-client.sh`, avec les textes du dépôt du serveur).
