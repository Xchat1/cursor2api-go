'use strict';
const [major, minor, patch] = process.versions.node.split('.').map(Number);
const minimum = {22: [24, 0], 24: [24, 0], 26: [15, 1]}[major];
const isPrerelease = process.versions.node.includes('-');
if (!minimum || isPrerelease || minor < minimum[0] || (minor === minimum[0] && patch < minimum[1])) {
  console.error('Use a patched Node.js release: 22.24.0+, 24.24.0+, or 26.15.1+ within these supported majors.');
  process.exit(1);
}
