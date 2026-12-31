"""
Generates all app icons for رفيقي (Option 4: Open Illuminated Mushaf on Rehal
inside the Sovereign Sitara Mihrab & 24-Fold Khatam Shamsa) from a single master.

Run from flutter_app/:
    python tool/build_rafiki_icons.py
"""

import base64
import math
import os
import re
import subprocess
import tempfile
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # flutter_app/
REPO_ROOT = os.path.dirname(ROOT)
DESIGN_DIR = os.path.join(ROOT, "design")
CALLIG_PNG = os.path.join(DESIGN_DIR, "rafiki_calligraphy.png")

CHROME_CANDIDATES = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
]
CHROME = next((p for p in CHROME_CANDIDATES if os.path.exists(p)), None)
if not CHROME:
    raise RuntimeError("Chrome or Edge executable is required for SVG rendering.")


def b64_uri(path):
    with open(path, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode("ascii")


def b64_white_callig(path):
    """Pure white silhouette of the sculpted calligraphy for Android 13+ monochrome icon."""
    im = Image.open(path).convert("RGBA")
    arr = np.array(im)
    out = np.zeros_like(arr)
    out[:, :, 0] = 255
    out[:, :, 1] = 255
    out[:, :, 2] = 255
    out[:, :, 3] = arr[:, :, 3]
    buf_path = os.path.join(tempfile.gettempdir(), "rafiki_callig_white.png")
    Image.fromarray(out, "RGBA").save(buf_path)
    return b64_uri(buf_path)


URI_CALLIG = b64_uri(CALLIG_PNG)
URI_CALLIG_WHITE = b64_white_callig(CALLIG_PNG)
SZ_CALLIG = Image.open(CALLIG_PNG).size


def polar(cx, cy, r, deg):
    rad = math.radians(deg)
    return cx + r * math.cos(rad), cy + r * math.sin(rad)


def star_poly(cx, cy, n, r_out, r_in, rot=-90):
    pts = []
    step = 360.0 / (2 * n)
    for i in range(2 * n):
        r = r_out if i % 2 == 0 else r_in
        x, y = polar(cx, cy, r, rot + i * step)
        pts.append(f"{x:.2f},{y:.2f}")
    return " ".join(pts)


def build_royal_girih_shamsa(cx=512, cy=512):
    parts = []
    n = 24
    petals_outer, petals_inner = [], []
    for i in range(n):
        a0 = i * (360.0 / n) - 90
        a1 = (i + 1) * (360.0 / n) - 90
        am = (a0 + a1) / 2.0
        p0, p1 = polar(cx, cy, 424, a0), polar(cx, cy, 424, a1)
        tip = polar(cx, cy, 476, am)
        c0, c1 = polar(cx, cy, 456, a0 + 3.0), polar(cx, cy, 456, a1 - 3.0)
        petals_outer.append(
            f"M {p0[0]:.1f},{p0[1]:.1f} Q {c0[0]:.1f},{c0[1]:.1f} {tip[0]:.1f},{tip[1]:.1f} "
            f"Q {c1[0]:.1f},{c1[1]:.1f} {p1[0]:.1f},{p1[1]:.1f}"
        )
        q0, q1, qtip = polar(cx, cy, 428, a0 + 1.8), polar(cx, cy, 428, a1 - 1.8), polar(cx, cy, 460, am)
        petals_inner.append(f"M {q0[0]:.1f},{q0[1]:.1f} Q {qtip[0]:.1f},{qtip[1]:.1f} {q1[0]:.1f},{q1[1]:.1f}")
        tx, ty = polar(cx, cy, 483, am)
        parts.append(f"<circle cx='{tx:.1f}' cy='{ty:.1f}' r='2.1' fill='#F3D58E' opacity='0.52'/>")

    parts.append(f"<path d='{' '.join(petals_outer)}' fill='#261C0E' fill-opacity='0.28' stroke='#E4BA68' stroke-width='1.55' opacity='0.56'/>")
    parts.append(f"<path d='{' '.join(petals_inner)}' fill='none' stroke='#FBE8B8' stroke-width='0.85' opacity='0.36'/>")
    parts.append(f"<circle cx='{cx}' cy='{cy}' r='424' fill='none' stroke='#E4BA68' stroke-width='2.1' opacity='0.52'/>")
    parts.append(f"<circle cx='{cx}' cy='{cy}' r='414' fill='none' stroke='#B88635' stroke-width='1.1' stroke-dasharray='3 5' opacity='0.55'/>")
    parts.append(f"<circle cx='{cx}' cy='{cy}' r='372' fill='none' stroke='#D7A955' stroke-width='1.4' opacity='0.44'/>")

    for i in range(n):
        ang = i * (360.0 / n) - 90 + (180.0 / n)
        sx, sy = polar(cx, cy, 393, ang)
        parts.append(
            f"<polygon points='{star_poly(sx, sy, 8, 15.5, 7.2, ang)}' "
            f"fill='#1A130A' fill-opacity='0.55' stroke='#E7C070' stroke-width='1.15' opacity='0.55'/>"
        )
        parts.append(f"<circle cx='{sx:.1f}' cy='{sy:.1f}' r='2.6' fill='#FBE8B8' opacity='0.58'/>")

    m = 16
    for r_o, r_i, sw, op in [(372, 314, 1.35, 0.44), (314, 246, 1.25, 0.36), (246, 178, 1.05, 0.26)]:
        parts.append(f"<polygon points='{star_poly(cx, cy, m, r_o, r_i, -90)}' fill='none' stroke='#E3BA6A' stroke-width='{sw}' opacity='{op}'/>")
        parts.append(f"<polygon points='{star_poly(cx, cy, m, r_o, r_i, -90 + 180.0 / m)}' fill='none' stroke='#C4933E' stroke-width='{sw * 0.85:.2f}' opacity='{op * 0.78:.2f}'/>")

    lines = []
    for i in range(m):
        a = i * (360.0 / m) - 90
        am = a + (180.0 / m)
        p1, p2 = polar(cx, cy, 178, a), polar(cx, cy, 372, a)
        lines.append(f"M {p1[0]:.1f},{p1[1]:.1f} L {p2[0]:.1f},{p2[1]:.1f}")
        k1, k2, k3, k4 = polar(cx, cy, 246, a), polar(cx, cy, 314, am), polar(cx, cy, 372, a), polar(cx, cy, 314, a - 180.0 / m)
        lines.append(f"M {k1[0]:.1f},{k1[1]:.1f} L {k2[0]:.1f},{k2[1]:.1f} L {k3[0]:.1f},{k3[1]:.1f} L {k4[0]:.1f},{k4[1]:.1f} Z")
    parts.append(f"<path d='{' '.join(lines)}' fill='none' stroke='#CFA04E' stroke-width='0.95' opacity='0.28'/>")
    return "\n".join(parts)


def arch_point(cx, base_y, rx, ry, lift_max, t):
    ang = math.pi * (1.0 - t)
    s = 1.0 - abs(2.0 * t - 1.0)
    lift = lift_max * (s ** 1.75)
    x = cx + rx * math.cos(ang) * (1.0 - 0.04 * (s ** 3))
    y = base_y - ry * math.sin(ang) - lift
    return x, y


def sample_arch_path(cx, base_y, rx, ry, lift_max, steps=90):
    pts = [arch_point(cx, base_y, rx, ry, lift_max, i / steps) for i in range(steps + 1)]
    d = [f"M {pts[0][0]:.2f},{pts[0][1]:.2f}"] + [f"L {x:.2f},{y:.2f}" for x, y in pts[1:]]
    return " ".join(d), pts


def build_jeweled_mihrab_band(cx=512, base_y=515, include_niche=True):
    outer_d, outer_pts = sample_arch_path(cx, base_y, rx=344, ry=316, lift_max=74)
    inner_d, inner_pts = sample_arch_path(cx, base_y, rx=310, ry=284, lift_max=66)
    mid_d, _ = sample_arch_path(cx, base_y, rx=327, ry=300, lift_max=70)
    rev_inner = " ".join(f"L {x:.2f},{y:.2f}" for x, y in reversed(inner_pts))
    band_fill_d = f"{outer_d} {rev_inner} Z"
    niche_d = (
        f"{inner_d} L {inner_pts[-1][0]:.1f},670 "
        f"C {inner_pts[-1][0]:.1f},795 690,858 512,868 "
        f"C 334,858 {inner_pts[0][0]:.1f},795 {inner_pts[0][0]:.1f},670 Z"
    )
    band_jewels = []
    for k in range(1, 30):
        t = k / 30
        if abs(t - 0.5) < 0.028:
            continue
        x, y = arch_point(cx, base_y, rx=327, ry=300, lift_max=70, t=t)
        x2, y2 = arch_point(cx, base_y, rx=327, ry=300, lift_max=70, t=min(1.0, t + 0.005))
        deg = math.degrees(math.atan2(y2 - y, x2 - x))
        if k % 2 == 1:
            band_jewels.append(f"<polygon points='{star_poly(x, y, 8, 9.2, 4.0, deg)}' fill='url(#goldBright)' opacity='0.95'/>")
        else:
            band_jewels.append(
                f"<g transform='translate({x:.1f} {y:.1f}) rotate({deg:.1f})'>"
                f"<polygon points='-8.5,0 0,-4.4 8.5,0 0,4.4' fill='url(#gold)' opacity='0.92'/>"
                f"<circle cx='0' cy='0' r='1.7' fill='#140E07'/></g>"
            )
    lobes = 11
    cpts = [arch_point(cx, base_y, rx=294, ry=268, lift_max=61, t=k / lobes) for k in range(lobes + 1)]
    scallop_d = [f"M {cpts[0][0]:.1f},{cpts[0][1]:.1f}"]
    cusp_beads = []
    for k in range(lobes):
        x0, y0 = cpts[k]
        x1, y1 = cpts[k + 1]
        mx, my = (x0 + x1) / 2.0, (y0 + y1) / 2.0
        dx, dy = x1 - x0, y1 - y0
        sl = math.hypot(dx, dy)
        nx, ny = dy / sl, -dx / sl
        if (mx + nx * 10 - cx) * (mx - cx) + (my + ny * 10 - (base_y + 40)) * (my - (base_y + 40)) < 0:
            nx, ny = -nx, -ny
        bulge = 19.0 if k != lobes // 2 else 25.0
        scallop_d.append(f"Q {mx + nx * bulge:.1f},{my + ny * bulge:.1f} {x1:.1f},{y1:.1f}")
        if 0 < k < lobes:
            cusp_beads.append(f"<circle cx='{x0:.1f}' cy='{y0:.1f}' r='3.5' fill='url(#goldBright)'/>")

    niche_svg = f"<path d='{niche_d}' fill='url(#nicheInterior)'/>" if include_niche else ""
    return f"""
    {niche_svg}
    <g filter='url(#shadow)'>
      <path d='{band_fill_d}' fill='#140F09' fill-opacity='{"1" if include_niche else "0.55"}'/>
      <path d='{mid_d}' fill='none' stroke='#A7772C' stroke-width='1.5' opacity='0.62'/>
      {''.join(band_jewels)}
      <path d='{outer_d}' fill='none' stroke='url(#gold)' stroke-width='6.4' stroke-linecap='round' stroke-linejoin='round'/>
      <path d='{outer_d}' fill='none' stroke='#FFF6D8' stroke-width='1.3' opacity='0.65'/>
      <path d='{inner_d}' fill='none' stroke='url(#gold)' stroke-width='4.2' stroke-linecap='round' stroke-linejoin='round'/>
      <path d='{' '.join(scallop_d)}' fill='none' stroke='url(#goldBright)' stroke-width='2.6' opacity='0.92'/>
      {''.join(cusp_beads)}
    </g>
    """


def build_royal_spandrels():
    left = """
      <path d='M 476 116 C 424 108, 366 126, 316 164 C 266 202, 214 264, 182 332' stroke-width='3.6'/>
      <path d='M 442 118 C 414 92, 372 90, 354 114 C 340 132, 354 152, 374 146 C 388 142, 388 126, 376 124' stroke-width='3.1'/>
      <path d='M 338 154 C 296 136, 252 156, 244 190 C 238 214, 260 232, 282 222 C 296 214, 292 196, 276 196' stroke-width='3.1'/>
      <path d='M 244 234 C 206 230, 174 260, 176 294 C 178 318, 200 326, 214 314' stroke-width='2.9'/>
      <path d='M 392 100 C 388 80, 412 72, 424 88 C 430 98, 412 108, 392 100 Z' fill='url(#gold)' stroke='none'/>
      <path d='M 282 150 C 272 132, 292 118, 308 132 C 316 140, 300 154, 282 150 Z' fill='url(#gold)' stroke='none'/>
      <path d='M 206 232 C 190 220, 202 200, 220 208 C 230 214, 222 232, 206 232 Z' fill='url(#gold)' stroke='none'/>
      <circle cx='456' cy='96' r='4.2' fill='url(#goldBright)' stroke='none'/>
      <circle cx='316' cy='128' r='3.6' fill='url(#goldBright)' stroke='none'/>
      <circle cx='226' cy='198' r='3.4' fill='url(#goldBright)' stroke='none'/>
      <path d='M 168 515 C 160 538, 134 542, 126 524 C 120 510, 134 494, 148 502' stroke-width='4.6'/>
      <path d='M 168 515 L 168 626 C 168 708, 212 778, 286 826' stroke-width='3.2' opacity='0.78'/>
      <path d='M 184 515 L 184 622 C 184 698, 224 764, 294 810' stroke-width='1.6' opacity='0.52'/>
      <circle cx='168' cy='558' r='4.2' fill='url(#goldBright)' stroke='none'/>
      <polygon points='168,582 174,592 168,602 162,592' fill='url(#gold)' stroke='none'/>
    """
    return f"""
    <g fill='none' stroke='url(#gold)' stroke-linecap='round' stroke-linejoin='round' filter='url(#shadow)'>
      <g>{left}</g>
      <g transform='translate(1024,0) scale(-1,1)'>{left}</g>
    </g>
    """


def build_mushaf_emblem():
    rays = "".join(
        f"<line x1='{polar(512, 286, 48, -150 + i*10)[0]:.1f}' y1='{polar(512, 286, 48, -150 + i*10)[1]:.1f}' "
        f"x2='{polar(512, 286, 106 if i%2==0 else 86, -150 + i*10)[0]:.1f}' y2='{polar(512, 286, 106 if i%2==0 else 86, -150 + i*10)[1]:.1f}' "
        f"stroke='#FBE6B2' stroke-width='{1.8 if i%2==0 else 1.1}' opacity='{0.55 if i%2==0 else 0.32}'/>"
        for i in range(13)
    )
    return f"""
    <g filter='url(#shadow)'>
      <path d='M 512 125 L 512 72' stroke='url(#gold)' stroke-width='4.8' stroke-linecap='round'/>
      <path d='M 494 114 C 502 106, 522 106, 530 114 C 522 124, 502 124, 494 114 Z' fill='url(#gold)'/>
      <circle cx='512' cy='92' r='7.2' fill='url(#goldBright)'/>
      <path d='M 512 40 C 526 58, 528 74, 512 82 C 496 74, 498 58, 512 40 Z' fill='url(#gold)'/>
      <path d='M 512 48 C 519 60, 520 70, 512 75 C 504 70, 505 60, 512 48 Z' fill='#FFF6D8' opacity='0.52'/>
    </g>
    <g>
      <circle cx='512' cy='290' r='132' fill='url(#crescentAura)'/>
      {rays}
      <g filter='url(#shadow)'>
        <polygon points='{star_poly(512, 224, 8, 22, 9, -90)}' fill='url(#goldBright)'/>
        <circle cx='512' cy='224' r='4.2' fill='#181209'/>
        <path d='M 442 362 L 506 312 L 518 312 L 582 362 L 566 362 L 512 322 L 458 362 Z' fill='url(#gold)'/>
        <path d='M 446 300 L 512 332 L 578 300' fill='none' stroke='url(#gold)' stroke-width='6' stroke-linecap='round' stroke-linejoin='round'/>
        <path d='M 512 324 C 492 310, 456 298, 424 304 L 414 252 C 450 246, 490 258, 512 276 Z'
              fill='#1E170C' stroke='url(#gold)' stroke-width='4.5' stroke-linejoin='round'/>
        <path d='M 512 324 C 532 310, 568 298, 600 304 L 610 252 C 574 246, 534 258, 512 276 Z'
              fill='#19130A' stroke='url(#gold)' stroke-width='4.5' stroke-linejoin='round'/>
        <path d='M 424 304 C 456 304, 492 316, 512 330 C 532 316, 568 304, 600 304'
              fill='none' stroke='url(#goldBright)' stroke-width='2.6' stroke-linecap='round'/>
        <path d='M 432 266 C 458 263, 484 270, 500 282 M 435 280 C 460 277, 485 284, 500 295 M 438 293 C 462 290, 486 297, 500 308'
              fill='none' stroke='url(#goldBright)' stroke-width='2.2' stroke-linecap='round' opacity='0.82'/>
        <path d='M 592 266 C 566 263, 540 270, 524 282 M 589 280 C 564 277, 539 284, 524 295 M 586 293 C 562 290, 538 297, 524 308'
              fill='none' stroke='url(#goldBright)' stroke-width='2.2' stroke-linecap='round' opacity='0.82'/>
        <line x1='512' y1='276' x2='512' y2='328' stroke='url(#goldBright)' stroke-width='3'/>
      </g>
    </g>
    """


def build_royal_lower_cartouche():
    return f"""
    <g filter='url(#shadow)' fill='none' stroke='url(#gold)' stroke-linecap='round' stroke-linejoin='round'>
      <line x1='240' y1='864' x2='784' y2='864' stroke='url(#goldLine)' stroke-width='3.2'/>
      <path d='M 294 846 C 336 864, 386 854, 424 854 C 456 854, 482 874, 512 898 C 542 874, 568 854, 600 854 C 638 854, 688 864, 730 846' stroke-width='3.8'/>
      <path d='M 366 878 C 414 892, 466 896, 512 924 C 558 896, 610 892, 658 878' stroke-width='2.6' opacity='0.88'/>
      <path d='M 294 846 C 276 838, 268 854, 280 864 C 288 870, 298 864, 294 856' stroke-width='2.8'/>
      <path d='M 730 846 C 748 838, 756 854, 744 864 C 736 870, 726 864, 730 856' stroke-width='2.8'/>
      <rect x='496' y='848' width='32' height='32' rx='2' fill='#151009' stroke='url(#gold)' stroke-width='3'/>
      <rect x='496' y='848' width='32' height='32' rx='2' transform='rotate(45 512 864)' fill='#151009' stroke='url(#gold)' stroke-width='3'/>
      <polygon points='{star_poly(512, 864, 8, 12.5, 5.2, -90)}' fill='url(#goldBright)' stroke='none'/>
      <circle cx='462' cy='864' r='4.8' fill='url(#goldBright)' stroke='none'/>
      <circle cx='562' cy='864' r='4.8' fill='url(#goldBright)' stroke='none'/>
      <polygon points='414,864 424,858 434,864 424,870' fill='url(#gold)' stroke='none'/>
      <polygon points='610,864 600,858 590,864 600,870' fill='url(#gold)' stroke='none'/>
      <path d='M 512 924 C 520 936, 520 946, 512 954 C 504 946, 504 936, 512 924 Z' fill='url(#gold)' stroke='none'/>
    </g>
    """


def build_option4_svg(scale=1.0, ground=True, include_shamsa=True):
    tw = 592.0
    th = tw * SZ_CALLIG[1] / SZ_CALLIG[0]
    callig = f"<image href='{URI_CALLIG}' x='{512 - tw/2:.1f}' y='{608 - th/2:.1f}' width='{tw:.1f}' height='{th:.1f}' filter='url(#calligShadow)'/>"
    bg_rect = "<rect width='1024' height='1024' fill='url(#bg)'/>" if ground else ""
    shamsa_g = f"<g mask='url(#shamsaMask)'>{build_royal_girih_shamsa(512, 512)}</g>" if include_shamsa else ""

    return f"""<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'>
    <defs>
      <radialGradient id='bg' cx='50%' cy='44%' r='64%'>
        <stop offset='0%' stop-color='#473419'/>
        <stop offset='38%' stop-color='#20180D'/>
        <stop offset='74%' stop-color='#0F0C08'/>
        <stop offset='100%' stop-color='#070604'/>
      </radialGradient>
      <radialGradient id='nicheInterior' cx='50%' cy='34%' r='58%'>
        <stop offset='0%' stop-color='#332511' stop-opacity='0.78'/>
        <stop offset='42%' stop-color='#151009' stop-opacity='0.82'/>
        <stop offset='100%' stop-color='#090705' stop-opacity='0.90'/>
      </radialGradient>
      <radialGradient id='crescentAura' cx='50%' cy='50%' r='50%'>
        <stop offset='0%' stop-color='#FFF0BE' stop-opacity='0.44'/>
        <stop offset='42%' stop-color='#DDB058' stop-opacity='0.16'/>
        <stop offset='100%' stop-color='#DDB058' stop-opacity='0'/>
      </radialGradient>
      <linearGradient id='gold' x1='10%' y1='0%' x2='90%' y2='100%'>
        <stop offset='0%' stop-color='#FFF8DD'/>
        <stop offset='22%' stop-color='#F8DC99'/>
        <stop offset='50%' stop-color='#DCAD58'/>
        <stop offset='78%' stop-color='#B58231'/>
        <stop offset='100%' stop-color='#875B1A'/>
      </linearGradient>
      <linearGradient id='goldBright' x1='0%' y1='0%' x2='100%' y2='100%'>
        <stop offset='0%' stop-color='#FFFBE9'/>
        <stop offset='48%' stop-color='#F0CC7B'/>
        <stop offset='100%' stop-color='#A87628'/>
      </linearGradient>
      <linearGradient id='goldLine' gradientUnits='userSpaceOnUse' x1='240' y1='0' x2='784' y2='0'>
        <stop offset='0%' stop-color='#A6762C' stop-opacity='0'/>
        <stop offset='20%' stop-color='#DDB362' stop-opacity='0.92'/>
        <stop offset='50%' stop-color='#FFF6D8' stop-opacity='1'/>
        <stop offset='80%' stop-color='#DDB362' stop-opacity='0.92'/>
        <stop offset='100%' stop-color='#A6762C' stop-opacity='0'/>
      </linearGradient>
      <radialGradient id='shamsaFade' cx='50%' cy='50%' r='52%'>
        <stop offset='0%' stop-color='white' stop-opacity='0.35'/>
        <stop offset='54%' stop-color='white' stop-opacity='0.96'/>
        <stop offset='88%' stop-color='white' stop-opacity='0.68'/>
        <stop offset='100%' stop-color='white' stop-opacity='0'/>
      </radialGradient>
      <mask id='shamsaMask'><rect width='1024' height='1024' fill='url(#shamsaFade)'/></mask>
      <filter id='shadow' x='-15%' y='-15%' width='130%' height='130%'>
        <feDropShadow dx='0' dy='8' stdDeviation='9' flood-color='#000000' flood-opacity='0.82'/>
      </filter>
      <filter id='calligShadow' x='-15%' y='-15%' width='130%' height='130%'>
        <feDropShadow dx='0' dy='10' stdDeviation='12' flood-color='#000000' flood-opacity='0.88'/>
      </filter>
    </defs>
    {bg_rect}
    <g transform='translate(512 512) scale({scale}) translate(-512 -512)'>
      {shamsa_g}
      <g transform='translate(512 512) scale(0.90) translate(-512 -506)'>
        {build_jeweled_mihrab_band(512, 515, include_niche=ground)}
        {build_royal_spandrels()}
        {build_mushaf_emblem()}
        {callig}
        {build_royal_lower_cartouche()}
      </g>
    </g>
    </svg>"""


def build_monochrome_svg(scale=0.66):
    """Crisp 1-color white silhouette for Android 13+ Material You themed icons."""
    outer_d, _ = sample_arch_path(512, 515, rx=344, ry=316, lift_max=74)
    inner_d, _ = sample_arch_path(512, 515, rx=310, ry=284, lift_max=66)
    tw = 610.0
    th = tw * SZ_CALLIG[1] / SZ_CALLIG[0]
    callig_w = f"<image href='{URI_CALLIG_WHITE}' x='{512 - tw/2:.1f}' y='{615 - th/2:.1f}' width='{tw:.1f}' height='{th:.1f}'/>"
    return f"""<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1024 1024'>
    <g transform='translate(512 512) scale({scale}) translate(-512 -512)'>
      <g transform='translate(512 512) scale(0.94) translate(-512 -506)'>
        <!-- Clean Mihrab double arch -->
        <path d='{outer_d}' fill='none' stroke='#FFFFFF' stroke-width='16' stroke-linecap='round' stroke-linejoin='round'/>
        <path d='{inner_d}' fill='none' stroke='#FFFFFF' stroke-width='7' stroke-linecap='round' stroke-linejoin='round' opacity='0.85'/>
        <!-- Apex finial -->
        <path d='M 512 125 L 512 72' stroke='#FFFFFF' stroke-width='10' stroke-linecap='round'/>
        <path d='M 512 36 C 530 58, 532 76, 512 86 C 492 76, 494 58, 512 36 Z' fill='#FFFFFF'/>
        <!-- 8-pointed star & Open Mushaf on Rehal -->
        <polygon points='{star_poly(512, 224, 8, 28, 11.5, -90)}' fill='#FFFFFF'/>
        <path d='M 436 368 L 504 314 L 520 314 L 588 368 L 566 368 L 512 326 L 458 368 Z' fill='#FFFFFF'/>
        <path d='M 512 328 C 490 312, 454 300, 420 306 L 408 248 C 446 242, 488 256, 512 276 Z'
              fill='none' stroke='#FFFFFF' stroke-width='11' stroke-linejoin='round'/>
        <path d='M 512 328 C 534 312, 570 300, 604 306 L 616 248 C 578 242, 536 256, 512 276 Z'
              fill='none' stroke='#FFFFFF' stroke-width='11' stroke-linejoin='round'/>
        <!-- Sculpted رفيقي silhouette -->
        {callig_w}
        <!-- Lower balanced Tazhib finial -->
        <path d='M 300 860 C 370 866, 440 860, 512 894 C 584 860, 654 866, 724 860'
              fill='none' stroke='#FFFFFF' stroke-width='10' stroke-linecap='round'/>
        <polygon points='{star_poly(512, 864, 8, 22, 10, -90)}' fill='#FFFFFF'/>
      </g>
    </g>
    </svg>"""


def chrome_render(svg_str, bg_hex, px=1024, dpr=2):
    tmp_dir = tempfile.gettempdir()
    html_p = os.path.join(tmp_dir, "rafiki_icon_render.html")
    png_p = os.path.join(tmp_dir, f"rafiki_icon_{bg_hex.strip('#')}.png")
    html = f"""<!DOCTYPE html><html><head><meta charset='utf-8'><style>
    *{{margin:0;padding:0}} html,body{{width:{px}px;height:{px}px;overflow:hidden;background:{bg_hex}}}
    svg{{display:block;width:{px}px;height:{px}px}}
    </style></head><body>{svg_str}</body></html>"""
    with open(html_p, "w", encoding="utf-8") as f:
        f.write(html)
    subprocess.run(
        [
            CHROME,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            f"--window-size={px},{px}",
            f"--force-device-scale-factor={dpr}",
            f"--screenshot={png_p}",
            "file:///" + html_p.replace("\\", "/"),
        ],
        check=True,
    )
    im = Image.open(png_p).convert("RGB")
    if im.size != (px, px):
        im = im.resize((px, px), Image.Resampling.LANCZOS)
    return im


def chrome_render_rgba(svg_str, px=1024, dpr=2):
    """Exact two-pass black/white difference matting for bit-perfect RGBA alpha."""
    im_b = np.array(chrome_render(svg_str, "#000000", px=px, dpr=dpr), dtype=np.float32)
    im_w = np.array(chrome_render(svg_str, "#FFFFFF", px=px, dpr=dpr), dtype=np.float32)
    alpha = 1.0 - np.mean(im_w - im_b, axis=2) / 255.0
    alpha = np.clip(alpha, 0.0, 1.0)
    rgb = np.zeros_like(im_b)
    mask = alpha > 0.002
    rgb[mask] = np.clip(im_b[mask] / alpha[mask, None], 0.0, 255.0)
    rgba = np.dstack([rgb, alpha * 255.0]).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def save_rounded(im_rgb, size, radius_ratio, out_path):
    res = im_rgb.resize((size, size), Image.Resampling.LANCZOS).convert("RGBA")
    rad = max(1, round(size * radius_ratio))
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius=rad, fill=255)
    res.putalpha(mask)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    res.save(out_path, "PNG")


