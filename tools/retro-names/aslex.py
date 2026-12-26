"""Tokenizer for FFDec-decompiled ActionScript 2, aware of the Retro obfuscated identifiers.

An obfuscated identifier is a short string of control characters. FFDec writes it as
  §\\x18\\t\\x0b§            identifier
  ["\\x18\\t\\x0b"]          member access
  eval("\\x16\\x04\\t")      global lookup
"""
import re

KEYWORDS = set('''break case continue default delete do else for function if in instanceof new return switch this
typeof var void while with class extends implements interface static dynamic import get set super null undefined
true false try catch finally throw public private intrinsic NaN Infinity'''.split())

TOKEN = re.compile(r'''
  (?P<ws>[ \t\r\f\v]+)
 |(?P<nl>\n)
 |(?P<pseudo>§§[A-Za-z_]+)
 |(?P<obf>§(?:[^§\\\n]|\\.)*§)
 |(?P<str>"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*')
 |(?P<num>0x[0-9a-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+)
 |(?P<id>[A-Za-z_$][A-Za-z0-9_$]*)
 |(?P<punct>===|!==|>>>=|<<=|>>=|>>>|==|!=|<=|>=|&&|\|\||\+\+|--|\+=|-=|\*=|/=|%=|&=|\|=|\^=|<<|>>|[{}()\[\];,.<>+\-*/%&|^!~?:=@\#])
 |(?P<other>.)
''', re.X)

ESCAPES = {'n': '\n', 't': '\t', 'r': '\r', 'f': '\f', 'b': '\b', 'v': '\v', '0': '\0', '\\': '\\', '"': '"',
           "'": "'", '§': '§'}
ESC = re.compile(r'\\(x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|.)', re.S)


def unescape(text):
    def one(match):
        code = match.group(1)
        if code[0] == 'x' and len(code) == 3:
            return chr(int(code[1:], 16))
        if code[0] == 'u' and len(code) == 5:
            return chr(int(code[1:], 16))
        return ESCAPES.get(code, code)
    return ESC.sub(one, text)


def is_obf_key(text):
    return 0 < len(text) <= 3 and all(ord(c) < 0x20 for c in text)


def key_hex(key):
    return ''.join('%02x' % ord(c) for c in key)


class Tok(object):
    __slots__ = ('kind', 'text', 'key', 'line')

    def __init__(self, kind, text, key=None, line=0):
        self.kind, self.text, self.key, self.line = kind, text, key, line

    def __repr__(self):
        return '%s:%r' % (self.kind, self.text if self.key is None else key_hex(self.key))


def raw_tokens(source):
    line = 0
    for match in TOKEN.finditer(source):
        kind = match.lastgroup
        text = match.group()
        if kind == 'ws':
            continue
        if kind == 'nl':
            line += 1
            continue
        if kind == 'obf':
            inner = unescape(text[1:-1])
            if is_obf_key(inner):
                yield Tok('obf', text, inner, line)
            else:
                # identifier that FFDec had to quote for another reason (keyword, odd chars)
                yield Tok('id', inner, None, line)
            continue
        if kind == 'str':
            inner = unescape(text[1:-1])
            if is_obf_key(inner):
                yield Tok('obfstr', text, inner, line)
            else:
                yield Tok('str', text, None, line)
            continue
        if kind == 'id' and text in KEYWORDS:
            kind = 'kw'
        yield Tok(kind, text, None, line)


ACCESSOR = re.compile(r'\bfunction (get|set) ([A-Za-z_$][A-Za-z0-9_$]*)\(')


def index_of(key):
    """Rank of a code in the sorted name table. key: str of 1 to 3 control characters."""
    codes = [ord(c) for c in key]
    if len(codes) == 3:
        return ((codes[0] - 21) * 30 + (codes[1] - 1)) * 29 + (codes[2] - 1)
    if len(codes) == 2:
        return 8700 + (codes[0] - 1) * 29 + (codes[1] - 1)
    return 8700 + 870 + (codes[0] - 1)


def key_of(index):
    if index < 8700:
        return chr(21 + index // 870) + chr(1 + (index // 29) % 30) + chr(1 + index % 29)
    if index < 9570:
        return chr(1 + (index - 8700) // 29) + chr(1 + (index - 8700) % 29)
    return chr(1 + index - 9570)


def tokens(source):
    """Tokens with the three obfuscated forms folded into plain identifier tokens.

    A getter or setter is named as the compiler names it, __get__x / __set__x: the Retro table holds these names.
    """
    source = ACCESSOR.sub(lambda m: 'function __%s__%s(' % (m.group(1), m.group(2)), source)
    raw = list(raw_tokens(source))
    out = []
    i, n = 0, len(raw)
    while i < n:
        t = raw[i]
        # ["\x.."]  ->  . OBF
        if t.kind == 'punct' and t.text == '[' and i + 2 < n and raw[i + 1].kind == 'obfstr' \
                and raw[i + 2].kind == 'punct' and raw[i + 2].text == ']':
            out.append(Tok('punct', '.', None, t.line))
            out.append(Tok('obf', raw[i + 1].text, raw[i + 1].key, t.line))
            i += 3
            continue
        # eval("\x..")  ->  OBF
        if t.kind == 'id' and t.text == 'eval' and i + 3 < n and raw[i + 1].text == '(' \
                and raw[i + 2].kind == 'obfstr' and raw[i + 3].text == ')':
            out.append(Tok('obf', raw[i + 2].text, raw[i + 2].key, t.line))
            i += 4
            continue
        out.append(t)
        i += 1
    return out


def lines_of(toks):
    """Group tokens by source line, dropping empty lines."""
    rows, current, line = [], [], None
    for t in toks:
        if line is not None and t.line != line and current:
            rows.append(current)
            current = []
        line = t.line
        current.append(t)
    if current:
        rows.append(current)
    return rows
