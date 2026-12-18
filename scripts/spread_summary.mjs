#!/usr/bin/env node
/**
 * LunqFX 24-Hour Broker Spread Summary CLI (MIT License)
 * Parses CSV logs recorded by LunqFX_Spread_Slippage_Logger (.mq4/.mq5)
 * and prints hourly Min / Avg / Max spread plus spike counts.
 *
 * Usage:
 *   node scripts/spread_summary.mjs path/to/LunqFX_SpreadLog_XAUUSD.csv
 */

import fs from 'node:fs';
import path from 'node:path';

const target = process.argv[2];
if (!target) {
  console.log('Usage: node scripts/spread_summary.mjs <path-to-LunqFX_SpreadLog.csv>');
  process.exit(1);
}

const resolved = path.resolve(target);
if (!fs.existsSync(resolved)) {
  console.error(`File not found: ${resolved}`);
  process.exit(1);
}

const lines = fs.readFileSync(resolved, 'utf8').trim().split(/\r?\n/).filter(Boolean);
if (lines.length < 2) {
  console.error('CSV must contain a header and at least one sample row.');
  process.exit(1);
}

const buckets = Array.from({ length: 24 }, () => ({ min: Infinity, max: 0, sum: 0, n: 0, spikes: 0 }));
let totalSamples = 0;

for (let i = 1; i < lines.length; i++) {
  const cols = lines[i].split(',').map((c) => c.trim());
  const hour = parseInt(cols[1], 10);
  const pips = parseFloat(cols[6]);
  const flag = (cols[7] || '').toUpperCase();
  if (!Number.isInteger(hour) || hour < 0 || hour > 23 || !Number.isFinite(pips)) continue;

  const b = buckets[hour];
  if (pips < b.min) b.min = pips;
  if (pips > b.max) b.max = pips;
  b.sum += pips;
  b.n++;
  if (flag === 'SPIKE') b.spikes++;
  totalSamples++;
}

console.log('');
console.log(`LunqFX 24-Hour Broker Spread Profile — ${path.basename(resolved)} (${totalSamples} samples)`);
console.log('='.repeat(68));
console.log('Hour (Srv) | Samples | Min (pips) | Avg (pips) | Max (pips) | Spikes');
console.log('-'.repeat(68));

for (let h = 0; h < 24; h++) {
  const b = buckets[h];
  if (b.n === 0) continue;
  const hh = String(h).padStart(2, '0') + ':00';
  const avg = (b.sum / b.n).toFixed(2);
  console.log(
    `${hh.padEnd(10)} | ${String(b.n).padStart(7)} | ${b.min.toFixed(2).padStart(10)} | ${avg.padStart(10)} | ${b.max.toFixed(2).padStart(10)} | ${String(b.spikes).padStart(6)}`
  );
}
console.log('='.repeat(68));
