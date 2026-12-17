#include "sculpt.h"
// ---- MIMIC: the box itself. A lip of oak with gums and fangs that repeats every unit, a brow round an eye, and a long tongue ----
static f fang(v3 p, f x, f len, f r, f bend) {   // from the gum down, a little curved and flat
  v3 a = V(x, -.03f, .13f), b = V(x + bend * .5f, -len * .55f, .30f), c = V(x + bend, -len, .17f); f d = 1e9f; v3 o = a; for (int i = 1; i <= 10; i++) { f t = i / 10.f, u = 1 - t; v3 q = a * (u * u) + b * (2 * u * t) + c * (t * t); d = fminf(d, cap(p, o, q, r * powf(1 - (t - .1f), .62f) + .004f, r * powf(fmaxf(1 - t, 0.f), .62f) + .004f)); o = q; } return d; }
static S lip(v3 p, int kind) {
  f X = p.x; S a = s(9); a.d = 1e9f;
  f wob = .030f * sinf(X * 6.2832f + kind * 1.7f) + .014f * sinf(X * 12.566f + 1.f + kind);   // all that runs along the lip repeats every unit
  f beam = smax(fabsf(len2(fmaxf(fabsf(p.y - .36f) - .16f, 0), p.z - .02f)) - .25f, -(p.y - .02f - wob * .5f), .06f); a = s(beam);   // the wood of the lip
  a.d += .022f * ss(.030f, 0, fabsf(fabsf(X) - .5f)) + .016f * ss(.02f, 0, fabsf(p.y - .40f - wob * .4f)); a.d += .012f * (noise(V(X * 2, p.y * 15, p.z * 6) + V(kind * 9.f, 0, 0)) - .5f);
  f gum = len2((p.y - .045f - wob) * .95f, p.z - .115f) - (.135f + .018f * cosf(X * 25.13f)); a = U(a, s(gum, FLESH), .02f);
  static const f at[2][4] = {{-.27f, .00f, .23f, .50f}, {-.24f, .02f, .28f, .50f}}, lg[2][4] = {{.88f, .40f, .66f, .34f}, {.56f, .36f, .92f, .34f}}, rr[2][4] = {{.115f, .064f, .098f, .060f}, {.092f, .062f, .118f, .060f}}, bd[2][4] = {{.05f, -.02f, -.06f, .02f}, {.03f, .02f, -.05f, .02f}};
  for (int i = 0; i < 4; i++) for (int k = -1; k < 2; k++) { f x = at[kind][i] + k; if (fabsf(x - X) > .5f) continue; f d = fang(p, x, lg[kind][i], rr[kind][i], bd[kind][i]); d += .006f * ss(.5f, 1.f, sinf((X - x) * 70 + p.y * 6)) * ss(-.1f, -.3f, p.y); a = U(a, s(d, BONE), .012f); f cuff = torY(p, V(x, -.055f - wob * .3f, .19f), rr[kind][i] * .95f, .042f); a = U(a, s(cuff, FLESH), .03f); }
  return a; }
static S lipA(v3 p) { return lip(p, 0); }
static S lipB(v3 p) { return lip(p, 1); }
static f almond(v3 p, f w, f up, f low) { f y = p.y - .10f * p.x, h = y > 0 ? up : low, x = p.x / w; f k = len2(x * (1 + .10f * x * x), y / h); return (k - 1) * h * .92f; }
static S brow(v3 p) {   // the wood round an eye, with an angry ridge that comes down to the right, where the nose would be
  f e = almond(p, .56f, .27f, .24f); S a = s(smax(smax(fabsf(e - .085f) - .085f, fabsf(p.z - .02f) - .16f, .07f), -9.f, .01f));
  a = U(a, s(smax(fabsf(e - .030f) - .030f, fabsf(p.z - .05f) - .17f, .04f), FLESH), .015f);                     // the wet rim of the lid
  { f d = tube(p, V(-.72f, .20f, .0f), V(-.18f, .74f, .22f), V(.70f, .02f, .14f), .085f, .150f, 12); a = U(a, s(d), .06f); for (int i = 0; i < 5; i++) { f t = .22f + .15f * i, u = 1 - t; v3 q = V(-.72f, .20f, .0f) * (u * u) + V(-.18f, .74f, .22f) * (2 * u * t) + V(.70f, .02f, .14f) * (t * t); if (a.m < .5f && p.y > .10f) a = groove(a, (p.x - q.x) * .9f + (p.y - q.y) * .25f + .05f, .020f, .035f); } }   // the ridge, with folds
  { f d = tube(p, V(-.60f, -.16f, .0f), V(-.02f, -.52f, .12f), V(.58f, -.18f, .05f), .050f, .060f, 10); a = U(a, s(d), .05f); }   // the bag under it
  a = U(a, s(cap(p, V(.36f, .42f, .05f), V(.48f, .72f, .10f), .075f, .012f), BONE), .02f); a = U(a, s(cap(p, V(.06f, .55f, .06f), V(.10f, .80f, .12f), .062f, .010f), BONE), .02f);   // 2 splinters for lashes
  a.d += .014f * (noise(V(p.x * 4, p.y * 14, p.z * 6)) - .5f) * (a.m < .5f); return a; }
static S tongue(v3 p) {   // 1 slice of the tongue. The slices overlap, so that they read as 1 body: it changes only across
  f x = p.x / .42f, k = sqrtf(fmaxf(1 - x * x, 0.f)); f top = .20f * powf(k, .75f) - .075f * ss(.16f, 0, fabsf(p.x)) + .018f * cosf(p.x * 22); f d = smax((p.z - top) * .62f, smax(fabsf(p.x) - .42f, -.1f - p.z, .02f), .05f); d = smax(d, fabsf(p.y) - .20f, .004f);
  d -= .0035f * ss(.10f, .55f, cells(V(p.x * 24, p.y * 24, 0.f))) * ss(.0f, .25f, k); return s(d, FLESH); }
static S tip(v3 p) {   // its end: broad, round and thick
  f y = p.y, w = .42f * sqrtf(clampf(1 - powf(fmaxf((y - .02f) / .62f, 0.f), 2.4f))) * (1 + .13f * ss(-.2f, .25f, y)); f x = p.x / fmaxf(w, .01f), k = sqrtf(fmaxf(1 - x * x, 0.f)); f top = (.20f + .05f * ss(0, .4f, y)) * powf(k, .75f) * sqrtf(clampf((.66f - y) / .3f)) - .075f * ss(.16f, 0, fabsf(p.x)) * ss(.5f, .1f, y) + .018f * cosf(p.x * 22);
  f d = smax((p.z - top) * .55f, smax((fabsf(p.x) - w) * .7f, -.1f - p.z, .02f), .05f); d = smax(d, -.22f - y, .004f); d -= .0035f * ss(.10f, .55f, cells(V(p.x * 24, p.y * 24, 0.f))) * ss(.0f, .25f, k); return s(d, FLESH); }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"mim_lipa", lipA, -.56f, -1.00f, .56f, .62f, px}, {"mim_lipb", lipB, -.56f, -1.00f, .56f, .62f, px}, {"mim_brow", brow, -.92f, -.52f, .94f, .88f, px * .9f}, {"mim_tongue", tongue, -.46f, -.21f, .46f, .21f, px * .9f}, {"mim_tip", tip, -.52f, -.23f, .52f, .70f, px * .9f}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
