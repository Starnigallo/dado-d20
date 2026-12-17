# Pictures of a scene at some moments, side by side: scene.py out.png drago 1.2 2.1 4.2 [--size 402x874] [--dpr 1] [--cols 5]
# First: python3 src/build.py dev
import argparse, io
from PIL import Image
from phone import SRC, Site, phone, opened, ready
a = argparse.ArgumentParser(); a.add_argument("out"); a.add_argument("name"); a.add_argument("times", nargs="+", type=float); a.add_argument("--size", default="402x874"); a.add_argument("--dpr", type=float, default=1); a.add_argument("--cols", type=int); a = a.parse_args(); size = tuple(int(x) for x in a.size.split("x")); shots, t = [], 0
with phone(size, a.dpr) as c:
    c.add_init_script("const get = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return get.call(this, k, k === 'webgl2' ? { ...o, preserveDrawingBuffer: true } : o); };")
    errors = []; g = opened(c, Site(SRC / "dev"), errors=errors); g.wait_for_timeout(1500)
    if errors: raise SystemExit("\n".join(errors))
    ready(g); g.wait_for_timeout(300); g.evaluate("window.requestAnimationFrame = () => 1"); g.evaluate("n => __d20.epicStart(n)", a.name)   # from here on the clock is ours
    for T in a.times: g.evaluate("([a, b]) => { for (let t = a; t < b - 1e-6; t += 1 / 60) __d20.simulate(1 / 60); __d20.draw(false); }", [t, T]); t = T; shots.append(Image.open(io.BytesIO(g.screenshot(timeout=90000))).convert("RGB"))
cols = a.cols or len(shots); w, h = shots[0].size; sheet = Image.new("RGB", (w * min(cols, len(shots)), h * -(-len(shots) // cols)))
for i, im in enumerate(shots): sheet.paste(im, (i % cols * w, i // cols * h))
sheet.save(a.out); print("\n".join(errors[:3]) or "no errors")
