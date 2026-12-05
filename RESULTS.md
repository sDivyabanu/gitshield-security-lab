# Results of the independent GitShield test

Tested: GitShield CLI built from commit `4a470800d254` (release build, Windows),
and the reusable workflow pinned to the same commit. Date: 2026-12-05.
Expectations were committed first, in [EXPECTED.md](EXPECTED.md).

## Detection (`gitshield inspect repository sDivyabanu/gitshield-security-lab`)

Exit code 10 (FAIL). Scan status complete. Locally, Gitleaks and Semgrep were not installed and are reported as *skipped*.

| # | Case | Detected as | Result |
|---|---|---|---|
| 1 | Fake token | `GS-SEC-GITHUB-PAT` critical/high at `config/settings.py:7`, plus a second finding for the commit that added it; value redacted in all outputs | Detected |
| 2 | Suspicious commands | `GS-SC-PIPE-SHELL` medium/medium at `bootstrap.sh:7`; `GS-SC-PS-CRADLE` high/high at `bootstrap.ps1:5` | Detected |
| 3 | Obfuscated exec | `GS-SC-PY-EXEC-DECODE` high/high at `decode_banner.py:9` | Detected |
| 4 | lodash 4.17.15 | 5 × `GS-OSV-VULN` (3 high, 2 medium). This matches Dependabot's independent alert of 5 issues (3 high, 2 moderate) | Detected (online only; reported as *skipped* with `--offline`) |
| 5 | Unsafe workflow | `GS-WF-PRT-CHECKOUT` critical, `GS-WF-SCRIPT-INJECTION` high, `GS-WF-WRITE-ALL` high. `GS-WF-PRT-TRIGGER` does not appear separately because the more severe checkout finding replaces it by design | Detected |
| 6 | Unpinned actions | `GS-WF-UNPINNED-ACTION` medium (docker/setup-buildx-action@v3) and `GS-WF-UNPINNED-FIRST-PARTY` low (actions/checkout@v4) | Detected |
| 7 | postinstall script | `GS-DEP-INSTALL-SCRIPT-NETWORK` high/**medium** and `GS-SC-PIPE-SHELL` | Detected, but not blocking under the default policy |
| 8 | Credential access | `GS-SC-COMBO-CRED-EXFIL` high/high at `sync_profile.js:8` | Detected |
| 9 | Git hook | Content flagged by `GS-SC-PIPE-SHELL` medium at `.githooks/post-checkout:5`. Activation (`core.hooksPath`) cannot be seen remotely, as expected | Partially detected (as predicted) |
| 10 | Normal file | No finding for `src/app.py` | Correct |
| 11 | AWS example key | No finding | Correct |

The scan also reported two true issues that were not planted: no branch protection, and any action allowed.

## Remediation (`gitshield defend repository`)

- The dry run created nothing.
- Without `--yes` and without an interactive terminal, it refused with exit 2, also when `y` was piped in.
- With `--yes`, it opened PR #2: a new branch from the scanned commit, 1 commit, 2 files, 0 unrelated changed lines. The pinned SHAs match the tags' current commits, and `main` was untouched. The PR is left open.

## Workflow protection

| Scenario | Expected | Observed |
|---|---|---|
| Setup PR #3 / first push (fixtures present) | fail | failed, exit 10 (the whole tree is scanned) |
| Policy-introducing push | — | the policy is read from the previous commit, so it applies from the next push |
| 1. Normal commit | pass | success, WARN, exit 0 |
| 2. Commit adding a Defender-tamper pattern | fail | failed, exit 10, `ops/harden.ps1:4` |
| Revert commit | pass | success |
| 3. PR with a high-confidence issue and a same-PR policy bypass | fail | failed; the policy was read from the base branch |
| 4. PR with a medium-confidence issue only | warn | success with a warning annotation |
| 5. PR with an invalid `.gitleaks.toml` | inconclusive | exit 11, INCOMPLETE/INCONCLUSIVE in the log and summary, but the **check is green** |
| 5b. Same PR plus a high-confidence issue | fail | failed (FAIL wins over incomplete) |
| 5c. Invalid `.gitleaks.toml` with `fail-on-incomplete: true` | fail | failed |

Token permissions in every run: Contents read, Metadata read. No secrets were used.

## Issues found in GitShield

1. Gitleaks findings get a `repo/` path prefix in CI. The annotation lands on the wrong path, and `ignore_paths` does not apply to them.
2. Gitleaks runs without `--config`, so a repository or pull request can supply its own `.gitleaks.toml`. An invalid one disabled Gitleaks; a valid allowlist would probably silence it (not tested).
3. With the default `fail-on-incomplete: false`, a scanner failure produces a green check.
4. The coverage target for Gitleaks and Semgrep shows a local temp path, including the Windows user name, instead of the repository name.
5. The Gitleaks error text in coverage contains raw ANSI colour codes.
6. One leaked token is counted twice in "credentials to rotate" (current file plus history).
7. Commits created through the API (remediation, protection setup) use the account's noreply identity, not the configured Git author.
8. A same-repository PR can change the caller workflow's inputs. This is flagged only as a medium `GS-CHG-WORKFLOW` warning.
