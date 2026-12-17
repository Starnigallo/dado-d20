#include "sculpt.h"
// ---- KRAKEN: only its arms come up. 1 slice of an arm, with suckers along its left side, and its end. The slices overlap like those of the tongue ----
static f arm(v3 p, f w) { f x = p.x / w, k = sqrtf(fmaxf(1 - x * x, 0.f)); return .46f * k * (.55f + .45f * w / .42f) + .012f * sinf(p.x * 31) * k; }
static S slice(v3 p) {
  f w = .42f, top = arm(p, w); f d = smax((p.z - top) * .58f, smax(fabsf(p.x) - w, -.1f - p.z, .02f), .05f); d = smax(d, fabsf(p.y) - .20f, .004f); d -= .006f * ss(.06f, .45f, cells(V(p.x * 15, p.y * 15 + 3, 0.f))) * ss(-.12f, .05f, p.x); S a = s(d, FLESH);
  v3 c = V(-.265f, 0, .315f), n = V(-.55f, 0, .835f); v3 q = p - c; f along = dot(q, n); v3 side = q - n * along; f r = len(side); f cup = smax(smax(fabsf(r - .105f) - .036f, fabsf(along - .02f) - .05f, .02f), -9.f, .01f); a = U(a, s(cup, BONE), .012f); a = U(a, s(smax(r - .085f, fabsf(along + .03f) - .035f, .01f), FLESH));   // a sucker: a pale ring round a hollow
  return a; }
static S tip(v3 p) {   // thinner and thinner, and it bends to the left
  f d = 1e9f; v3 o = V(0, -.2f, 0); S a = s(9); for (int i = 1; i <= 44; i++) { f t = i / 44.f; v3 q = V(-.46f * t * t * t, -.2f + 1.42f * t - .18f * t * t * t, 0); f r0 = .42f * powf(1 - (i - 1) / 44.f, .72f) + .012f, r1 = .42f * powf(fmaxf(1 - t, 0.f), .72f) + .012f; d = fminf(d, cap(V(p.x, p.y, p.z * .92f), V(o.x, o.y, 0), q, r0, r1)); o = q; }
  d = smax(d, -.20f - p.y, .004f); a = s(d * .9f, FLESH);
  for (int i = 0; i < 6; i++) { f t = .14f + .135f * i, r = .42f * powf(1 - t, .72f); v3 m = V(-.46f * t * t * t, -.2f + 1.42f * t - .18f * t * t * t, 0), n = V(-.55f, 0, .835f), c = m + V(-.63f * r, 0, .75f * r); v3 q = p - c; f along = dot(q, n); f rr = len(q - n * along), R = .26f * r; a = U(a, s(smax(fabsf(rr - R) - .34f * R, fabsf(along - .01f) - .12f * r, .01f), BONE), .008f); }
  return a; }
int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"kra_arm", slice, -.46f, -.21f, .46f, .21f, px * .9f}, {"kra_tip", tip, -.62f, -.21f, .46f, 1.10f, px * .9f}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
