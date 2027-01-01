"""The figures of the dice: writes src/page/numbers.json, with the outlines 0 to 9 of each font, 1000 high.
Cinzel's are kept as they are. The others come from the npm packages @fontsource/<name>: python3 src/fonts/pack.py <folder with node_modules>
All these fonts have the SIL Open Font License."""
import json, pathlib, sys
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

FONTS = {"oxanium": 800, "new-rocker": 400, "creepster": 400, "rye": 400, "emilys-candy": 400, "metal-mania": 400, "iceberg": 400, "pirata-one": 400, "audiowide": 400, "mystery-quest": 400}
out = pathlib.Path(__file__).parent.parent / "page" / "numbers.json"; all_ = json.loads(out.read_text()); all_ = {"cinzel": all_.get("cinzel", all_)}
for name, weight in FONTS.items():
    font = TTFont(pathlib.Path(sys.argv[1]) / f"node_modules/@fontsource/{name}/files/{name}-latin-{weight}-normal.woff2"); glyphs, cmap = font.getGlyphSet(), font.getBestCmap(); names = [cmap[ord(d)] for d in "0123456789"]
    def box(n): p = BoundsPen(glyphs); glyphs[n].draw(p); return p.bounds
    _, low, _, top = box(names[1]); k = 1000 / (top - low); figures, widths = [], []
    for n in names:
        pen = SVGPathPen(glyphs, ntos=lambda v: str(round(v))); glyphs[n].draw(TransformPen(pen, (k, 0, 0, k, 0, -low * k))); b = box(n); figures.append(pen.getCommands()); widths.append([round(b[0] * k), round(b[2] * k), round(glyphs[n].width * k)])
    all_[name] = {"figures": figures, "widths": widths}
out.write_text(json.dumps(all_, separators=(",", ":"))); print(out, out.stat().st_size, {n: max(w[2] for w in f["widths"]) for n, f in all_.items()})
