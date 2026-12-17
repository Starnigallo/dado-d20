#include "sculpt.h"
// ---- DRAGON, seen from the side: its snout points to the left. The head hangs on a neck of many plates ----
static f scales(v3 p, f k) { return .012f * (1 - ss(0, .22f, cells(p * k))); }
static S upper(v3 p) {   // the joint is the hinge of the jaw
  v3 q = {p.x, p.y, fabsf(p.z)};
  S a = s(ell(p, V(-.18, .26, .0), V(.50, .34, .36)));                                                  // skull
  a = U(a, s(cap(p, V(-.40, .20, .02), V(-1.34, .085, .02), .275f, .150f)), .12f);                        // snout
  a = U(a, s(ell(p, V(-1.36, .155, .05), V(.175, .135, .155))), .07f); a = U(a, s(ell(q, V(-1.40, .225, .12), V(.075, .05, .06))), .03f); a = cut(a, ell(p, V(-1.425, .205, .19), V(.05, .032, .05)), .02f);   // nostril
  a = U(a, s(tube(p, V(-.02, .46, .20), V(-.42, .58, .30), V(-.78, .34, .22), .105f, .045f, 8)), .06f);    // brow
  a = U(a, s(tube(p, V(-1.28, .24, .03), V(-1.00, .37, .03), V(-.66, .42, .05), .045f, .07f, 6)), .06f);
  a = U(a, s(ell(p, V(.02, .04, .24), V(.27, .21, .17))), .08f);                                           // the muscle of the jaw
  a = cut(a, ell(p, V(-.47, .335, .37), V(.165, .105, .14)), .04f); a = U(a, s(ell(p, V(-.47, .33, .265), V(.118, .080, .07)), GLOW)); { f sl = smax(fabsf(p.x + .48f) * 1.0f - .016f, fabsf(p.y - .33f) - .07f, .01f); a = cut(a, smax(sl, .25f - p.z, .01f), .01f); }   // an eye with a slit
  { S lid = s(ell(p, V(-.47, .36, .262), V(.155, .115, .085))); lid = keep(lid, -(p.y - .365f + (p.x + .47f) * .34f), .015f); a = U(a, lid, .015f); }
  a = cut(a, smax(smax(p.y + .035f - .03f * sinf((p.x + .3f) * 9), -(p.x + 1.62f), .02f), p.x + .16f, .06f), .03f);   // the line of the mouth
  for (int i = 0; i < 12; i++) { f x = -.34f - .098f * i, big = (i == 10 || i == 8) ? 1.75f : (i % 3 == 1 ? 1.25f : .85f); f y = -.015f + .03f * sinf((x + .3f) * 9); a = U(a, s(cap(p, V(x, y, .14f - .03f * (i > 8)), V(x + .025f, y - .135f * big, .15f - .03f * (i > 8)), .038f, .005f)), .010f); }   // teeth
  // horns: 2 long ones with rings, 2 short ones, a fan of spikes on the cheek
  for (int k = 0; k < 2; k++) { v3 o = V(k * -.04f, k * -.02f, k ? -.16f : .10f); f d = tube(p, V(.10, .46, 0) + o, V(.62, .86, 0) + o, V(1.34, .66, 0) + o * 1.6f, .135f, .014f, 14); f rr = len2(p.x - .05f, p.y - .40f); d += .014f * sinf(rr * 42) * ss(1.15f, .2f, rr); a = U(a, s(d, DARK), .03f); }
  a = U(a, s(tube(p, V(.16, .28, .18), V(.50, .38, .24), V(.80, .22, .20), .075f, .010f, 8), DARK), .03f);
  for (int i = 0; i < 4; i++) { f y = .12f - .13f * i; a = U(a, s(tube(p, V(.16f - .02f * i, y, .22), V(.36f - .02f * i, y - .02f, .28), V(.58f - .07f * i, y - .10f - .02f * i, .20), .052f, .008f, 6), DARK), .025f); }
  a = U(a, s(cap(p, V(-1.20, .24, .03), V(-1.26, .44, .03), .060f, .008f), DARK), .02f); for (int i = 0; i < 4; i++) a = U(a, s(cap(p, V(-1.02f + .16f * i, .33f + .035f * i, .02), V(-.98f + .16f * i, .45f + .045f * i, .01), .045f, .008f), DARK), .015f);
  if (a.m < .5f) a.d -= scales(p + V(5, 5, 5), 8.5f) * ss(-1.5f, -.9f, p.x) * .9f; a.d += .006f * (noise(p * 9) - .5f); return a;
}
static S jaw(v3 p) {   // the same joint
  S a = s(cap(p, V(.02, -.06, .04), V(-1.16, -.135, .04), .170f, .098f)); a = U(a, s(ell(p, V(-1.16, -.13, .05), V(.145, .095, .12))), .05f); a = U(a, s(ell(p, V(-.02, -.02, .18), V(.20, .17, .15))), .06f); a = cut(a, smax(-(p.y + .085f - .02f * sinf((p.x + .3f) * 9)), p.x + .18f, .04f), .03f);
  for (int i = 0; i < 10; i++) { f x = -.36f - .096f * i, big = (i == 8) ? 1.9f : (i % 3 == 0 ? 1.2f : .8f); a = U(a, s(cap(p, V(x, -.10, .13f - .02f * (i > 7)), V(x + .02f, -.10f + .125f * big, .14f - .02f * (i > 7)), .035f, .005f)), .010f); }
  { f d = tube(p, V(-.30, -.07, .03), V(-.74, .03, .04), V(-1.06, -.03, .05), .070f, .030f, 9); d = smin(d, tube(p, V(-1.04, -.03, .05), V(-1.18, .02, .06), V(-1.30, .07, .06), .028f, .006f, 5), .02f); a = U(a, s(d, DARK), .01f); }   // tongue
  for (int i = 0; i < 4; i++) a = U(a, s(cap(p, V(-1.12f + .24f * i, -.20f - .01f * i, .04), V(-1.04f + .24f * i, -.36f - .02f * (i % 2), .03), .048f, .007f), DARK), .015f);
  if (a.m < .5f) a.d -= scales(p + V(5, 5, 5), 9) * .8f; a.d += .006f * (noise(p * 9) - .5f); return a; }
