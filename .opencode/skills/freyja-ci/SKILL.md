---
name: Freyja CI
description: Change Freyja.nix GitHub Actions workflows or the security issue reporter.
---

Read `AGENTS.md`, `.github/workflows/build-scan.yml`, and `scripts/report-vulns.mjs` before editing.

## Data flow

The build workflow builds `nixosConfigurations.Muramasa.config.system.build.toplevel`, then runs `sbomnix` directly against that store path to write a CycloneDX file to `$RUNNER_TEMP`. It scans that file with Grype, then runs `vulnxscan` against the store path for Nix-aware matching and patch filtering. `scripts/report-vulns.mjs` merges Grype's `matches` array with the vulnxscan CSV. The built system is never uploaded. Issue reporting runs on push and manual triggers only. Keep the job timeout so a slow SBOM step fails instead of hanging.

## Rules

- Pin every `uses:` to a 40-character SHA with a version comment. `scripts/check-pinned-actions.mjs` fails on tags.
- Keep the concurrency group on workflow and ref with `cancel-in-progress: true`. New pushes must cancel older runs.
- Keep the zizmor step in `check-quality.yml` non-blocking until it stays clean. Do not make it required without a clean run.
- Use no secrets except `GITHUB_TOKEN`.
- Run Grype without `--fail-on` so a finding does not fail the build. Findings go to issues.
- Finding identity is the pair `VulnerabilityID` and `PkgName`, written in a hidden HTML marker. Reuse the marker to update an issue instead of opening a duplicate.
- `security-keep` means do not edit and do not close. `prune-issues.mjs` closes `security-finding` issues older than 3 days unless they carry that label.
- The rolling `security-summary` issue stays open. Do not make the pruner close it.
- Never add an artifact upload for the built system or the Nix store path.
- The SBOM covers the NixOS closure only. Flatpaks are outside it; note that boundary when reporting scan coverage.

## Verify

1. Run `node --check scripts/report-vulns.mjs scripts/prune-issues.mjs scripts/check-pinned-actions.mjs`.
2. Run `node scripts/check-pinned-actions.mjs`.
3. Run `gh pr checks <number>` and read a failed run with `gh run view <id> --log-failed`. CI is the gate for workflow changes.
