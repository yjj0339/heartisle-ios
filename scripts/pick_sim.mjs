import { execSync } from 'node:child_process';

const json = JSON.parse(execSync('xcrun simctl list devices available -j', { encoding: 'utf8' }));
const versionOf = (runtime) => {
  const m = runtime.match(/iOS-(\d+)(?:-(\d+))?/);
  return m ? parseInt(m[1], 10) * 100 + parseInt(m[2] || '0', 10) : 0;
};
const runtimes = Object.keys(json.devices)
  .filter((k) => k.includes('iOS'))
  .sort((a, b) => versionOf(b) - versionOf(a));

const preferred = ['iPhone 17 Pro', 'iPhone 16 Pro', 'iPhone 17', 'iPhone 16', 'iPhone 15 Pro'];
let chosen = null;
for (const runtime of runtimes) {
  const devices = json.devices[runtime].filter((d) => d.isAvailable);
  for (const name of preferred) {
    const found = devices.find((d) => d.name === name);
    if (found) { chosen = found; break; }
  }
  if (!chosen && devices.length > 0) chosen = devices[0];
  if (chosen) break;
}
if (!chosen) {
  console.error('没有找到可用的 iPhone 模拟器');
  process.exit(1);
}
console.error(`选择模拟器: ${chosen.name} (${chosen.udid})`);
console.log(chosen.udid);
