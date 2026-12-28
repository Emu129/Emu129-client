#!/usr/bin/env python3
"""Fabrique l'avis de recherche de Ganos (EMU129-290), que le Retro affiche dans une fenêtre que le client 1.29 n'a pas.

    python3 tools/make-wanted-poster.py <dossier clips du client Retro>

Le document reprend le script d'un avis de 1.29 avec le texte du Retro ; son image met à la taille des autres avis le
dessin du monstre, repris du Retro.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf  # noqa: E402

DOCS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'client', 'data', 'docs')
MODEL_DOCUMENT, MODEL_IMAGE = 'fr_100_0706251214.swf', 'swf/25.swf'
NUMBER, VERSION, QUEST, ARTWORK, DRAWING = 148, '2509111438', 1186, 'artworks/big/1733.swf', 2
END, SHOW_FRAME, BACKGROUND, DO_ACTION, PLACE = 0, 1, 9, 12, 26
SHAPES = (2, 22, 32, 83)
CONSTANT_POOL = 0x88
TITLE = 'On recherche Ganos'
STORY = [
    "S'il y a bien une chose que semble détester Ganos, ce sont les mangeurs de viande. Ses nombreuses cicatrices prouvent "
    "à elles seules qu'il a déjà affronté plusieurs hordes d'aventuriers déterminés à le cuire à la broche. Jusqu'ici, "
    "aucun des chasseurs parcourant la forêt de Cania n'est parvenu à l'abattre.",
    "Pire encore, sa présence auprès des sangliers des plaines transforme la moindre partie de chasse en un véritable "
    "cauchemar pour les aventuriers. Ceux qui espéraient revenir les bras chargés de viande se retrouvent bien souvent "
    "blessés, voire pire...",
    '<b>En quelques mots</b>',
    'Ganos veille sur ses confrères dans la forêt de Cania.',
    "Recherché pour avoir blessé mortellement des aventuriers pendant leurs parties de chasse",
    "Condamné à l'emprisonnement à Astrub",
    'Sa capture est à réserver aux Mercenaires très expérimentés.',
    '<b>Récompense</b>',
    '136000 kamas',
    f"<u><a href='asfunction:onHref,34|{QUEST}'>Se mettre en quête de Ganos</a></u>",
]


def page():
    image = f"<img vspace='0' hspace='0' align='right' src='##swf,{NUMBER}##' width='200' height='290'>"
    return f"<p class='n'>{image}</p>" + ''.join(f"<p class='n'>{line}</p>" for line in STORY)


def with_texts(script):
    """Le même script, dont la table de constantes porte le titre et la page de Ganos."""
    length, count = struct.unpack_from('<HH', script, 1)
    assert script[0] == CONSTANT_POOL
    texts = script[5:3 + length].split(b'\0')[:count]
    for index, text in enumerate(texts):
        if text.startswith(b'On recherche'):
            texts[index] = TITLE.encode()
        elif text.startswith(b"<p class='n'>"):
            texts[index] = page().encode()
    pool = struct.pack('<H', count) + b''.join(text + b'\0' for text in texts)
    return bytes([CONSTANT_POOL]) + struct.pack('<H', len(pool)) + pool + script[3 + length:]


def bits(*fields):
    """Assemble des (valeur, largeur) en octets, complétés de zéros."""
    text = ''.join(format(value & (1 << width) - 1, f'0{width}b') for value, width in fields)
    text += '0' * (-len(text) % 8)
    return int(text, 2).to_bytes(len(text) // 8, 'big')


def bounds_of(shape):
    """Le rectangle d'une forme, en vingtièmes de pixel : gauche, droite, haut, bas."""
    text = ''.join(format(byte, '08b') for byte in shape[2:22])
    width = int(text[:5], 2)
    values = [int(text[5 + index * width:5 + (index + 1) * width], 2) for index in range(4)]
    return [value - (1 << width) if value >> width - 1 else value for value in values]


def place(character, scale, x, y):
    matrix = bits((1, 1), (20, 5), (round(scale * 65536), 20), (round(scale * 65536), 20), (0, 1), (16, 5), (x, 16), (y, 16))
    return bytes([0b110]) + struct.pack('<HH', 1, character) + matrix


def draw(artwork, model):
    """Le dessin, réduit pour tenir dans une image d'avis (180 × 270) et centré."""
    code, shape = next((code, data) for code, data in artwork['tags']
                       if code in SHAPES and struct.unpack_from('<H', data)[0] == DRAWING)
    left, right, top, bottom = bounds_of(shape)
    width, height = 180 * 20, 270 * 20
    scale = min(width / (right - left), height / (bottom - top))
    x = round((width - (right - left) * scale) / 2 - left * scale)
    y = round((height - (bottom - top) * scale) / 2 - top * scale)
    background = [[tag, data] for tag, data in model['tags'] if tag == BACKGROUND]
    return background + [[code, shape], [PLACE, place(DRAWING, scale, x, y)], [SHOW_FRAME, b''], [END, b'']]


def main(retro):
    document = read_swf(os.path.join(DOCS, MODEL_DOCUMENT))
    tags = [[code, with_texts(data) if code == DO_ACTION else data] for code, data in document['tags']]
    write_swf(os.path.join(DOCS, f'fr_{NUMBER}_{VERSION}.swf'), document['version'], document['rect'], document['rate'],
              tags)
    image = read_swf(os.path.join(DOCS, MODEL_IMAGE))
    write_swf(os.path.join(DOCS, 'swf', f'{NUMBER}.swf'), image['version'], image['rect'], image['rate'],
              draw(read_swf(os.path.join(retro, ARTWORK)), image))


if __name__ == '__main__':
    main(sys.argv[1])
