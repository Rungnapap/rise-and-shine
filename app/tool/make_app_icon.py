"""The app icon (2026-11-23, owner's request): Sunny drawn flat like the
HukTalk icon (simple shapes, two tones, big round eyes with a white shine).

  python tool/make_app_icon.py <background>     writes tool/screens/icon-<background>.svg
Backgrounds: navy (like HukTalk), sky, cream.
"""
import math
import os
import sys

BACKGROUNDS = {'navy': '#1c1c30', 'sky': '#7cc4f4', 'cream': '#fff3d6'}

RAY = '#ffb020'      # rays: a deeper yellow
BODY = '#ffc93c'     # the sun
FACE = '#ffdd73'     # the lighter face, like the owl's face in HukTalk
INK = '#16162a'
CHEEK = '#f7965b'
SMILE = '#e0702a'


def svg(bg):
    cx = cy = 512
    rays = []
    for k in range(12):
        a = math.radians(k * 30)
        def pt(r, da=0.0):
            return (cx + r * math.cos(a + da), cy + r * math.sin(a + da))
        x1, y1 = pt(318, -0.17)
        x2, y2 = pt(448)
        x3, y3 = pt(318, 0.17)
        rays.append(f'<path d="M{x1:.1f} {y1:.1f} L{x2:.1f} {y2:.1f} L{x3:.1f} {y3:.1f} Z" fill="{RAY}" '
                    f'stroke="{RAY}" stroke-width="34" stroke-linejoin="round"/>')
    eye = lambda x: (f'<circle cx="{x}" cy="470" r="66" fill="#f4f2ec"/>'
                     f'<circle cx="{x + 6}" cy="478" r="44" fill="{INK}"/>'
                     f'<circle cx="{x + 20}" cy="460" r="14" fill="#f4f2ec"/>')
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
<rect width="1024" height="1024" fill="{bg}"/>
<g transform="translate(512 512) scale(0.86) translate(-512 -512)">
{''.join(rays)}
<circle cx="{cx}" cy="{cy}" r="300" fill="{BODY}"/>
<ellipse cx="{cx}" cy="{cy + 14}" rx="242" ry="226" fill="{FACE}"/>
{eye(412)}{eye(600)}
<ellipse cx="368" cy="590" rx="40" ry="26" fill="{CHEEK}"/>
<ellipse cx="656" cy="590" rx="40" ry="26" fill="{CHEEK}"/>
<path d="M448 596 Q512 664 576 596" fill="none" stroke="{SMILE}" stroke-width="30" stroke-linecap="round"/>
</g>
</svg>
'''


def main():
    names = sys.argv[1:] or list(BACKGROUNDS)
    here = os.path.dirname(os.path.abspath(__file__))
    os.makedirs(os.path.join(here, 'screens'), exist_ok=True)
    for n in names:
        p = os.path.join(here, 'screens', f'icon-{n}.svg')
        open(p, 'w', encoding='utf-8').write(svg(BACKGROUNDS[n]))
        print(p)


if __name__ == '__main__':
    main()
