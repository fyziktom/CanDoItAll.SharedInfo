---
name: candoitall-api-access
description: Use when authenticating to CanDoItAll, using Swagger JWT authorization, or managing API users, capabilities, sessions and machine-token registrations through the HTTP API.
---

# CanDoItAll API Access

Use the supported access API for account and credential operations. The configured
administrator manages access; business operations use separately granted capabilities.

## Contract and exposure

- On Personal hosts inspect anonymous `GET /api/access/status` and the target host's OpenAPI document.
- On Shared hosts use the [Collaboration workflow](../candoitall-api-collaboration/SKILL.md)
  for private conversations. Only an ordinary registered user with `api.collaboration.read`
  can read `GET /api/collaboration/openapi/v1.json` when enabled. General Swagger
  and `/api/access/status` are absent there.
- Use the [shared snapshot](../_candoitall-api-shared/references/candoitall-web.openapi.json)
  when its [provenance manifest](../_candoitall-api-shared/manifest.json) matches the target.
- Read [authentication, configuration and capability rules](../_candoitall-api-shared/references/access-and-authentication.md)
  before choosing a credential or interpreting a 401, 403 or 404.
- `Api:UserAuthentication:Enabled` maps login/me/logout; `Api:AccessManagement:Enabled`
  separately maps account and token administration. Unmapped routes return 404.
- For `/api/prompt-firewall` use the [prompt firewall skill](../candoitall-api-prompt-firewall/SKILL.md).
  Check `promptFirewallManagementEnabled` and `promptFirewallManagementUntilUtc`.
  The default is closed, independently of account management. Use an administrator
  session or a dedicated registered machine token explicitly granted
  `api.prompt-firewall.manage` while the window is open.
  Only a human administrator session can list `/api/prompt-firewall/expired-hosts`
  or attest to host isolation during publication. Recheck access after any
  interruption. Closing the window leaves the last committed policy in effect.
- Keep the registered credential and dataset fixed when recovering a keyed
  [decision](../candoitall-api-llm-chats/SKILL.md#direct-decisions).
  A different credential creates a separate operation namespace.
- Personal Swagger and its documents are anonymous when enabled. Use HTTPS and **Authorize** with
  a raw JWT to call protected operations. Swagger's **Logout** clears its authorization;
  the API logout operation revokes the current session.

## Session workflow

Read the current account's theme and menu settings with `GET /api/access/preferences`.
Send only changed fields with `PATCH` to the same route. `theme` is 0 (Light) or
1 (Dark). `mainMenuCollapsed` is a boolean. Omitted or null fields keep their
saved values. Both operations use the current registered user or administrator
session and work with an empty business-scope selection.

1. Use the intended host and the caller's supplied or privately configured credentials.
   Send `userName` and `password` to `POST /api/access/login`; never print credentials.
2. Send the returned token as `Authorization: Bearer <token>`. Use `GET /api/access/me`
   for the current user/administrator session, not for machine-token validation.
3. Handle expiry and revocation by authenticating again; there is no refresh-token flow.
   `POST /api/access/logout` revokes only that session.

## Account administration

Use a registered configured-administrator session on a management-enabled host.
A token claiming `api`, `api.tokens.issue`, a role or an administrator-looking subject
cannot substitute. Ordinary users cannot be promoted through account properties.

1. Read `/api/access/scopes` and select only the requested, user-selectable capabilities.
   Read/write/execute grants are independent; an empty business selection is self-session only.
   For a connected instance, grant the exact read scopes for its selected template
   catalogs. Add provider catalog and invocation access when it will also use a
   published model. See [remote instance permissions](../_candoitall-api-shared/references/remote-instances.md).
2. Search `/api/access/users` before creating an account when avoiding duplicates matters.
   Paging uses `offset` and `pageSize` (default 25, maximum 100).
3. Create with explicit `userName`, `displayName`, `password`, `enabled` and `scopes`.
   The returned account GUID is the identity; the configured administrator name is reserved.
4. Read the account and carry its current version as `expectedVersion` in a replacement
   or password reset, or in the delete query. On 409, reread and reconcile.
5. Read back the result. Profile, grant, password and enabled-state changes invalidate
   existing sessions. Re-enabling never restores them; a recreated username gets a new GUID.

When linking a CRM person, verify the immutable person ID and the requested
employee or contractor classification. For an unlinked account, set
`provisionExternalWorkforce` only when a link is requested. Omit it to preserve
the existing link. After saving, check `workforcePending` and read the latest
version before any further changes. Do not duplicate the account while the
link is pending. Route password recovery for a `federationManaged` account to
its identity provider.

Perform only the requested account/grant changes. Do not edit private account or registry
files to work around a denied operation. Workspace settings are a separate business API:
see [workspace settings](../candoitall-api-workspace-settings/SKILL.md).

## Assigned services

The configured administrator can review and replace a provider's machine
assignments under `/api/access/shared-providers/{id}/media`. On an importing
instance the corresponding preview and approval path is
`/api/access/shared-sources/{id}/media`. Use GET before PUT and carry forward
the original revisions. Both operations change complete selections. Read
[the assignment workflow](../candoitall-api-shared-providers/references/assigned-services.md)
before editing grants or approving a remote offer.

## Machine tokens and session registrations

Issue a machine credential at `POST /api/access/tokens` using administrator authority.
Select machine-assignable catalog capabilities and an allowed lifetime. Return/store the
one-time plaintext only through the caller's intended private credential channel.

`GET /api/access/tokens` lists metadata, defaulting to machine credentials; use
`kind=UserSession` or `kind=AdministratorSession` for session metadata. Revoke with
`POST /api/access/tokens/{id}/revoke` or delete the exact registration at
`DELETE /api/access/tokens/{id}`. Account edits do not revoke unrelated machine tokens.

## Source route appendix

<!-- api-docs-skills-parity:routes:start -->

| Method | Route |
| --- | --- |
| `GET` | `/api/access/status` |
| `POST` | `/api/access/login` |
| `GET` | `/api/access/me` |
| `GET` | `/api/access/preferences` |
| `PATCH` | `/api/access/preferences` |
| `POST` | `/api/access/logout` |
| `GET` | `/api/access/scopes` |
| `GET` | `/api/access/users` |
| `POST` | `/api/access/users` |
| `GET` | `/api/access/users/{id}` |
| `PUT` | `/api/access/users/{id}` |
| `DELETE` | `/api/access/users/{id}` |
| `POST` | `/api/access/users/{id}/reset-password` |
| `GET` | `/api/access/tokens` |
| `POST` | `/api/access/tokens` |
| `POST` | `/api/access/tokens/{id}/revoke` |
| `DELETE` | `/api/access/tokens/{id}` |

| `GET` | `/api/access/shared-providers/{id}/media` |
| `PUT` | `/api/access/shared-providers/{id}/media` |
| `GET` | `/api/access/shared-sources/{id}/media` |
| `PUT` | `/api/access/shared-sources/{id}/media` |
<!-- api-docs-skills-parity:routes:end -->
