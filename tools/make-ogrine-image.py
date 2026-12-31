#!/usr/bin/env python3
"""Fabrique l'image de l'ogrine : tools/ogrine/ogrine.png vers client/clips/ogrine.swf (EMU129-363, EMU129-434).

    python3 tools/make-ogrine-image.py

L'image vient du PO. Pour la changer, remplacer le PNG (carré, sans marge) et relancer.
"""
import importlib
import os

from PIL import Image

art = importlib.import_module('make-season-art')
# Le jeu la montre sur 16 pixels, agrandis avec la fenêtre
SIZE = 24


def main():
    side = SIZE * art.DETAIL
    image = Image.open(os.path.join(art.HERE, 'ogrine', 'ogrine.png')).convert('RGBA')
    art.write(os.path.join(art.HERE, '..', 'client', 'clips', 'ogrine.swf'), image.resize((side, side), Image.LANCZOS))


if __name__ == '__main__':
    main()
