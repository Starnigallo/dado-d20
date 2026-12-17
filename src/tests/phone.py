# What the tests share: a small web server, and Chrome dressed as a phone that draws WebGL without a graphics card
# It needs playwright (pip install playwright). CHROME can name another browser than the one that playwright brings
import contextlib, functools, http.server, os, pathlib, threading, time
from playwright.sync_api import sync_playwright
SRC = pathlib.Path(__file__).resolve().parents[1]
FLAGS = ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--no-sandbox"]


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):   # browsers ask for this by themselves, and the test page has no icon
        if self.path == "/favicon.ico": self.send_response(204); self.end_headers()
        else: super().do_GET()


class Site:   # a folder, served as a site. It can go off the air, and come back
    def __init__(self, folder, port=0): self.folder, self.port, self.server = folder, port, None; self.on()
    def on(self):
        self.server = http.server.ThreadingHTTPServer(("127.0.0.1", self.port), functools.partial(Quiet, directory=str(self.folder))); self.port = self.server.server_port
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
    def off(self): self.server.shutdown(); self.server.server_close()


@contextlib.contextmanager
def phone(size=(402, 874), dpr=1, profile=None, strict=False):   # with a profile the browser remembers, as a phone does. strict: as on a phone, a page may be heard only after a touch
    look = {"viewport": {"width": size[0], "height": size[1]}, "device_scale_factor": dpr, "has_touch": True, "is_mobile": True}; run = {"args": FLAGS + ([] if strict else ["--autoplay-policy=no-user-gesture-required"]), **({"executable_path": os.environ["CHROME"]} if os.environ.get("CHROME") else {})}
    with sync_playwright() as p:
        if profile: c = p.chromium.launch_persistent_context(str(profile), **run, **look); yield c; c.close()
        else: b = p.chromium.launch(**run); yield b.new_context(**look); b.close()


def opened(context, site, path="", errors=None):
    g = context.new_page()
    if errors is not None: g.on("pageerror", lambda e: errors.append(str(e)[:400])); g.on("console", lambda m: errors.append(m.text[:300]) if m.type == "error" else None)
    g.goto(f"http://127.0.0.1:{site.port}/{path}"); return g


def ready(g): g.wait_for_function("window.__d20 && __d20.fx && __d20.fx.full", timeout=30000); g.evaluate("document.fonts.ready")   # the page of build.py dev, with its pictures


class Finger:   # each touch carries its own time, as on a phone, so that a slow machine does not make a flick slow
    def __init__(self, context, page): self.cdp = context.new_cdp_session(page)
    def send(self, kind, at=None, when=None): self.cdp.send("Input.dispatchTouchEvent", {"type": kind, "touchPoints": [{"x": at[0], "y": at[1]}] if at else [], "timestamp": when or time.time()})
    def down(self, x, y, when=None): self.send("touchStart", (x, y), when)
    def to(self, x, y, when=None): self.send("touchMove", (x, y), when)
    def up(self, when=None): self.send("touchEnd", None, when)
    def flick(self, x, y, dx, dy, steps=6, down=True):   # from x, y in 12 thousandths of a second for each step
        t = time.time()
        if down: self.down(x, y, t)
        for i in range(1, steps + 1): self.to(x + dx * i / steps, y + dy * i / steps, t + i * 0.012)
        self.up(t + steps * 0.012 + 0.004)


class Checks:
    def __init__(self): self.bad = []
    def __call__(self, name, ok, info=""): print(("ok    " if ok else "FAIL  ") + name + (f"  [{info}]" if info != "" else "")); self.bad += [] if ok else [name]
    def end(self): print("failed:", ", ".join(self.bad) or "nothing"); raise SystemExit(bool(self.bad))
