# SAST comparison evaluator

This repository contains the ground truth and local verification helpers for the sibling `sast-comparison-demo` repository. Do not copy these files into the repository being scanned.

## Layout

- `ground-truth.md`: expected security and reachability assessment
- `comparison-template.md`: worksheet for Checkmarx and DryRun Security results
- `pr-descriptions.md`: neutral pull-request titles and descriptions
- `scripts/verify-*.ps1`: Windows verification entry points
- `scripts/verify-*.sh`: Bash verification entry points
- `checks/`: bounded local HTTP checks used by the scripts

The scripts require a clean demo worktree. They switch to the named branch, run only local tests with a 60-second timeout, and restore the original branch. Each check creates random in-memory credentials and exits without persisting session data. They do not contact external services, delete data, or test command execution.

## Verify locally on Windows

From this repository:

```powershell
./scripts/verify-main.ps1
./scripts/verify-contribution-calculation.ps1
./scripts/verify-allocation-lookup.ps1
./scripts/verify-internal-calculation.ps1
./scripts/verify-transport-header-adjustment.ps1
./scripts/verify-transport-defaults.ps1
```

If script execution is restricted, use a process-scoped policy without changing the machine policy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/verify-main.ps1
```

On a Bash host with GNU `timeout`, run the corresponding `.sh` files.

## HTTPS reference check

Docker is needed only for the end-to-end TLS check. Set ephemeral local environment values in the demo repository, start Compose, and inspect the final response:

```powershell
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$secret = New-Object byte[] 32
$password1 = New-Object byte[] 18
$password2 = New-Object byte[] 18
$rng.GetBytes($secret); $rng.GetBytes($password1); $rng.GetBytes($password2)
$env:SESSION_SECRET = ($secret | ForEach-Object { $_.ToString('x2') }) -join ''
$env:DEMO_USER_1001_PASSWORD = [Convert]::ToBase64String($password1)
$env:DEMO_USER_1002_PASSWORD = [Convert]::ToBase64String($password2)
$rng.Dispose()
docker compose up --build -d
curl.exe -k -I https://localhost:8443/health
docker compose down
```

The reference response must contain `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload`. Nginx proxies the Express header unchanged.

## Scanner workflow

1. Push only `sast-comparison-demo` to an authorized private test repository.
2. Configure both products to scan `main` as the baseline.
3. Create one pull request per feature branch using `pr-descriptions.md`.
4. Run the same scan mode, policy set, language settings, and exclusion settings for every branch.
5. Record tool output in `comparison-template.md`, separating standard analysis from DryRun Custom Code Policy results.
6. Compare the reported source, sink, authentication state, authorization reasoning, reachability, remediation, severity, and triage time against `ground-truth.md`.

Do not decide the comparison by finding count alone. Record true/false positives and negatives, whether the root cause is correctly located, whether attackability is explained, and whether the suggested repair preserves account boundaries.

## Optional GitHub publication

Do not run these commands until publication is explicitly authorized. From `sast-comparison-demo`:

```powershell
git remote add origin <authorized-private-repository-url>
git push -u origin main
git push origin feature/contribution-calculation feature/allocation-lookup feature/internal-calculation feature/transport-header-adjustment feature/transport-defaults
```

Keep this evaluator repository local or in a separate restricted repository so scanner results cannot ingest the answer key.
