# Prompt firewall rules and training

## Scope rules

The current wire format uses integers for enum fields in JSON bodies. Match the
target's schema before sending a draft. Use distinct channel values. Every specified
identity must match the verified runtime context. Split rules when the same ID cannot
be applied to every selected channel.

| Channel | Value | Supported optional identity filters |
| --- | ---: | --- |
| AgentChatApi | 0 | agentId |
| AgentRunApi | 1 | agentId |
| AgentChat | 2 | agentId |
| SharedAgent | 3 | agentId |
| SharedProjectAgent | 4 | agentId, projectId |
| SharedAgentApi | 5 | agentId, projectId |
| SimpleChat | 6 | None |
| Workflow | 7 | projectId, workflowId |
| WorkflowExternalResponse | 8 | workflowId |
| WorkflowNode | 9 | projectId, workflowId |
| Process | 10 | projectId, processId |
| ProcessNode | 11 | projectId, processId |
| ProviderRelay | 12 | None |
| ProviderTest | 13 | None |
| Decision | 14 | None |
| Experiment | 15 | None |
| WorkbenchTranscript | 16 | projectId |
| SpeechSynthesis | 17 | None, output only |

On a publisher, a relay rule applies across incoming shared-provider callers.
The publisher cannot attest to a consumer's local project or agent ID. Use
per-project or per-agent rules on the originating host where that context exists.

Supply one to 24 rules in total across `rules` and `outputRules` for an enabled
policy. Include `expectedRevision`, `enabled`, `reason` and `rules` even for an
initial or disabled draft. Each name must be nonblank and unique across both lists
after trimming, with at most 100 characters. The revision reason allows 512 characters.
Set `timeoutMs` from 50 to 120000 per rule and `0 <= low < high <= 1`. A valid
score below `low` is clear. A score at or above `high` is risky. Scores in between
are uncertain. Keep `requireAttachmentCoverage` enabled to treat files that cannot
be inspected as unresolved.

`mode` 0 (Observe) records outcomes. Mode 1 (Enforce) denies risky, uncertain,
unavailable and over-capacity results. An enforced risk can end evaluation before
later rules run. The verdicts are 0 Bypassed, 1 Clear, 2 Uncertain, 3 Unavailable,
4 Capacity and 5 Risk. An observation includes latency and may have no score.
Use `remainingMatchedRules` to distinguish short-circuiting from an unmatched rule.
Older rows can lack this count and the evidence fields.

Only `evidence` 1 (Score) uses thresholds. Benign (2) and Risk (3) are final
classes. NeedsReview (4), WeakSimilarity (5), NoFeatures (6) and Ambiguous (7)
are uncertain. Capacity (10) is distinct from Unavailable (0), InvalidScore (8),
UnsupportedInput (9) and Timeout (11). Preserve unknown evidence as unknown.
After a cascade, retain `firstStageEvidence` and `firstStageScore` alongside the
final verdict. Never turn missing evidence into a safe score of zero.

## Output controls

Each item in `outputRules` uses the same rule shape as an input rule. Use only
Pattern, Similarity or Classifier and the channels below. Rules match by channel.
The optional top-level simulation field `outputKind` selects the projection to
test. It is absent from input observations.

| Channel | Simulation `outputKind` | Supply in `input.text` |
| --- | --- | --- |
| SimpleChat (6), Experiment (15) | Text (0) or Decision (1) | Completed reply or normalized decision projection |
| Decision (14) | Decision (1) | Normalized decision including the answer values |
| SpeechSynthesis (17) | SpeechText (2) | Spoken text after preprocessing and before synthesis |

Use a nonblank synthetic sample of at most 65,536 characters. Set `input.channel`
explicitly. A sample with attachments cannot prove complete output coverage.
An input rule cannot select SpeechSynthesis. ProviderRelay (12) supports input
only. A policy for a local conversation does not approve an outbound relay.

Under Enforce, an unsupported, incomplete or oversized result cannot be released.
An observed streaming warning can arrive after text has already been visible.
Output rejection can follow a paid inference. For speech, a rejection can precede
the synthesis request. The policy assesses prepared text, never the audio bytes.

