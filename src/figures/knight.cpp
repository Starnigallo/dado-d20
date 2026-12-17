#include "sculpt.h"
// ---- WARRIOR: full plate, a closed helmet with a crest, a long sword, a shield with a d20 on it ----
static S head(v3 p) {   // the joint is the base of the neck
  v3 q = mx(p);
  S a = s(ell(q, V(0, .52, -.02), V(.385, .47, .44)), METAL);                              // the bell of the helmet
  a = U(a, s(ell(q, V(0, .36, .16), V(.335, .37, .36)), METAL), .05f);
  { v3 k = q; f ridge = k.x * .82f + (k.z - .50f) * .57f + fabsf(k.y - .36f) * .16f; a.d = smin(a.d, smax(ridge - .02f, smax(fabsf(k.y - .34f) - .32f, .05f - k.z, .05f), .05f), .05f); }   // a beak down the middle of the visor
  a = U(a, s(smax(ell(q, V(0, .04, .0), V(.40, .22, .40)), -.12f - p.y, .03f), METAL), .03f); a = layer(a, fabsf(p.y + .07f) - .035f, .035f, METAL);   // the collar of the helmet
  { f sl = smax(smax(fabsf(p.y - .50f - .06f * q.x) - .030f, q.x - .315f, .015f), .06f - q.x * .0f - p.z, .01f); a = cut(a, sl, .02f); a = U(a, s(ell(p, V(0, .50, .10), V(.30, .10, .23)), GLOW)); }   // eyes of light behind the slit
  for (int s0 = 0; s0 < 2; s0++) a = layer(a, smax(fabsf(p.y - .50f - .06f * q.x - (s0 ? .062f : -.062f)) - .022f, q.x - .345f, .01f), .022f, METAL);
  for (int i = 0; i < 4; i++) for (int j = 0; j < 3; j++) { f x = .085f + .062f * j, y = .33f - .075f * i - .02f * j; if (i + j < 5) a.d = smax(a.d, -(len2(q.x - x, q.y - y) - .0185f + (p.z < .1f)), .008f); }   // holes to breathe
  a = U(a, s(sph(q, V(.375, .46, .06), .065f), METAL)); a = U(a, s(torZ(ry(q, 0), V(.375, .46, .10), .045f, .012f), METAL));
  a = layer(a, smax(q.x - .036f, .62f - p.y, .01f), .035f, METAL);                        // a comb
  for (int i = 0; i < 9; i++) { f t = i / 8.f, an = mixf(-1.15f, 1.15f, t); v3 b = V(.0f + .06f * sinf(an), .94f, -.04), m = V(.20f * sinf(an), 1.24f + .08f * cosf(an), .02f + .05f * cosf(i * 2.1f)), e = V(.50f * sinf(an) + .05f, 1.20f + .34f * cosf(an * .9f), .10f + .05f * cosf(i * 2.1f)); a = U(a, s(tube(p, b, m, e, .072f, .030f, 8), DARK), .018f); }   // a plume
  a = U(a, s(cap(p, V(0, .90, -.04), V(0, 1.02, -.04), .085f, .060f), METAL)); a.d += .004f * (noise(p * 9) - .5f); return a;
}
static S torso(v3 p) {   // the joint is the middle of the waist
  v3 q = mx(p);
  S a = s(ell(p, V(0, .98, .02), V(.80, .74, .50)), METAL); { f keel = smax((q.x * .42f + p.z * .907f) - .585f, -1, .01f); a.d = smax(a.d, keel - .06f * ss(1.6f, .5f, p.y), .06f); }
  a = U(a, s(ell(p, V(0, .40, .0), V(.58, .50, .40)), METAL), .10f); a = U(a, s(cap(q, V(.10, 1.60, -.02), V(.70, 1.46, -.02), .22f, .24f), METAL), .12f);
  for (int i = 0; i < 2; i++) { f r = smax(fabsf(len2(q.x * 1.0f, (p.y - 1.88f) * .95f) - (.56f + .085f * i)) - .020f, -p.z, .01f); a = layer(a, r, .028f, METAL); }   // a rim round the neck
  { f r = fabsf(len2(q.x - 1.16f, p.y - 1.40f) - .54f) - .024f; a = layer(a, smax(r, -p.z, .01f), .030f, METAL); }
  for (int i = 0; i < 3; i++) { f y0 = .14f - .20f * i, w = .62f + .07f * i; f sh = smax(fabsf(ell(p, V(0, y0 - .02f, 0), V(w, .42, .42f + .035f * i))) - .022f, smax(p.y - y0 - .02f, y0 - .25f - p.y, .02f), .02f); a = U(a, s(sh, METAL)); a = layer(a, smax(fabsf(p.y - (y0 - .21f)) - .016f, -p.z, .01f), .018f, METAL); for (int k = -1; k < 2; k += 2) a = U(a, s(sph(p, V(k * .40f, y0 - .09f, .34f + .03f * i), .030f), METAL)); }   // plates on the hips
  { f y = p.y - .20f; a = layer(a, fabsf(y) - .085f, .055f, DARK); a = layer(a, fabsf(fabsf(y) - .07f) - .012f, .068f, DARK); a = U(a, s(smax(box(p, V(0, .20, .47), V(.15, .12, .05), .03f), -box(p, V(0, .20, .47), V(.085, .06, .2), .02f), .01f), METAL)); }
  { f c = smax(fabsf(len2(p.x, p.y - 1.02f) - .20f) - .020f, -p.z, .01f); a = layer(a, c, .035f, METAL); for (int i = 0; i < 8; i++) { v3 r = rz(p - V(0, 1.02, 0), i * .7854f); a = layer(a, smax(smax(fabsf(r.x) - .040f * clampf(1.3f - r.y / .34f), .235f - r.y, .005f), smax(r.y - .40f, -p.z, .01f), .005f), .035f, METAL); } a = U(a, s(ell(p, V(0, 1.02, .52), V(.125, .125, .10)), GLOW)); }   // a sun with a stone of light
  a = U(a, s(ell(p, V(0, 1.72, .02), V(.36, .20, .34)), METAL), .04f); a.d += .004f * (noise(p * 8) - .5f); return a;
}
static S cape(v3 p) {   // behind him: folds that swing. The joint is the neck
  f t = clampf(-p.y / 2.5f), w = .62f + .58f * t; f x = p.x / w; f z = -.28f + .10f * sinf(x * 8.5f + 1.2f * sinf(p.y * 1.3f)) * (.35f + t) + .05f * sinf(x * 17 + p.y); f d = smax(smax(fabsf(p.x) - w, p.y - .08f, .05f), -2.5f - .09f * sinf(x * 11) - p.y, .05f);
  S a = s(smax(d, fabsf(p.z - z) - .05f, .04f) * .62f, DARK); a = layer(a, smax(-2.5f + .05f - .09f * sinf(x * 11) - p.y + .0f, p.y + 2.36f, .01f), .02f, METAL); return a; }
