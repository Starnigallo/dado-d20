#include "sculpt.h"
// ---- GOBLIN: a big head with long ears and a hooked nose, a thin body, a crooked dagger. 1 unit is about 1 head ----
static S head(v3 p) {
  v3 q = mx(p); p.x += .0f;
  S a = s(ell(q, V(0, .36, .02), V(.43, .34, .36)));                                   // skull, wide
  a = U(a, s(ell(q, V(0, .08, .14), V(.27, .22, .26))), .16f);                          // jaw, narrow
  a = U(a, s(ell(q, V(.24, .20, .26), V(.15, .12, .13))), .10f);                        // cheekbones
  a = U(a, s(cap(q, V(.05, .44, .36), V(.36, .60, .20), .075f, .055f)), .07f);          // angry brow
  // ears
  { v3 e = q; f t = clampf((q.x - .34f) / .84f), mid = .36f + .42f * t * t, wide = .155f * powf(sinf(3.1416f * clampf(.16f + .80f * t)), .8f) * (1 - .35f * t) + .004f; f d2 = fabsf(q.y - mid) - wide; f flat = smax(d2 * .72f, fabsf(q.z + .02f + .10f * t) - .060f * (1 - .5f * t), .06f); flat = smax(flat, smax(.30f - q.x, q.x - 1.18f, .02f), .04f);
    f in = smax((fabsf(q.y - mid - .01f) - wide * .62f) * .72f, smax(.46f - q.x, q.x - 1.02f, .03f), .05f); a = U(a, s(flat), .07f); a = cut(a, smax(in, .012f - .06f * t - q.z, .03f), .03f); a = U(a, s(tube(q, V(.42, .37, .02), V(.66, .42, .05), V(.92, .56, -.02), .020f, .006f)), .03f); }
  // nose: long, crooked, hanging over the grin
  { f d = tube(p, V(0, .44, .34), V(-.02, .36, .74), V(.03, .0, .74), .078f, .098f); d = smin(d, tube(p, V(.03, .04, .74), V(.035, -.05, .76), V(.02, -.09, .70), .085f, .035f), .05f); d = smin(d, ell(q, V(.095, .05, .64), V(.07, .055, .065)), .05f); a = U(a, s(d), .06f); a = cut(a, sph(p, V(.20, .16, .52), .0f), .01f); f wart = sph(p, V(.06, .24, .80), .028f); a = U(a, s(wart), .02f); }
  // eyes
  a = cut(a, ell(q, V(.185, .36, .40), V(.125, .095, .12)), .05f);
  a = U(a, s(ell(q, V(.185, .355, .325), V(.098, .078, .07)), GLOW));
  { S lid = s(ell(q, V(.185, .37, .318), V(.125, .105, .09))); lid = keep(lid, -(q.y - .375f - (q.x - .185f) * .55f), .015f); a = U(a, lid, .015f); }
  // a wide grin with crooked teeth
  { f y = p.y - (.045f + 1.15f * p.x * p.x); f mouth = smax(fabsf(y) - .052f * ss(.30f, .06f, fabsf(p.x)) - .004f, smax(fabsf(p.x) - .27f, .14f - p.z, .02f), .02f); a = cut(a, mouth, .025f);
    for (int i = 0; i < 9; i++) { f x = -.22f + i * .055f, yy = .045f + 1.15f * x * x; int up = i % 2; f zz = .345f - 1.0f * x * x; f h = .055f + .03f * hash3(i, 3, 1); f d = up ? cap(p, V(x, yy + .05f, zz), V(x + .004f, yy + .05f - h, zz + .012f), .024f, .006f) : cap(p, V(x, yy - .05f, zz - .01f), V(x, yy - .05f + h, zz), .022f, .006f); a = U(a, s(d), .006f); } }
  // a leather cap with a seam and studs, 3 hairs
  { f reg = smax(.50f + .16f * q.x * q.x * 4 - q.y - .10f * (q.z - .1f), -1.f, .02f); a = layer(a, reg, .032f, DARK); f seam = fabsf(p.x); if (p.y > .5f) a = groove(a, seam, .016f, .02f); for (int i = 0; i < 4; i++) { f x = .07f + .09f * i; f y = .56f + .64f * x * x; f z = sqrtf(fmaxf(1 - (x / .46f) * (x / .46f) - ((y - .36f) / .375f) * ((y - .36f) / .375f), 0)) * .39f + .02f; a = U(a, s(sph(q, V(x, y, z), .021f), METAL)); } }
  a = U(a, s(torZ(q, V(.60, .28, .06), .052f, .013f), METAL));                         // earrings
  a.d += .010f * (noise(p * 9) - .5f) * (a.m < .5f);
  return a;
}
static S torso(v3 p) {
  v3 q = mx(p);
  S a = s(ell(p, V(0, .46, .0), V(.30, .34, .24)));                                    // chest, pivot at the hips
  a = U(a, s(ell(p, V(0, .16, .05), V(.27, .24, .25))), .10f);                          // belly
  a = U(a, s(cap(q, V(0, .72, .0), V(.26, .66, -.02), .10f, .10f)), .08f);              // shoulders
  a = U(a, s(cap(p, V(0, .70, .02), V(0, .90, .06), .10f, .09f)), .06f);                // neck
  { f vest = smax(smax(q.y - .74f, -(q.y - .06f), .02f), .085f + .10f * (q.y - .1f) - q.x, .02f); a = layer(a, vest, .038f, DARK); f lace = fabsf(fabsf(q.y - .42f) - .13f); (void)lace; }
  for (int i = 0; i < 3; i++) a = U(a, s(cap(p, V(-.13, .22f + .16f * i, .27), V(.13, .30f + .16f * i, .27), .013f, .013f), DARK));
  { f belt = fabsf(p.y - .02f) - .052f; a = layer(a, belt, .055f, DARK); a = U(a, s(smax(box(p, V(0, .02, .31), V(.075, .065, .03), .02f), -box(p, V(0, .02, .31), V(.038, .03, .2), .01f), .01f), METAL)); }
  { f flap = box(p, V(0, -.20, .16), V(.15f - .05f * (-p.y), .20, .05), .03f); flap += .018f * sinf(p.x * 34); a = U(a, s(flap, DARK), .02f); a = U(a, s(box(q, V(.2, -.12, .10), V(.09, .13, .06), .03f), DARK), .02f); }
  { f pouch = ell(rz(p, .1f), V(-.25, -.08, .17), V(.085, .095, .08)); a = U(a, s(pouch, DARK), .02f); }
  a = U(a, s(tube(p, V(-.16, .80, .12), V(0, .62, .34), V(.16, .80, .12), .035f, .035f), DARK), .03f);   // scarf
  a = U(a, s(ell(p, V(0, .60, .27), V(.035, .055, .03)), METAL));
  a.d += .010f * (noise(p * 9) - .5f); return a;
}
static S armUp(v3 p) {   // from the shoulder down
  S a = s(ell(p, V(0, -.02, .03), V(.11, .12, .12))); a = U(a, s(cap(p, V(0, -.05, .03), V(.0, -.42, .05), .078f, .066f)), .04f); a = U(a, s(sph(p, V(0, -.44, .05), .078f)), .03f);
  a = layer(a, fabsf(p.y + .20f) - .028f, .018f, METAL); a.d += .008f * (noise(p * 10) - .5f); return a; }
