#include "sculpt.h"
// ---- ORC: a huge bust with tusks, a spiked shoulder plate and a double axe. 1 unit is about 100 points on the screen ----
static S head(v3 p) {   // the joint is the base of the neck
  v3 q = mx(p);
  S a = s(ell(q, V(0, .62, .02), V(.47, .46, .46)));
  a = U(a, s(ell(q, V(0, .34, .16), V(.50, .30, .36))), .14f);                          // the wide lower face
  a = U(a, s(cap(q, V(.0, .68, .43), V(.40, .80, .20), .105f, .10f)), .07f);             // heavy angry brow
  a = U(a, s(ell(q, V(.33, .47, .30), V(.17, .13, .16))), .08f);                          // cheekbones
  a = U(a, s(ell(q, V(0, .47, .49), V(.155, .12, .13))), .07f); a = U(a, s(ell(q, V(.11, .44, .48), V(.075, .065, .08))), .04f); a = cut(a, sph(q, V(.075, .405, .60), .040f), .03f);   // flat nose
  a = U(a, s(cap(q, V(0, .70, .42), V(0, .52, .52), .07f, .08f)), .05f);
  a = U(a, s(ell(q, V(0, .29, .40), V(.34, .13, .20))), .07f);                            // upper lip
  for (int i = 0; i < 2; i++) a = groove(a, q.y - (.60f + .065f * i) + .25f * (q.x - .05f) * (q.x < .12f ? 1 : 9), .012f, .014f);   // wrinkles on the nose
  // ears, torn, with a ring
  { f t = clampf((q.x - .40f) / .62f), mid = .55f + .30f * t, w = .125f * powf(sinf(3.1416f * clampf(.2f + .78f * t)), .8f) + .004f; f e = smax((fabsf(q.y - mid) - w) * .75f, fabsf(q.z + .02f + .16f * t) - .05f, .05f); e = smax(e, q.x - 1.03f, .03f); e = smax(e, .34f - q.x, .03f); a = U(a, s(e), .06f);
    f in = smax((fabsf(q.y - mid) - w * .6f) * .75f, smax(.50f - q.x, q.x - .90f, .03f), .04f); a = cut(a, smax(in, -.03f - .1f * t - q.z, .03f), .03f); a = U(a, s(torZ(p, V(.66, .50, .04), .075f, .018f), METAL)); a.d = smax(a.d, -sph(p, V(-.80, .88, -.1), .07f), .02f); }
  // eyes, deep under the brow
  a = cut(a, ell(q, V(.205, .575, .46), V(.125, .075, .12)), .05f); a = U(a, s(ell(q, V(.205, .57, .385), V(.085, .052, .06)), GLOW));
  { S lid = s(ell(q, V(.205, .59, .375), V(.12, .085, .09))); lid = keep(lid, -(q.y - .592f - (q.x - .205f) * .5f), .015f); a = U(a, lid, .02f); }
  // the mouth: a dark hollow, with embers at its bottom, that shows when the jaw drops
  a = U(a, s(ell(p, V(0, .06, .05), V(.36, .30, .30))), .06f); a = cut(a, ell(p, V(0, .06, .38), V(.27, .20, .30)), .04f); a = U(a, s(ell(p, V(0, .00, .10), V(.17, .13, .06)), GLOW));
  for (int i = 0; i < 6; i++) { f x = -.20f + .08f * i; a = U(a, s(cap(p, V(x, .205, .50f - .8f * x * x), V(x, .205f - (i == 1 || i == 4 ? .10f : .055f), .52f - .8f * x * x), .032f, .010f)), .008f); }
  // a tail of hair held by rings
  a = U(a, s(cap(p, V(0, 1.02, -.06), V(0, 1.20, -.10), .10f, .085f), DARK), .03f); for (int i = 0; i < 2; i++) a = U(a, s(torY(p, V(0, 1.10f + i * .07f, -.09), .095f, .022f), METAL));
  for (int i = 0; i < 5; i++) { f x = -.16f + .08f * i; a = U(a, s(tube(p, V(x * .3f, 1.18, -.08), V(x * 1.2f, 1.48f + .05f * (i % 2), -.02), V(x * 2.6f + .10f, 1.40f - fabsf(x) * .8f, .06), .062f, .018f), DARK), .02f); }
  // war paint, cut in
  a = groove(a, smax(fabsf(rz(p - V(-.30, .44, 0), .35f).x) - .0f, fabsf(p.y - .43f) - .16f, .01f), .014f, .016f); a = groove(a, smax(fabsf(rz(p - V(-.37, .44, 0), .35f).x), fabsf(p.y - .43f) - .13f, .01f), .014f, .016f);
  a.d += .012f * (noise(p * 8) - .5f) * (a.m < .5f); return a;
}
static S jaw(v3 p) {   // the same joint as the head
  v3 q = mx(p);
  S a = s(ell(q, V(0, .10, .22), V(.45, .19, .30))); a = U(a, s(ell(q, V(0, .02, .40), V(.27, .145, .16))), .08f); a = cut(a, ell(p, V(0, .30, .22), V(.34, .17, .27)), .05f);
  a = U(a, s(cap(q, V(.0, .165, .515), V(.26, .185, .40), .038f, .040f)), .04f);
  a = U(a, s(tube(q, V(.235, .14, .46), V(.34, .28, .58), V(.285, .50, .60), .076f, .014f)), .025f);       // tusks
  a = U(a, s(tube(q, V(.235, .16, .47), V(.262, .18, .50), V(.27, .20, .52), .088f, .084f), METAL));        // their rings
  for (int i = 0; i < 5; i++) { f x = -.14f + .07f * i; a = U(a, s(cap(p, V(x, .17, .50f - x * x), V(x, .245, .50f - x * x), .030f, .010f)), .006f); }
  a = groove(a, smax(fabsf(p.x) - .0f, p.y + .02f, .01f), .012f, .018f); a = U(a, s(cap(p, V(0, -.06, .50), V(0, -.22, .46), .035f, .012f), DARK), .02f);
  a.d += .012f * (noise(p * 8) - .5f) * (a.m < .5f); return a;
}
static S torso(v3 p) {   // the joint is the middle of the waist
  v3 q = mx(p);
  S a = s(ell(p, V(0, .55, .0), V(.86, .80, .56)));                                       // belly
  a = U(a, s(ell(p, V(0, 1.36, .02), V(1.12, .70, .56))), .30f);                           // chest
  a = U(a, s(cap(q, V(.18, 2.05, -.02), V(1.02, 1.74, .0), .34f, .36f)), .20f);           // neck and shoulders
  a = U(a, s(ell(q, V(.45, 1.42, .40), V(.50, .35, .26))), .10f);                          // breast
  for (int i = 0; i < 3; i++) a = U(a, s(ell(q, V(.185f - .012f * i, .98f - .235f * i, .40f + .05f * i), V(.205, .135, .16))), .05f);   // a hard belly
  a = groove(a, smax(fabsf(p.x), fabsf(p.y - 1.32f) - .34f, .05f), .05f, .09f); a = U(a, s(ell(rz(q, .5f), V(.93, .50, .22), V(.15, .42, .24))), .12f);
  { f n1 = rz(p - V(0, 1.30, 0), -.82f).y; a = layer(a, smax(fabsf(n1) - .125f, .55f - p.y, .02f), .045f, DARK); a = groove(a, smax(fabsf(fabsf(n1) - .095f), .55f - p.y, .01f), .012f, .012f); for (int i = -5; i < 6; i++) { v3 c = rz(p - V(0, 1.30, 0), -.82f); f dx = c.x - i * .20f; if (p.z > .2f && p.y > .6f) { f r = len2(dx, c.y); a = layer(a, r - .045f, .085f, METAL, .03f); } } }   // the strap
  { f y = p.y - .06f; a = layer(a, fabsf(y) - .155f, .075f, DARK); a = layer(a, fabsf(fabsf(y) - .135f) - .022f, .095f, DARK); a = U(a, s(ell(p, V(0, .06, .60), V(.23, .23, .07)), METAL)); a = cut(a, ell(q, V(.085, .09, .68), V(.055, .06, .06)), .02f); a = cut(a, box(p, V(0, .0, .68), V(.018, .03, .05), .01f), .01f); for (int i = -2; i < 3; i++) a = cut(a, box(p, V(i * .036f, -.075, .67), V(.006, .035, .05), .004f), .006f); }   // a skull on the belt
  for (int i = 0; i < 7; i++) { f x = -.66f + .22f * i; a = U(a, s(box(rz(p, x * .22f), V(x, -.36f - .05f * (i % 2), .34f - .35f * x * x), V(.10, .30, .05), .03f), DARK), .015f); a = U(a, s(sph(rz(p, x * .22f), V(x, -.16, .40f - .35f * x * x), .035f), METAL)); }   // strips of hide
  for (int i = 0; i < 3; i++) a = U(a, s(tube(p, V(-.34f + .34f * i, 1.93f - .10f * (i % 2 == 0 ? 0 : 1), .44), V(-.34f + .34f * i, 1.80, .58), V(-.32f + .33f * i, 1.64f - .06f * (i == 1), .62), .05f, .010f)), .01f);   // a necklace of fangs
  a = U(a, s(tube(p, V(-.62, 2.0, .28), V(0, 1.76, .66), V(.62, 2.0, .28), .022f, .022f), DARK), .01f);
  a = groove(a, smax(fabsf(rz(p - V(.52, 1.42, 0), .9f).x), fabsf(p.y - 1.42f) - .20f, .01f), .025f, .022f);   // a scar
  a.d += .014f * (noise(p * 6) - .5f); return a;
}
static S armUp(v3 p) {
  S a = s(ell(p, V(0, -.04, .06), V(.40, .42, .38))); a = U(a, s(ell(p, V(.02, -.50, .10), V(.295, .42, .29))), .12f); a = U(a, s(ell(p, V(-.05, -.60, .02), V(.28, .36, .26))), .10f); a = U(a, s(sph(p, V(0, -.95, .06), .225f)), .10f);
  a = groove(a, smax(fabsf(p.x + .16f + .2f * (p.y + .5f)), fabsf(p.y + .52f) - .3f, .03f), .03f, .06f); a = layer(a, fabsf(p.y + .62f + .12f * p.x) - .055f, .035f, DARK); a.d += .012f * (noise(p * 7) - .5f); return a; }
