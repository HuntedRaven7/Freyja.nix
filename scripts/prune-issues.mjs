const token = process.env.GITHUB_TOKEN;
const repo = process.env.GITHUB_REPOSITORY;

if (!token) fail('GITHUB_TOKEN is required');
if (!repo) fail('GITHUB_REPOSITORY is required');

const apiBase = process.env.GITHUB_API_URL || 'https://api.github.com';
const threeDays = 3 * 24 * 60 * 60 * 1000;
const cutoff = Date.now() - threeDays;

function fail(message) {
  console.error(message);
  process.exit(1);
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
    throw new Error(`${options.method || 'GET'} ${path} failed: ${response.status} ${await response.text()}`);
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

function hasLabel(issue, name) {
  return (issue.labels || []).some((label) => (typeof label === 'string' ? label : label.name) === name);
}

async function listOpenFindings() {
  const issues = [];
  let path = `/repos/${repo}/issues?state=open&labels=security-finding&per_page=100`;
  while (path) {
    const page = await api(path);
    issues.push(...page.body);
    path = nextLink(page.headers.get('link'));
  }
  return issues.filter((issue) => !issue.pull_request);
}

try {
  const issues = await listOpenFindings();
  for (const issue of issues) {
    if (hasLabel(issue, 'security-keep')) continue;
    if (new Date(issue.created_at).getTime() >= cutoff) continue;

    await api(`/repos/${repo}/issues/${issue.number}/comments`, {
      method: 'POST',
      body: JSON.stringify({ body: 'Closing automatically: this finding is older than 3 days and was not marked `security-keep`. Reopen it and apply `security-keep` to keep it.' }),
    });
    await api(`/repos/${repo}/issues/${issue.number}`, {
      method: 'PATCH',
      body: JSON.stringify({ state: 'closed' }),
    });
    console.log(`Closed #${issue.number}`);
  }
} catch (error) {
  fail(error.message);
}
