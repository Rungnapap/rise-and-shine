// Makes the app's soft sound effects from plain tones (no recordings, no licences needed).
//   node tool/make_sounds.js
// Writes assets/sounds/{pop,chime,hmm,tada}.wav. All short and quiet (calm rule: no loud sounds).
"use strict";
const fs = require("fs");
const path = require("path");

const RATE = 22050;
const out = path.join(__dirname, "..", "assets", "sounds");
fs.mkdirSync(out, { recursive: true });

/** A bell-like note: a sine with a soft overtone, quick attack, gentle fade. */
function note(buf, start, freq, dur, vol, { glideTo } = {}) {
  const n = Math.floor(dur * RATE);
  const s0 = Math.floor(start * RATE);
  let phase = 0;
  for (let i = 0; i < n && s0 + i < buf.length; i++) {
    const t = i / RATE;
    const f = glideTo ? freq + (glideTo - freq) * (i / n) : freq;
    phase += (2 * Math.PI * f) / RATE;
    const attack = Math.min(1, t / 0.008);
    const fade = Math.exp((-4.5 * t) / dur);
    const v = (Math.sin(phase) + 0.25 * Math.sin(2 * phase) + 0.08 * Math.sin(3 * phase)) / 1.33;
    buf[s0 + i] += v * vol * attack * fade;
  }
}

function wav(name, seconds, draw) {
  const buf = new Float32Array(Math.ceil(seconds * RATE));
  draw(buf);
  const data = Buffer.alloc(buf.length * 2);
  for (let i = 0; i < buf.length; i++) {
    // A short fade at the very end so nothing clicks.
    const tail = Math.min(1, (buf.length - i) / (0.01 * RATE));
    data.writeInt16LE(Math.round(Math.max(-1, Math.min(1, buf[i] * tail)) * 32767), i * 2);
  }
  const head = Buffer.alloc(44);
  head.write("RIFF", 0);
  head.writeUInt32LE(36 + data.length, 4);
  head.write("WAVEfmt ", 8);
  head.writeUInt32LE(16, 16);
  head.writeUInt16LE(1, 20);
  head.writeUInt16LE(1, 22);
  head.writeUInt32LE(RATE, 24);
  head.writeUInt32LE(RATE * 2, 28);
  head.writeUInt16LE(2, 32);
  head.writeUInt16LE(16, 34);
  head.write("data", 36);
  head.writeUInt32LE(data.length, 40);
  fs.writeFileSync(path.join(out, name + ".wav"), Buffer.concat([head, data]));
  console.log("wrote", name + ".wav", (seconds * 1000).toFixed(0) + " ms");
}

// Tap on a card: a tiny bubble pop.
wav("pop", 0.12, (b) => note(b, 0, 520, 0.1, 0.3, { glideTo: 900 }));

// Right answer: a little two-note sparkle (G6, then C7).
wav("chime", 0.7, (b) => {
  note(b, 0, 1568, 0.45, 0.22);
  note(b, 0.11, 2093, 0.55, 0.22);
});

// Not quite: a soft, low "hmm?" going up a little, like a question. Never a buzzer.
wav("hmm", 0.35, (b) => note(b, 0, 294, 0.3, 0.22, { glideTo: 349 }));

// Finished: a happy rising tune (C5 E5 G5 C6) and a soft chord.
wav("tada", 1.6, (b) => {
  [523, 659, 784, 1047].forEach((f, i) => note(b, i * 0.12, f, 0.35, 0.2));
  [523, 659, 784, 1047].forEach((f) => note(b, 0.5, f, 1.0, 0.09));
});
