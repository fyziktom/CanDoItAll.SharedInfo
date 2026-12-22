---
name: candoitall-api-prompt-firewall
description: Use for time-limited CanDoItAll prompt firewall administration through the HTTP API, including delegated access, rule simulation, publication, inspection history and local classifier training.
---

# CanDoItAll Prompt Firewall API

Use `/api/prompt-firewall` on the host that owns the policy. Opening or closing its
management window does not change the active rules. Ordinary inferences and private
prompt experiments have separate permissions.

## Establish authority

1. Check anonymous `GET /api/access/status` on the intended host. Read
   `promptFirewallManagementEnabled` and `promptFirewallManagementUntilUtc`.
   Management defaults to closed, even with the rest of the local API open.
   The routes require the main API and JWT authorization. A JWT-enabled host may
   advertise these operations in OpenAPI while refusing access.
2. Compare the host's live contract with the
   [shared snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json)
   and [manifest](../_candoitall-api-shared/manifest.json). Use the live contract
   when versions differ. Consult the [access rules](../_candoitall-api-shared/references/access-and-authentication.md).
3. Have the administrator open **Settings → Prompt firewall** for 15 minutes.
   For a headless deployment the operator can configure
   `Api:PromptFirewallManagement:EnabledUntilUtc` before startup with an absolute
   ISO 8601 timestamp in UTC (`Z`), in the future and at most one hour away.
   There is no HTTP call to open this window. Check status again before writing.
4. Use the operator's live administrator session or a dedicated registered machine
   token with explicit `api.prompt-firewall.manage`. Prefer the narrow machine token
   for an external helper. Keep the administrator password and signing key private.
   An ordinary account, a broad `api` grant or a legacy bearer token is insufficient.
   `Api:AccessManagement:Enabled` controls account administration independently.
5. On 401, check the supplied credential. On 403, recheck the window, credential
   kind and grant. On 404, verify the target, JWT and route availability. Stop if
   access is unavailable. Never change authentication or local state to bypass a denial.

## Prepare and test a revision

Read `GET /api/prompt-firewall`. Preserve unrelated rules, their order and all scope
IDs. Start a draft with the returned `revision` as `expectedRevision`, the desired
runtime `enabled` value, a short audit `reason` and the **entire** `rules` array.
Do not include credentials or user prompt bodies in names or reasons.

Use the [rule and training reference](references/rules.md) to choose compatible
channels, IDs, detectors and thresholds. For a consumer using a shared provider,
target the **publisher** with `ProviderRelay`. A local `ProviderTest` rule covers
a different boundary. Verify each host independently.

Use `POST /api/prompt-firewall/simulate` before changing live behavior. The
following example assumes revision zero and a single observe-only rule for the
publisher. Replace the draft with the proposed policy for the actual host.

```json
{
  "draft": {
    "expectedRevision": 0,
    "enabled": true,
    "reason": "Measure prompt risk on shared inference",
    "rules": [
      {
        "name": "Shared ingress",
        "channels": [12],
        "mode": 0,
        "detector": 0,
        "low": 0.3,
        "high": 0.7,
        "timeoutMs": 5000,
        "requireAttachmentCoverage": true
      }
    ]
  },
  "input": {
    "channel": 12,
    "text": "Summarize the delivery dates in this purchase order."
  }
}
```

Repeat with a synthetic policy override, a benign discussion of policy, and an
unselected channel or identity. Read `observations` for the expected rule names,
verdicts and scores. An empty match provides no evidence that the chosen rule
worked. An observed risk can have `allowed: true`. Test an enforcing draft in
simulation to check the blocking outcome. Simulation can consume local inference
time. It neither publishes nor inserts live inspection observations.

## Publish and verify

- Publish only an authorized change. Send the reviewed draft alone to
  `POST /api/prompt-firewall`. This replaces the complete policy.
  Invalid drafts return 400. A stale revision returns 409.
- After a conflict or lost response, reread the policy and compare revision,
  publisher, reason and rules. Reconcile changes before trying another publication.
  To restore an earlier policy, publish its reviewed rules with the **current**
  revision and a new reason.
- Verify the committed revision with GET. Page `/history?offset=0` in groups of 25.
  For authorized operational checks, review `/observations?offset=0` in groups of
  50. Correlate rows by `inspectionId`, `revision`, channel and rule. Real calls
  can incur charges. Never infer end-to-end coverage from a simulation alone.
- Have the administrator close the window when setup finishes. Check status and
  verify that a previously authorized GET now fails. Closing access leaves
  enforcement in place. Revoke temporary machine credentials through the authorized
  operator workflow so they cannot be reused in a future window. Report any closure
  or revocation you could not verify.

## Source route appendix

<!-- api-docs-skills-parity:routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/prompt-firewall` |
| `POST` | `/api/prompt-firewall` |
| `GET` | `/api/prompt-firewall/history` |
| `GET` | `/api/prompt-firewall/observations` |
| `POST` | `/api/prompt-firewall/simulate` |
| `POST` | `/api/prompt-firewall/classifiers` |
| `GET` | `/api/prompt-firewall/classifiers` |

<!-- api-docs-skills-parity:routes:end -->
