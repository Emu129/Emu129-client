#!/usr/bin/env python3
# Copie un SWF « d'imports » (clips/objects.swf, clips/ground.swf) en réécrivant les adresses de ses ImportAssets.
#   python3 tools/make-import-variant.py <entrée> <sortie> <ancien>=<nouveau> [...]
# Ex. : clips/gfx/o1.swf=clips/gfx/hd20/o1.swf (EMU129-85 : décors HD du client de bureau, à 20 images/s).
import struct, sys, zlib

def main(src, dst, pairs):
    repl = dict(p.split('=', 1) for p in pairs)
    d = open(src, 'rb').read()
    body = zlib.decompress(d[8:]) if d[:3] == b'CWS' else d[8:]
    nbits = body[0] >> 3
    pos = (5 + nbits * 4 + 7) // 8 + 4
    out = bytearray(body[:pos])
    while pos < len(body):
        head = struct.unpack('<H', body[pos:pos + 2])[0]
        code, length, hlen = head >> 6, head & 63, 2
        if length == 63:
            length, hlen = struct.unpack('<I', body[pos + 2:pos + 6])[0], 6
        data = body[pos + hlen:pos + hlen + length]
        if code in (57, 71):
            end = data.index(b'\0')
            url = data[:end].decode('latin-1')
            data = repl.get(url, url).encode('latin-1') + data[end:]
        out += struct.pack('<HI', (code << 6) | 63, len(data)) + data if len(data) >= 63 or hlen == 6 else struct.pack('<H', (code << 6) | len(data)) + data
        pos += hlen + length
    full = bytes(out)
    res = d[:4] + struct.pack('<I', len(full) + 8) + (zlib.compress(full, 9) if d[:3] == b'CWS' else full)
    open(dst, 'wb').write(res)

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
