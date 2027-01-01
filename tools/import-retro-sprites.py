#!/usr/bin/env python3
"""Ajoute au client des sprites propres à Dofus Retro (monstres d'Ilyzaelle, de Qu'Tan, du Sanctuaire de Pandala, de la Source, d'Halouine — EMU129-283 à 315).

    python3 tools/import-retro-sprites.py <dossier clips du client Retro> 1718 1719 …

Le pack Remastered prend le fichier tel quel : le Retro y a triplé chaque image pour passer de 20 à 60 images/s. Le pack
Classique, qui joue à 20 images/s, reçoit une version où chaque groupe de trois images n'en fait plus qu'une.
"""
import os
import shutil
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import parse_tags, read_swf, tag_bytes, write_swf  # noqa: E402

CLIPS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'client', 'clips')
END, SHOW_FRAME, DO_ACTION, DEFINE_SPRITE, FRAME_LABEL = 0, 1, 12, 39, 43
STOP = 0x07
REPEATED = 3


def stops(actions):
    """Vrai si ce script contient un stop()."""
    position = 0
    while position < len(actions):
        code = actions[position]
        if code == STOP:
            return True
        position += 1 if code < 0x80 else 3 + struct.unpack_from('<H', actions, position + 1)[0]
    return False


def thin(tags):
    """Garde une image sur trois ; ce que les images retirées posaient, déplaçaient ou lançaient passe dans la suivante.

    Une image nommée commence toujours un groupe : un script qui y saute doit trouver le début de son animation.
    Une image où le clip s'arrête termine toujours le sien : elle reste à l'écran, et l'image d'après peut tout effacer
    (Lazarus était invisible, EMU129-473).
    """
    result, frame, shown, waiting, stopped = [], [], 0, 0, False
    for code, data in tags:
        if code == SHOW_FRAME:
            waiting += 1
            result += frame
            frame = []
            if waiting == REPEATED or stopped:
                result.append([SHOW_FRAME, b''])
                shown, waiting, stopped = shown + 1, 0, False
            continue
        if code in (FRAME_LABEL, END) and waiting:
            result.append([SHOW_FRAME, b''])
            shown, waiting = shown + 1, 0
        stopped = stopped or code == DO_ACTION and stops(data)
        frame.append([code, data])
    return result + frame, shown


def classic(tags):
    result = []
    for code, data in tags:
        if code == DEFINE_SPRITE:
            timeline, frames = thin(parse_tags(data[4:]))
            data = data[:2] + struct.pack('<H', frames) + b''.join(tag_bytes(*tag) for tag in timeline)
        result.append([code, data])
    return result


def main(retro, numbers, clips=CLIPS):
    for number in numbers:
        source = os.path.join(retro, 'sprites', f'{number}.swf')
        shutil.copyfile(source, os.path.join(clips, 'sprites', f'{number}.swf'))
        movie = read_swf(source)
        write_swf(os.path.join(clips, 'classic', 'sprites', f'{number}.swf'), movie['version'], movie['rect'],
                  movie['rate'], classic(movie['tags']))
    print(f'{len(numbers)} sprites ajoutés')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
