# Shows carved parts as oiled wood under a lamp, to judge their shapes: look.py out.png name[@x,y,angle,scale,flip] ...   Without places, side by side
import sys, math, pathlib, numpy as np, cv2
def load(name, d=pathlib.Path(__file__).resolve().parent / "raw"):
    b = open(f"{d}/{name}.raw", "rb").read(); W, H, ss = np.frombuffer(b, np.int32, 3); win = np.frombuffer(b, np.float32, 5, 12); a = np.frombuffer(b, np.float32, -1, 32).reshape(H, W, 6).copy()
    h, w = H // ss, W // ss; a = a[:h * ss, :w * ss].reshape(h, ss, w, ss, 6); cov = a[..., 3].mean((1, 3)); s = np.maximum(a[..., 3].sum((1, 3)), 1e-6)
    out = np.stack([(a[..., k] * a[..., 3]).sum((1, 3)) / s for k in (0, 1, 2, 4, 5)], -1)
    votes = np.stack([((np.round(a[..., 5]) == m) * a[..., 3]).sum((1, 3)) for m in range(6)], -1); out[..., 4] = votes.argmax(-1); return out, cov, win   # at a border the material that has most of the pixel
def shade(nx, ny, z, ao, m, cov, glow=(.6, 1., .35)):
    nz = np.sqrt(np.clip(1 - nx ** 2 - ny ** 2, 0, 1)); L = np.array([-.5, .55, .67]); L /= np.linalg.norm(L); d = np.clip(nx * L[0] + ny * L[1] + nz * L[2], 0, 1); Hv = L + [0, 0, 1]; Hv /= np.linalg.norm(Hv); sp = np.clip(nx * Hv[0] + ny * Hv[1] + nz * Hv[2], 0, 1)
    yy, xx = np.mgrid[0:nx.shape[0], 0:nx.shape[1]]; g = .5 + .5 * np.sin(xx * .22 + 3 * np.sin(yy * .006) + 2 * np.sin(xx * .031)); wood = np.array([.36, .20, .092])[None, None] * (.82 + .3 * g[..., None])
    stuff = np.zeros(m.shape + (3,)); M = np.round(m).astype(int)
    for i, c0 in enumerate((wood, wood * .42, [.42, .43, .46], [0, 0, 0], [.40, .07, .10], [.66, .58, .44])): stuff = np.where(M[..., None] == i, c0, stuff)
    base = stuff; k = np.choose(M, [.16, .16, 1.6, .16, .7, .22]); tight = np.choose(M, [14, 14, 22, 14, 30, 18])
    c = base * (d * 1.5 + .16)[..., None] * ao[..., None] + (k * sp ** tight * ao)[..., None]; c = np.where(M[..., None] == 3, np.array(glow), c); return c
def film(c): c = c * 1.18; c = c * (2.51 * c + .03) / (c * (2.43 * c + .59) + .14); return (np.clip(c, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)
if __name__ == "__main__":
    out, names = sys.argv[1], sys.argv[2:]; placed = any("@" in n for n in names); floor = np.array([.20, .108, .05])
    if not placed:
        tiles = []
        for n in names:
            a, cov, win = load(n); c = shade(a[..., 0], a[..., 1], a[..., 2], a[..., 3], a[..., 4], cov); c = floor * (1 - cov[..., None]) + c * cov[..., None]; tiles.append(film(c))
        H = max(t.shape[0] for t in tiles); canvas = np.hstack([np.pad(t, ((0, H - t.shape[0]), (0, 8), (0, 0)), constant_values=40) for t in tiles])
    else:
        W, H, PX = 900, 1000, 200; canvas = np.tile(floor, (H, W, 1));
        for n in names:
            nm, pl = n.split("@"); v = [float(x) for x in pl.split(",")] + [0] * 5; x, y, ang, sc, fl = v[0], v[1], v[2], v[3] or 1, v[4]; a, cov, win = load(nm); px = win[4]; s = sc * PX / px; t = math.radians(ang); c, sn = math.cos(t), math.sin(t); mir = -1 if fl else 1
            X, Y = np.meshgrid(np.arange(W), np.arange(H)); ux = (X - W / 2) / PX - x; uy = (H * .72 - Y) / PX - y; lx = (ux * c + uy * sn) * mir / sc; ly = (-ux * sn + uy * c) / sc
            mx = ((lx - win[0]) * px).astype(np.float32) - .5; my = ((win[3] - ly) * px).astype(np.float32) - .5; R = lambda im: cv2.remap(im.astype(np.float32), mx, my, cv2.INTER_LINEAR, borderValue=0); C = R(cov); nx0, ny0 = R(a[..., 0]) * mir, R(a[..., 1]); nx, ny = nx0 * c - ny0 * sn, nx0 * sn + ny0 * c
            sh = cv2.GaussianBlur(np.roll(C, (10, 8), (0, 1)), (0, 0), 7); canvas *= (1 - .5 * sh)[..., None]; col = shade(nx, ny, R(a[..., 2]), R(a[..., 3]), R(a[..., 4]), C); canvas = canvas * (1 - C[..., None]) + col * C[..., None]
        canvas = film(canvas)
    cv2.imwrite(out, canvas[..., ::-1])
