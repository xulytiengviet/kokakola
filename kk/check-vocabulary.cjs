// Run with the user's audit-safe converter file; no external dependencies.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
if (!process.argv[2]) throw new Error('Usage: node kk/check-vocabulary.cjs /path/to/converter.js');
const c = require(path.resolve(process.argv[2]));
assert.equal(c.VERSION, '5.0.0-audit-safe');
assert.equal(c.selfTest().ok, true);
const s = fs.readFileSync(path.join(__dirname, '../src/Syntax/KK.hs'), 'utf8');
const rows = [...s.matchAll(/\("([^"]+)", "([^"]+)", "([^"]+)", "(keyword|name|constructor)"\)/g)];
assert.equal(rows.length, 32);
const seen = new Set();
for (const [, cqn, kk, target, cls] of rows) {
  let expected = c.fromCqn(cqn).cvss.replaceAll(' ', '-');
  if (cls === 'constructor') expected = expected[0].toUpperCase() + expected.slice(1);
  assert.equal(kk, expected, cqn);
  assert(!seen.has(kk), 'duplicate alias: ' + kk);
  seen.add(kk);
}
console.log('Verified ' + rows.length + ' frozen CVNSS4.0 aliases; converter self-test passed.');