static S hand(v3 p, v3 c, f open) {   // a bony hand closed round a stick that runs across
  S a = s(box(p, c, V(.085, .075, .07), .045f)); for (int i = 0; i < 4; i++) { f x = c.x - .062f + i * .041f; a = U(a, s(tube(p, V(x, c.y + .045f, c.z + .04f), V(x, c.y - .01f, c.z + .125f), V(x + .004f, c.y - .075f - open, c.z + .07f), .027f, .019f, 6)), .010f); }
  a = U(a, s(tube(p, V(c.x + .08f, c.y + .03f, c.z + .03f), V(c.x + .09f, c.y - .03f, c.z + .11f), V(c.x + .02f, c.y - .05f, c.z + .13f), .028f, .02f, 6)), .012f); return a; }
static S armLow(v3 p) {   // from the elbow down, with a wrapped wrist
  S a = s(cap(p, V(0, 0, .05), V(0, -.38, .07), .072f, .052f)); a = U(a, s(ell(p, V(0, -.13, .07), V(.085, .15, .085))), .04f);
  { f w = fabsf(p.y + .27f) - .085f; a = layer(a, w, .02f, DARK); if (w < 0) a = groove(a, sinf((p.y + p.x * .35f) * 62) * .05f, .010f, .03f); }
  a = U(a, hand(p, V(0, -.48, .08), 0), .03f); a.d += .006f * (noise(p * 10) - .5f); return a; }
