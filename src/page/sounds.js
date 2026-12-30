// THE SOUNDS. All are recordings: dice on a table, boards, blades, thunder, animals, an orchestra. src/sounds/pack.py cuts them and puts them one after the other in 1 file, and CLIPS tells where each one is: [start, length], in seconds
const CLIPS = @CLIPS@;
let tape = null, zero = 0, hall = null, show = null;   // tape: the whole file, ready to play. zero: how much silence stands in front of it. show: the sounds of the scene that runs. They stop when the die is taken out of it
const reel = fetch('sounds.m4a').then(r => { if (!r.ok) throw new Error('sounds ' + r.status); return r.arrayBuffer(); }).then(b => new Promise((ok, no) => { const a = new (window.OfflineAudioContext || window.webkitOfflineAudioContext)(1, 1, 44100); a.decodeAudioData(b, ok, no)?.catch?.(no); })).then(b => {   // it can be unpacked before any tap
  const d = b.getChannelData(0), n = Math.floor(b.sampleRate * 0.3); let best = 0; for (let i = 0; i < n; i++) if (Math.abs(d[i]) > Math.abs(d[best])) best = i; zero = best / b.sampleRate; tape = b; }).catch(e => console.warn(e));   // the click at its start
function stage(a) {   // all goes through 1 limiter, and a little comes back from the wooden box and the room round it
  if (hall?.context === a) return hall; const limit = a.createDynamicsCompressor(), room = a.createConvolver(), wet = a.createGain(), n = Math.floor(a.sampleRate * 0.9), b = a.createBuffer(2, n, a.sampleRate);
  limit.threshold.value = -7; limit.knee.value = 5; limit.ratio.value = 14; limit.attack.value = 0.002; limit.release.value = 0.14; limit.connect(a.destination);
  for (const c of [0, 1]) { const d = b.getChannelData(c); let low = 0; for (let i = 0; i < n; i++) { const t = i / n, k = 0.42 * (1 - t) ** 2 + 0.03; low += ((Math.random() * 2 - 1) - low) * k; d[i] = i < 0.006 * a.sampleRate ? 0 : low * (1 - t) ** 4.2; } } room.buffer = b; wet.gain.value = 0.30; room.connect(wet); wet.connect(limit);   // the echo gets darker as it fades, as wood makes it
  hall = a.createGain(); hall.connect(limit); hall.connect(room); return hall;
}
const chain = (...nodes) => nodes.reduce((x, y) => { x.connect(y); return y; }), level = (a, v) => { const g = a.createGain(); g.gain.value = v; return g; };
const before = {}, one = (name, n) => { let i = Math.floor(Math.random() * n); if (i === before[name]) i = (i + 1) % n; before[name] = i; return name + i; };   // one of n takes, never the same twice in a row
// plays a clip. v: how loud. rate: how fast and high. len: it goes on for so long, over and over if it must, and swells and fades. dull: what is higher than this fades away
function clip(a, t, out, name, { v = 1, rate = 1, len = 0, dull = 0, rise = 0.2, sag = 0.3 } = {}) {
  if (!tape) return; const [at, dur] = CLIPS[name], s = a.createBufferSource(); s.buffer = tape; s.playbackRate.value = rate; const g = level(a, v); let last = s; if (dull) { const f = a.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = Math.min(dull, 20000); f.Q.value = 0.5; last = chain(s, f); } chain(last, g, out);
  if (!len) return void s.start(t, zero + at, dur); s.loop = true; s.loopStart = zero + at; s.loopEnd = zero + at + dur; g.gain.setValueAtTime(0.0001, t); g.gain.linearRampToValueAtTime(v, t + len * rise); g.gain.setValueAtTime(v, t + len * (1 - sag)); g.gain.linearRampToValueAtTime(0.0001, t + len); s.start(t, zero + at + Math.random() * dur * 0.5); s.stop(t + len + 0.02); }
