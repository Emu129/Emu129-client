#!/usr/bin/env python3
# Exporte des classes et des symboles graphiques d'un client Dofus Retro, pour les lire avant de refaire une fenêtre.
#
#   python3 tools/export-retro.py <loader.swf du Retro> <dossier de travail> [nom...]
#
# Un nom est celui d'une classe sans son paquet (JobViewer) ou d'un symbole exporté (UI_JobViewer) ; `*` et `?` sont
# acceptés (« CustomSet* »). Sans nom : les fenêtres Titres, Mes métiers et Équipement rapide.
#
# Le dossier reçoit :
# - scripts/  les classes en ActionScript, et les paramètres des composants posés dans chaque symbole ;
# - sprites/  une image PNG de chaque symbole ;
# - index.txt ce qui a été trouvé, avec le numéro de chaque symbole (la clé « source » de tools/retro-ui/*.json).
#
# Décompiler le loader.swf entier prend plusieurs minutes, à cause des noms brouillés : FFDec ne reçoit donc qu'un
# petit SWF, avec les seules classes demandées, et retire les faux branchements ajoutés par le brouillage (les noms
# brouillés, eux, restent). Le code du Retro appartient à Ankama : le dossier de travail doit
# rester hors du dépôt.
import fnmatch
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf

DEFINE_SPRITE, EXPORT_ASSETS, DO_INIT_ACTION, END = 39, 56, 59, 0
PACKAGES = '__Packages.'
ROOT = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
DEFAULT_NAMES = ['TitleAndOrnament', 'TitleItem', 'NameCustomization*', 'JobViewer*', 'CustomSet*', 'RapidStuff',
                 'UI_TitleAndOrnament', 'UI_JobViewer', 'UI_CustomSet*']


def exported_names(tags):
    """Numéro -> nom exporté. Une classe est un clip vide exporté sous « __Packages.<paquet>.<nom> »."""
    names = {}
    for code, data in tags:
        if code != EXPORT_ASSETS:
            continue
        position = 2
        for _ in range(struct.unpack_from('<H', data)[0]):
            end = data.index(b'\0', position + 2)
            names[struct.unpack_from('<H', data, position)[0]] = data[position + 2:end]
            position = end + 1
    return names


def readable(raw):
    """Les noms brouillés du Retro contiennent des caractères de contrôle : ils sont écrits \\x.."""
    text = raw.decode('utf-8', 'replace')
    return re.sub(r'[^\x20-\x7e\xa0-\uffef]', lambda match: '\\x%02x' % ord(match.group()), text)


def simple_name(name):
    return name.rsplit('.', 1)[-1] if name.startswith(PACKAGES) else name


def select(names, patterns):
    """Les symboles et classes demandés, et les motifs qui n'ont rien trouvé."""
    found, missing = {}, []
    for pattern in patterns:
        matches = {number: name for number, name in names.items()
                   if fnmatch.fnmatchcase(simple_name(name), pattern)}
        if not matches:
            missing.append(pattern)
        found.update(matches)
    return found, missing


def reduced_tags(tags, numbers):
    """Les seules définitions, exports et codes de ces numéros."""
    kept = []
    for code, data in tags:
        if code in (DEFINE_SPRITE, DO_INIT_ACTION) and struct.unpack_from('<H', data)[0] in numbers:
            kept.append([code, data])
        elif code == EXPORT_ASSETS:
            entries = [struct.pack('<H', number) + name + b'\0'
                       for number, name in exported_names([[code, data]]).items() if number in numbers]
            if entries:
                kept.append([code, struct.pack('<H', len(entries)) + b''.join(entries)])
    return kept + [[END, b'']]


def ffdec(*arguments):
    jar = os.environ.get('FFDEC_JAR', os.path.join(ROOT, 'dist', 'ffdec', 'ffdec-cli.jar'))
    if not os.path.isfile(jar):
        sys.exit('FFDec not found: run tools/download-ffdec.sh, or set FFDEC_JAR')
    done = subprocess.run(['java', '-jar', jar, *arguments], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if done.returncode != 0:
        sys.exit('FFDec failed:\n' + done.stdout.decode('utf-8', 'replace')[-2000:])


def main():
    if len(sys.argv) < 3:
        sys.exit('Usage: export-retro.py <Retro loader.swf> <work directory> [name...]')
    source, output = sys.argv[1], os.path.realpath(sys.argv[2])
    if os.path.commonpath([ROOT, output]) == ROOT:
        sys.exit('The work directory must stay out of the repository: ' + output)
    swf = read_swf(source)
    raw_names = exported_names(swf['tags'])
    found, missing = select({number: readable(raw) for number, raw in raw_names.items()},
                            sys.argv[3:] or DEFAULT_NAMES)
    if not found:
        sys.exit('Nothing found for: ' + ', '.join(missing))
    symbols = sorted(number for number, name in found.items() if not name.startswith(PACKAGES))

    os.makedirs(output, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        reduced = os.path.join(work, 'reduced.swf')
        write_swf(reduced, swf['version'], swf['rect'], swf['rate'], reduced_tags(swf['tags'], found))
        ffdec('-config', 'autoDeobfuscate=1', '-export', 'script', os.path.join(work, 'script'), reduced)
        shutil.copytree(os.path.join(work, 'script', 'scripts'), os.path.join(output, 'scripts'), dirs_exist_ok=True)
        if symbols:
            ffdec('-selectid', ','.join(map(str, symbols)), '-format', 'sprite:png', '-export', 'sprite',
                  os.path.join(work, 'sprite'), source)
            shutil.copytree(os.path.join(work, 'sprite'), os.path.join(output, 'sprites'), dirs_exist_ok=True)

    with open(os.path.join(output, 'index.txt'), 'w', encoding='utf-8') as index:
        for number, name in sorted(found.items(), key=lambda entry: entry[1]):
            index.write('%6d  %s\n' % (number, name))
    print('%d classes, %d symbols exported to %s' % (len(found) - len(symbols), len(symbols), output))
    for pattern in missing:
        print('Not found: ' + pattern, file=sys.stderr)


if __name__ == '__main__':
    main()
