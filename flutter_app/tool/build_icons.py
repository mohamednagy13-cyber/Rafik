#!/usr/bin/env python3
"""Builds assets/fonts/RafikIcons.ttf and lib/theme/rafik_icons.dart.

The drawings are Hugeicons' free set (MIT, assets/licenses/hugeicons.txt), as
packed by @iconify-json/hugeicons, and four of Rafiqy's own below.

    npm pack @iconify-json/hugeicons   # unpack it, then
    pip install fonttools picosvg
    python3 tool/build_icons.py path/to/icons.json
"""
import json
import pathlib
import sys

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.misc.transform import Transform
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from picosvg.svg import SVG

ROOT = pathlib.Path(__file__).resolve().parent.parent
EM = 1000

_LINE = (
    '<g fill="none" stroke="currentColor" stroke-width="1.5" '
    'stroke-linecap="round" stroke-linejoin="round">'
)
OWN = {
    # Two hands raised side by side, as in a dua.
    "own-palms": _LINE
    + '<path d="M11.2 20.5v-6.2c0-1.4-.5-2.6-1.5-3.6L8.2 9.2M11.2 20.5H8.3c-1 0-1.9-.4-2.6-1.1l-1.9-2.1c-.8-.9-1.3-2-1.3-3.2V9.3a1 1 0 0 1 2 0v3.2M4.5 9.3V6.2a1 1 0 0 1 2 0v5.3M6.5 6.2V4.6a1 1 0 0 1 2 0v5.7M8.5 5.7a1 1 0 0 1 2 0v5.9"/>'
    '<path d="M12.8 20.5v-6.2c0-1.4.5-2.6 1.5-3.6l1.5-1.5M12.8 20.5h2.900c1 0 1.9-.4 2.6-1.100l1.9-2.100c.8-.9 1.3-2 1.3-3.200V9.300a1 1 0 0 0-2 0v3.200M19.5 9.300V6.200a1 1 0 0 0-2 0v5.300M17.5 6.200V4.600a1 1 0 0 0-2 0v5.700M15.5 5.700a1 1 0 0 0-2 0v5.9"/></g>',
    "own-compass": _LINE
    + '<circle cx="12" cy="12" r="9.5"/><path d="M16 8l-2.3 5.700L8 16l2.3-5.700z"/></g>',
    "own-disc": '<circle cx="12" cy="12" r="9.5" fill="currentColor"/>',
    "own-radio-on": _LINE
    + '<circle cx="12" cy="12" r="9.5"/></g>'
    '<circle cx="12" cy="12" r="5" fill="currentColor"/>',
}

