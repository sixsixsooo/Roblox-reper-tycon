import fs from 'node:fs';
import path from 'node:path';

const sampleRate = 44100;
const output = path.join(process.cwd(), 'assets', 'audio');
fs.mkdirSync(output, { recursive: true });

function saveWav(name, duration, synthesizer) {
  const count = Math.floor(sampleRate * duration);
  const bytes = Buffer.alloc(44 + count * 2);
  bytes.write('RIFF', 0);
  bytes.writeUInt32LE(36 + count * 2, 4);
  bytes.write('WAVEfmt ', 8);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20);
  bytes.writeUInt16LE(1, 22);
  bytes.writeUInt32LE(sampleRate, 24);
  bytes.writeUInt32LE(sampleRate * 2, 28);
  bytes.writeUInt16LE(2, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write('data', 36);
  bytes.writeUInt32LE(count * 2, 40);
  for (let i = 0; i < count; i++) {
    const t = i / sampleRate;
    const value = Math.max(-1, Math.min(1, synthesizer(t, i)));
    bytes.writeInt16LE(Math.round(value * 32767), 44 + i * 2);
  }
  fs.writeFileSync(path.join(output, name + '.wav'), bytes);
}

let seed = 271828;
function noise() {
  seed = (1664525 * seed + 1013904223) >>> 0;
  return (seed / 0xffffffff) * 2 - 1;
}

saveWav('kick', 0.44, (t) => {
  const phase = 2 * Math.PI * (46 * t + 95 * 0.035 * (1 - Math.exp(-t / 0.035)));
  return 0.85 * Math.sin(phase) * Math.exp(-t * 10);
});

saveWav('snare', 0.30, (t) => {
  const body = Math.sin(2 * Math.PI * 185 * t) * Math.exp(-t * 22);
  return 0.38 * body + 0.58 * noise() * Math.exp(-t * 18);
});

let previousNoise = 0;
saveWav('hat', 0.17, (t) => {
  const current = noise();
  const high = current - previousNoise * 0.85;
  previousNoise = current;
  return 0.5 * high * Math.exp(-t * 38);
});

saveWav('bass', 0.58, (t) => {
  const envelope = Math.min(1, t * 70) * Math.exp(-t * 5);
  const fundamental = Math.sin(2 * Math.PI * 65.406 * t);
  const overtone = Math.sin(2 * Math.PI * 130.812 * t);
  return envelope * (0.62 * fundamental + 0.15 * overtone);
});

console.log(`Generated samples in ${output}`);
