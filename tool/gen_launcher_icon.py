#!/usr/bin/env python3
"""Genera l'icona dell'app (Android adaptive + PNG legacy, iOS AppIcon).

Disegno: due carte impilate e ruotate (giallo accento del tema su fondo
scuro), come l'illustrazione della card "Pronte da vendere" in Home.
Colori da lib/core/theme/app_colors.dart. Richiede Pillow.

    python3 tool/gen_launcher_icon.py
"""
import json
import math
import os

from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(__file__), '..')
RES = os.path.join(ROOT, 'android/app/src/main/res')
IOS = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')

BACKGROUND = '#0C0D0F'  # AppColors.background
ACCENT = '#F2B544'  # AppColors.accent
ACCENT_PRESSED = '#D99E31'  # AppColors.accentPressed
INK = '#1E1709'  # AppColors.accentInk

# Geometria nel viewport 108×108 dell'adaptive icon (zona sicura: cerchio
# di raggio 33 al centro).
CARD_W, CARD_H, CARD_R = 30.0, 42.0, 4.0
BACK = dict(cx=46.0, cy=56.0, angle=-14.0)
FRONT = dict(cx=61.0, cy=53.0, angle=10.0)
# Elementi della carta frontale (coordinate relative all'angolo in alto a
# sinistra della carta): finestra dell'illustrazione e due righe di testo.
FRONT_PARTS = [
    (4.0, 5.0, 22.0, 17.0, 2.0),
    (4.0, 26.0, 22.0, 3.0, 1.5),
    (4.0, 32.0, 14.0, 3.0, 1.5),
]


def rounded_rect_path(x, y, w, h, r):
    return (
        f'M{x + r:.2f},{y:.2f} H{x + w - r:.2f} '
        f'A{r:.2f},{r:.2f} 0 0 1 {x + w:.2f},{y + r:.2f} V{y + h - r:.2f} '
        f'A{r:.2f},{r:.2f} 0 0 1 {x + w - r:.2f},{y + h:.2f} H{x + r:.2f} '
        f'A{r:.2f},{r:.2f} 0 0 1 {x:.2f},{y + h - r:.2f} V{y + r:.2f} '
        f'A{r:.2f},{r:.2f} 0 0 1 {x + r:.2f},{y:.2f} Z'
    )


def card_group(card, fill, parts, alpha='1'):
    x, y = card['cx'] - CARD_W / 2, card['cy'] - CARD_H / 2
    paths = [
        f'        <path android:fillColor="{fill}" android:fillAlpha="{alpha}"\n'
        f'            android:pathData="{rounded_rect_path(x, y, CARD_W, CARD_H, CARD_R)}"/>'
    ]
    for px, py, pw, ph, pr in parts:
        paths.append(
            f'        <path android:fillColor="{INK}"\n'
            f'            android:pathData="{rounded_rect_path(x + px, y + py, pw, ph, pr)}"/>'
        )
    return (
        f'    <group android:pivotX="{card["cx"]}" android:pivotY="{card["cy"]}"\n'
        f'        android:rotation="{card["angle"]}">\n'
        + '\n'.join(paths)
        + '\n    </group>'
    )


def write_vectors():
    body = '\n'.join([
        card_group(BACK, ACCENT_PRESSED, [], alpha='0.75'),
        card_group(FRONT, ACCENT, FRONT_PARTS),
    ])
    vector = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Generato da tool/gen_launcher_icon.py: non modificare a mano. -->\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        '    android:width="108dp" android:height="108dp"\n'
        '    android:viewportWidth="108" android:viewportHeight="108">\n'
        f'{body}\n'
        '</vector>\n'
    )
    os.makedirs(os.path.join(RES, 'drawable'), exist_ok=True)
    with open(os.path.join(RES, 'drawable/ic_launcher_foreground.xml'), 'w') as f:
        f.write(vector)
    adaptive = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Generato da tool/gen_launcher_icon.py. -->\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n'
    )
    os.makedirs(os.path.join(RES, 'mipmap-anydpi-v26'), exist_ok=True)
    with open(os.path.join(RES, 'mipmap-anydpi-v26/ic_launcher.xml'), 'w') as f:
        f.write(adaptive)
    with open(os.path.join(RES, 'values/colors.xml'), 'w') as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<resources>\n'
            f'    <color name="ic_launcher_background">{BACKGROUND}</color>\n'
            f'    <color name="splash_background">{BACKGROUND}</color>\n'
            '</resources>\n'
        )


