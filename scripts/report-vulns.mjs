import { readFileSync } from 'node:fs';

const token = process.env.GITHUB_TOKEN;
const repo = process.env.GITHUB_REPOSITORY;

if (!token) fail('GITHUB_TOKEN is required');
if (!repo) fail('GITHUB_REPOSITORY is required');

const reportPath = process.argv[2];
const vulnxscanPath = process.argv[3];
if (!reportPath) fail('Usage: node scripts/report-vulns.mjs <grype-results.json> [vulnxscan.csv]');

const apiBase = process.env.GITHUB_API_URL || 'https://api.github.com';
const sha = process.env.GITHUB_SHA || 'unknown';
const server = process.env.GITHUB_SERVER_URL || 'https://github.com';
const runId = process.env.GITHUB_RUN_ID || '0';
const runUrl = `${server}/${repo}/actions/runs/${runId}`;

const summaryLabel = 'security-summary';
const findingLabel = 'security-finding';
const genericLabel = 'security';
const keepLabel = 'security-keep';
const summaryMarker = '<!-- freyja-security-summary:Muramasa -->';

function fail(message) {
  console.error(message);
  process.exit(1);
}

function findingMarker(id, pkg) {
  return `<!-- freyja-security-finding:${id}:${pkg} -->`;
}

async function api(path, options = {}) {
  let response;
  try {
    response = await fetch(`${apiBase}${path}`, {
      method: options.method || 'GET',
      headers: {
        Accept: 'application/vnd.github+json',
        Authorization: `Bearer ${token}`,
        'X-GitHub-Api-Version': '2022-11-28',
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
      },
      body: options.body,
    });
  } catch (error) {
    throw new Error(`Request to ${path} failed: ${error.message}`);
  }

  if (!response.ok) {
    const error = new Error(`${options.method || 'GET'} ${path} failed: ${response.status} ${await response.text()}`);
    error.status = response.status;
    throw error;
  }

  const text = await response.text();
  return { body: text ? JSON.parse(text) : null, headers: response.headers };
}

function nextLink(header) {
  if (!header) return null;
  for (const part of header.split(',')) {
    const match = part.match(/<([^>]+)>;\s*rel="next"/);
    if (!match) continue;
    const url = new URL(match[1]);
    return url.pathname + url.search;
  }
  return null;
}

async function listOpenIssues(label) {
  const issues = [];
  let path = `/repos/${repo}/issues?state=open&labels=${encodeURIComponent(label)}&per_page=100`;
  while (path) {
    const page = await api(path);
    issues.push(...page.body);
    path = nextLink(page.headers.get('link'));
  }
  return issues.filter((issue) => !issue.pull_request);
}

function labelNames(issue) {
  return (issue.labels || []).map((label) => (typeof label === 'string' ? label : label.name));
}

function hasLabel(issue, name) {
  return labelNames(issue).includes(name);
}

function mergedLabels(issue, required) {
  return [...new Set([...labelNames(issue), ...required])];
}

function cell(value) {
  return String(value).replace(/\|/g, '\\|').replace(/\r?\n/g, ' ');
}

function linkToFinding(finding) {
  return finding.url ? `[${finding.id}](${finding.url})` : finding.id;
}

function collectFindings(report) {
  if (!Array.isArray(report.matches)) {
    throw new Error('Expected Grype results with a matches array');
  }

  const unique = new Map();
  for (const match of report.matches) {
    const vulnerability = match.vulnerability || {};
    const artifact = match.artifact || {};
    const fix = vulnerability.fix || {};
    const related = (match.relatedVulnerabilities || [])[0] || {};
    const description = vulnerability.description || related.description || '';
    const finding = {
      id: vulnerability.id || 'UNKNOWN',
      pkg: artifact.name || 'unknown',
      installed: artifact.version || '',
      fixed: (fix.versions || []).join(', '),
      severity: String(vulnerability.severity || 'UNKNOWN').toUpperCase(),
      title: description,
      url: (vulnerability.urls || [])[0] || vulnerability.dataSource || '',
      description,
    };
    const key = `${finding.id}:${finding.pkg}`;
    if (!unique.has(key)) unique.set(key, finding);
  }
  return [...unique.values()];
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;

  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"') {
        if (text[i + 1] === '"') {
          field += '"';
          i += 1;
        } else {
          quoted = false;
        }
      } else {
        field += char;
      }
    } else if (char === '"') {
      quoted = true;
    } else if (char === ',') {
      row.push(field);
      field = '';
    } else if (char === '\n') {
      row.push(field);
      rows.push(row);
      row = [];
      field = '';
    } else if (char !== '\r') {
      field += char;
    }
  }
  if (field || row.length) {
    row.push(field);
    rows.push(row);
  }

  const headers = rows.shift() || [];
  return rows.map((values) => Object.fromEntries(headers.map((header, index) => [header, values[index] ?? ''])));
}

