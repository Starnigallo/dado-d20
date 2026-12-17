#include "sculpt.h"
// ---- DEATH: a ragged robe, a deep hood, a skull that laughs, hands of bone, a scythe. 1 unit is about 1 skull ----
static S skull(v3 p) {   // the joint is between the jaws
  v3 q = mx(p);
  S a = s(ell(p, V(0, .62, -.06), V(.47, .46, .50)), BONE);                                     // the dome
  a = U(a, s(ell(q, V(0, .28, .14), V(.33, .30, .30)), BONE), .12f);                              // the face
  a = U(a, s(cap(q, V(.10, .235, .36), V(.405, .33, .06), .062f, .045f), BONE), .05f);             // cheekbones
  a = U(a, s(cap(q, V(.04, .585, .40), V(.33, .615, .25), .060f, .050f), BONE), .06f);             // the brow, frowning
  a = cut(a, ell(rz(q - V(.40, .50, .20), .3f), V(0, 0, 0), V(.07, .19, .22)), .06f);              // temples
  a = cut(a, ell(rz(q - V(.178, .425, .42), -.22f), V(0, 0, 0), V(.128, .118, .20)), .045f);       // sockets
  a = U(a, s(ell(q, V(.172, .425, .215), V(.060, .060, .05)), GLOW));                             // a spark in each
  { f d = smax(fabsf(q.x - .030f) * 1.1f + fabsf(p.y - .235f) * .52f - .060f, -(p.y - .13f), .02f); a = cut(a, smax(d, .20f - p.z, .02f), .025f); }   // the hole of the nose
  a = U(a, s(ell(q, V(0, .045, .16), V(.245, .12, .245)), BONE), .07f);                            // the upper jaw
  a = cut(a, smax(p.y + .035f + .10f * q.x * q.x, -9.f, .01f) * 1.f, .02f);
  for (int i = 0; i < 4; i++) { f x = .036f + .070f * i, z = .385f - 1.25f * x * x; a = U(a, s(box(q, V(x, -.030f + .012f * i, z), V(.031, .066f - .006f * i, .034), .022f), BONE), .006f); }
  { f c = fabsf(p.x + .10f + .10f * sinf(p.y * 14) * (p.y - .6f)); if (p.y > .72f) a = groove(a, c, .020f, .016f); }   // a crack in the dome
  a = groove(a, smax(fabsf(fabsf(p.x) - .30f - .06f * sinf(p.y * 30)), .52f - p.y, .02f) + .004f, .010f, .012f); a.d += .010f * (noise(p * 8) - .5f) * (a.m > 4.5f); return a; }
static S jaw(v3 p) {
  v3 q = mx(p); S a = s(tube(q, V(.0, -.235, .33), V(.25, -.24, .30), V(.335, .06, -.02), .082f, .060f, 10), BONE); a = U(a, s(ell(p, V(0, -.245, .345), V(.15, .085, .08)), BONE), .05f); a = U(a, s(ell(q, V(.10, -.27, .37), V(.06, .05, .05)), BONE), .04f);
  for (int i = 0; i < 4; i++) { f x = .034f + .066f * i, z = .362f - 1.1f * x * x; a = U(a, s(box(q, V(x, -.135f + .020f * i, z), V(.029, .062f - .005f * i, .032), .020f), BONE), .006f); } a.d += .008f * (noise(p * 9) - .5f); return a; }
static S hood(v3 p) {   // the joint is the neck. A cowl with a hollow, a fold on the brow and a pointed top
  v3 q = mx(p); f lean = .05f * p.y; q.x = fabsf(p.x - .0f);
  f out = ell(p, V(0, .56, -.10), V(.74, .86, .62)); out = smin(out, ell(p, V(.05, 1.22, -.14), V(.26, .42, .26)), .28f); out = smin(out, ell(q, V(.30, -.10, -.02), V(.58, .36, .46)), .22f);
  f in = ell(p, V(0, .47, .30), V(.545, .70, .62)); S a = s(smax(out, -in, .05f), DARK);
  { f rim = fabsf(in) - .045f; rim = smax(rim, smax(out - .05f, -p.z - .0f, .03f), .03f); a = U(a, s(rim, DARK), .05f); a = layer(a, smax(fabsf(in) - .014f, -p.z, .01f), .020f, METAL, .008f); }   // a thin border of silver
  f w = p.y * 5.f + q.x * 3.f; a.d += .030f * sinf(w + 1.5f * sinf(p.x * 3.f)) * ss(.45f, .75f, len2(p.x, p.y - .45f)) + .020f * sinf(p.x * 11 + p.y * 2) * ss(.3f, -.2f, p.y); (void)lean; return a; }
