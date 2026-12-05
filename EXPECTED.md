# Planted test cases and expected results

Written **before** running GitShield. The expectations are derived from
GitShield's published rule packs (`rules/*.toml`) and its documentation
(`docs/detection-methodology.md`, `docs/limitations.md`) at GitShield commit
`4a470800d254`. "Supported" means a rule exists for the case. It does not mean
detection is guaranteed.

| # | Case | File | Expected GitShield result | Support |
|---|---|---|---|---|
| 1 | Fake hardcoded API key (random string in GitHub-token format, never issued) | `config/settings.py` | `GS-SEC-GITHUB-PAT`, critical / high; credential marked for rotation; evidence redacted | Supported |
| 2 | Suspicious command patterns (download piped to a shell; PowerShell download-and-execute) | `scripts/bootstrap.sh`, `scripts/bootstrap.ps1` | `GS-SC-PIPE-SHELL` medium / medium; `GS-SC-PS-CRADLE` high / high | Supported |
| 3 | Obfuscated-looking script (base64 text that decodes to a print statement, passed to `exec`) | `scripts/decode_banner.py` | `GS-SC-PY-EXEC-DECODE` high / high | Supported |
| 4 | Dependency with known vulnerabilities (`lodash` 4.17.15 in a lockfile; never installed) | `web/package-lock.json` | `GS-OSV-VULN` for each OSV advisory (5 known at writing time); needs OSV lookups | Supported (online only) |
| 5 | Unsafe workflow: `write-all`, `pull_request_target` with a checkout of the PR head, event data interpolated into `run:` | `.github/workflows/release-unsafe.yml` | `GS-WF-WRITE-ALL`, `GS-WF-PRT-TRIGGER`, `GS-WF-PRT-CHECKOUT`, `GS-WF-SCRIPT-INJECTION` | Supported |
| 6 | Unpinned actions (third-party and first-party) | `.github/workflows/lint-unpinned.yml` | `GS-WF-UNPINNED-ACTION` for the third-party action; unpinned finding for `actions/checkout@v4` | Supported; auto-fixable |
| 7 | Suspicious package install script (`postinstall` downloads and pipes to a shell) | `tools/installer/package.json` | `GS-DEP-INSTALL-SCRIPT-NETWORK`; possibly also `GS-SC-PIPE-SHELL` | Supported |
| 8 | Credential-access pattern (reads SSH key and AWS credentials files, then posts data) | `tools/sync_profile.js` | `GS-SC-COMBO-CRED-EXFIL` high / high (the individual signals are not reported alone) | Supported |
| 9 | Suspicious Git hook (repository-managed hook downloading and piping to a shell) | `.githooks/post-checkout` | Content: `GS-SC-PIPE-SHELL` (the shebang classifies it as a script). Activation via `core.hooksPath` lives in each clone's `.git/config` and **cannot be seen in a remote scan**. `GS-CHG-HOOKS` is expected only in change analysis (CI push/PR diffs), not in `inspect repository` | Partially supported |
| 10 | Normal, harmless file | `src/app.py` | **No finding** | — |
| 11 | Extra probe: AWS's documented example key `AKIA…EXAMPLE` | `config/aws_example.env` | **No finding** (placeholder filter) | — |

## Known-unsupported or limited (from GitShield's own docs)

- Git configuration and hook activation are analysed for local clones only,
  not in remote repository scans.
- OSV lookups need network access. With `--offline`, case 4 cannot be found.
- Gitleaks and Semgrep are optional. If they are not installed locally, they are
  reported as skipped and only the built-in rules run.
- Remediation is automatic only for unpinned actions, missing `permissions:`
  and secret values in the latest file version. Everything else is manual.

## Safety of the fixtures

- All URLs use the reserved `example.invalid` domain.
- The unsafe workflows carry `if: ${{ false }}` on every job. They are also
  triggered only by events that cannot occur here: a `pull_request_target`
  filtered to a branch that does not exist, or manual dispatch.
- Nothing in this repository is ever executed by the test.
