#!/usr/bin/env python3
# Réencode les musiques MP3 (DefineSound) d'un musics.swf du Retro à un débit plus bas.
# Le musics.swf du Retro (160 kb/s, 110 Mo) dépasse la limite de 100 Mo par fichier de GitHub :
# à 128 kb/s il fait 88 Mo. Identifiants, noms d'export, fréquence et stéréo sont conservés.
# Usage : python3 tools/reencode-retro-musics.py <musics.swf Retro> <sortie> [débit, 128k par défaut]
# Nécessite ffmpeg (libmp3lame).
import os, struct, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from retro_swf_tags import read_swf, write_swf

DEFINE_SOUND = 14
MP3_FORMAT = 2
RATES = [5512, 11025, 22050, 44100]


def reencode(mp3, rate, channels, bitrate, work):
    src = os.path.join(work, "in.mp3")
    dst = os.path.join(work, "out.mp3")
    with open(src, "wb") as f:
        f.write(mp3)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-c:a", "libmp3lame", "-b:a", bitrate,
                    "-ar", str(rate), "-ac", str(channels), "-write_xing", "0", "-id3v2_version", "0",
                    "-map_metadata", "-1", dst], check=True)
    with open(dst, "rb") as f:
        data = f.read()
    # SampleCount = nombre d'échantillons décodés, par canal
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", dst, "-f", "s16le", "-ac", "1", "-"],
                         capture_output=True, check=True).stdout
    return data, len(pcm) // 2


def main():
    src, dst = sys.argv[1], sys.argv[2]
    bitrate = sys.argv[3] if len(sys.argv) > 3 else "128k"
    swf = read_swf(src)
    with tempfile.TemporaryDirectory() as work:
        for tag in swf["tags"]:
            if tag[0] != DEFINE_SOUND:
                continue
            data = tag[1]
            flags = data[2]
            if flags >> 4 != MP3_FORMAT:
                continue
            rate = RATES[(flags >> 2) & 3]
            channels = 2 if flags & 1 else 1
            seek = data[7:9]
            mp3, samples = reencode(data[9:], rate, channels, bitrate, work)
            tag[1] = data[:3] + struct.pack("<I", samples) + seek + mp3
            print("sound", struct.unpack_from("<H", data)[0], len(data) - 9, "->", len(mp3), flush=True)
    write_swf(dst, swf["version"], swf["rect"], swf["rate"], swf["tags"])


if __name__ == "__main__":
    main()