static S armUp(v3 p) {
  S a = s(cap(p, V(0, -.10, .04), V(0, -.82, .06), .215f, .175f), METAL);
  for (int i = 3; i >= 0; i--) { f y = .10f - .15f * i, r = .40f - .028f * i; f sh = fabsf(ell(p, V(0, y - .10f, .04), V(r, .30, r * .98f))) - .020f; sh = smax(sh, -(p.y - y + .14f + .12f * p.x * p.x), .015f); a = U(a, s(sh, METAL)); a = layer(a, smax(fabsf(p.y - y + .125f + .12f * p.x * p.x) - .014f, -p.z, .01f), .015f, METAL); }
  a = U(a, s(ell(p, V(0, .20, .05), V(.30, .16, .29)), METAL), .03f); a = U(a, s(sph(p, V(0, -.86, .08), .205f), METAL), .02f); a = layer(a, fabsf(p.y + .58f) - .020f, .02f, METAL); a = U(a, s(sph(p, V(0, -.86, .28), .045f), METAL), .02f); a = layer(a, smax(fabsf(len2(p.x, p.y + .86f) - .12f) - .012f, -p.z, .01f), .018f, METAL); a.d += .004f * (noise(p * 8) - .5f); return a; }
static S armLow(v3 p) {
  S a = s(cap(p, V(0, 0, .07), V(0, -.62, .09), .185f, .135f), METAL); a = layer(a, fabsf(p.x) - .016f, .022f, METAL); a = layer(a, fabsf(p.y + .20f) - .016f, .018f, METAL);
  { f t = clampf((-p.y - .50f) / .26f); f cuff = fabsf(len2(p.x, p.z - .09f) - mixf(.215f, .135f, t)) - .022f; cuff = smax(cuff * .9f, fabsf(p.y + .63f) - .13f, .02f); a = U(a, s(cuff, METAL)); a = U(a, s(cap(p, V(0, -.6, .09), V(0, -.8, .10), .14f, .12f), METAL)); }
  v3 c = V(0, -.93, .13); a = U(a, s(box(p, c, V(.150, .130, .115), .06f), METAL), .03f); for (int i = 0; i < 4; i++) { f x = c.x - .108f + i * .072f; f d = tube(p, V(x, c.y + .08f, c.z + .07f), V(x, c.y, c.z + .21f), V(x, c.y - .115f, c.z + .11f), .049f, .037f, 7); d += .006f * ss(.018f, 0, fabsf(fmodf(fabsf(p.y - c.y) + .04f, .075f) - .037f)); a = U(a, s(d, METAL), .008f); }
  a = U(a, s(tube(p, V(c.x + .14f, c.y + .07f, c.z + .03f), V(c.x + .17f, c.y - .04f, c.z + .17f), V(c.x + .05f, c.y - .09f, c.z + .21f), .052f, .040f, 7), METAL), .01f); a.d += .003f * (noise(p * 9) - .5f); return a; }
