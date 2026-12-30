# The app on a phone: its manifest, its copy for when there is no network, the notch, and how an update arrives
# First: python3 src/build.py
import json, os, pathlib, shutil, tempfile, time
from phone import SRC, Site, Finger, Checks, phone, opened
FILES = "index.html sw.js manifest.webmanifest icon-180.png icon-512.png fx-a.jpg fx-b.jpg sounds.m4a".split(); check, errors = Checks(), []
with tempfile.TemporaryDirectory() as tmp:
    web = pathlib.Path(tmp) / "web"; folder = web / "dado-d20"; folder.mkdir(parents=True); [shutil.copy(SRC.parent / f, folder / f) for f in FILES]; [os.utime(folder / f, (time.time() - 5000,) * 2) for f in FILES]; site = Site(web)
    plate = "document.getElementById('plate').textContent"
    with phone((402, 874), 1, pathlib.Path(tmp) / "profile") as c:
        g = opened(c, site, "dado-d20/", errors); g.wait_for_timeout(2500); cdp = c.new_cdp_session(g); m = cdp.send("Page.getAppManifest"); check("the manifest is right", not m["errors"] and json.loads(m["data"])["display"] == "standalone", m["errors"]); check("a worker runs", g.evaluate("navigator.serviceWorker.ready.then(r => r.active.state)").startswith("activ"))
        kept = g.evaluate("caches.open('dado-d20').then(c => c.keys()).then(k => k.map(r => new URL(r.url).pathname.split('/').pop()))"); check("all is kept on the phone", set(kept) == set(FILES) - {"index.html", "sw.js"} | {""}, kept)
        cdp.send("Emulation.setSafeAreaInsetsOverride", {"insets": {"top": 62, "topMax": 62, "bottom": 34, "bottomMax": 34, "left": 0, "leftMax": 0, "right": 0, "rightMax": 0}}); g.evaluate("dispatchEvent(new Event('resize'))"); g.wait_for_timeout(500); check("it keeps clear of the notch and the home bar", g.evaluate("[document.getElementById('top').offsetHeight, document.getElementById('front').offsetHeight]") == [96, 108])
        f = Finger(c, g); check("the box is shut, and asks for a tap", g.evaluate(plate) == "Tocca per aprire", g.evaluate(plate)); f.down(190, 400); time.sleep(0.06); f.up(); g.wait_for_timeout(2500); check("a tap opens it", g.evaluate(plate).startswith("Lancia"), g.evaluate(plate)); f.flick(190, 600, 63, -210, 8); g.wait_for_function(f"/^\\d/.test({plate})", timeout=90000); check("a throw gives a number", True, g.evaluate(plate)); check("no errors", not errors, errors[:3]); g.close()
        site.off(); g = opened(c, site, "dado-d20/"); g.wait_for_timeout(2500); check("it opens without a network", g.evaluate("[document.title, document.getElementById('box').width > 0]") == ["Dado giochi di ruolo", True]); check("  with its pictures", g.evaluate("fetch(document.documentElement.innerHTML.match(/fx-a\\.jpg\\?v=\\w+/)[0]).then(r => r.blob()).then(b => b.size)") == (folder / "fx-a.jpg").stat().st_size); g.close()
        f = folder / "index.html"; f.write_text(f.read_text(encoding="utf-8").replace("</head>", "<!-- NEXT -->\n</head>"), encoding="utf-8"); site.on(); g = opened(c, site, "dado-d20/"); g.wait_for_timeout(5000); check("an update shows at the first opening", g.evaluate("document.documentElement.innerHTML.includes('NEXT')")); g.close()
check.end()
