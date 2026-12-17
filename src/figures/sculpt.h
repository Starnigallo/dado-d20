// A small kit to sculpt with distances. Every figure is made of parts that can turn about a joint. A part looks at the viewer: x right, y up, z to the eye
#pragma once
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
typedef float f;
struct v3 { f x, y, z; };
static inline v3 V(f x, f y, f z) { return {x, y, z}; }
static inline v3 operator+(v3 a, v3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
static inline v3 operator-(v3 a, v3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
static inline v3 operator*(v3 a, f k) { return {a.x * k, a.y * k, a.z * k}; }
static inline f dot(v3 a, v3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline f len(v3 a) { return sqrtf(dot(a, a)); }
static inline f len2(f x, f y) { return sqrtf(x * x + y * y); }
static inline f clampf(f x, f a = 0, f b = 1) { return fminf(fmaxf(x, a), b); }
static inline f mixf(f a, f b, f t) { return a + (b - a) * t; }
static inline f ss(f a, f b, f x) { f t = clampf((x - a) / (b - a)); return t * t * (3 - 2 * t); }
static inline f smin(f a, f b, f k) { f h = fmaxf(k - fabsf(a - b), 0) / k; return fminf(a, b) - h * h * k * .25f; }
static inline f smax(f a, f b, f k) { return -smin(-a, -b, k); }
static inline v3 mx(v3 p) { return {fabsf(p.x), p.y, p.z}; }   // the same on both sides
static inline v3 rz(v3 p, f a) { f c = cosf(a), s = sinf(a); return {p.x * c + p.y * s, -p.x * s + p.y * c, p.z}; }
static inline v3 rx(v3 p, f a) { f c = cosf(a), s = sinf(a); return {p.x, p.y * c + p.z * s, -p.y * s + p.z * c}; }
static inline v3 ry(v3 p, f a) { f c = cosf(a), s = sinf(a); return {p.x * c - p.z * s, p.y, p.x * s + p.z * c}; }

static inline f ell(v3 p, v3 c, v3 r) { p = p - c; v3 q = {p.x / r.x, p.y / r.y, p.z / r.z}, w = {q.x / r.x, q.y / r.y, q.z / r.z}; f a = len(q), b = len(w); return b < 1e-6f ? -fminf(r.x, fminf(r.y, r.z)) : a * (a - 1) / b; }
static inline f sph(v3 p, v3 c, f r) { return len(p - c) - r; }
static inline f cap(v3 p, v3 a, v3 b, f r1, f r2) { v3 d = b - a, q = p - a; f t = clampf(dot(q, d) / dot(d, d)); return len(q - d * t) - mixf(r1, r2, t); }
static inline f box(v3 p, v3 c, v3 b, f r) { p = p - c; v3 q = {fabsf(p.x) - b.x + r, fabsf(p.y) - b.y + r, fabsf(p.z) - b.z + r}; v3 o = {fmaxf(q.x, 0), fmaxf(q.y, 0), fmaxf(q.z, 0)}; return len(o) + fminf(fmaxf(q.x, fmaxf(q.y, q.z)), 0) - r; }
static inline f torZ(v3 p, v3 c, f R, f r) { p = p - c; return len2(len2(p.x, p.y) - R, p.z) - r; }   // a ring that faces the eye
static inline f torY(v3 p, v3 c, f R, f r) { p = p - c; return len2(len2(p.x, p.z) - R, p.y) - r; }   // a ring round an upright thing
static inline f tube(v3 p, v3 a, v3 b, v3 c, f r1, f r2, int n = 9) { f d = 1e9f; v3 o = a; for (int i = 1; i <= n; i++) { f t = f(i) / n, u = 1 - t; v3 q = a * (u * u) + b * (2 * u * t) + c * (t * t); d = fminf(d, cap(p, o, q, mixf(r1, r2, f(i - 1) / n), mixf(r1, r2, t))); o = q; } return d; }
static inline f polygon(f x, f y, const std::vector<std::pair<f, f>>& v) { int n = v.size(); f d = 1e9f, s = 1; for (int i = 0, j = n - 1; i < n; j = i, i++) { f ex = v[j].first - v[i].first, ey = v[j].second - v[i].second, wx = x - v[i].first, wy = y - v[i].second, t = clampf((wx * ex + wy * ey) / (ex * ex + ey * ey)), bx = wx - ex * t, by = wy - ey * t; d = fminf(d, bx * bx + by * by); bool c1 = y >= v[i].second, c2 = y < v[j].second, c3 = ex * wy > ey * wx; if ((c1 && c2 && c3) || (!c1 && !c2 && !c3)) s = -s; } return s * sqrtf(d); }

static inline f hash3(int x, int y, int z) { unsigned h = x * 374761393u + y * 668265263u + z * 2147483647u; h = (h ^ (h >> 13)) * 1274126177u; return ((h ^ (h >> 16)) & 0xffffff) / f(0xffffff); }
static inline f noise(v3 p) { int x = floorf(p.x), y = floorf(p.y), z = floorf(p.z); f u = p.x - x, v = p.y - y, w = p.z - z; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v); w = w * w * (3 - 2 * w);
  #define HH(a, b, c) hash3(x + a, y + b, z + c)
  return mixf(mixf(mixf(HH(0,0,0), HH(1,0,0), u), mixf(HH(0,1,0), HH(1,1,0), u), v), mixf(mixf(HH(0,0,1), HH(1,0,1), u), mixf(HH(0,1,1), HH(1,1,1), u), v), w); }
// the nearest of scattered points: scales and chisel marks
static inline f cells(v3 p) { int X = floorf(p.x), Y = floorf(p.y), Z = floorf(p.z); f d = 9, e = 9; for (int i = -1; i < 2; i++) for (int j = -1; j < 2; j++) for (int k = -1; k < 2; k++) { int a = X + i, b = Y + j, c = Z + k; v3 q = {a + hash3(a, b, c), b + hash3(a + 57, b, c), c + hash3(a, b + 91, c)}; f l = len(p - q); if (l < d) { e = d; d = l; } else if (l < e) e = l; } return e - d; }

// a distance and what it is made of: 0 wood, 1 stained wood, 2 metal, 3 light, 4 flesh, 5 bone
struct S { f d; f m; };
enum { WOOD = 0, DARK = 1, METAL = 2, GLOW = 3, FLESH = 4, BONE = 5 };
static inline S s(f d, f m = WOOD) { return {d, m}; }
static inline S U(S a, S b) { return a.d < b.d ? a : b; }
static inline S U(S a, S b, f k) { return {smin(a.d, b.d, k), a.d < b.d ? a.m : b.m}; }
static inline S cut(S a, f d, f k = .03f) { return {smax(a.d, -d, k), a.m}; }
static inline S keep(S a, f d, f k = .02f) { return {smax(a.d, d, k), a.m}; }
// a thin layer on what is there, inside a region: straps, bands, plates
static inline S layer(S a, f region, f high, f m, f k = .02f) { f d = smax(a.d - high, region, k); return d < a.d ? S{d, m} : a; }
static inline S groove(S a, f line, f deep, f wide) { a.d += deep * ss(wide, 0, fabsf(line)); return a; }

typedef S (*Fn)(v3);
struct Part { const char* name; Fn map; f x0, y0, x1, y1; f px; };   // its window, with the joint at 0, 0, and how many pixels 1 unit has
static void carve(const Part& q, int ssn, const char* dir) {
  int w = ceilf((q.x1 - q.x0) * q.px), h = ceilf((q.y1 - q.y0) * q.px), W = w * ssn, Hh = h * ssn; std::vector<f> out(size_t(W) * Hh * 6, 0.f);
  #pragma omp parallel for schedule(dynamic, 4)
  for (int j = 0; j < Hh; j++) for (int i = 0; i < W; i++) {
    f x = q.x0 + (i + .5f) / (q.px * ssn), y = q.y1 - (j + .5f) / (q.px * ssn), z = 2.2f; S a{9, 0}; bool hit = false;
    for (int n = 0; n < 170 && z > -1.f; n++) { a = q.map(V(x, y, z)); if (a.d < .0012f) { hit = true; break; } z -= fmaxf(a.d * .78f, .0015f); }
    if (!hit || z < -.6f) continue;
    v3 p = V(x, y, z); const f e = .004f; v3 n = V(q.map(p + V(e,0,0)).d - q.map(p - V(e,0,0)).d, q.map(p + V(0,e,0)).d - q.map(p - V(0,e,0)).d, q.map(p + V(0,0,e)).d - q.map(p - V(0,0,e)).d); f l = len(n); n = l > 0 ? n * (1 / l) : V(0,0,1); if (n.z < .02f) n.z = .02f;
    f occ = 0, sca = 1; for (int k = 0; k < 6; k++) { f t = .015f + .055f * k; f d = fminf(q.map(p + n * t).d, q.map(p + (n + V(0,0,.6f)) * (t * .8f)).d * 1.1f); occ += fmaxf(t - d, 0) * sca; sca *= .78f; }
    f* o = &out[(size_t(j) * W + i) * 6]; o[0] = n.x; o[1] = n.y; o[2] = z; o[3] = 1; o[4] = clampf(1 - 2.4f * occ, .06f, 1); o[5] = a.m;
  }
  char path[300]; snprintf(path, 300, "%s/%s.raw", dir, q.name); FILE* o = fopen(path, "wb"); int head[3] = {W, Hh, ssn}; f win[5] = {q.x0, q.y0, q.x1, q.y1, q.px}; fwrite(head, 4, 3, o); fwrite(win, 4, 5, o); fwrite(out.data(), 4, out.size(), o); fclose(o); fprintf(stderr, "%s %dx%d\n", q.name, w, h);
}