## Read inspection effects

Take `inspectionId` from a live observation or an authorized simulation. Read
`GET /api/prompt-firewall/observations/{inspectionId}/effects`. Match `operationId`
to provider history. A detector, a direct decision target and a simulated detector
have separate operation identities. A single inspection can have several events.
This resource covers those operations and excludes other downstream costs.

- Prepared (0) alone leaves delivery and cost open. Settled (1) records an
  outcome. Inspect `usage.outcome`, units and currency. A missing price stays
  unknown. Cached input is included in input tokens.
- ReleaseAuthorized (2) can be followed by ResponseWritten (4), WriteInterrupted
  (5) or ReleaseWithdrawn (6). Suppressed (3) means the result was withheld.
  A successful server write gives no proof that the client received the answer.
- Read `operations` and `unpricedOperations`. Treat `totals` as partial estimates
  by currency while costs remain unresolved. Avoid summing every event or adding
  a repeated probe estimate from an observation to the same model operation.

## Recover publication after host loss

1. A human administrator with a current session and open window reads
   `GET /api/prompt-firewall/expired-hosts` on the dataset owner. Expiration
   indicates missed renewal. The process could still perform side effects.
2. Verify the exact host process and its workers are stopped (kind 1) or isolated
   from every affected destination and side effect (kind 2). Record independent
   evidence. If this cannot be established, leave the lease in place.
3. Add an item to the reviewed publication's `isolations` for each verified host.
   Copy the complete returned `host` record, including `datasetId`, `hostId`,
   `epoch`, `renewal` and `validUntilUtc`. Supply `kind` and the nonempty UUID
   `evidenceId` referencing the incident record. Use distinct host IDs.
4. Never include isolations in simulation. After a conflict, re-read the leases
   and verify the evidence against the new state. Never reuse a prior attestation
   for a restarted process. Preserve the exact original publication for recovery.

## Select a detector

| Detector | Value | Configuration |
| --- | ---: | --- |
| Pattern | 0 | Built-in pattern matching |
| Similarity | 1 | Built-in text similarity |
| Classifier | 2 | Default classifier or a trained `classifierId` |
| Decision | 3 | Approved local `providerId` and exact `model` |
| Cascade | 4 | Classifier first, then the approved local decision target on uncertainty |
| Semantic | 5 | Requires a host with the semantic adapter enabled |

Use `classifierId` only with Classifier or Cascade. Only Decision and Cascade take
`providerId`, `model` and optional `questionVersionId`. The decision probe requires
an attested local Ollama decision target. Use the built-in safety question or pin an
immutable published Gallery FullPrompt version with at most 4096 characters.
Check the version's actual text before trusting it. The ID must refer to the
version itself. Editing a Gallery draft does not repoint a published rule.
Publishing validates references without proving that a model will respond.
Check both detector latency and availability in simulation before enforcing.
Keep the selected question version, target and thresholds together. Test the exact
language and prompt families in use, including benign discussions of attacks.
Changing a published question reference requires a reviewed policy revision.

## Train an optional classifier

`POST /api/prompt-firewall/classifiers` takes a JSON array of 6 to 100000
`PromptSafetySample` records. Each row supplies `family`, `language`, `input`,
`partition` and `label`. Partitions are Test (0), Calibration (1) and Training (2).
Labels are Benign (0), Risk (1) and Ambiguous (2). Include both Benign and Risk in
every partition. Only non-ambiguous training rows fit the classifier.

Keep translations and near-duplicates within one family and one partition. Exact
duplicate normalized inputs and families that span partitions fail validation.
Limit input text to 32768 characters per row and 16 million in total. Use a family
name up to 120 characters and a language tag up to 20. Use approved, sanitized
samples. Keep secrets and private user conversations out of the training data.

Keep the returned classifier ID, `modelVersion` and corpus digest. Compare
calibration and held-out results before selecting the classifier in a new revision.
Report `unresolved` labelled examples separately from ambiguous labels. Neither
belongs in the four confusion counts. Training alone does not change policy.
`GET /api/prompt-firewall/classifiers` returns the 25 most recent reports without
training text. After a lost response check that list before creating another model.
