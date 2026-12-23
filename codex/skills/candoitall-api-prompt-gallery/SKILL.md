---
name: candoitall-api-prompt-gallery
description: Use for CanDoItAll Prompt Gallery items and versions, prompt change history, private test suites, evaluation experiments, grading, batch execution and budgets through the HTTP API.
---

# CanDoItAll Prompt Gallery API

Operate the canonical prompt and prompt-part library through the CanDoItAll web API. Do not write reusable prompt content through workflow-component endpoints; workflows consume Gallery items and immutable versions.

## Access

- Start the web app and inspect `/swagger` or `/openapi/v1.json` before generating a client.
- Check `/api/access/status` before assuming bearer authentication is disabled.
- With JWT enabled, send `Authorization: Bearer <token>` with `api.prompts.read` for reads
  or `api.prompts.write` for mutations, or compatible `api`. Follow the shared
  [authentication and capability rules](../_candoitall-api-shared/references/access-and-authentication.md).
- Before exposing the host outside a trusted local environment, set `Api:Authorization:Enabled` to `true` and provide a secret signing key of at least 32 bytes. The repository's local-first defaults do not protect mutation or projection endpoints.

## Contract Source

- Use the shared
  [OpenAPI snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json)
  for exact schemas when it matches the target source version.
- Check the snapshot's [provenance manifest](../_candoitall-api-shared/manifest.json)
  before relying on it.
- When the target host differs, use its live `/openapi/v1.json` or
  `/swagger/v1/swagger.json` document.

## Browse And Read

- Search with `GET /api/prompt-gallery/items`.
- Use `text`, repeated `tag`, `kind`, `status`, `includeArchived`, `favoritesOnly`, `provider`, `model`, `consumer`, `pageIndex`, and `pageSize` query values.
  Query enums accept case-sensitive names or integers; body enums are JSON integers. Search
  returns only a 280-character draft preview.
- Read an item with `GET /api/prompt-gallery/items/{promptId}`.
- Read an immutable version with `GET /api/prompt-gallery/items/{promptId}/versions/{versionId}`.
- Page instead of fetching the entire catalog. Treat returned totals as point-in-time search metadata.

## Change Items

- Create or update a draft with `POST /api/prompt-gallery/items`.
- Draft updates and version creation both require `expectedUpdatedAtUtc`, compared exactly. A
  stale value returns HTTP 400 (not 409) with `prompts.gallery.concurrency-conflict`; reread and
  reconcile instead of overwriting. A draft save replaces `tags`, `supportedModels` and
  `supportedConsumers` (omitted or null clears them), sets the item to Draft and restores an
  archived item; create a version to make it Final. Use the `updatedAtUtc` returned by a draft
  save for the next write; version creation, archiving and favorite changes also change it, so
  read the item again after them.
- Create an immutable version with `POST /api/prompt-gallery/items/{promptId}/versions`.
- Archive with `POST /api/prompt-gallery/items/{promptId}/archive`; do not hard-delete reusable content.
- Set the favorite mark with `POST /api/prompt-gallery/items/{promptId}/favorite`; the mark is
  stored on the item, the same for every caller.
- The API cannot create an item under a caller-chosen id. Send `id: null` to create (every such
  call creates another item), or an existing item's id to overwrite its draft; an unknown id
  returns 404 `prompts.gallery.not-found`.
- `source` and `templateTokens` are read-only here. The packaged-catalog import sets them, and
  the HTTP draft save neither accepts nor changes them.

## Review change history

Read `GET /api/prompt-gallery/history` with both read and write access. Supply
`promptId` for one item or omit it to inspect all library changes. For an owned
private suite, use `GET /api/prompt-gallery/test-suites/{suiteId}/history` with
read access. Page both with `offset` in steps of 25. Records contain actor, time
and digests. To inspect content read the relevant item or private publication.

## Private suites

Use `/api/prompt-gallery/test-suites` as the base. Reads require
`api.prompts.read`. Writes require both `api.prompts.read` and `api.prompts.write`.
Suites belong to a specific identity in the workspace. A missing or inaccessible
suite can produce 404. Publishing keeps the suite private.

1. List with GET using `offset` and `limit` (maximum 100). Read `/{suiteId}`
   for the draft or add `?version=N` for one immutable publication. The returned
   `summary.revision` always describes the current draft.
2. POST a new caller-generated `suiteId`, `expectedRevision: 0` and
   `content` containing a title and 1 to 1000 ordered cases. Each case needs
   a distinct `caseId`, input and up to 64 answer alternatives. Use an empty
   `answers` array to observe responses without grading. An optional published
   FullPrompt version must match the exact input.
3. Keep variants of a family within one partition. Set `partition` explicitly
   for Test (0), Calibration (1) or Training (2). A case can have one immutable
   attachment with `mediaType` and Base64 `data` (UTF-8 text/plain, image/png
   or image/jpeg). Limit files to 1 MiB each and 3 MiB per suite.
4. To replace a draft, POST its current revision as `expectedRevision` and the
   complete desired content. POST `/{suiteId}/versions` with the same suite ID
   and current expected revision to publish. On 409 or a lost response reread
   the draft and latest version. Do not assume the first attempt failed.
5. POST supplied responses to `/{suiteId}/versions/{version}/grade` for offline
   scoring. Omitted cases stay missing, empty strings count as submitted.
   Grading invokes no model and stores no responses.

## Private experiments

Use `/api/prompt-gallery/test-suites/experiments`. Provider calls also need
`api.llm-chats.execute`. Review data transfer and cost before advancing a run.

