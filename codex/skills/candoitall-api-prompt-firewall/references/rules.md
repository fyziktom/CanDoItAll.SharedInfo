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

On a publisher, a relay rule applies across incoming shared-provider callers.
The publisher cannot attest to a consumer's local project or agent ID. Use
per-project or per-agent rules on the originating host where that context exists.

Supply one to 24 rules for an enabled policy. Each name must be nonblank and unique
after trimming, with at most 100 characters. The revision reason allows 512 characters.
Set `timeoutMs` from 50 to 120000 per rule and `0 <= low < high <= 1`. A valid
score below `low` is clear. A score at or above `high` is risky. Scores in between
are uncertain. Keep `requireAttachmentCoverage` enabled to treat files that cannot
be inspected as unresolved.

`mode` 0 (Observe) records outcomes. Mode 1 (Enforce) denies risky, uncertain,
unavailable and over-capacity results. An enforced risk can end evaluation before
later rules run. The verdicts are 0 Bypassed, 1 Clear, 2 Uncertain, 3 Unavailable,
4 Capacity and 5 Risk. An observation includes latency and may have no score.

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

Keep the returned classifier ID and corpus digest. Compare held-out errors before
selecting the classifier in a new revision. Training alone does not change policy.
`GET /api/prompt-firewall/classifiers` returns the 25 most recent reports without
training text. After a lost response check that list before creating another model.