def draw_card(size, card, fill, parts, alpha=255):
    """Carta su un livello trasparente size×size (scala 108 → size)."""
    s = size / 108.0
    ss = 4  # supersampling
    layer = Image.new('RGBA', (size * ss, size * ss), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = (card['cx'] - CARD_W / 2) * s * ss, (card['cy'] - CARD_H / 2) * s * ss
    rgb = Image.new('RGB', (1, 1), fill).getpixel((0, 0))
    d.rounded_rectangle(
        [x, y, x + CARD_W * s * ss, y + CARD_H * s * ss],
        radius=CARD_R * s * ss,
        fill=rgb + (alpha,),
    )
    ink = Image.new('RGB', (1, 1), INK).getpixel((0, 0))
    for px, py, pw, ph, pr in parts:
        d.rounded_rectangle(
            [x + px * s * ss, y + py * s * ss,
             x + (px + pw) * s * ss, y + (py + ph) * s * ss],
            radius=pr * s * ss,
            fill=ink + (255,),
        )
    # Android ruota in senso orario per angoli positivi, PIL antiorario.
    layer = layer.rotate(
        -card['angle'],
        resample=Image.BICUBIC,
        center=(card['cx'] * s * ss, card['cy'] * s * ss),
    )
    return layer.resize((size, size), Image.LANCZOS)


def render(size, rounded=True, zoom=1.0):
    """Icona completa (fondo + carte). [zoom] ingrandisce il disegno per le
    icone legacy, dove non c'è il ritaglio della zona sicura."""
    inner = int(round(size * zoom))
    art = Image.new('RGBA', (inner, inner), (0, 0, 0, 0))
    art.alpha_composite(draw_card(inner, BACK, ACCENT_PRESSED, [], alpha=191))
    art.alpha_composite(draw_card(inner, FRONT, ACCENT, FRONT_PARTS))
    off = (inner - size) // 2
    art = art.crop((off, off, off + size, off + size))
    bg = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    mask = Image.new('L', (size * 4, size * 4), 0)
    md = ImageDraw.Draw(mask)
    if rounded:
        md.rounded_rectangle([0, 0, size * 4 - 1, size * 4 - 1],
                             radius=size * 4 * 0.22, fill=255)
    else:
        md.rectangle([0, 0, size * 4, size * 4], fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)
    fill = Image.new('RGBA', (size, size), BACKGROUND)
    bg.paste(fill, (0, 0), mask)
    bg.alpha_composite(art)
    if rounded:
        alpha = Image.composite(bg.getchannel('A'), Image.new('L', (size, size), 0), mask)
        bg.putalpha(alpha)
    return bg


def write_pngs():
    for folder, px in {
        'mipmap-mdpi': 48, 'mipmap-hdpi': 72, 'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144, 'mipmap-xxxhdpi': 192,
    }.items():
        render(px, zoom=1.45).save(os.path.join(RES, folder, 'ic_launcher.png'))


def write_ios():
    contents_path = os.path.join(IOS, 'Contents.json')
    if not os.path.exists(contents_path):
        return
    with open(contents_path) as f:
        contents = json.load(f)
    for image in contents['images']:
        name = image.get('filename')
        if not name:
            continue
        points = float(image['size'].split('x')[0])
        scale = int(image['scale'].rstrip('x'))
        px = int(round(points * scale))
        # iOS applica da sé gli angoli arrotondati: icona quadrata opaca.
        render(px, rounded=False, zoom=1.45).convert('RGB').save(
            os.path.join(IOS, name))


if __name__ == '__main__':
    write_vectors()
    write_pngs()
    write_ios()
    print('ok')
