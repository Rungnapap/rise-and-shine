// Cuts some of the binder / task-card pictures into parts, so one part can move
// (Milestone 12): wheels and body, wings, a tail, clock hands, eyes, a tear...
//   node tool/split_moving_pics.js
// Writes assets/pics/parts/<picture>-<n>.svg (each part in the picture's own
// view box, so the parts stack back into the same picture) and
// lib/app/moving_pics_data.dart (which part moves how, and around which point).
// The drawing itself is not changed: every path goes into exactly one part, in
// the original order.
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const pics = path.join(root, 'assets', 'pics');
const out = path.join(pics, 'parts');

// --- Reading a picture ------------------------------------------------------

/** The picture's top-level shapes (inside the one <g> if there is one). */
function readPic(name) {
  const svg = fs.readFileSync(path.join(pics, `${name}.svg`), 'utf8').replace(/<!--[\s\S]*?-->/g, '');
  const vb = svg.match(/viewBox="([^"]+)"/)[1].split(/[\s,]+/).map(Number);
  const open = svg.match(/^\s*<svg[^>]*>/)[0];
  let body = svg.slice(open.length, svg.lastIndexOf('</svg>')).trim();
  let group = null;
  const g = body.match(/^<g\b[^>]*>([\s\S]*)<\/g>$/);
  if (g && !/<g\b/.test(g[1])) {
    group = body.match(/^<g\b[^>]*>/)[0];
    body = g[1];
  }
  const shapes = [];
  const re = /<(\w+)\b([^>]*?)(\/>|>([\s\S]*?)<\/\1>)/g;
  let m;
  while ((m = re.exec(body))) shapes.push({ tag: m[1], attrs: m[2], text: m[0] });
  return { name, open, vb, group, shapes };
}

const attr = (s, k) => (s.attrs.match(new RegExp(`(?:^|\\s)${k}="([^"]*)"`)) || [])[1];

/** Points along a path (end and control points): enough for a box. */
function pathPoints(d) {
  const tokens = d.match(/[a-zA-Z]|-?(?:\d*\.\d+|\d+\.?)(?:e-?\d+)?/g);
  const pts = [];
  let i = 0, cmd = 'M', x = 0, y = 0, sx = 0, sy = 0;
  const num = () => parseFloat(tokens[i++]);
  while (i < tokens.length) {
    if (/[a-zA-Z]/.test(tokens[i])) cmd = tokens[i++];
    const rel = cmd === cmd.toLowerCase();
    const C = cmd.toUpperCase();
    const ox = rel ? x : 0, oy = rel ? y : 0;
    if (C === 'Z') { x = sx; y = sy; continue; }
    if (C === 'H') { x = num() + (rel ? x : 0); pts.push([x, y]); continue; }
    if (C === 'V') { y = num() + (rel ? y : 0); pts.push([x, y]); continue; }
    if (C === 'A') {
      const rx = num(), ry = num(); num(); num(); num();
      x = num() + ox; y = num() + oy;
      pts.push([x, y], [x - rx, y - ry], [x + rx, y + ry]);
      continue;
    }
    const n = { M: 1, L: 1, T: 1, S: 2, Q: 2, C: 3 }[C];
    for (let k = 0; k < n; k++) pts.push([num() + ox, num() + oy]);
    [x, y] = pts[pts.length - 1];
    if (C === 'M') { sx = x; sy = y; cmd = rel ? 'l' : 'L'; }
  }
  return pts;
}

/** The shape's box [x0, y0, x1, y1] in view-box units. */
function box(s) {
  const n = (k) => parseFloat(attr(s, k) || '0');
  switch (s.tag) {
    case 'circle': return [n('cx') - n('r'), n('cy') - n('r'), n('cx') + n('r'), n('cy') + n('r')];
    case 'ellipse': {
      const r = Math.max(n('rx'), n('ry'));
      return [n('cx') - r, n('cy') - r, n('cx') + r, n('cy') + r];
    }
    case 'rect': return [n('x'), n('y'), n('x') + n('width'), n('y') + n('height')];
    case 'path': {
      const p = pathPoints(attr(s, 'd'));
      const xs = p.map((q) => q[0]), ys = p.map((q) => q[1]);
      return [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)];
    }
    default: return [n('x'), n('y') - 10, n('x') + 10, n('y')];
  }
}

