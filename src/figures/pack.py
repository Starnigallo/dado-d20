# Packs the carved parts into 2 pictures: A holds the slope and the height, B the outline, the shade in the hollows and the material
import numpy as np, cv2, json, pathlib, sys
from scipy import ndimage as nd
from look import load
here = pathlib.Path(__file__).resolve().parent; app = here.parents[1]
PAD, REACH, TALL = 7, 12.0, 1.1   # pixels round a part, how far the outline's distance reaches, the height in units that is stored as 1
names = "gob_head gob_torso gob_up gob_low gob_dagger gob_leg orc_head orc_jaw orc_torso orc_up orc_plate orc_low orc_axe kni_head kni_torso kni_cape kni_up kni_low kni_sword kni_shield mag_head mag_robe mag_up mag_fist mag_open mag_staff dra_head dra_jaw dra_neck dra_wing mim_lipa mim_lipb mim_brow mim_tongue mim_tip rea_skull rea_jaw rea_hood rea_robe rea_sleeve rea_fist rea_point rea_scythe kra_arm kra_tip chi_body chi_head chi_beak chi_wing chi_leg chi_egg chi_shell kni_hilt kni_blade".split()
STUFF = np.array([0, .2, .4, 1, .8, .6])   # how each material is stored: wood, stained wood, steel, light, flesh, bone. Beside steel stands the dark wood, so that the soft border between wood and steel is a dark line
parts = []
for n in names:
    a, cov, win = load(n); cov = np.pad(cov, PAD); a = np.pad(a, ((PAD, PAD), (PAD, PAD), (0, 0))); solid = cov > .5
    d = nd.distance_transform_edt(solid) - nd.distance_transform_edt(~solid); soft = np.where(np.abs(d) < 1.6, (cov - .5) * 2, d); idx = nd.distance_transform_edt(cov < .35, return_distances=False, return_indices=True); a = a[idx[0], idx[1]]
    A = np.stack([a[..., 0] * .5 + .5, a[..., 1] * .5 + .5, a[..., 2] / TALL], -1); B = np.stack([soft / REACH * .5 + .5, a[..., 3], STUFF[np.round(a[..., 4]).astype(int)]], -1); parts.append([n, np.clip(A, 0, 1), np.clip(B, 0, 1), [float(x) for x in win]])
# shelves: the tall ones first
W = 2048; order = sorted(range(len(parts)), key=lambda i: -parts[i][1].shape[0]); sky = np.zeros(W, int); at = {}
for i in order:
    h, w = parts[i][1].shape[:2]; best = None
    for x in range(0, W - w + 1, 4):
        y = sky[x:x + w].max()
        if best is None or y < best[0]: best = (y, x)
    y, x = best; sky[x:x + w] = y + h; at[i] = (int(x), int(y))
H = int(np.ceil(sky.max() / 16) * 16); A = np.full((H, W, 3), [.5, .5, 0.]); B = np.zeros((H, W, 3)); B[..., 1] = 1; table = {}
for i, (n, a, b, win) in enumerate(parts):
    x, y = at[i]; h, w = a.shape[:2]; A[y:y + h, x:x + w] = a; B[y:y + h, x:x + w] = b; px = win[4]; table[n] = [int(x), int(y), int(w), int(h), round(win[0] - PAD / px, 4), round(win[3] + PAD / px, 4), round(px, 2)]
q = int(sys.argv[1]) if len(sys.argv) > 1 else 88
for k, im in (("a", A), ("b", B)): cv2.imwrite(str(app / f"fx-{k}.jpg"), np.round(im[..., ::-1] * 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, q, cv2.IMWRITE_JPEG_SAMPLING_FACTOR, cv2.IMWRITE_JPEG_SAMPLING_FACTOR_444])
json.dump({"size": [W, H], "parts": table}, open(here / "atlas.json", "w"), separators=(",", ":")); print(W, H, "fill", round(sum(p[1].shape[0] * p[1].shape[1] for p in parts) / W / H, 2), [(app / f"fx-{k}.jpg").stat().st_size // 1024 for k in "ab"], "KB")