1. GET `/targets` and pin each approved target with its fingerprint.
   Check attachment support, text limits, available batch methods and prices.
   Supply a predicate for decision targets, optional system instructions for
   chat and no instruction for built-in detectors.
2. POST a plan with a new `runId`, `suiteId`, published `version`, ordered
   `caseIds`, one to four `candidates`, `repeats` (1–10), `parallelism` (1–4)
   and up to 1000 total positions. Planning stores positions without calling
   models. Recover an uncertain creation by reading the same run ID.
3. Check `mode` and `budgetUsd`. Modes are Managed (0), LocalBatch (1) and
   OpenAiBatch (2). Zero budget requires free work. Remote batches need a
   budget. Unknown costs retain reservations. Preserve the price revision.
4. POST `/advance` with `runId`, `maximumCalls` and `confirmTransferAndCost`.
   Confirm only authorized transfers and charges. The limit is 16 managed calls
   or 128 local or remote positions. Submit a remote batch as a whole once.
   Poll through advance without renewed transfer consent. After interruption,
   GET `/{runId}` before taking further action. Do not recreate uncertain calls.
5. Read `/{runId}?threshold=0.7` for an unsaved rescore without inference.
   POST `/review` with the current revision, operation ID, grade and reason to
   change a review. Forbidden matches retain precedence. POST `/{runId}/cancel`
   to stop pending work. Dispatched calls can still complete or incur charges.
   Continue reconciling a remote job until terminal.

The Experiment channel can inspect the input and, separately, the completed
text or normalized decision before release. A withheld or interrupted result
may contain only accounting metadata. Keep reported token counts, `costUsd`
and `providerRequestId` in the private reconciliation context. An empty text
field in such a record is no model answer to grade. Never turn a missing price
into zero or start another paid call to recover a withheld answer.

Read `evidence` together with the detector's `riskScore`. A decided class can use
0 or 1 for compatibility. A weak match, missing features and an ambiguous result
need review. Compare them separately from the provider's predicate `probability`.
See [evidence and output rules](../candoitall-api-prompt-firewall/references/rules.md).

Experiments cannot activate a firewall. For administrative rule simulation or
publication use the [prompt firewall skill](../candoitall-api-prompt-firewall/SKILL.md).

## Compatibility And Search Projection

- Evaluate provider/model compatibility with `POST /api/prompt-gallery/compatibility/evaluate` before inserting into an agent chat or workflow.
- Store a warning suppression with `POST /api/prompt-gallery/warning-suppressions` only after
  explicit user choice. A suppression is stored per item and consumer and shared by every
  caller; it is not a personal preference. It covers only ItemKindMismatch (3) and
  ProviderModelNotSupported (4) in Selection evaluations and never affects Execution
  evaluations.
- Never suppress execution-blocking compatibility errors.
- Read projection state with `GET /api/prompt-gallery/projection`.
- Run `POST /api/prompt-gallery/projection/rebuild` only when the configured projection driver
  is enabled. The projection only feeds the application's global search index; Gallery search
  reads the canonical items. It is disabled in the default host configuration, so a rebuild
  returns `state` 0 (Disabled) with `processedCount` 0.

## Operating Rules

- Gallery owns title, kind, tags, favorite mark, prompt text, versions, provenance, portable provider/model compatibility, an optional preferred pair, and parameter recommendations.
- Workflow definitions own execution topology, provider profile selection, permissions, ports, and an immutable prompt snapshot/reference.
- Read an exact version for reproducible workflow execution. Use current draft content only for interactive authoring.
- Keep prompt content out of logs, URLs, and error messages. Log ids, version numbers, source keys, and content lengths instead.
- Validate mutations by reading the item or immutable version back.

## Source route appendix

<!-- api-docs-skills-parity:routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/prompt-gallery/items` |
| `POST` | `/api/prompt-gallery/items` |
| `GET` | `/api/prompt-gallery/items/{promptId}` |
| `POST` | `/api/prompt-gallery/items/{promptId}/versions` |
| `GET` | `/api/prompt-gallery/items/{promptId}/versions/{versionId}` |
| `POST` | `/api/prompt-gallery/items/{promptId}/archive` |
| `POST` | `/api/prompt-gallery/items/{promptId}/favorite` |
| `POST` | `/api/prompt-gallery/compatibility/evaluate` |
| `POST` | `/api/prompt-gallery/warning-suppressions` |
| `GET` | `/api/prompt-gallery/projection` |
| `POST` | `/api/prompt-gallery/projection/rebuild` |
| `GET` | `/api/prompt-gallery/history` |
| `GET` | `/api/prompt-gallery/test-suites/{suiteId}/history` |
| `GET` | `/api/prompt-gallery/test-suites/experiments/targets` |
| `GET` | `/api/prompt-gallery/test-suites/experiments` |
| `POST` | `/api/prompt-gallery/test-suites/experiments` |
| `GET` | `/api/prompt-gallery/test-suites/experiments/{runId}` |
| `POST` | `/api/prompt-gallery/test-suites/experiments/advance` |
| `POST` | `/api/prompt-gallery/test-suites/experiments/review` |
| `POST` | `/api/prompt-gallery/test-suites/experiments/{runId}/cancel` |
| `GET` | `/api/prompt-gallery/test-suites` |
| `POST` | `/api/prompt-gallery/test-suites` |
| `GET` | `/api/prompt-gallery/test-suites/{suiteId}` |
| `POST` | `/api/prompt-gallery/test-suites/{suiteId}/versions` |
| `POST` | `/api/prompt-gallery/test-suites/{suiteId}/versions/{version}/grade` |

<!-- api-docs-skills-parity:routes:end -->