const center = (b) => [(b[0] + b[2]) / 2, (b[1] + b[3]) / 2];
const union = (bs) => [Math.min(...bs.map((b) => b[0])), Math.min(...bs.map((b) => b[1])),
  Math.max(...bs.map((b) => b[2])), Math.max(...bs.map((b) => b[3]))];
const fill = (s) => (attr(s, 'fill') || '').toLowerCase();

// --- Finding parts by their shape ---------------------------------------------

/** Round, dark, filled shapes in the lower part of the picture: wheels and their hubs. */
function wheels(p) {
  const bottom = p.vb[1] + p.vb[3] * 0.55;
  const dark = p.shapes.map(box).filter((b, i) => fill(p.shapes[i]) === '#222222' && isRound(b) && b[1] > bottom);
  return p.shapes.map((s, i) => i).filter((i) => {
    const b = box(p.shapes[i]);
    const c = center(b);
    return isRound(b) && dark.some((w) => c[0] > w[0] && c[0] < w[2] && c[1] > w[1] && c[1] < w[3]);
  });
}

/** Open round rings low in the picture (a bike's wheels) and the dots in them. */
function rings(p) {
  const bottom = p.vb[1] + p.vb[3] * 0.4;
  const ring = p.shapes.map(box).filter((b, i) => isRound(b) && b[2] - b[0] > p.vb[2] * 0.3 && b[1] > bottom);
  return p.shapes.map((s, i) => i).filter((i) => {
    const b = box(p.shapes[i]);
    const c = center(b);
    const member = isRound(b) && (fill(p.shapes[i]) === '#222222' || b[2] - b[0] > p.vb[2] * 0.3);
    return member && ring.some((w) => c[0] > w[0] && c[0] < w[2] && c[1] > w[1] && c[1] < w[3]);
  });
}

/** Small dark dots in the top 60 % of a face: eyes (with their whites when given). */
function eyes(p, { maxSize = 0.12, whites = false } = {}) {
  const top = p.vb[1] + p.vb[3] * 0.6;
  const isEye = (s, b) => {
    const w = b[2] - b[0];
    const darkDot = ['#222222', '#3b3330'].includes(fill(s)) && w < p.vb[2] * maxSize;
    const white = whites && fill(s) === '#ffffff' && w < p.vb[2] * 0.25;
    return (darkDot || white) && isRound(b) && b[3] < top;
  };
  return p.shapes.map((s, i) => i).filter((i) => isEye(p.shapes[i], box(p.shapes[i])));
}

const isRound = (b) => Math.abs((b[2] - b[0]) - (b[3] - b[1])) < 0.15 * (b[2] - b[0]);

const all = (p) => p.shapes.map((s, i) => i);
const except = (p, ...lists) => all(p).filter((i) => !lists.flat().includes(i));

// --- What moves ---------------------------------------------------------------
// Each picture: a move for the whole picture (optional, with the point it turns
// around) and the parts that move on their own. Parts not named stay still.
// Points: 'center' = middle of the part, [x, y] = in the picture's own units.
// The rest of the picture is drawn in between, in the original order.

const vehicle = (p) => {
  const w = wheels(p).length ? wheels(p) : rings(p);
  return { whole: ['roll', 'bottom'], parts: [[except(p, w), 'bounce', 'center']] };
};
const blinkEyes = (opts) => (p) => ({ parts: [[eyes(p, opts), 'blink', 'center']] });
const sway = (where) => () => ({ whole: ['sway', where] });