static S sword(v3 p) {   // the grip at 0, the blade up
  f y = p.y, w = .118f * (1 - .22f * clampf(y / 2.7f)); w *= clampf((2.86f - y) / .34f) * .999f + .001f; f d = (fabsf(p.x) / fmaxf(w, .004f) + fabsf(p.z) / .042f - 1) * .036f; d = smax(d, smax(.18f - y, y - 2.86f, .005f), .004f);
  S a = s(d, METAL); a = groove(a, smax(fabsf(p.x), y - 1.75f, .03f), .016f, .035f);
  { f b = .03f * cosf(p.x * 4.2f); a = U(a, s(smax(box(p, V(0, .155f - b * .0f + .05f * p.x * p.x * 2, 0), V(.40, .042, .055), .025f), -9, .01f), METAL)); for (int k = -1; k < 2; k += 2) { a = U(a, s(ell(p, V(k * .42f, .17, 0), V(.062, .075, .062)), METAL), .03f); } a = U(a, s(ell(p, V(0, .155, .04), V(.085, .075, .065)), METAL), .02f); a = U(a, s(ell(p, V(0, .155, .085), V(.040, .040, .035)), GLOW)); (void)b; }
  { S g = s(cap(p, V(0, .12, 0), V(0, -.28, 0), .046f, .042f), DARK); g = groove(g, sinf((p.y + p.x * .5f) * 70) * .05f, .010f, .03f); a = U(a, g); } a = U(a, s(ell(p, V(0, -.37, 0), V(.095, .095, .055)), METAL)); a = layer(a, smax(fabsf(len2(p.x, p.y + .37f) - .055f) - .010f, -p.z, .005f), .012f, METAL); return a; }
static f snap_(v3 p) { return p.y - 1.02f - .16f * p.x / .12f * .5f - .055f * (fabsf(fmodf(p.x * 17 + 20.2f, 2.f) - 1) * 2 - 1); }   // where a bad sword breaks
static S hilt(v3 p) { S a = sword(p); a.d = smax(a.d, snap_(p) * .6f, .004f); return a; }
static S blade(v3 p) { v3 q = p + V(0, 1.95f, 0); S a = sword(q); a.d = smax(a.d, -snap_(q) * .6f, .004f); return a; }   // what breaks off, with its middle at 0
static S shield(v3 p) {   // its middle at 0
  v3 q = mx(p); f d2 = smax(len2(q.x + .66f, p.y - .46f) - 1.38f, p.y - .84f + .10f * q.x * q.x * 2, .03f); f dome = .26f - .30f * (p.x * p.x) - .05f * p.y * p.y;
  S a = s(smax(d2, fabsf(p.z - dome) - .05f, .03f) * .85f, DARK); f rim = smax(-.115f - d2, -9, .01f); a = layer(a, smax(rim, d2 - .02f, .01f), .040f, METAL, .015f); for (int i = 0; i < 9; i++) { f an = -1.15f + .2875f * i; (void)an; }
  a = layer(a, fabsf(d2 + .135f) - .012f, .030f, METAL);
  // the 20 faces: 1 in the middle, the corners of the next 3, and the outline
  f R = .47f, yy = p.y - .08f; v3 c[6], t[3]; for (int i = 0; i < 6; i++) { f an = (30 + 60 * i) * .0174533f; c[i] = V(R * cosf(an), R * sinf(an), 0); } for (int i = 0; i < 3; i++) { f an = (90 + 120 * i) * .0174533f; t[i] = V(R * .56f * cosf(an), R * .56f * sinf(an), 0); }
  auto seg = [&](v3 A, v3 B) { v3 w = {p.x - A.x, yy - A.y, 0}, e = {B.x - A.x, B.y - A.y, 0}; f h = clampf(dot(w, e) / dot(e, e)); return len(w - e * h); }; f l = 9; for (int i = 0; i < 6; i++) l = fminf(l, seg(c[i], c[(i + 1) % 6])); for (int i = 0; i < 3; i++) { l = fminf(l, seg(t[i], t[(i + 1) % 3])); int k = 1 + 2 * i; l = fminf(l, seg(t[i], c[k])); l = fminf(l, seg(t[i], c[(k + 1) % 6])); l = fminf(l, seg(t[i], c[(k + 5) % 6])); }
  a = layer(a, smax(l - .020f, -p.z, .005f), .045f, METAL, .012f); for (int i = 0; i < 5; i++) { f an = (-150 + 60 * i) * .0174533f; (void)an; } a.d += .004f * (noise(p * 9) - .5f); return a; }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"kni_head", head, -.62f, -.22f, .68f, 1.68f, px}, {"kni_torso", torso, -.98f, -.52f, .98f, 1.98f, px}, {"kni_cape", cape, -1.28f, -2.66f, 1.28f, .14f, px * .7f}, {"kni_up", armUp, -.44f, -1.10f, .44f, .42f, px}, {"kni_low", armLow, -.28f, -1.14f, .28f, .22f, px}, {"kni_sword", sword, -.50f, -.50f, .50f, 2.90f, px}, {"kni_shield", shield, -.82f, -1.02f, .82f, .90f, px}, {"kni_hilt", hilt, -.50f, -.50f, .50f, 1.26f, px}, {"kni_blade", blade, -.17f, -1.14f, .17f, .96f, px}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