function normalizeSeverity(value) {
  const raw = String(value || '').trim();
  const upper = raw.toUpperCase();
  if (['CRITICAL', 'HIGH', 'MEDIUM', 'LOW', 'NEGLIGIBLE', 'UNKNOWN'].includes(upper)) return upper;

  const score = Number.parseFloat(raw);
  if (Number.isNaN(score)) return 'UNKNOWN';
  if (score >= 9) return 'CRITICAL';
  if (score >= 7) return 'HIGH';
  if (score >= 4) return 'MEDIUM';
  if (score > 0) return 'LOW';
  return 'UNKNOWN';
}

function collectVulnxscanFindings(text) {
  const findings = [];
  for (const row of parseCsv(text)) {
    if (String(row.whitelist || '').toLowerCase() === 'true') continue;
    const id = row.vuln_id || 'UNKNOWN';
    const pkg = row.package || 'unknown';
    const description = row.description || '';
    findings.push({
      id,
      pkg,
      installed: row.version || row.version_local || '',
      fixed: row.fix_versions || '',
      severity: normalizeSeverity(row.severity),
      title: description,
      url: row.url || '',
      description,
    });
  }
  return findings;
}

function buildSummary(findings) {
  const counts = { CRITICAL: 0, HIGH: 0, MEDIUM: 0, LOW: 0, NEGLIGIBLE: 0, UNKNOWN: 0 };
  for (const finding of findings) {
    const key = finding.severity in counts ? finding.severity : 'UNKNOWN';
    counts[key] += 1;
  }

  return [
    summaryMarker,
    '# Muramasa security summary',
    '',
    `Workflow run: ${runUrl}`,
    `Commit: ${sha}`,
    '',
    `Total findings: ${findings.length}`,
    '',
    '## Counts by severity',
    '',
    '| Severity | Count |',
    '| --- | ---: |',
    ...Object.entries(counts).map(([severity, count]) => `| ${severity} | ${count} |`),
    '',
    '## Findings',
    '',
    '| Vulnerability | Package | Installed | Fixed | Severity |',
    '| --- | --- | --- | --- | --- |',
    ...findings.map((finding) => `| ${cell(linkToFinding(finding))} | ${cell(finding.pkg)} | ${cell(finding.installed)} | ${cell(finding.fixed || 'none')} | ${cell(finding.severity)} |`),
  ].join('\n');
}

function buildFindingBody(finding) {
  return [
    findingMarker(finding.id, finding.pkg),
    `## ${finding.id} in ${finding.pkg}`,
    '',
    `- Severity: ${finding.severity}`,
    `- Installed: ${finding.installed || 'unknown'}`,
    `- Fixed: ${finding.fixed || 'none'}`,
    `- Title: ${finding.title || 'n/a'}`,
    `- Reference: ${finding.url || 'n/a'}`,
    `- Workflow run: ${runUrl}`,
    `- Commit: ${sha}`,
    '',
    '### Description',
    '',
    finding.description || 'No description provided.',
  ].join('\n');
}

async function ensureLabels() {
  const definitions = [
    { name: summaryLabel, color: '0E8A16', description: 'Rolling security summary for the Muramasa configuration.' },
    { name: findingLabel, color: 'D93F0B', description: 'A vulnerability finding from an SBOM scan.' },
    { name: genericLabel, color: 'FBCA04', description: 'Security-related issue.' },
    { name: keepLabel, color: '5319E7', description: 'Keep this finding open; cleanup will not close or edit it.' },
  ];

  for (const definition of definitions) {
    try {
      await api(`/repos/${repo}/labels`, { method: 'POST', body: JSON.stringify(definition) });
    } catch (error) {
      if (error.status !== 422) throw error;
    }
  }
}

