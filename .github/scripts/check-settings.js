// Fails when the shared Claude settings are broken. Reads files only. Run from the repo root.
const fs = require('fs');
const path = require('path');

const dir = 'src/settings-claudecode';
const settings = JSON.parse(fs.readFileSync(path.join(dir, 'settings.json'), 'utf8'));
if (!settings.enabledPlugins || typeof settings.enabledPlugins !== 'object') {
  throw new Error('enabledPlugins is missing from settings.json');
}

const walk = d => fs.readdirSync(d, { withFileTypes: true })
  .flatMap(e => (e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]));
const files = walk(dir);
const withCR = files.filter(f => fs.readFileSync(f).includes(13)); // byte 13 is CR
if (withCR.length) throw new Error('CR bytes (CRLF) found in: ' + withCR.join(', '));

console.log('ok: settings.json parses; no CR bytes in ' + files.length + ' files');
