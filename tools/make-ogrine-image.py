#!/usr/bin/env python3
"""Fabrique l'image de l'ogrine (EMU129-363) : tools/ogrine/ogrine.svg vers client/clips/ogrine.swf.

    python3 tools/make-ogrine-image.py

Aucun client n'a cette image : c'est le dessin du site. Pour la changer, remplacer le SVG et relancer.
"""
import importlib
import os
import subprocess
import tempfile

from PIL import Image

art = importlib.import_module('make-season-art')
# Le jeu la montre sur 16 pixels, agrandis avec la fenêtre
SIZE = 24


def main():
    with open(os.path.join(art.HERE, 'ogrine', 'ogrine.svg'), encoding='utf-8') as source:
        drawing = source.read().replace('<svg ', f'<svg width="{SIZE}" height="{SIZE}" style="display:block" ', 1)
    with tempfile.TemporaryDirectory() as work:
        file = os.path.join(work, 'ogrine.svg')
        script = os.path.join(work, 'render.js')
        for path, content in ((file, drawing), (script, art.RENDER)):
            with open(path, 'w', encoding='utf-8') as out:
                out.write(content)
        subprocess.run(['node', script, str(art.DETAIL), file], check=True)
        image = Image.open(os.path.join(work, 'ogrine.png')).convert('RGBA')
        art.write(os.path.join(art.HERE, '..', 'client', 'clips', 'ogrine.swf'), image)


if __name__ == '__main__':
    main()
