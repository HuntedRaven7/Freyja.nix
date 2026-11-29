import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const workflowsDir = join(root, '.github', 'workflows');

if (!existsSync(workflowsDir)) {
  console.error(`No workflows directory found at ${workflowsDir}`);
  process.exit(1);
}

const shaRef = /^[^@\s]+@([0-9a-fA-F]{40})$/;
const offenders = [];

for (const name of readdirSync(workflowsDir)) {
  if (!name.endsWith('.yml')) continue;

  const lines = readFileSync(join(workflowsDir, name), 'utf8').split(/\r?\n/);
  lines.forEach((line, index) => {
    const match = line.match(/^\s*(?:-\s+)?uses:\s*(\S+)/);
    if (!match) return;

    const value = match[1].replace(/^["']|["']$/g, '');
    if (value.startsWith('./') || value.startsWith('docker://')) return;
    if (!shaRef.test(value)) offenders.push(`${name}:${index + 1}: ${line.trim()}`);
  });
}

if (offenders.length > 0) {
  console.error('Unpinned actions:');
  for (const offender of offenders) console.error(`  ${offender}`);
  process.exit(1);
}

console.log('All actions are pinned to a 40-character SHA.');