const plan = {
  // Wheels stay on the road; the body gives a little "brrm" bounce while the
  // vehicle rolls forward a little and back.
  'lc-bus': vehicle,
  'lc-car': vehicle,
  'lc-van': vehicle,
  'lc-bike': vehicle,
  // Two see-through wings, each flapping from where it meets the body.
  'lc-bee': (p) => ({
    parts: [[[0], 'flap', [31, 27]], [[1], 'flapBack', [36, 27]]],
  }),
  // The tail: the orange shape at the right that is not the body.
  'lc-fish': (p) => {
    const tail = all(p).filter((i) => box(p.shapes[i])[0] > p.vb[0] + p.vb[2] * 0.65);
    const b = union(tail.map((i) => box(p.shapes[i])));
    return { parts: [[tail, 'swish', [b[0], (b[1] + b[3]) / 2]]] };
  },
  // The blue blades and the blue middle turn; the cage and stand stay.
  'lc-fan': (p) => {
    const blades = all(p).filter((i) => ['#8ecdf7', '#2b7de9'].includes(fill(p.shapes[i])));
    const hub = blades.find((i) => fill(p.shapes[i]) === '#2b7de9');
    return { parts: [[blades, 'spin', center(box(p.shapes[hub]))]] };
  },
  // A spinning top wobbles on its point.
  'lc-top': (p) => ({ whole: ['wobble', 'bottom'] }),
  // The two hands: long one goes round once, short one moves one hour.
  'lc-clock': (p) => {
    const dot = all(p).find((i) => fill(p.shapes[i]) === '#222222');
    const c = center(box(p.shapes[dot]));
    const hands = all(p).filter((i) => {
      const b = box(p.shapes[i]);
      return i !== dot && b[0] <= c[0] + 0.5 && b[2] >= c[0] - 0.5 && b[1] <= c[1] + 0.5 && b[3] >= c[1] - 0.5 &&
        Math.max(b[2] - b[0], b[3] - b[1]) > p.vb[2] * 0.15 && Math.max(b[2] - b[0], b[3] - b[1]) < p.vb[2] * 0.5;
    });
    const long = hands.reduce((a, i) => (size(p, i) > size(p, a) ? i : a));
    const short = hands.find((i) => i !== long);
    return { parts: [[[long], 'minute', c], [[short], 'hour', c]] };
  },
  // Kite and balloon sway on their string; plants sway from the ground.
  'lc-kite': sway('bottom'),
  'lc-balloon': sway('bottom'),
  'lc-flower': sway('bottom'),
  'lc-tree': sway('bottom'),
  'lc-leaf': (p) => ({ whole: ['sway', 'bottomLeft'] }),
  // Animals blink.
  'lc-cat': blinkEyes(),
  'lc-dog': blinkEyes(),
  'lc-pig': blinkEyes(),
  'animal-owl': blinkEyes({ whites: true, maxSize: 0.25 }),
  // The card sun winks its right eye and its rays turn one step.
  'lc-sun': (p) => {
    const face = all(p).find((i) => fill(p.shapes[i]) === '#ffc93c');
    const fb = box(p.shapes[face]);
    // Rays: the lines whose middle is outside the round face.
    const rays = all(p).filter((i) => {
      const c = center(box(p.shapes[i]));
      return Math.hypot(c[0] - center(fb)[0], c[1] - center(fb)[1]) > (fb[2] - fb[0]) / 2;
    });
    const right = eyes(p).reduce((a, i) => (box(p.shapes[i])[0] > box(p.shapes[a])[0] ? i : a));
    return { parts: [[rays, 'rays', center(fb)], [[right], 'blink', 'center']] };
  },
  // The 10 feelings faces.
  happy: blinkEyes(),
  worried: blinkEyes(),
  scared: blinkEyes({ whites: true, maxSize: 0.2 }),
  // The white tear (already in the picture) runs down the cheek.
  sad: (p) => ({ parts: [[all(p).filter((i) => fill(p.shapes[i]) === '#ffffff'), 'tear', 'center']] }),
  // The open mouth slowly opens wide: a yawn.
  tired: (p) => ({ parts: [[all(p).filter((i) => p.shapes[i].tag === 'ellipse'), 'yawn', 'center']] }),
  angry: () => ({ whole: ['shake', 'center'] }),
  excited: () => ({ whole: ['hop', 'bottom'] }),
  calm: () => ({ whole: ['breathe', 'center'] }),
  // The thermometer wiggles in the mouth.
  sick: (p) => {
    const t = all(p).filter((i) => ['rect', 'circle'].includes(p.shapes[i].tag) && box(p.shapes[i])[0] > 33);
    return { parts: [[t, 'wiggle', [34, 42]]] };
  },
  // The tongue wiggles.
  silly: (p) => {
    const t = all(p).filter((i) => fill(p.shapes[i]) === '#e0857a');
    return { parts: [[t, 'wiggle', [34, 41]]] };
  },
};