static S dagger(v3 p) {   // the grip at 0, the blade up
  f t = clampf(p.y / .80f), bend = .10f * t * t, w = .078f * (1 - .80f * t * t) + .006f; v3 q = p; q.x -= bend; f d = smax(smax(fabsf(q.x) * .9f + fabsf(q.z) * 2.6f - w, p.y - .84f, .01f), .06f - p.y, .01f) * .55f;
  S a = s(d, METAL); for (int i = 0; i < 3; i++) a.d = smax(a.d, -(sph(q, V(-.085, .30f + i * .15f, 0), .035f)), .01f);   // notches
  a = U(a, s(box(p, V(0, .06, 0), V(.12, .026, .04), .018f), METAL)); a = U(a, s(cap(p, V(0, .04, 0), V(0, -.14, 0), .032f, .034f), DARK)); a = U(a, s(sph(p, V(0, -.17, 0), .045f), METAL)); return a; }
static S leg(v3 p) {   // from the hip down, the knee to the right
  S a = s(cap(p, V(0, 0, .0), V(.13, -.32, .12), .118f, .088f)); a = U(a, s(cap(p, V(.13, -.32, .12), V(.04, -.70, .0), .080f, .055f)), .05f); a = U(a, s(ell(p, V(.11, -.50, .04), V(.07, .13, .08))), .05f);
  a = U(a, s(ell(p, V(.10, -.76, .06), V(.17, .062, .13))), .05f); for (int i = 0; i < 3; i++) a = U(a, s(cap(p, V(.16f + .02f * i, -.765, .02f + .06f * i), V(.28f - .03f * i, -.79, .06f + .07f * i), .035f, .012f)), .015f);
  { f w = fabsf(p.y + .60f) - .07f; a = layer(a, w, .018f, DARK); if (w < 0) a = groove(a, sinf((p.y - p.x * .4f) * 66) * .05f, .010f, .03f); } a = layer(a, p.y * -1 - .24f, .03f, DARK);
  a.d += .008f * (noise(p * 10) - .5f); return a; }

int main(int n, char** v) { int q = n > 2 ? atoi(v[2]) : 1; f px = n > 1 ? atof(v[1]) : 200;
  Part all[] = {{"gob_head", head, -1.22f, -.22f, 1.22f, .92f, px}, {"gob_torso", torso, -.46f, -.48f, .46f, 1.02f, px}, {"gob_up", armUp, -.17f, -.56f, .17f, .16f, px}, {"gob_low", armLow, -.19f, -.64f, .19f, .12f, px}, {"gob_dagger", dagger, -.18f, -.26f, .24f, .88f, px}, {"gob_leg", leg, -.17f, -.88f, .38f, .16f, px}};
  for (auto& a : all) if (n < 4 || strstr(a.name, v[3])) carve(a, q, "raw"); }
