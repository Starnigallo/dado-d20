"""The small pictures of the looks in the choice of the dice: writes src/page/looks.webp, one d20 after the other. Run it after a change to page/skins.glsl, then build again.
CHROME=/usr/bin/google-chrome python3 src/looks.py"""
import io, pathlib, subprocess, sys
src = pathlib.Path(__file__).parent; sys.path.insert(0, str(src / "tests"))
from PIL import Image
from phone import *
out = src / "page" / "looks.webp"
if not out.exists(): Image.new("RGB", (8, 8)).save(out)
subprocess.run([sys.executable, src / "build.py", "dev"], check=True); pics = []; size = 116
with phone((402, 874), 3) as c:
    c.add_init_script("const get = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return get.call(this, k, k === 'webgl2' ? { ...o, preserveDrawingBuffer: true } : o); };")
    g = opened(c, Site(src / "dev"), errors=[]); ready(g); g.evaluate("window.requestAnimationFrame = () => 1")
    for i in range(g.evaluate("__d20.STYLES.length")):
        x, y, r = g.evaluate("i => { __d20.dress(i); __d20.setDice([20]); for (let k = 0; k < 60; k++) __d20.simulate(1 / 60); __d20.draw(true); const b = document.getElementById('top').offsetHeight, f = document.getElementById('front').offsetHeight; return [innerWidth / 2, b + (innerHeight - b - f) / 2, __d20.die.r]; }", i)
        a = Image.open(io.BytesIO(g.screenshot(timeout=90000))).convert("RGB"); r *= 1.13; pics.append(a.crop([round(v * 3) for v in (x - r, y - r, x + r, y + r)]).resize((size, size), Image.LANCZOS))
strip = Image.new("RGB", (size * len(pics), size))
for i, a in enumerate(pics): strip.paste(a, (i * size, 0))
strip.save(out, quality=82, method=6); print(out, out.stat().st_size)