static S armPlate(v3 p) {   // the same arm under a plate with spikes
  S a = armUp(p); f sh = fabsf(ell(p, V(0, .02, .04), V(.50, .47, .47))) - .035f; sh = smax(sh, -(p.y + .20f + .10f * p.x * p.x), .02f); a = U(a, s(sh, METAL)); f sh2 = fabsf(ell(p, V(0, -.10, .04), V(.455, .45, .45))) - .03f; sh2 = smax(sh2, -(p.y + .40f), .02f); a = U(a, s(sh2, METAL));
  a = layer(a, fabsf(p.y + .165f + .10f * p.x * p.x) - .030f, .035f, METAL); v3 c[3] = {V(-.20, .34, .30), V(.16, .30, .36), V(.0, .10, .46)}; for (auto& k : c) { v3 d = k - V(0, .0, .0); f l = len(d); d = d * (1 / l); a = U(a, s(cap(p, k, k + d * .34f, .085f, .006f), METAL), .03f); } for (int i = -2; i < 3; i++) a = U(a, s(sph(p, V(i * .17f, -.12f + .10f * (i * .17f) * (i * .17f), .04f + .50f * sqrtf(fmaxf(1 - (i * .34f) * (i * .34f), .05f))), .030f), METAL)); return a; }
static S armLow(v3 p) {
  S a = s(ell(p, V(0, -.22, .08), V(.275, .38, .265))); a = U(a, s(cap(p, V(0, -.30, .08), V(0, -.82, .10), .23f, .165f)), .10f);
  { f w = fabsf(p.y + .60f) - .19f; a = layer(a, w, .05f, DARK); a = layer(a, fabsf(fabsf(p.y + .60f) - .165f) - .028f, .075f, METAL); for (int i = -1; i < 2; i++) a = U(a, s(cap(p, V(i * .13f, -.60, .29f - .5f * i * i * .02f), V(i * .16f, -.60, .42f - .05f * i * i), .05f, .008f), METAL), .015f); }
  v3 c = V(0, -1.06, .14); a = U(a, s(box(p, c, V(.215, .185, .165), .10f)), .08f);      // a fist round a handle that runs across
  for (int i = 0; i < 4; i++) { f x = c.x - .155f + i * .103f; a = U(a, s(tube(p, V(x, c.y + .12f, c.z + .10f), V(x, c.y + .0f, c.z + .30f), V(x, c.y - .16f, c.z + .16f), .070f, .052f, 7)), .018f); }
  a = U(a, s(tube(p, V(c.x + .20f, c.y + .10f, c.z + .05f), V(c.x + .24f, c.y - .06f, c.z + .24f), V(c.x + .08f, c.y - .13f, c.z + .30f), .075f, .055f, 7)), .02f); for (int i = 0; i < 4; i++) a = U(a, s(sph(p, V(c.x - .155f + i * .103f, c.y + .045f, c.z + .225f), .032f)), .02f);
  a.d += .012f * (noise(p * 7) - .5f); return a; }
