"""Les décors de Parchomancie : la tour dans la nuit, les étages et les jauges."""
import random

WIDTH, HEIGHT = 530, 262
FLOOR_WIDTH, FLOOR_HEIGHT = 212, 46


def svg(width, height, content):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">{content}</svg>'


def polygon(points, fill, more=''):
    return f'<polygon points="{" ".join(f"{x},{y}" for x, y in points)}" fill="{fill}" {more}/>'


def windows(rows, columns, x, y, dx, dy, dice):
    colors = ('#e9d9a0', '#c8c08a', '#3b5358')
    return ''.join(f'<rect x="{x + c * dx}" y="{y + r * dy + abs(c - columns / 2) * .6}" width="2.6" height="4.4" rx="1" '
                   f'fill="{dice.choice(colors)}" opacity=".85"/>' for r in range(rows) for c in range(columns))


def background():
    dice = random.Random(2)
    stones = ''.join(f'<path d="M{430 + dice.randint(-26, 22)} {dice.randint(130, 255)}h{dice.randint(5, 11)}" stroke="#17282d" '
                     'stroke-width="1" opacity=".5"/>' for _ in range(60))
    tower = (polygon([(398, 262), (404, 116), (456, 116), (463, 262)], 'url(#stone)')
             + polygon([(388, 92), (472, 92), (468, 110), (456, 120), (404, 120), (392, 110)], 'url(#stone)')
             + polygon([(384, 68), (476, 68), (472, 94), (388, 94)], 'url(#stone)')
             + '<ellipse cx="430" cy="68" rx="46" ry="11" fill="#5d6d69"/><ellipse cx="430" cy="66" rx="38" ry="7.5" fill="#33474b"/>'
             + ''.join(f'<rect x="{384 + i * 11.6}" y="{62 + abs(4 - i) * -.4}" width="6.6" height="9" fill="#4d5f5e"/>' for i in range(8))
             + '<path d="M388 94h84M396 112h68" stroke="#14252a" stroke-width="1.6" opacity=".7"/>' + stones
             + windows(2, 9, 395, 76, 8.2, 8, dice) + windows(1, 5, 410, 99, 9, 0, dice)
             + windows(1, 1, 420, 150, 0, 0, dice) + windows(1, 1, 438, 186, 0, 0, dice) + windows(1, 1, 418, 222, 0, 0, dice))
    birds = ''.join(f'<path d="M{x} {y}q3 -3 5 0q2 -3 5 0" fill="none" stroke="#1c3036" stroke-width="1"/>'
                    for x, y in ((352, 58), (366, 70), (498, 48), (340, 82)))
    hills = ('<path d="M0 236Q70 214 150 232T330 226T530 238V262H0z" fill="#253a3d"/>'
             '<path d="M0 250Q120 232 260 248T530 246V262H0z" fill="#1b2b2e"/>')
    return svg(WIDTH, HEIGHT, f'''<defs>
<linearGradient id="sky" x1="0" y1="0" x2=".25" y2="1"><stop offset="0" stop-color="#6f998a"/><stop offset=".28" stop-color="#3f6b6c"/>
<stop offset=".62" stop-color="#2d4c54"/><stop offset="1" stop-color="#5a6963"/></linearGradient>
<linearGradient id="stone" x1="0" x2="1"><stop offset="0" stop-color="#5b6c69"/><stop offset=".35" stop-color="#465856"/>
<stop offset="1" stop-color="#1f3236"/></linearGradient>
<radialGradient id="glow"><stop offset="0" stop-color="#d7e2c8" stop-opacity=".5"/><stop offset="1" stop-color="#d7e2c8" stop-opacity="0"/></radialGradient>
<filter id="clouds" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".006 .021" numOctaves="5" seed="8"/>
<feColorMatrix values="0 0 0 0 .74  0 0 0 0 .83  0 0 0 0 .76  1.9 0 0 0 -.82"/></filter>
<filter id="shade" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".005 .03" numOctaves="4" seed="21"/>
<feColorMatrix values="0 0 0 0 .05  0 0 0 0 .13  0 0 0 0 .16  1.8 0 0 0 -.75"/></filter></defs>
<rect width="100%" height="100%" fill="url(#sky)"/><rect width="100%" height="100%" filter="url(#shade)"/>
<rect width="100%" height="100%" filter="url(#clouds)" opacity=".55"/><ellipse cx="430" cy="90" rx="120" ry="90" fill="url(#glow)"/>
{birds}{tower}{hills}<rect width="100%" height="100%" filter="url(#clouds)" opacity=".16"/>''')


def torch(x):
    return (f'<circle cx="{x}" cy="14" r="13" fill="url(#light)"/><path d="M{x - 1.4} 18h2.8l-.6 9h-1.6z" fill="#4a3426"/>'
            f'<path d="M{x} 7q4.4 5 2.6 9q-2.6 3 -5.2 0q-1.8 -4 2.6 -9z" fill="#f6a11d"/>'
            f'<path d="M{x} 11q2 3 1 5q-1 1.4 -2 0q-1 -2 1 -5z" fill="#fff2a8"/>')