const size = (p, i) => {
  const b = box(p.shapes[i]);
  return Math.hypot(b[2] - b[0], b[3] - b[1]);
};

// --- Writing ---------------------------------------------------------------

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
const dart = [];
for (const [name, make] of Object.entries(plan)) {
  const p = readPic(name);
  const { whole, parts = [] } = make(p);
  const moveOf = new Map();
  for (const [ids, move, at] of parts) {
    if (!ids.length) throw new Error(`${name}: no shapes for ${move}`);
    for (const i of ids) {
      if (moveOf.has(i)) throw new Error(`${name}: shape ${i} in two parts`);
      moveOf.set(i, [move, at, ids]);
    }
  }
  // Runs of shapes in drawing order: still shapes together, each moving part
  // together (unless something still is drawn in between).
  const layers = [];
  p.shapes.forEach((s, i) => {
    const m = moveOf.get(i);
    const key = m ? m[2] : null;
    const last = layers[layers.length - 1];
    if (last && last.key === key) last.ids.push(i);
    else layers.push({ key, ids: [i], move: m ? m[0] : 'still', at: m ? m[1] : null });
  });
  const frac = (pt) => [(pt[0] - p.vb[0]) / p.vb[2], (pt[1] - p.vb[1]) / p.vb[3]];
  const lines = layers.map((l, n) => {
    const file = `${name}-${n}.svg`;
    const shapes = l.ids.map((i) => p.shapes[i].text).join('');
    const inner = p.group ? `${p.group}${shapes}</g>` : shapes;
    fs.writeFileSync(path.join(out, file), `${p.open}${inner}</svg>\n`);
    const at = l.at === null ? [0.5, 0.5] : frac(l.at === 'center' ? center(union(l.key.map((i) => box(p.shapes[i])))) : l.at);
    return `    PicPart('parts/${name}-${n}', PartMove.${l.move}, ${at.map((v) => v.toFixed(3)).join(', ')}),`;
  });
  const wholeAt = { bottom: 'bottomCenter', bottomLeft: 'bottomLeft', center: 'center' }[whole ? whole[1] : 'center'];
  dart.push(`  '${name}': MovingPic(WholeMove.${whole ? whole[0] : 'none'}, Alignment.${wholeAt}, [\n${lines.join('\n')}\n  ]),`);
  console.log(name, layers.map((l) => `${l.move}[${l.ids.join(',')}]`).join(' '), whole ? `whole ${whole[0]}` : '');
}

fs.writeFileSync(
  path.join(root, 'lib', 'app', 'moving_pics_data.dart'),
  `// Made by tool/split_moving_pics.js: do not change by hand.
import 'package:flutter/widgets.dart';

import 'moving_pics.dart';

/// The pictures that have a moving part, cut into parts (assets/pics/parts).
const movingPics = <String, MovingPic>{
${dart.join('\n')}
};
`,
);