async function upsertSummary(summaryIssues, findings) {
  const existing = summaryIssues.find((issue) => issue.body && issue.body.includes(summaryMarker));
  if (existing && hasLabel(existing, keepLabel)) return;

  const body = buildSummary(findings);
  if (existing) {
    await api(`/repos/${repo}/issues/${existing.number}`, {
      method: 'PATCH',
      body: JSON.stringify({ body, labels: mergedLabels(existing, [summaryLabel, genericLabel]) }),
    });
    return;
  }

  await api(`/repos/${repo}/issues`, {
    method: 'POST',
    body: JSON.stringify({ title: 'Security summary: Muramasa', body, labels: [summaryLabel, genericLabel] }),
  });
}

async function upsertFindings(findingIssues, findings) {
  const byMarker = new Map();
  for (const issue of findingIssues) {
    const match = issue.body && issue.body.match(/<!-- freyja-security-finding:[^>]+ -->/);
    if (match && !byMarker.has(match[0])) byMarker.set(match[0], issue);
  }

  for (const finding of findings) {
    const marker = findingMarker(finding.id, finding.pkg);
    const existing = byMarker.get(marker);
    if (existing && hasLabel(existing, keepLabel)) continue;

    const body = buildFindingBody(finding);
    if (existing) {
      await api(`/repos/${repo}/issues/${existing.number}`, {
        method: 'PATCH',
        body: JSON.stringify({ body, labels: mergedLabels(existing, [findingLabel, genericLabel]) }),
      });
    } else {
      await api(`/repos/${repo}/issues`, {
        method: 'POST',
        body: JSON.stringify({ title: `${finding.id} in ${finding.pkg}`, body, labels: [findingLabel, genericLabel] }),
      });
    }
  }
}

async function closeStaleFindings(findingIssues, findings) {
  const currentMarkers = new Set(findings.map((finding) => findingMarker(finding.id, finding.pkg)));

  for (const issue of findingIssues) {
    if (hasLabel(issue, keepLabel)) continue;

    const match = issue.body && issue.body.match(/<!-- freyja-security-finding:[^>]+ -->/);
    const marker = match ? match[0] : null;
    if (!marker) continue;
    if (currentMarkers.has(marker)) continue;

    await api(`/repos/${repo}/issues/${issue.number}/comments`, {
      method: 'POST',
      body: JSON.stringify({ body: 'Closing automatically: this vulnerability no longer appears in the latest SBOM scan. Reopen it if it is still relevant.' }),
    });
    await api(`/repos/${repo}/issues/${issue.number}`, {
      method: 'PATCH',
      body: JSON.stringify({ state: 'closed' }),
    });
    console.log(`Closed #${issue.number}`);
  }
}

async function main() {
  let report;
  try {
    report = JSON.parse(readFileSync(reportPath, 'utf8'));
  } catch (error) {
    throw new Error(`Could not read Grype results from ${reportPath}: ${error.message}`);
  }

  const findingsByKey = new Map();
  for (const finding of collectFindings(report)) {
    findingsByKey.set(`${finding.id}:${finding.pkg}`, finding);
  }
  if (vulnxscanPath) {
    let csv;
    try {
      csv = readFileSync(vulnxscanPath, 'utf8');
    } catch (error) {
      throw new Error(`Could not read vulnxscan results from ${vulnxscanPath}: ${error.message}`);
    }
    for (const finding of collectVulnxscanFindings(csv)) {
      const key = `${finding.id}:${finding.pkg}`;
      if (!findingsByKey.has(key)) findingsByKey.set(key, finding);
    }
  }
  const findings = [...findingsByKey.values()];
  await ensureLabels();

  const [summaryIssues, findingIssues] = await Promise.all([
    listOpenIssues(summaryLabel),
    listOpenIssues(findingLabel),
  ]);

  await upsertSummary(summaryIssues, findings);
  await upsertFindings(findingIssues, findings);
  await closeStaleFindings(findingIssues, findings);
}

try {
  await main();
} catch (error) {
  fail(error.message);
}