def door(kind):
    frame = '<path d="M93 43V22a16 16 0 0 1 32 0V43z" fill="#2c241d"/>'
    if kind == 2:
        bars = ''.join(f'<path d="M{x} 43V10" stroke="#8b8a84" stroke-width="1.7"/>' for x in range(98, 124, 5))
        return (frame + '<clipPath id="arch"><path d="M96 43V22a13 13 0 0 1 26 0V43z"/></clipPath><g clip-path="url(#arch)">'
                '<rect x="96" y="8" width="26" height="36" fill="#0d0b0a"/>' + bars
                + '<path d="M96 20h26M96 31h26" stroke="#8b8a84" stroke-width="1.7"/></g>')
    planks = ''.join(f'<path d="M{x} 43V10" stroke="#3c2110" stroke-width=".8" opacity=".8"/>' for x in (102, 109, 116))
    hole = ('<rect x="104" y="17" width="10" height="7" rx="1" fill="#120d0a"/><path d="M106.5 17v7M109 17v7M111.5 17v7" stroke="#8b8a84"/>'
            if kind == 1 else '<circle cx="109" cy="29" r="2" fill="none" stroke="#e8b43a" stroke-width="1.2"/>')
    return (frame + '<path d="M96 43V22a13 13 0 0 1 26 0V43z" fill="#7a4824"/>' + planks
            + '<path d="M96 24h26M96 37h26" stroke="#38302a" stroke-width="2"/>' + hole)


def floor(kind):
    dice = random.Random(kind)
    bricks = ''
    for row in range(5):
        x = -dice.randint(0, 16)
        while x < FLOOR_WIDTH:
            size = dice.randint(14, 24)
            tone = dice.randint(-8, 8)
            bricks += (f'<rect x="{x}" y="{3 + row * 8}" width="{size - 1}" height="7" rx=".8" '
                       f'fill="rgb({84 + tone},{75 + tone},{60 + tone})"/>')
            x += size
    return svg(FLOOR_WIDTH, FLOOR_HEIGHT, f'''<defs>
<radialGradient id="light"><stop offset="0" stop-color="#ffd270" stop-opacity=".75"/><stop offset="1" stop-color="#ffb347" stop-opacity="0"/></radialGradient>
<radialGradient id="dark" cx=".51" cy=".45" r=".6"><stop offset=".25" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".78"/></radialGradient></defs>
<rect width="100%" height="100%" fill="#2f2921"/>{bricks}<rect width="100%" height="100%" fill="url(#dark)"/>
<path d="M0 43h212v3H0z" fill="#14110e"/><path d="M0 0h212v3H0z" fill="#1d1914"/>{door(kind)}{torch(84)}{torch(134)}''')


def panel():
    return svg(WIDTH, HEIGHT, '''<defs><linearGradient id="side" x1="0" x2="1"><stop offset="0" stop-color="#0d0b09"/>
<stop offset=".4" stop-color="#14110e"/><stop offset=".5" stop-color="#3a332b"/><stop offset="1" stop-color="#3a332b"/></linearGradient></defs>
<rect width="100%" height="100%" fill="url(#side)"/>''')


INK = 'stroke="#1c1712" stroke-width="1.2" stroke-linejoin="round" stroke-linecap="round"'


def scroll():
    return svg(32, 32, f'''<g {INK}><path d="M9 6l13 -3l3 6l-13 19l-6 -4l5 -14z" fill="#efe6c4"/>
<path d="M22 3q5 1 3 6q-3 2 -5 -1q-1 -4 2 -5z" fill="#d8caa0"/><path d="M6 24q-1 5 4 5q4 -1 2 -5q-3 -3 -6 0z" fill="#d8caa0"/>
<path d="M10.5 16.5l8 5l1.8 -2.8l-8.2 -5z" fill="#e0a02c"/></g>''')


def key():
    return svg(32, 32, f'''<g {INK}><path d="M14 14l12 13l3 -2.6l-12 -13z" fill="#6c6a66"/>
<path d="M22 23l-4 4l3 3l1.6 -1.6l1.6 1.6l3.4 -3.4z" fill="#e0a02c"/>
<path d="M10 2a8 8 0 1 0 .1 0zM10 6a4 4 0 1 1 -.1 0z" fill="#8b8983" fill-rule="evenodd"/></g>''')


def skull():
    return svg(32, 32, '''<path d="M2 4q1 7 7 7q7 -3 14 0q6 0 7 -7q3 9 -5 12l-1 7l-4 1v4h-8v-4l-4 -1l-1 -7q-8 -3 -5 -12z" fill="#15120f"/>
<path d="M8.500 15l6 3.400q-4 2.600 -6 -3.400zM23.500 15l-6 3.400q4 2.600 6 -3.400z" fill="#fff"/>
<path d="M10 23l2 3l2 -2l2 2.600l2 -2.600l2 2l2 -3l-1 5h-10z" fill="#fff"/><path d="M12 10q4 -2 8 0l-1 2h-6z" fill="#4b4640"/>''')


def tower():
    return svg(32, 32, f'''<g {INK}><path d="M16 9V1.500" fill="none"/><path d="M16 1.500l6 2.400l-6 2.400z" fill="#e2261c"/>
<path d="M8 9h3v2.500h3V9h4v2.500h3V9h3v7h-2l1 13H9l1 -13H8z" fill="#aeb0b2"/><path d="M10 16h12M9.500 25h13" fill="none"/>
<path d="M13.500 29v-4a2.500 2.500 0 0 1 5 0v4z" fill="#3b2f1c"/></g>''')


def drawings():
    return {'general': background(), 'tower': panel(), 'floor0': floor(0), 'floor1': floor(1), 'floor2': floor(2),
            'gauge0': scroll(), 'gauge1': key(), 'gauge2': skull(), 'gauge3': tower()}
