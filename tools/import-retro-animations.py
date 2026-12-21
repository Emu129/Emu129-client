#!/usr/bin/env python3
# Remplace les animations 1.29 (faites pour 20 images/s) par celles de Dofus Retro 1.50.2 (faites pour 60) — EMU129-55.
# Chaque fichier 1.29 de ces dossiers est d'abord gardé dans client/clips/classic/<même chemin> pour le pack « Classique ».
# Seuls les fichiers que nous avons déjà sont remplacés (pas les sprites ou sorts propres au Retro).
#
#   python3 tools/import-retro-animations.py <dossier clips du client Retro>
import filecmp, os, shutil, sys

FOLDERS = ['sprites', 'sprites/chevauchor', 'spells', 'auras', 'cinematics', 'maps', 'extra']
# Pas les défis (challenges/) : les icônes du Retro n'ont pas le fond orange, que son interface dessine à part (EMU129-85).
ROOT_FILES = ['demonangel.swf', 'fallenDemonAngel.swf', 'effectsicons.swf', 'ready.swf']
GFX_FILES = ['g1.swf'] + ['o%d.swf' % i for i in range(1, 12)]  # décors : les versions classiques sont déjà dans gfx/classic

def main(retro):
    clips = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'client', 'clips')
    names = [os.path.join(d, f) for d in FOLDERS for f in sorted(os.listdir(os.path.join(clips, d)))
             if f.endswith('.swf') and os.path.isfile(os.path.join(clips, d, f))] + ROOT_FILES
    replaced = 0
    for name in names:
        ours, theirs = os.path.join(clips, name), os.path.join(retro, name)
        keep = os.path.join(clips, 'classic', name)
        if not os.path.exists(keep):
            # copie complète des dossiers, le pack « Classique » y lit tous ses fichiers
            os.makedirs(os.path.dirname(keep), exist_ok=True)
            shutil.copy2(ours, keep)
        if not os.path.isfile(theirs) or filecmp.cmp(keep, theirs, shallow=False):
            continue
        shutil.copyfile(theirs, ours)
        replaced += 1
    for name in GFX_FILES:
        shutil.copyfile(os.path.join(retro, 'gfx', name), os.path.join(clips, 'gfx', name))
    print('%d animations remplacées, %d fichiers de décors repris du Retro' % (replaced, len(GFX_FILES)))

if __name__ == '__main__':
    main(sys.argv[1])
