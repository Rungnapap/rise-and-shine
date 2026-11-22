"""Builds the new story scenes (st-37 to st-60, Milestone 13) from the existing
story drawings: a room or playground from one scene, and children or objects
taken out of other scenes. Nothing is drawn new; the owner's drawings are only
moved around.

  python tool/compose_scenes.py        (run in app/; reads tool/scenes.json)

Each scene in scenes.json:
  "bg":     the scene number used as the background,
  "remove": boxes (fractions 0..1 of the picture) whose drawings are taken out,
  "dropWhite": boxes where a big white shape (a speech bubble) is taken out,
  "add":    pieces: {"from": scene, "box": [x0, y0, x1, y1] (fractions),
             "at": [x, y] (fraction where the box's top-left goes), "flip": bool}
A drawing belongs to a box when it lies completely inside it. Words written in
a scene (the board's "AbC 123") stay with the background.
"""
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
PICS = os.path.join(HERE, '..', 'assets', 'pics')
NUM = r'-?\d+(?:\.\d+)?'


def read(n):
    s = open(os.path.join(PICS, f'st-{n}.svg'), encoding='utf-8').read()
    vb = [float(v) for v in re.search(r'viewBox="([^"]+)"', s).group(1).split()]
    els = re.findall(r'<path\b[^>]*/>|<text\b.*?</text>', s, re.S)
    return vb, els


def bbox(el):
    if el.startswith('<text'):
        x = float(re.search(r'\bx="(' + NUM + ')"', el).group(1))
        y = float(re.search(r'\by="(' + NUM + ')"', el).group(1))
        return (x, y - 8, x + 4, y)
    d = re.search(r'\bd="([^"]*)"', el).group(1)
    xs, ys = [], []
    cx = cy = 0.0
    for cmd, args in re.findall(r'([MLCHVZ])([^MLCHVZ]*)', d):
        nums = [float(v) for v in re.findall(NUM, args)]
        if cmd == 'H':
            for v in nums:
                cx = v
                xs.append(cx); ys.append(cy)
        elif cmd == 'V':
            for v in nums:
                cy = v
                xs.append(cx); ys.append(cy)
        elif cmd in 'MLC':
            for i in range(0, len(nums) - 1, 2):
                cx, cy = nums[i], nums[i + 1]
                xs.append(cx); ys.append(cy)
    if not xs:
        return None
    return (min(xs), min(ys), max(xs), max(ys))


def absbox(vb, f):
    return (vb[0] + f[0] * vb[2], vb[1] + f[1] * vb[3], vb[0] + f[2] * vb[2], vb[1] + f[3] * vb[3])


def inside(b, r):
    return b is not None and b[0] >= r[0] and b[1] >= r[1] and b[2] <= r[2] and b[3] <= r[3]


def compose(spec):
    vb, els = read(spec['bg'])
    removes = [absbox(vb, r) for r in spec.get('remove', [])]
    keep = [e for e in els if not any(inside(bbox(e), r) for r in removes)]
    # "dropWhite": a big white shape (a speech bubble) touching these boxes is taken out.
    for f in spec.get('dropWhite', []):
        r = absbox(vb, f)
        def touches(e):
            b = bbox(e)
            return (b is not None and 'fill="#ffffff"' in e and b[2] - b[0] > 0.08 * vb[2]
                    and b[0] < r[2] and b[2] > r[0] and b[1] < r[3] and b[3] > r[1])
        keep = [e for e in keep if not touches(e)]
    out = list(keep)
    for p in spec.get('add', []):
        svb, sels = read(p['from'])
        box = absbox(svb, p['box'])
        piece = [e for e in sels if e.startswith('<path') and inside(bbox(e), box)]
        # "noFence": leave out tall white drawings (a fence behind a person).
        if p.get('noFence'):
            piece = [e for e in piece if not ('fill="#ffffff"' in e and bbox(e)[3] - bbox(e)[1] > 6)]
        tx = vb[0] + p['at'][0] * vb[2]
        ty = vb[1] + p['at'][1] * vb[3]
        s = p.get('scale', 1.0)
        w = box[2] - box[0]
        if p.get('flip'):
            t = f'translate({tx + w * s:.2f} {ty:.2f}) scale({-s} {s}) translate({-box[0]:.2f} {-box[1]:.2f})'
        else:
            t = f'translate({tx:.2f} {ty:.2f}) scale({s}) translate({-box[0]:.2f} {-box[1]:.2f})'
        out.append(f'<g transform="{t}">{"".join(piece)}</g>')
    head = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{" ".join(f"{v:.2f}" for v in vb)}">'
    return head + ''.join(out) + '</svg>\n'


def main():
    specs = json.load(open(os.path.join(HERE, 'scenes.json'), encoding='utf-8'))
    for n, spec in specs.items():
        if n.startswith('_'):
            continue
        open(os.path.join(PICS, f'st-{n}.svg'), 'w', encoding='utf-8').write(compose(spec))
        print(f'st-{n}.svg')


if __name__ == '__main__':
    main()