static S robe(v3 p) {   // from the neck down, open in rags at the hem
  f t = clampf(-p.y / 3.0f), w = .52f + .62f * powf(t, .8f); f x = p.x / w, z0 = .36f * sqrtf(fmaxf(1 - x * x, 0.f)) * (1 - .25f * t);
  f fold = .085f * sinf(x * 9.f + 1.3f * sinf(p.y * 1.1f) + .6f) * (.25f + t) + .040f * sinf(x * 21 + p.y * 1.7f) * t; f top = z0 + fold; f rag = -2.72f - .24f * sinf(x * 7.5f + .8f) - .15f * sinf(x * 17.f) - .10f * sinf(x * 31.f);
  f d = smax(smax((p.z - top) * .60f, -.35f - p.z, .05f), smax((fabsf(p.x) - w) * .85f, smax(p.y - .10f, (rag - p.y) * .35f, .03f), .05f), .06f); S a = s(d, DARK);
  a = U(a, s(ell(mx(p), V(.40, -.10, .02), V(.42, .30, .36)), DARK), .16f);                         // shoulders
  { v3 q = mx(p); a = layer(a, smax(fabsf(q.x - .06f - .10f * t) - .022f, p.y + .3f, .02f), .020f, METAL, .01f); }   // 2 silver borders down the front
  { f y = p.y + 1.02f + .10f * cosf(p.x * 2.4f); f rope = fabsf(y) - .050f; a = layer(a, rope, .070f, WOOD, .03f); if (rope < .02f) a = groove(a, sinf((p.x * 1.4f + y) * 34) * .05f, .016f, .03f); a = U(a, s(cap(p, V(.10, -1.02, top + .06f), V(.16, -1.62, top + .05f), .046f, .038f)), .02f); a = U(a, s(sph(p, V(.16, -1.66, top + .05f), .075f)), .02f); }   // a rope
  a.d += .008f * (noise(p * 9) - .5f); return a; }
static S sleeve(v3 p) {   // from the shoulder down to the elbow
  f t = clampf(-p.y / .95f), r = mixf(.30f, .27f, t); f d = smax(len2(p.x, p.z - .04f) - r - .020f * sinf(p.y * 13 + p.x * 5), fabsf(p.y + .44f) - .62f, .12f); S a = s(d * .85f, DARK); a.d += .008f * (noise(p * 9) - .5f); return a; }
static f finger(v3 p, v3 a, v3 b, v3 c, f r) { f d = smin(cap(p, a, b, r * .72f, r * .72f), cap(p, b, c, r * .68f, r * .42f), .008f); d = smin(d, sph(p, a, r * 1.12f), .014f); d = smin(d, sph(p, b, r * 1.10f), .014f); return d; }
static S cuff(v3 p) {   // the wide mouth of the sleeve, with the 2 bones of the arm coming out of it
  f t = clampf(-p.y / .62f), r = mixf(.24f, .40f, t * t), edge = -.62f - .05f * sinf(p.x * 17) - .03f * sinf(p.x * 31); f d = smax(fabsf(len2(p.x, p.z - .04f) - r - .016f * sinf(p.x * 18 + p.y * 3)) - .035f, smax(edge - p.y, p.y - .14f, .03f), .04f); d = smin(d, sph(p, V(0, 0, .03), .26f), .08f); S a = s(d * .85f, DARK); a = layer(a, smax(fabsf(p.y - edge - .06f) - .016f, -p.z, .01f), .020f, METAL, .008f);
  a = U(a, s(cap(p, V(.055, -.30, .10), V(.050, -.98, .12), .050f, .044f), BONE)); a = U(a, s(cap(p, V(-.060, -.30, .08), V(-.045, -.98, .10), .042f, .038f), BONE)); a = U(a, s(ell(p, V(0, -1.00, .11), V(.10, .055, .075)), BONE), .03f); return a; }