# name in Dart: (drawing, how). "fill" also fills the drawing's outer shape;
# "badge" is a full disc with the mark cut out of it. A trailing * mirrors the
# icon in Arabic and Urdu.
ICONS = {
    "add": ("plus-sign", ""),
    "addCircleOutline": ("plus-sign-circle", ""),
    "addLocation": ("location-add-01", ""),
    "altRoute": ("route-01", ""),
    "arrowBack*": ("arrow-left-02", ""),
    "arrowDownward": ("arrow-down-02", ""),
    "arrowForward*": ("arrow-right-02", ""),
    "arrowUpward": ("arrow-up-02", ""),
    "autoAwesome": ("stars", ""),
    "autoStories": ("quran-02", ""),
    "bedtime": ("moon-02", ""),
    "block": ("blocked", ""),
    "bookmark": ("bookmark-01", "fill"),
    "bookmarkAdd": ("bookmark-add-01", ""),
    "calendarMonth": ("calendar-03", ""),
    "call": ("call", ""),
    "check": ("tick-02", ""),
    "checkCircle": ("checkmark-circle-02", "badge"),
    "checkCircleOutline": ("checkmark-circle-02", ""),
    "checklist": ("check-list", ""),
    "chevronLeft*": ("arrow-left-01", ""),
    "chevronRight*": ("arrow-right-01", ""),
    "circle": ("own-disc", ""),
    "close": ("cancel-01", ""),
    "cloudDownload": ("cloud-download", ""),
    "copy": ("copy-01", ""),
    "counter": ("tasbih", ""),
    "darkMode": ("moon-02", ""),
    "dates": ("dates", ""),
    "deleteOutline": ("delete-02", ""),
    "directionsWalk": ("walking", ""),
    "diversity": ("user-group", ""),
    "doNotTouch": ("unavailable", ""),
    "doneAll": ("tick-double-02", ""),
    "door": ("door-01", ""),
    "download": ("download-04", ""),
    "downloadDone": ("checkmark-circle-01", ""),
    "dua": ("own-palms", ""),
    "edit": ("pencil-edit-02", ""),
    "editLocation": ("maps-editing", ""),
    "emergency": ("ambulance", ""),
    "errorOutline": ("alert-circle", ""),
    "expandMore": ("arrow-down-01", ""),
    "explore": ("own-compass", ""),
    "familyRestroom": ("user-multiple", ""),
    "favoriteBorder": ("favourite", ""),
    "festival": ("tent", ""),
    "greetingCard": ("mail-love-01", ""),
    "hadith": ("books-02", ""),
    "flag": ("flag-02", ""),
    "formatListBulleted": ("left-to-right-list-bullet", ""),
    "formatListNumbered": ("left-to-right-list-number", ""),
    "gpsFixed": ("gps-01", ""),
    "gpsNotFixed": ("gps-off-01", ""),
    "graphicEq": ("audio-wave-01", ""),
    "handshake": ("agreement-02", ""),
    "headphones": ("headphones", ""),
    "helpCircle": ("help-circle", ""),
    "history": ("clock-04", ""),
    "hotel": ("hotel-01", ""),
    "image": ("image-01", ""),
    "infoOutline": ("information-circle", ""),
    "iosShare": ("share-03", ""),
    "kaaba": ("kaaba-01", ""),
    "landscape": ("mountain", ""),
    "lantern": ("lantern", ""),
    "lightMode": ("sun-03", ""),
    "locationCity": ("city-01", ""),
    "locationOff": ("location-offline-01", ""),
    "locationOn": ("location-01", ""),
    "lockOutline": ("square-lock-02", ""),
    "lockReset": ("reset-password", ""),
    "luggage": ("luggage-01", ""),
    "map": ("maps", ""),
    "menuBook": ("quran-01", ""),
    "moreTime": ("clock-add", ""),
    "mosque": ("mosque-01", ""),
    "myLocation": ("gps-01", ""),
    "navigation": ("navigation-03", "fill"),
    "nearMe": ("navigation-03", ""),
    "nightlight": ("ramadhan-month", ""),
    "nightsStay": ("moon-02", ""),
    "notificationsActive": ("notification-03", ""),
    "notificationsNone": ("notification-off-01", ""),
    "offlinePin": ("checkmark-badge-01", ""),
    "openInNew": ("link-square-02", ""),
    "palette": ("paint-board", ""),
    "panTool": ("own-palms", ""),
    "personAdd": ("user-add-01", ""),
    "pinDrop": ("pin-location-01", ""),
    "place": ("location-01", ""),
    "playArrow": ("play", "fill"),
    "playCircle": ("play-circle", ""),
    "palm": ("tree-palm", ""),
    "prayerRug": ("prayer-rug-01", ""),
    "prophetsMosque": ("the-prophets-mosque", ""),
    "public": ("globe-02", ""),
    "radioButtonChecked": ("own-radio-on", ""),
    "radioButtonOff": ("circle", ""),
    "refresh": ("refresh", ""),
    "remove": ("minus-sign", ""),
    "removeCircleOutline": ("minus-sign-circle", ""),
    "replay": ("reload", ""),
    "restartAlt": ("reload", ""),
    "restaurant": ("dates", ""),
    "rotateLeft": ("undo", ""),
    "rule": ("task-01", ""),
    "saveAlt": ("download-04", ""),
    "search": ("search-01", ""),
    "send*": ("sent", ""),
    "settings": ("setting-07", ""),
    "share": ("share-08", ""),
    "shield": ("security-check", ""),
    "south": ("arrow-down-02", ""),
    "star": ("star", "fill"),
    "starOutline": ("star", ""),
    "stop": ("stop", "fill"),
    "stopCircle": ("stop-circle", ""),
    "sunAfternoon": ("sun-01", ""),
    "sunHigh": ("sun-02", ""),
    "sunrise": ("sunrise", ""),
    "sunset": ("sunset", ""),
    "taskAlt": ("prayer-rug-01", ""),
    "textFields": ("text-font", ""),
    "touchApp": ("touch-01", ""),
    "translate": ("translate", ""),
    "tune": ("sliders-horizontal", ""),
    "undo*": ("undo", ""),
    "volumeUp": ("volume-high", ""),
    "volunteerActivism": ("own-palms", ""),
    "wayBack": ("mosque-location", ""),
    "wbSunny": ("sun-03", ""),
    "wbTwilight": ("sunrise", ""),
    "widgets": ("dashboard-square-02", ""),
    "woman": ("user", ""),
}


