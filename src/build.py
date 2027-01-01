# Makes the app out of its parts
#   python3 src/build.py          the app: index.html and sw.js, in the root of the repository
#   python3 src/build.py dev      the page with window.__d20, for the tests, in src/dev
#   python3 src/build.py claude   the page alone, for an artifact in Claude, in src/claude
# The 2 pictures of the carved figures, fx-a.jpg and fx-b.jpg, come from src/figures/carve.sh, and the sounds, sounds.m4a, from src/sounds/pack.py
import base64, hashlib, json, pathlib, re, sys
src = pathlib.Path(__file__).resolve().parent; root = src.parent; kind = sys.argv[1] if len(sys.argv) > 1 else "app"
assert kind in ("app", "dev", "claude"), kind
read = lambda p: (src / p).read_text(encoding="utf-8").strip()
page = (src / "page/page.html").read_text(encoding="utf-8")


def swap(a, b):
    global page
    assert page.count(a) == 1, (page.count(a), a)
    page = page.replace(a, b)


numbers = json.loads(read("page/numbers.json"))
HOOK = "window.__d20 = { epic, epicStart, nextScene, tell, setDice, choose, dress, STYLES, get style() { return style; }, KINDS, facing, get mode() { return mode; }, get fine() { return fine; }, gl, SCENES, get die() { return die; }, get dice() { return dice; }, get shown() { return shown; }, get tape() { return tape; }, reel, get fx() { return fx; }, simulate, draw, say, go, top: () => dice.map(d => topOf(d).n), fate, whereFigure, figuresOf, onTop, FONTS, get dusk() { return dusk; }, NOISES, TURN, stage, get audio() { return audio; }, get air() { return air; }, cover, openBox, get missed() { return missed; } };\n"
for mark, text in {
    "@FONT@": read("page/cinzel.b64"), "@OAK@": read("page/oak.glsl"), "@SHADER@": read("page/shader.glsl").replace("@LIGHT@", read("page/light.glsl")).replace("@SKINS@", read("page/skins.glsl")).replace("@HYPER@", read("page/hyper.glsl")),
    "@PUPPET-PLACE@": read("page/puppet-place.glsl"), "@PUPPET@": read("page/puppet.glsl"), "@SPARKS-PLACE@": read("page/sparks-place.glsl"), "@SPARKS@": read("page/sparks.glsl").replace("@LIGHT@", read("page/light.glsl")),
    "@PHYSICS@": read("page/physics.js"), "@EPIC@": read("page/sounds.js").replace("@CLIPS@", read("sounds/clips.json")).replace("@TURN@", ", ".join(f"{k}: {v}" for k, v in json.loads(read("page/loud.json")).items())).replace("/*CALLS*/", "if (window.__calls) window.__calls.push([name, how, window.__clock]); " if kind == "dev" else "") + "\n\n" + read("page/epic.js").replace("@ATLAS@", read("figures/atlas.json")) + "\n\n" + read("page/fumble.js") + "\n" + read("page/lid.js"),
    "@LOOKS@": base64.b64encode((src / "page/looks.webp").read_bytes()).decode(), "@FIGURES@": json.dumps(numbers), "/*DEV*/\n": HOOK if kind == "dev" else "",
}.items(): swap(mark, text)
cuts = {name: (root / name).read_bytes() for name in ("fx-a.jpg", "fx-b.jpg", "sounds.m4a")}

if kind == "claude":   # there a page may not fetch: it carries its sounds itself
    swap("fetch('sounds.m4a').then(r => { if (!r.ok) throw new Error('sounds ' + r.status); return r.arrayBuffer(); })", f"Promise.resolve('{base64.b64encode(cuts.pop('sounds.m4a')).decode()}').then(s => Uint8Array.from(atob(s), c => c.charCodeAt(0)).buffer)")
if kind != "app":
    out = src / kind; out.mkdir(exist_ok=True); (out / "index.html").write_text(page, encoding="utf-8")
    for name, data in cuts.items(): (out / name).write_bytes(data)
    sys.exit(print(out.relative_to(root), len(page), "characters"))

# the app: an icon, a name, and a copy on the phone for when there is no network
page, n = re.subn(r'<meta name="claude:search"[^>]*>\n', "", page); assert n == 1
swap('<meta name="theme-color"', '''<meta name="description" content="Una scatola di rovere con uno o due dadi, da d3 a d20 più un d100 iperdimensionale, in 11 stili: si lanciano con il dito. Con un 20 succede qualcosa di epico, con un 1 un disastro.">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="apple-mobile-web-app-title" content="Dado giochi di ruolo">
<meta name="robots" content="noindex">
<link rel="manifest" href="manifest.webmanifest">
<link rel="apple-touch-icon" href="icon-180.png">
<link rel="icon" href="icon-512.png">
<meta name="theme-color"''')
urls = {name: f"{name}?v={hashlib.sha256(data).hexdigest()[:8]}" for name, data in cuts.items()}   # the version is in the address, so that a page never meets the pictures of another one
for name, url in urls.items(): swap(f"'{name}'", f"'{url}'")
swap("}\n</script>\n</body>", '''// a copy on the phone, for when there is no network. If a newer box arrives while this one is still shut, or with the sound off before the first throw, it comes at once
const helper = navigator.serviceWorker; if (helper) {
  helper.register('sw.js').catch(() => {});
  helper.addEventListener('message', e => { if (e.data !== 'new' || mode !== 'shut' && (mode !== 'rest' || loud || lately.length || hand.id !== null)) return; try { if (sessionStorage.fresh) return; sessionStorage.fresh = 1; } catch { return; } location.reload(); });
  helper.startMessages?.(); helper.controller?.postMessage('news?');
}
}
</script>
</body>''')
(root / "index.html").write_text(page, encoding="utf-8")
worker = (src / "page/sw.js").read_text(encoding="utf-8"); assert worker.count("'@CUTS@'") == 1
(root / "sw.js").write_text(worker.replace("'@CUTS@'", ", ".join(f"'{u}'" for u in urls.values())), encoding="utf-8")
print("index.html", len(page), "characters, sw.js with", ", ".join(urls.values()))