static S neck(v3 p) {   // 1 plate of the neck. The head is up, its throat is at the left, a spike at the right
  f y = p.y; S a = s(ell(p, V(0, .0, .0), V(.47, .30, .42))); a = U(a, s(cap(p, V(0, -.20, 0), V(0, .20, 0), .41f, .38f)), .05f);
  { f th = smax(p.x + .16f, -p.z - .2f, .02f); for (int i = 0; i < 2; i++) { f c = y - (-.12f + .24f * i); f pl = smax(th, fabsf(c) - .105f, .03f); a = layer(a, pl, .045f - .10f * clampf(c + .10f, 0, .2f) * 1.2f, WOOD, .03f); } }   // belly plates
  a = layer(a, smax(.17f - p.x, fabsf(y + .02f) - .20f, .03f), .035f, WOOD, .03f);
  a = U(a, s(tube(p, V(.36, .02, .05), V(.60, .02, .05), V(.84, -.20, .03), .125f, .008f, 8), DARK), .04f); a = U(a, s(tube(p, V(.30, -.08, .26), V(.44, -.10, .34), V(.56, -.22, .30), .060f, .008f, 6), DARK), .03f);
  if (a.m < .5f && p.x > -.14f) a.d -= scales(p + V(5, 5, 5), 7.5f); a.d += .006f * (noise(p * 8) - .5f); return a; }