const about = (x = 1, by = 0.04) => x * rand(1 - by, 1 + by), plain = (name, takes = 0, by = 0.03) => (a, t, out, v = 1, k = 1) => clip(a, t, out, takes ? one(name, takes) : name, { v, rate: about(k, by) }), fits = name => (a, t, out, v = 1, len = CLIPS[name][1]) => clip(a, t, out, name, { v, rate: clamp(CLIPS[name][1] / len, 0.8, 1.3) }), going = (name, set = {}) => (a, t, out, v = 1, len = 1) => clip(a, t, out, name, { v, len, rate: about(set.k ?? 1), ...set });
const NOISES = {
  // ---- the dice, the plate and the list ----
  knock(a, t, out, strength = 34, onWall = false, k = 1) {   // a die on oak. The softer the blow, the duller. A hard one also makes the box sound. The walls are shorter boards than the bottom
    const v = Math.min(strength / 34, 1), r = about((onWall ? 1.10 : 1) * k * mix(0.96, 1.04, v), 0.05); clip(a, t, out, one('die', 8), { v: v ** 0.95, rate: r, dull: 1700 + 15000 * v ** 0.8 }); if (v > 0.22) clip(a, t, out, one('box', 3), { v: (v - 0.18) * 0.85, rate: about((onWall ? 1.28 : 1) * k ** 0.5, 0.05) }); },
  touch(a, t, out, strength = 20, k = 1) { const v = Math.min(strength / 26, 1); clip(a, t, out, one('touch', 4), { v: v ** 0.9, rate: about(k, 0.08), dull: 2600 + 13000 * v }); },   // one die against the other
  lift: plain('lift', 2), toss: plain('toss', 2, 0.06), seat: plain('seat', 0, 0.05), pick: plain('pick', 0, 0.05),
  engrave(a, t, out, n = 10, most = 20) { clip(a, t, out, 'engrave', { rate: 0.80 + 0.42 * n / most }); },   // the number is struck into the plate: the higher it is, the higher it rings
  quill(a, t, out) { clip(a, t + 0.11, out, one('quill', 2), { rate: about() }); },
  tap: plain('tap'), press: plain('press'), charge: plain('charge', 0, 0), turnOn: plain('turnOn', 0, 0), good: plain('good', 0, 0), bad: plain('bad', 0, 0),
  // ---- wood, air, metal and water ----
  creak(a, t, out, v = 1, len = 1) { const n = one('creak', 3), r = about(clamp(CLIPS[n][1] / len, 0.82, 1.2)); if (len < 0.6) clip(a, t, out, n, { v, len, rate: about(1.1), rise: 0.1, sag: 0.4 }); else clip(a, t, out, n, { v, rate: r }); },
  unlatch: plain('unlatch'), rumble: going('rumble'), whoosh: (a, t, out, v = 1, len = 0.4) => clip(a, t, out, one('whoosh', 2), { v, rate: about(clamp(0.42 / len, 0.7, 1.4)) }),
  howl: going('howl', { rise: 0.25, sag: 0.35 }), hum: (a, t, out, v = 1, len = 3, f = 146.8) => clip(a, t, out, 'hum', { v, len, rate: f / 146.8 > 1.3 ? 1.5 : f / 146.8 > 1.05 ? 1.1225 : 1, rise: 0.3, sag: 0.35 }),
  shing: plain('shing'), armour: plain('armour', 3, 0.06), clatter: plain('clatter', 0, 0.06), toll: plain('toll', 0, 0),
  water: fits('water'), bubbles: going('bubbles'), splash: plain('splash', 2), slap: plain('slap', 3), slither: plain('slither', 2),
  // ---- what happens on a 20 ----
  boom: plain('boom', 2, 0.06), arc: going('arc', { rise: 0.12, sag: 0.2 }), fallIn: plain('fallIn', 0, 0.08), flyOut: plain('flyOut', 0, 0.08),
  glint(a, t, out, i = 0, v = 1) { clip(a, t, out, 'glint', { v, rate: 2 ** ([-10, -8, -6, -3, -1, 2, 4, 6, 9, 11, 14, 16][i % 12] / 12) }); },
  clang(a, t, out, v = 0.6, i = 0) { clip(a, t, out, 'clang', { v, rate: about(0.86 + 0.035 * (i % 12), 0.02) }); },   // a sword that sticks in the wood: each rings a little higher than the one before
  choir: plain('choir', 0, 0), roar: (a, t, out, v = 1, f = 60) => clip(a, t, out, one('roar', 2), { v, rate: about(clamp((f / 60) ** 0.6, 0.85, 1.25)) }), growl: (a, t, out, v = 1, f = 46) => clip(a, t, out, 'growl', { v, rate: about((f / 46) ** 0.5) }),
  snort: plain('snort'), gasp: fits('gasp'), crash: plain('crash'), stomp: plain('stomp', 0, 0.06), horn: plain('horn', 0, 0), slash: plain('slash'), magic: plain('magic', 0, 0), sizzle: going('sizzle', { rise: 0.15 }),
  cackle: plain('cackle', 2, 0.05), shout: plain('shout', 0, 0.05), drum: plain('drum', 2, 0.02), coins: plain('coins'), embers: going('embers', { rise: 0.1 }), flap: plain('flap', 0, 0.07), scales: going('scales'),
  fire(a, t, out, s = 1.75) { clip(a, t, out, 'fire', { rate: about(clamp(1.75 / s, 0.8, 1.2)) }); },
  // ---- what happens on a 1 ----
  teeth: plain('teeth'), slurp: plain('slurp'), chomp: plain('chomp'), crunch: (a, t, out, v = 1) => clip(a, t, out, one('crunch', 3), { v, rate: about() }), blink: plain('blink', 0, 0.06), gulp: plain('gulp'), burp: plain('burp'), spit: plain('spit'),
  laugh(a, t, out, v = 1, n = 5) { clip(a, t, out, 'laugh', { v, ...(n < 5 ? { len: n * 0.3125 + 0.30, rise: 0.005, sag: 0.25 } : {}) }); },   // Death laughs, deep and slow
  bones: plain('bones', 0, 0.06), reap: plain('reap'), soul: plain('soul', 0, 0), moan: plain('moan'), squeeze: plain('squeeze'), clack: plain('clack'), doors: plain('doors'), fall: fits('fall'), thudFar: plain('thudFar'), drip: plain('drip', 0, 0.06),
  shiver: going('shiver', { rise: 0.05, sag: 0.1 }), boing: plain('boing'), spell: fits('spell'), fizz: fits('fizz'), poof: plain('poof'), cluck: plain('cluck', 2), squawk: plain('squawk'), flaps: plain('flaps'), claw: plain('claw', 2, 0.08), strain: plain('strain'), plop: plain('plop'), inflate: fits('inflate'),
  crack: plain('crack', 2, 0.08), burst: plain('burst'), snap: plain('snap'), whirl: going('whirl', { rise: 0.05, sag: 0.1 }), bonk: plain('bonk'), trombone: plain('trombone', 0, 0), crickets: going('crickets', { rise: 0.1 }),
};
// how much each one is turned up, so that on a phone's small loudspeaker a blow is a blow and a whisper a whisper. src/tests/sounds.py works it out
const TURN = { @TURN@ };
let lastKnock = 0, rising = null, late = null;   // late: the last sound that was asked for while the phone was still mute
function sfx(name, ...how) {
  if (epic.running && epic.leaving) return; /*CALLS*/const f = NOISES[name]; if (!f || !audio || !loud) return; if (audio.state !== 'running') { late = [performance.now(), name, how]; return; }
  const main = stage(audio), to = level(audio, TURN[name] ?? 1); if (epic.running && (!show || show.context !== audio || show.gone)) { show = audio.createGain(); show.connect(main); }
  to.connect(epic.running ? show : main); f(audio, audio.currentTime + 0.005, to, ...how); }
