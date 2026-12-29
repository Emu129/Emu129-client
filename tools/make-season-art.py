#!/usr/bin/env python3
"""Dessine les décors de la fenêtre d'une saison Temporis (EMU129-308) : tools/season-art/<saison>/ vers client/clips/seasons/<saison>/.

    python3 tools/make-season-art.py 2

Ceux du client Retro n'ont pas été gardés : les nôtres sont dessinés ici, d'après des captures de la saison. scene.py donne un
SVG par fichier ; Chromium (Playwright) en fait une image, deux fois plus fine que sa taille dans le jeu, et chaque image devient
un SWF que la fenêtre charge.
"""
import importlib.util
import io
import os
import struct
import subprocess
import sys
import tempfile
import zlib

from PIL import Image

from retro_swf_tags import write_swf

HERE = os.path.dirname(os.path.abspath(__file__))
DETAIL = 2
TWIPS = 20
JPEG, SHAPE, LOSSLESS_ALPHA, PLACE, SHOW_FRAME, END = 21, 2, 36, 26, 1, 0
RENDER = """
const {chromium} = require('playwright');
(async () => {
  const [, , detail, ...files] = process.argv;
  const browser = await chromium.launch();
  const page = await browser.newPage({deviceScaleFactor: Number(detail)});
  for (const file of files) {
    await page.goto('file://' + file);
    await page.locator('svg').first().screenshot({path: file.replace('.svg', '.png'), omitBackground: true});
  }
  await browser.close();
})();
"""


class Bits:
    def __init__(self):
        self.text = ''

    def signed(self, value, size):
        self.text += format(value & ((1 << size) - 1), f'0{size}b')
        return self

    def data(self):
        padded = self.text + '0' * (-len(self.text) % 8)
        return bytes(int(padded[i:i + 8], 2) for i in range(0, len(padded), 8))


def rect(width, height):
    return Bits().signed(18, 5).signed(0, 18).signed(width, 18).signed(0, 18).signed(height, 18).data()


def bitmap(image, opaque):
    """La définition de l'image : en JPEG si rien ne se voit au travers, sinon sans perte et prémultipliée."""
    if opaque:
        content = io.BytesIO()
        image.convert('RGB').save(content, 'JPEG', quality=88)
        return JPEG, struct.pack('<H', 1) + content.getvalue()
    source = image.tobytes()
    pixels = b''.join(bytes((a, r * a // 255, g * a // 255, b * a // 255))
                      for r, g, b, a in zip(source[::4], source[1::4], source[2::4], source[3::4]))
    return LOSSLESS_ALPHA, struct.pack('<HBHH', 1, 5, *image.size) + zlib.compress(pixels, 9)


def shape(width, height):
    """Un rectangle rempli par l'image, ramenée à sa taille dans le jeu."""
    scale = TWIPS * 65536 // DETAIL
    matrix = Bits().signed(1, 1).signed(22, 5).signed(scale, 22).signed(scale, 22).signed(0, 1).signed(0, 5).data()
    fills = b'\x01\x41' + struct.pack('<H', 1) + matrix + b'\0'
    edges = Bits().signed(1, 4).signed(0, 4)                       # un remplissage, aucun trait
    edges.signed(0, 1).signed(0b00101, 5).signed(1, 5).signed(0, 1).signed(0, 1).signed(1, 1)
    for vertical, length in ((0, width), (1, height), (0, -width), (1, -height)):
        edges.signed(0b11, 2).signed(15, 4).signed(0, 1).signed(vertical, 1).signed(length, 17)
    return struct.pack('<H', 2) + rect(width, height) + fills + edges.signed(0, 6).data()


def write(path, image):
    width, height = image.width // DETAIL * TWIPS, image.height // DETAIL * TWIPS
    opaque = image.getextrema()[3][0] == 255
    place = b'\x06' + struct.pack('<HH', 1, 2) + b'\0'
    write_swf(path, 8, rect(width, height), b'\0\x18',
              [bitmap(image, opaque), (SHAPE, shape(width, height)), (PLACE, place), (SHOW_FRAME, b''), (END, b'')])


def main(season):
    spec = importlib.util.spec_from_file_location('scene', os.path.join(HERE, 'season-art', season, 'scene.py'))
    scene = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(scene)
    target = os.path.join(HERE, '..', 'client', 'clips', 'seasons', season)
    os.makedirs(target, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        drawings = scene.drawings()
        files = [os.path.join(work, name + '.svg') for name in drawings]
        for file, drawing in zip(files, drawings.values()):
            with open(file, 'w', encoding='utf-8') as out:
                out.write(drawing)
        script = os.path.join(work, 'render.js')
        with open(script, 'w', encoding='utf-8') as out:
            out.write(RENDER)
        subprocess.run(['node', script, str(DETAIL), *files], check=True)
        for name in drawings:
            write(os.path.join(target, name + '.swf'), Image.open(os.path.join(work, name + '.png')).convert('RGBA'))


if __name__ == '__main__':
    main(sys.argv[1])