static S axe(v3 p) {   // the grip at 0, the head up
  v3 q = mx(p); S a = s(cap(p, V(0, -1.0, 0), V(0, 1.78, 0), .062f, .066f), DARK); a.d += .006f * sinf(p.y * 9 + 2 * noise(p * 5));
  for (int i = 0; i < 2; i++) { f y0 = i ? 1.02f : -.30f, w = i ? .16f : .34f; f b = fabsf(p.y - y0) - w; a = layer(a, b, .016f, DARK); if (b < 0) a = groove(a, sinf((p.y + p.x * .6f) * 44) * .05f, .010f, .03f); }
  f y = p.y - 1.42f; f d2 = smax(len2(q.x + .10f, y) - .98f, -(len2(q.x - .34f, fabsf(y) - .92f) - .60f), .02f); d2 = smax(d2, -(len2(q.x - .02f, fabsf(y) - 1.02f) - .62f), .02f); f th = .105f * clampf(1.04f - q.x * 1.12f, .06f, 1); S b = s(smax(d2, fabsf(p.z) - th, .015f) * .8f, METAL);
  b = groove(b, smax(fabsf(len2(q.x + .10f, y) - .80f), .2f - q.x, .02f), .018f, .016f); b = groove(b, smax(fabsf(len2(q.x - .36f, y) - .12f), -1, .01f), .014f, .014f); a = U(a, b, .01f); a = U(a, s(box(p, V(0, 1.42, 0), V(.115, .24, .12), .05f), METAL), .02f); a = U(a, s(cap(p, V(0, 1.72, 0), V(0, 2.10, 0), .075f, .004f), METAL), .02f); a = U(a, s(sph(p, V(0, 1.42, .12), .055f), GLOW));
  a = U(a, s(sph(p, V(0, -1.02, 0), .095f), METAL), .01f); a.d += (a.m > 1.5f) * .006f * (noise(p * 14) - .5f); return a; }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"orc_head", head, -1.08f, -.30f, 1.08f, 1.66f, px}, {"orc_jaw", jaw, -.56f, -.30f, .56f, .58f, px}, {"orc_torso", torso, -1.46f, -.80f, 1.46f, 2.44f, px}, {"orc_up", armUp, -.48f, -1.22f, .48f, .46f, px}, {"orc_plate", armPlate, -.60f, -1.22f, .60f, .86f, px}, {"orc_low", armLow, -.40f, -1.36f, .40f, .24f, px}, {"orc_axe", axe, -.96f, -1.16f, .96f, 2.14f, px}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