static S fist(v3 p) {   // the hand closed round a pole that runs up and down
  S a = cuff(p); for (int i = 0; i < 4; i++) { f y = -1.10f - .075f * i; a = U(a, s(finger(p, V(-.10f, y + .02f, .10f), V(.03f, y, .27f), V(.135f, y - .012f, .17f), .038f), BONE), .006f); a = U(a, s(cap(p, V(0, -1.0, .10), V(-.10f, y + .02f, .10f), .030f, .030f), BONE), .012f); } a = U(a, s(finger(p, V(.02, -1.05, .16), V(.13, -1.09, .25), V(.05, -1.16, .31), .036f), BONE), .006f); return a; }
static S point(v3 p) {   // the hand that points: 1 finger straight, the others half shut
  S a = cuff(p); for (int i = 0; i < 4; i++) { f x = -.095f + .062f * i; a = U(a, s(cap(p, V(x * .6f, -1.0, .11), V(x, -1.21f - .015f * (i == 1), .13), .030f, .031f), BONE), .010f); if (i != 2) a = U(a, s(finger(p, V(x, -1.215, .13), V(x - .01f, -1.36f, .24), V(x, -1.30f, .33), .036f), BONE), .006f); }
  a = U(a, s(finger(p, V(.032, -1.225, .13), V(.045, -1.46, .17), V(.040, -1.70, .16), .037f), BONE), .006f); a = U(a, s(finger(p, V(.09, -1.07, .13), V(.19, -1.20, .18), V(.17, -1.34, .24), .036f), BONE), .006f); return a; }
static S scythe(v3 p) {   // the grip at 0. The pole runs up, and the blade goes to the left
  f bx = .10f * sinf((p.y + 1.6f) * .85f); v3 o = V(p.x - bx, p.y, p.z); S a = s(smax(len2(o.x, o.z - .0f) - .060f - .010f * sinf(p.y * 3.1f), fabsf(p.y - .55f) - 2.25f, .03f)); a.d += .016f * (noise(V(p.x * 6, p.y * 1.6f, p.z * 6)) - .5f); for (int i = 0; i < 3; i++) a = U(a, s(ell(o, V(.02, -.9f + 1.15f * i, .02), V(.085, .10, .085))), .04f);   // knots
  a = U(a, s(cap(p, V(.02, -.28, .02), V(.27, -.30, .06), .048f, .052f)), .02f);
  { f x = -(p.x - .02f), cy = 2.62f; f t = clampf(x / 2.25f), up = cy + .30f * sinf(t * 2.5f) - .78f * t * t, wide = .34f * powf(1 - t, .62f) * ss(-.16f, .12f, x) + .002f; f y = p.y - up; f edge = (y + wide) / fmaxf(wide, .01f); f d = smax(smax(y, -(y + wide), .006f), smax(-x - .12f, x - 2.25f, .01f), .006f); f thick = .012f + .040f * clampf(edge); S b = s(smax(d * .7f, fabsf(p.z - .03f) - thick, .010f) * .9f, METAL); b = groove(b, smax(fabsf(y + .10f * (1 - t)), x - 1.7f, .03f), .014f, .025f); a = U(a, b); a = U(a, s(box(p, V(bx * .3f + .07f, 2.56, .02), V(.12, .20, .085), .03f), METAL), .02f); for (int k = 0; k < 2; k++) a = U(a, s(sph(p, V(.07, 2.47f + .17f * k, .10), .030f), METAL)); }
  a = U(a, s(cap(p, V(bx, -1.70, 0), V(bx, -1.80, 0), .075f, .05f), METAL), .01f); return a; }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"rea_skull", skull, -.52f, -.14f, .52f, 1.12f, px}, {"rea_jaw", jaw, -.44f, -.38f, .44f, .16f, px}, {"rea_hood", hood, -1.02f, -.52f, 1.02f, 1.72f, px * .85f}, {"rea_robe", robe, -1.24f, -3.22f, 1.24f, .26f, px * .75f}, {"rea_sleeve", sleeve, -.36f, -1.10f, .36f, .22f, px * .85f}, {"rea_fist", fist, -.46f, -1.44f, .46f, .30f, px}, {"rea_point", point, -.46f, -1.78f, .46f, .30f, px}, {"rea_scythe", scythe, -2.32f, -1.90f, .40f, 3.02f, px * .75f}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