const wakeUp = () => { const l = late; late = null; if (!l || l[1] === 'tap' || performance.now() - l[0] > 400) return false; sfx(l[1], ...l[2]); return true; };
function knock(strength, onWall, k = 1) { if (strength < 0.8) return; if (audio) { const now = audio.currentTime; if (now - lastKnock < 0.014) return; lastKnock = now; } sfx('knock', strength, onWall, k); }
let lastTouch = 0; function touch(strength, k = 1) { if (strength < 1.2) return; if (audio) { const now = audio.currentTime; if (now - lastTouch < 0.03) return; lastTouch = now; } sfx('touch', strength, k); }
function rise(up) {   // while the plate is held down a cymbal swells. It stops when the finger goes
  if (rising) { rising.gain.setTargetAtTime(0, audio.currentTime, 0.02); rising = null; } if (!up || !(audio && loud && audio.state === 'running')) return; rising = level(audio, TURN.charge ?? 1); rising.connect(stage(audio)); NOISES.charge(audio, audio.currentTime + 0.05, rising, 1, 1.7); }
const hush = () => { if (show && !show.gone && audio) { show.gone = true; show.gain.setTargetAtTime(0, audio.currentTime, 0.07); } };   // the die is taken out of a scene: its sounds stop too
const play = name => (...how) => sfx(name, ...how), boom = play('boom'), clang = play('clang'), choir = play('choir'), roarSound = play('roar'), crash = play('crash'), horn = play('horn'), slashSound = play('slash'), magicSound = play('magic'), cackle = play('cackle'), drum = play('drum'), coins = play('coins'), fireSound = play('fire');
// the air round the dice while they are moved or fly: real wind, and the faster, the louder and the higher
let air = null;
function breeze() {
  if (audio?.state !== 'running' || !tape) return; const on = loud && (mode === 'hand' || mode === 'fly'), v = on ? Math.max(...dice.map(d => Math.hypot(...d.v) / d.r)) : 0; if (air?.a !== audio) { if (!on) return; stage(audio); const f = audio.createBiquadFilter(), s = audio.createBufferSource(), [at, dur] = CLIPS.howl; f.type = 'bandpass'; f.Q.value = 0.6; s.buffer = tape; s.loop = true; s.loopStart = zero + at; s.loopEnd = zero + at + dur; s.start(0, zero + at); air = { a: audio, g: level(audio, 0), f }; chain(s, f, air.g, hall); }
  const low = Math.min(...dice.map(d => d.p[2] / d.r)), much = mode === 'hand' ? 0.42 : low < 1.25 ? 0.10 : 0.24, k = clamp((v - 4) / 46) ** 1.3 * much; air.g.gain.setTargetAtTime(k, audio.currentTime, 0.035); air.f.frequency.setTargetAtTime(420 + 26 * v, audio.currentTime, 0.05); }