def save_resized(im, size, out_path, mode=None):
    res = im.resize((size, size), Image.Resampling.LANCZOS)
    if mode:
        res = res.convert(mode)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    res.save(out_path, "PNG")


def main():
    print("1/4 Building SVG masters...")
    svg_full = build_option4_svg(scale=1.0, ground=True, include_shamsa=True)
    svg_safe = build_option4_svg(scale=0.80, ground=True, include_shamsa=True)
    svg_fg_adaptive = build_option4_svg(scale=0.66, ground=False, include_shamsa=True)
    svg_fg_launch = build_option4_svg(scale=0.92, ground=False, include_shamsa=True)
    svg_mono = build_monochrome_svg(scale=0.65)

    # Save master SVG to design/rafik_mark.svg (matches DESIGN.md)
    with open(os.path.join(DESIGN_DIR, "rafik_mark.svg"), "w", encoding="utf-8") as f:
        f.write(svg_full)

    print("2/4 Rendering high-res masters (2x supersampled)...")
    im_full = chrome_render(svg_full, "#070604", px=1024, dpr=2)
    im_safe = chrome_render(svg_safe, "#070604", px=1024, dpr=2)
    im_fg_adaptive = chrome_render_rgba(svg_fg_adaptive, px=1024, dpr=2)
    im_fg_launch = chrome_render_rgba(svg_fg_launch, px=1024, dpr=2)
    im_mono = chrome_render_rgba(svg_mono, px=1024, dpr=2)

    # Save 1024px master PNG into design/
    im_full.save(os.path.join(DESIGN_DIR, "rafiki_logo_master.png"), "PNG")

    print("3/4 Exporting platform icons...")
    count = 0

    # Flutter app assets
    save_resized(im_full, 512, os.path.join(ROOT, "assets/images/icon-512.png"), "RGB")
    save_resized(im_safe, 512, os.path.join(ROOT, "assets/images/icon-maskable-512.png"), "RGB")
    save_rounded(im_full, 384, 25 / 108.0, os.path.join(ROOT, "assets/images/logo.png"))
    count += 3

    # Android legacy mipmaps + adaptive foreground + monochrome themed icons
    res_dir = os.path.join(ROOT, "android/app/src/main/res")
    for folder, size, fg_size in [
        ("mdpi", 48, 108),
        ("hdpi", 72, 162),
        ("xhdpi", 96, 216),
        ("xxhdpi", 144, 324),
        ("xxxhdpi", 192, 432),
    ]:
        save_rounded(im_full, size, 22 / 108.0, os.path.join(res_dir, f"mipmap-{folder}/ic_launcher.png"))
        save_resized(im_fg_adaptive, fg_size, os.path.join(res_dir, f"drawable-{folder}/ic_launcher_foreground.png"), "RGBA")
        save_resized(im_mono, fg_size, os.path.join(res_dir, f"drawable-{folder}/ic_launcher_monochrome.png"), "RGBA")
        count += 3

    # Remove old Kaaba vector monochrome XML so Android resolves drawable-*/ic_launcher_monochrome.png
    old_mono_xml = os.path.join(res_dir, "drawable/ic_launcher_monochrome.xml")
    if os.path.exists(old_mono_xml):
        os.remove(old_mono_xml)
        print("Removed legacy Kaaba monochrome XML:", old_mono_xml)

    # iOS AppIcon (opaque RGB, no alpha per Apple Store rules)
    ios_appicon = os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset")
    for name in sorted(os.listdir(ios_appicon)):
        m = re.search(r"-([\d.]+)x[\d.]+@(\d)x\.png$", name)
        if m:
            px = round(float(m.group(1)) * int(m.group(2)))
            save_resized(im_full, px, os.path.join(ios_appicon, name), "RGB")
            count += 1

    # iOS LaunchImage (transparent artwork)
    ios_launch = os.path.join(ROOT, "ios/Runner/Assets.xcassets/LaunchImage.imageset")
    for suffix, px in [("", 168), ("@2x", 336), ("@3x", 504)]:
        save_resized(im_fg_launch, px, os.path.join(ios_launch, f"LaunchImage{suffix}.png"), "RGBA")
        count += 1

    # Flutter Web icons
    for px in (192, 512):
        save_resized(im_full, px, os.path.join(ROOT, f"web/icons/Icon-{px}.png"), "RGB")
        save_resized(im_safe, px, os.path.join(ROOT, f"web/icons/Icon-maskable-{px}.png"), "RGB")
        count += 2
    save_rounded(im_full, 192, 22 / 108.0, os.path.join(ROOT, "web/favicon.png"))
    count += 1

    # Root PWA icons
    save_resized(im_full, 192, os.path.join(REPO_ROOT, "icon-192.png"), "RGB")
    save_resized(im_full, 512, os.path.join(REPO_ROOT, "icon-512.png"), "RGB")
    save_resized(im_safe, 512, os.path.join(REPO_ROOT, "icon-maskable-512.png"), "RGB")
    count += 3

    print(f"4/4 Done! Exported {count} icon files cleanly.")


if __name__ == "__main__":
    main()