static S wing(v3 p) {   // the joint is the shoulder. It opens up and to the right
  v3 W = V(.62, 1.46, .16); v3 tip[5] = {V(1.62, 2.62, .02), V(2.60, 2.06, .0), V(2.98, 1.06, .0), V(2.66, .06, .0), V(1.40, -.52, .0)}; S a = s(tube(p, V(0, 0, .06), V(.10, .95, .22), W, .150f, .095f, 8)); a = U(a, s(sph(p, W, .12f)), .04f);
  static std::vector<std::pair<f, f>> edge; 
  #pragma omp critical
  if (edge.empty()) { std::vector<std::pair<f, f>> e; e.push_back({.0f, -.06f}); e.push_back({.10f, .95f}); e.push_back({W.x, W.y}); for (int i = 0; i < 5; i++) { e.push_back({tip[i].x, tip[i].y}); if (i < 4) for (int k = 1; k < 7; k++) { f t = k / 7.f, sag = .30f * 4 * t * (1 - t); f mxx = mixf(tip[i].x, tip[i + 1].x, t), my = mixf(tip[i].y, tip[i + 1].y, t); f dx = W.x - mxx, dy = W.y - my, l = len2(dx, dy); e.push_back({mxx + dx / l * sag, my + dy / l * sag}); } } for (int k = 1; k < 6; k++) { f t = k / 6.f, sag = .16f * 4 * t * (1 - t); e.push_back({mixf(tip[4].x, 0, t) , mixf(tip[4].y, -.06f, t) + sag}); } edge = e; }
  f bone = 9; for (int i = 0; i < 5; i++) { v3 m = (W + tip[i]) * .5f; v3 d = tip[i] - W; m = m + V(-d.y, d.x, 0) * (.07f - .03f * i) + V(0, 0, .06); f t = tube(p, W, m, tip[i], .070f, .016f, 9); bone = fminf(bone, t); }
  f d2 = polygon(p.x, p.y, edge); f z = .0f + .03f * sinf(p.x * 5 + p.y * 3) - .10f * ss(0, .30f, bone) + .012f * sinf((p.x * 1.4f + p.y) * 26 + 3 * noise(p * 2)); a = U(a, s(smax(d2, fabsf(p.z - z) - .022f, .02f) * .6f, DARK), .03f); a = U(a, s(bone), .05f);
  a = U(a, s(tube(p, W + V(-.02, .06, .04), W + V(-.16, .34, .10), W + V(-.02, .52, .06), .075f, .006f, 7), DARK), .02f); for (int i = 0; i < 5; i++) a = U(a, s(cap(p, tip[i], tip[i] + (tip[i] - W) * .055f, .022f, .004f), DARK)); if (a.m < .5f) a.d -= scales(p + V(5, 5, 5), 8) * ss(1.5f, .6f, p.x); a.d += .005f * (noise(p * 9) - .5f); return a; }
static S claw(v3 p) {   // a foot that grips the edge. The joint is the wrist, the claws point down
  S a = s(tube(p, V(0, .70, .0), V(.06, .35, .14), V(0, 0, .12), .23f, .165f, 8)); a = U(a, s(ell(p, V(0, -.06, .14), V(.25, .17, .16))), .08f); f an[4] = {-.62f, -.16f, .24f, .66f}; for (int i = 0; i < 4; i++) { f sx = sinf(an[i]), cy = -cosf(an[i]); v3 b = V(sx * .16f, -.08f + cy * .10f, .16), m = V(sx * .38f, -.06f + cy * .34f, .30), e = V(sx * .50f, cy * .56f, .12); a = U(a, s(tube(p, b, m, e, .098f, .062f, 8)), .03f); a = U(a, s(tube(p, e + V(0, 0, .02), e + V(sx * .07f, cy * .13f, .06), e + V(sx * .10f, cy * .26f, -.02), .056f, .004f, 6), DARK), .02f); } for (int i = 0; i < 3; i++) a = U(a, s(cap(p, V(.14, .55f - .20f * i, .02), V(.36, .60f - .20f * i, .0), .05f, .006f), DARK), .02f);
  if (a.m < .5f) a.d -= scales(p + V(5, 5, 5), 8); a.d += .006f * (noise(p * 8) - .5f); return a; }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"dra_head", upper, -1.62f, -.50f, 1.42f, 1.06f, px}, {"dra_jaw", jaw, -1.36f, -.46f, .26f, .26f, px}, {"dra_neck", neck, -.56f, -.64f, .88f, .62f, px * .9f}, {"dra_wing", wing, -.22f, -.66f, 3.14f, 2.74f, px * .62f}, {"dra_claw", claw, -.78f, -.98f, .78f, .96f, px * .8f}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