def outline(body, how):
    """The drawing as one filled path, in its 24 by 24 grid."""
    svg = SVG.fromstring(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">%s</svg>'
        % body.replace("currentColor", "#000")
    ).topicosvg()
    shape = pathops.Path()
    for part in svg.shapes():
        _draw(part, shape)
    shape.simplify()
    if not how:
        return shape
    # The outer contours alone, which fills every hole.
    outer = pathops.Path()
    contours = list(shape.contours)
    for i, contour in enumerate(contours):
        inside = any(
            j != i and _within(contour.bounds, other.bounds)
            for j, other in enumerate(contours)
        )
        if not inside:
            contour.draw(outer.getPen())
    outer.simplify()
    if how == "fill":
        return outer
    # A badge: the disc without its inner mark, a little heavier to read.
    mark = pathops.Path()
    for contour in contours:
        if _within(contour.bounds, outer.bounds) and _width(contour) < 14:
            contour.draw(mark.getPen())
    bold = pathops.Path(mark)
    bold.stroke(0.5, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    mark = pathops.op(mark, bold, pathops.PathOp.UNION)
    return pathops.op(outer, mark, pathops.PathOp.DIFFERENCE)


def _draw(part, shape):
    pen = shape.getPen()
    for cmd, args in part.as_path().absolute().explicit_lines().expand_shorthand().arcs_to_cubics():
        if cmd == "M":
            if getattr(_draw, "open", False):
                pen.endPath()
            pen.moveTo(args)
            _draw.open = True
        elif cmd == "L":
            pen.lineTo(args)
        elif cmd == "C":
            pen.curveTo(args[:2], args[2:4], args[4:])
        elif cmd == "Q":
            pen.qCurveTo(args[:2], args[2:])
        elif cmd == "Z":
            pen.closePath()
            _draw.open = False
        else:
            raise ValueError(cmd)


def _width(contour):
    left, _, right, _ = contour.bounds
    return right - left


def _within(a, b):
    return a != b and a[0] >= b[0] and a[1] >= b[1] and a[2] <= b[2] and a[3] <= b[3]


def main(source):
    drawings = {k: v["body"] for k, v in json.load(open(source))["icons"].items()}
    drawings.update(OWN)
    # Skia closes the hole in this one at exactly 1.5.
    drawings["star"] = drawings["star"].replace('"1.5"', '"1.49"')
    order, cmap, glyphs, lines = [".notdef"], {}, {}, []
    glyphs[".notdef"] = TTGlyphPen(None).glyph()
    codes = {}
    for name in sorted(ICONS):
        drawing, how = ICONS[name]
        if drawing not in drawings:
            sys.exit(f"{name}: no drawing called {drawing}")
        key = (drawing, how)
        if key not in codes:
            code = 0xE000 + len(codes)
            codes[key] = code
            glyph = f"i{code:X}"
            pen = TTGlyphPen(None)
            scale = EM / 24
            outline(drawings[drawing], how).draw(
                TransformPen(
                    Cu2QuPen(pen, 0.6, reverse_direction=True),
                    Transform(scale, 0, 0, -scale, 0, EM),
                )
            )
            order.append(glyph)
            cmap[code] = glyph
            glyphs[glyph] = pen.glyph()
        plain = name.rstrip("*")
        mirror = ", matchTextDirection: true" if name.endswith("*") else ""
        lines.append(
            f"  static const {plain} = IconData(0x{codes[key]:x}, "
            f"fontFamily: _family{mirror});"
        )

    font = FontBuilder(EM, isTTF=True)
    font.setupGlyphOrder(order)
    font.setupCharacterMap(cmap)
    font.setupGlyf(glyphs)
    font.setupHorizontalMetrics({g: (EM, 0) for g in order})
    font.setupHorizontalHeader(ascent=EM, descent=0)
    font.setupNameTable({"familyName": "RafikIcons", "styleName": "Regular"})
    font.setupOS2(sTypoAscender=EM, sTypoDescender=0, usWinAscent=EM, usWinDescent=0)
    font.setupPost()
    font.save(ROOT / "assets/fonts/RafikIcons.ttf")

    (ROOT / "lib/theme/rafik_icons.dart").write_text(
        "// Written by tool/build_icons.py. Change that, not this.\n"
        "import 'package:flutter/widgets.dart';\n\n"
        "/// Rafiqy's icons: one line weight, drawn on a 24 grid. The mosques, the\n"
        "/// Kaaba, the mushaf and the tasbih are from Hugeicons (MIT).\n"
        "abstract final class RafikIcons {\n"
        "  static const _family = 'RafikIcons';\n\n" + "\n".join(lines) + "\n}\n"
    )
    print(len(codes), "drawings,", len(lines), "names")


if __name__ == "__main__":
    main(sys.argv[1])
