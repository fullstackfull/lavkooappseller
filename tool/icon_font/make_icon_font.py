"""Draws the icons of the app into its icon font.

The font bears the name and the code points of Material's own icon font, so `Icons.check_rounded` is
written as in any Flutter app and appears as a line of the LAVKOO set, in every widget, those of
Flutter included. What icons.json does not name keeps Material's drawing.

    pip install fonttools skia-pathops
    npm pack lucide-static@1.96.0        # the lines, ISC licence
    python3 make_icon_font.py LUCIDE_FOLDER FLUTTER_FOLDER ../../assets/font/icons/LavkooIcons.otf
"""

import json
import re
import sys
import xml.etree.ElementTree as xml
from pathlib import Path

import pathops
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont

HERE = Path(__file__).parent
STROKE = 1.8
GRID = 24


def outline(tag, given):
    """One part of an icon as a path, and whether it closes."""
    path = pathops.Path()
    pen = path.getPen(glyphSet=None)
    number = lambda name, default=0: float(given.get(name, default))
    if tag == 'path':
        parse_path(given['d'], pen)
        return path, given['d'].rstrip().lower().endswith('z')
    if tag in ('circle', 'ellipse'):
        x, y = number('cx'), number('cy')
        across = number('r') or number('rx')
        down = number('r') or number('ry')
        parse_path(f'M{x - across} {y}a{across} {down} 0 1 0 {2 * across} 0'
                   f'a{across} {down} 0 1 0 {-2 * across} 0z', pen)
        return path, True
    if tag == 'rect':
        x, y, w, h = (number(name) for name in ('x', 'y', 'width', 'height'))
        r = number('rx') or number('ry')
        parse_path(f'M{x + r} {y}h{w - 2 * r}a{r} {r} 0 0 1 {r} {r}v{h - 2 * r}a{r} {r} 0 0 1 {-r} {r}'
                   f'h{2 * r - w}a{r} {r} 0 0 1 {-r} {-r}v{2 * r - h}a{r} {r} 0 0 1 {r} {-r}z', pen)
        return path, True
    if tag == 'line':
        parse_path(f'M{given["x1"]} {given["y1"]}L{given["x2"]} {given["y2"]}', pen)
        return path, False
    points = re.findall(r'-?[\d.]+', given['points'])
    parse_path('M' + 'L'.join(f'{x} {y}' for x, y in zip(points[::2], points[1::2]))
               + ('z' if tag == 'polygon' else ''), pen)
    return path, tag == 'polygon'


def stroked(path, width=STROKE):
    line = pathops.Path(path)
    line.stroke(width, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    line.convertConicsToQuads()
    return line


def together(paths):
    whole = pathops.Path()
    pathops.union([list_of(path) for path in paths], whole.getPen(glyphSet=None))
    return whole


class list_of:
    """What pathops asks of a shape: that it draws itself."""

    def __init__(self, path):
        self.draw = path.draw


def extent(path):
    left, top, right, bottom = path.bounds
    return (right - left) * (bottom - top)


def drawn(icon, is_filled):
    parts = [outline(part.tag.split('}')[-1], part.attrib) for part in xml.parse(icon).getroot()]
    if not is_filled:
        return together([stroked(path) for path, _ in parts])

    body, _ = max(parts, key=lambda part: extent(part[0]))
    closed = pathops.Path(body)
    closed.close()
    whole = max(stroked(closed).contours, key=extent)
    for path, is_closed in parts:
        if path is body:
            continue
        hole = pathops.Path()
        pathops.difference([list_of(whole)], [list_of(path if is_closed else stroked(path, 2))],
                           hole.getPen(glyphSet=None))
        whole = hole
    return whole


def main(lucide, flutter, target):
    wanted = json.loads((HERE / 'icons.json').read_text())
    source = (Path(flutter) / 'packages/flutter/lib/src/material/icons.dart').read_text()
    points = {name: int(point, 16) for name, point in
              re.findall(r'static const IconData (\w+) = IconData\(\s*0x([0-9a-f]+)', source)}

    font = TTFont(Path(flutter) / 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
    glyphs = font.getBestCmap()
    table = font['CFF '].cff
    top = table.topDictIndex[0]
    letters = top.CharStrings
    em = font['head'].unitsPerEm
    scale = em / GRID

    for line, names in wanted.items():
        is_filled = line.startswith('fill:')
        icon = drawn(Path(lucide) / 'icons' / f'{line.removeprefix("fill:")}.svg', is_filled)
        for name in names:
            if name not in points:
                raise SystemExit(f'Flutter has no Icons.{name}')
            pen = T2CharStringPen(em, None)
            icon.draw(TransformPen(pen, (scale, 0, 0, -scale, 0, em)))
            letters[glyphs[points[name]]] = pen.getCharString(
                private=top.Private if hasattr(top, 'Private') else None, globalSubrs=table.GlobalSubrs)

    Path(target).parent.mkdir(parents=True, exist_ok=True)
    font.save(target)
    print(len(wanted), 'drawings for', sum(map(len, wanted.values())), 'names')


if __name__ == '__main__':
    main(*sys.argv[1:])
