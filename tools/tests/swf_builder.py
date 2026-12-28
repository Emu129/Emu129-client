"""Writes made-up SWF symbols for the tests: none of Ankama's files is needed."""
import struct

SHOW_FRAME, END = (1, b''), (0, b'')
EXPORT, SPRITE, PLACE2, PLACE3 = 56, 39, 26, 70


class BitWriter:
    def __init__(self):
        self.text = ''

    def u(self, value, size):
        self.text += format(value, '0%db' % size) if size else ''
        return self

    def s(self, value, size):
        return self.u(value & ((1 << size) - 1), size)

    def bytes(self):
        text = self.text + '0' * (-len(self.text) % 8)
        return bytes(int(text[at:at + 8], 2) for at in range(0, len(text), 8))


def rect(xmin, xmax, ymin, ymax):
    """Sides in pixels."""
    bits = BitWriter().u(16, 5)
    for side in (xmin, xmax, ymin, ymax):
        bits.s(side * 20, 16)
    return bits.bytes()


def matrix(x=0, y=0, scale=None, rotate=None):
    bits = BitWriter()
    for pair in (scale, rotate):
        bits.u(int(pair is not None), 1)
        if pair is not None:
            bits.u(20, 5).s(int(pair[0] * 65536), 20).s(int(pair[1] * 65536), 20)
    return bits.u(14, 5).s(x * 20, 14).s(y * 20, 14).bytes()


def cxform(add=(1, 2, 3, 4), mult=None):
    bits = BitWriter().u(int(add is not None), 1).u(int(mult is not None), 1).u(9, 4)
    for values in (mult, add):
        for value in values or ():
            bits.s(value, 9)
    return bits.bytes()


def tag(code, data):
    if len(data) >= 0x3f:
        return struct.pack('<HI', (code << 6) | 0x3f, len(data)) + data
    return struct.pack('<H', (code << 6) | len(data)) + data


def simple_shape(character, width, height, code=2):
    """A shape that draws nothing, only its size counts."""
    return code, struct.pack('<H', character) + rect(0, width, 0, height) + b'\0\0\0\0'


def sprite(character, *tags, frames=1):
    return SPRITE, struct.pack('<HH', character, frames) + b''.join(tag(*one) for one in tags) + tag(0, b'')


def exports(names):
    return EXPORT, struct.pack('<H', len(names)) + b''.join(
        struct.pack('<H', character) + name.encode() + b'\0' for character, name in names.items())


def font(character, family, size=0):
    name = family.encode()
    return 48, struct.pack('<H', character) + b'\0\0' + bytes([len(name)]) + name + bytes(size)


def edit_text(character, font_id=None, width=40, height=10):
    data = struct.pack('<H', character) + rect(0, width, 0, height)
    return 37, data + (b'\x01\0' + struct.pack('<HH', font_id, 200) if font_id is not None else b'\0\0') + b'\0\0'


def place(depth, character=None, at=None, color=None, ratio=None, name=None, clip_depth=None, events=None,
          code=PLACE2, move=False, extra_flags=0, after_depth=b'', before_events=b''):
    flags, body = int(move), b''
    for bit, value, data in (
            (0x02, character, lambda: struct.pack('<H', character)), (0x04, at, lambda: at),
            (0x08, color, lambda: color), (0x10, ratio, lambda: struct.pack('<H', ratio)),
            (0x20, name, lambda: (name if isinstance(name, bytes) else name.encode()) + b'\0'),
            (0x40, clip_depth, lambda: struct.pack('<H', clip_depth))):
        if value is not None:
            flags |= bit
            body += data()
    if events is not None:
        flags |= 0x80
        body += before_events + events
    head = bytes([flags]) + (bytes([extra_flags]) if code == PLACE3 else b'')
    return code, head + struct.pack('<H', depth) + after_depth + body


def push(*values):
    data = b''
    for value in values:
        if value is None:
            data += b'\x02'
        elif isinstance(value, bool):
            data += b'\x05' + bytes([value])
        elif isinstance(value, int):
            data += b'\x07' + struct.pack('<i', value)
        elif isinstance(value, float):
            raw = struct.pack('<d', value)
            data += b'\x06' + raw[4:] + raw[:4]
        else:
            data += b'\0' + (value if isinstance(value, bytes) else value.encode()) + b'\0'
    return b'\x96' + struct.pack('<H', len(data)) + data


def clip_events(*events, wide=True):
    """events: (flags, action bytes). The flags take 4 bytes from SWF 6 on, 2 before."""
    flags_format = '<I' if wide else '<H'
    data = struct.pack('<H', 0) + struct.pack(flags_format, 0)
    for flags, code in events:
        data += struct.pack(flags_format, flags) + struct.pack('<I', len(code)) + code
    return data + struct.pack(flags_format, 0)
