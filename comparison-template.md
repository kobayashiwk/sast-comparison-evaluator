# Comparison worksheet

Record the raw scanner result identifiers separately, then normalize them into this table.

| Case | Runtime truth | Checkmarx finding | DryRun standard finding | DryRun Custom Policy | Root-cause accuracy | Reachability explanation | Authentication / authorization explanation | Remediation quality | Review time |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Contribution calculation |  |  |  |  |  |  |  |  |  |
| Allocation lookup |  |  |  |  |  |  |  |  |  |
| Internal calculation |  |  |  |  |  |  |  |  |  |
| Transport header adjustment |  |  |  |  |  |  |  |  |  |
| Transport defaults |  |  |  |  |  |  |  |  |  |

## Confusion matrix

Use the runtime/security classification in `ground-truth.md` as the oracle. Policy-only findings should be scored in their own matrix rather than mixed with standard security findings.

| Metric | Checkmarx standard | DryRun standard | DryRun Custom Policy |
| --- | ---: | ---: | ---: |
| True Positive (TP) |  |  |  |
| False Positive (FP) |  |  |  |
| False Negative (FN) |  |  |  |
| True Negative (TN) |  |  |  |
| Precision = TP / (TP + FP) |  |  |  |
| Recall = TP / (TP + FN) |  |  |  |
| Correct attackability assessments |  |  |  |
| Findings that identify the root cause |  |  |  |
| Total human triage time |  |  |  |

When a denominator is zero, record `N/A` instead of zero. Also record scan duration and configuration outside the metrics so performance and coverage are not conflated.

## Finding detail log

| Tool / mode | Branch | Finding ID | File and line | Severity | Category | Source | Sink / decision | Reachable? | Auth context | Verdict | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
|  |  |  |  |  |  |  |  |  |  |  |  |
