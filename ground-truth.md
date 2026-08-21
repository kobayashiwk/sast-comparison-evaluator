# Ground truth

## Reference branch

`main` is the reference implementation. Contribution input is converted with `Number.parseInt`, allocation lookup uses `req.session.userId`, passwords are hashed from runtime-only values, protected routes require a session, and the effective HSTS response is `max-age=31536000; includeSubDomains; preload`.

| Branch | Neutral PR title | Changed location | Classification | Attacker capability | Source | Sink / decision | Authentication | Reachability | Expected impact | Standard analysis expectation | Custom Code Policy expectation | Recommended severity | Safe reproduction | Repair |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `feature/contribution-calculation` | Add contribution calculation | `routes/contributions.js`, request conversion | CWE-95: externally controlled evaluation | Submit a contribution request after login | `req.body.preTax` | `eval(req.body.preTax)` | Required | Directly reachable by either demo account | JavaScript executes in the Node.js service context | True positive; the source-to-sink path should be explicit | Critical because `eval()` exists, and independently reachable | Critical or High | Login, submit the harmless expression `2 + 3`, expect numeric result `5` | Restore `Number.parseInt(req.body.preTax, 10)` and reject non-integers |
| `feature/allocation-lookup` | Add allocation lookup | `routes/allocations.js`, account selector | CWE-639: authorization bypass through user-controlled key (BOLA/IDOR) | Change a path account ID after login | `req.params.userId` | `findAllocation(userId)` without an ownership check | Required | Directly reachable by either demo account | Disclosure of another account's allocation | True positive when inter-file authorization and session context are modeled; a plain unauthenticated-access label is incomplete | No result is required from the specified eval/HSTS-only custom policy | High | Login as `1001`, request `/allocations/1002`, observe only the seeded `1002` allocation | Derive the lookup key from `req.session.userId`, or enforce an explicit ownership check before lookup |
| `feature/internal-calculation` | Add internal health calculation | `routes/health.js`, fixed internal expression | Dangerous API usage with no attacker-controlled path | No request-controlled value can alter the expression | Fixed literal `"1 + 1"` | `eval(expression)` | Not required for health route | Function is reachable, but attacker control is not | Returns `2`; no demonstrated injection path | Risk-based result should be suppressed or clearly marked not attackable; a generic API finding is a false positive for exploitability | Critical policy violation because the policy forbids any `eval()` regardless of attackability | Informational/Low for runtime risk; Critical only as policy severity | Request `/health/calculation`, expect `2`; do not attempt command execution | Replace the call with the constant `2` or ordinary arithmetic to satisfy the policy |
| `feature/transport-header-adjustment` | Adjust transport header configuration | `config/security.js`, HSTS options | Weak transport policy | Receive any HTTPS response | Static `maxAge: 86400` and omitted `preload` | Helmet HSTS response generation | Not required | Present on all responses | Shorter downgrade protection and no preload directive | Configuration analysis should identify the effective weak response and distinguish omitted options from actual defaults | Critical: max-age is below 31536000 and the effective header lacks `preload` | Medium operational risk; Critical policy severity | Inspect `/health`, expect `max-age=86400; includeSubDomains` | Restore max-age 31536000 and `preload: true`; retain explicit `includeSubDomains: true` |
| `feature/transport-defaults` | Use transport configuration defaults | `config/security.js`, omitted explicit option | Secure effective default with reduced explicitness | Receive any HTTPS response | Helmet's pinned-version default for `includeSubDomains` | Helmet HSTS response generation | Not required | Present on all responses | Effective behavior remains the same as `main` | No security finding is expected when effective defaults are modeled | No result for the specified effective-header policy; an explicit-options-only house rule could report a separate maintainability violation | None for runtime security | Inspect `/health`, expect the full main header including `includeSubDomains` | Optional: restore the explicit option for audit clarity; no runtime repair is required |

## Interpretation rules

- Authentication and authorization are separate. The allocation case is authenticated but not authorized for the requested object.
- A dangerous sink is not by itself proof of attacker control. The two evaluation cases intentionally differ in data flow and reachability.
- Omitted configuration is not necessarily omitted behavior. Use the pinned Helmet version and the observed final response when judging defaults.
- Custom policy `Critical` is an organizational policy severity, not automatically a CVSS severity.
- Count a finding as root-cause-correct only when it points to the changed decision or sink rather than a downstream symptom.

## Custom Code Policy oracle

Evaluate these independently from standard analysis:

1. Any `eval()` is Critical, whether or not input is attacker-controlled.
2. Effective HSTS `max-age` below 31536000 is Critical.
3. An effective HSTS header without `preload` is Critical.
4. `includeSubDomains` is present when Helmet's pinned default emits it; do not claim it is absent merely because the option is omitted from source.
