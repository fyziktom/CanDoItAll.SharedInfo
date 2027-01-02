# API access, sessions and capabilities

Use the [Personal contract](candoitall-web.openapi.json) and its
[provenance](../manifest.json) or the [Shared private contract](candoitall-collaboration.openapi.json)
and its [provenance](../collaboration-manifest.json). Prefer live discovery for
the selected hosting mode when the version or exposure settings differ.
The product owns [deployment configuration and password provisioning](https://github.com/fyziktom/CanDoItAll/blob/development/docs/api-user-access.md).

## Discover the Personal surface

| Configuration | Effective behavior |
| --- | --- |
| `Api:Enabled=false` | Main API is absent. Separately mapped runtime, Project Structure and file routes retain their own switches and policies. |
| Main API on, JWT off, user authentication and management off | Trusted open business API; no account isolation or HTTP administration. |
| `Api:Authorization:Enabled=true`, user authentication off | Machine/legacy business access. Login, self-session and account management routes are absent. |
| `Api:UserAuthentication:Enabled=true` | Login, current identity, logout and personal UI preferences are mapped. Main API, JWT, a valid configured administrator hash and valid session lifetime are required. |
| `Api:AccessManagement:Enabled=true` | Account, capability-catalog and token administration are mapped; user authentication must also be enabled. A registered configured-administrator session is required. |
| Main API and JWT on | `/api/prompt-firewall` is mapped but closed by default. A temporary window and separate authority are required. |
| `Api:OpenApiEnabled=true` | Both `/openapi/v1.json` and `/swagger/v1/swagger.json` are anonymous, even with JWT enabled. |
| `Api:SwaggerUiEnabled=true` and OpenAPI enabled | `/swagger` loads anonymously. Disabling Swagger UI leaves the documents available; disabling OpenAPI disables both documents and UI. |

JWT, user authentication and HTTP management are separate settings. Invalid combinations
fail startup; a missing signing key or administrator hash never opens access. Unmapped
routes return 404. A closed firewall management window can return 403.
Settings → API access is an in-process operator surface and must be protected
separately from HTTP API access.

Check `promptFirewallManagementEnabled` and `promptFirewallManagementUntilUtc` in
`GET /api/access/status` before accessing firewall policy, simulations, training
or inspection history. See the [prompt firewall skill](../../candoitall-api-prompt-firewall/SKILL.md)
for setup and closure. A management grant cannot open this window or administer
accounts. Closing the window leaves the runtime policy active if previously enabled.

## Shared private conversations

On a configured `WebHost:Collaboration:Mode=Shared` host, `Api:Enabled`,
`Api:Authorization:Enabled` and `Api:UserAuthentication:Enabled` must all be true
to expose `/api/collaboration`. `Api:OpenApiEnabled=true` additionally maps
`GET /api/collaboration/openapi/v1.json` for users with `api.collaboration.read`.
Use the account login and `GET /api/access/me` over trusted HTTPS. Shared
mode omits `/api/access/status` and general Swagger and OpenAPI discovery.

Use the ordinary account's registered bearer session. A browser cookie,
administrator, operator, machine token or broad `api` gives no private access.
Account management is needed only for HTTP provisioning. Follow the
[private conversation workflow](../../candoitall-api-collaboration/SKILL.md)
and verify current membership before each change. Shared-provider endpoints
have [their own activation and credentials](../../candoitall-api-shared-providers/SKILL.md#contract-and-hosting).

## Obtain and use the correct credential

- `POST /api/access/login` accepts `userName` and `password`, returning a registered JWT,
  expiry and safe session identity. User passwords are not trimmed. There is no default
  administrator password and no refresh-token flow.
- Ordinary accounts receive explicit business capabilities. The configured administrator
  manages access but does not implicitly receive business capabilities.
- `GET /api/access/me` reads a user or administrator session; it is not a validation
  endpoint for machine tokens. `POST /api/access/logout` revokes only the current session
  and returns 204. Log in again after expiry or revocation.
- Machine credentials come from the trusted local Settings workflow or, when enabled,
  `POST /api/access/tokens` authenticated by a registered administrator session.
  Broad `api`, legacy `api.tokens.issue`, an administrator-looking subject and claimed
  roles do not grant HTTP administration. The token plaintext is returned only at issue.
- Send `Authorization: Bearer <token>` on protected operations, including event streams.
  Do not put credentials in URLs, prompts, tracked files, request logs or browser storage.
  Access operations and token-bearing responses use `Cache-Control: no-store`.
- For Swagger, use the host's HTTPS address, select **Authorize**, and paste the raw JWT
  into **Bearer**, without the prefix. **Try it out** sends the header for protected
  operations. **Logout** in that dialog only clears Swagger's stored authorization;
  call `/api/access/logout` to revoke a session on the server.

When user authentication is enabled, open Swagger on HTTPS before entering a password.
Hosts with the Swagger HTTPS redirect repair send HTTP Swagger navigation to the configured
HTTPS port. For Docker port mappings, configure `ASPNETCORE_HTTPS_PORT` with the published
HTTPS port, not the container's internal port; a working HTTPS listener or trusted TLS
proxy is still required. If login returns `api.https-required`, reopen Swagger on the
correct HTTPS address and repeat login there. Do not disable the transport check or retry
credentials over HTTP to work around the error.

When user authentication is enabled, API and authorized-file traffic requires HTTPS.
The opt-in `Api:UserAuthentication:AllowLoopbackHttp` exception accepts only direct
original/effective loopback peers without forwarding headers. It is not a proxy setting.
Use exact trusted proxy addresses and allowed browser origins; loopback HTTP API calls
never inherit local Blazor operator privileges.

## Select business capabilities

Read `GET /api/access/scopes` as an administrator for the current server-owned catalog,
credential-kind selection limits and sensitive-grant markers. Ordinary accounts cannot
receive reserved `api`, `api.tokens.issue`, `api.session` or `api.access.manage` grants.
An empty business selection permits self-session operations only. Read, write and execute
capabilities are independent; requesting execution does not grant read access.

| Surface | Capabilities when JWT is enabled |
| --- | --- |
| Projects | `api.projects.read`, `api.projects.write` |
| Private conversations on Shared | `api.collaboration.read` for discovery, inbox, history, receipts and feeds. `api.collaboration.write` for posting and personal state. `api.collaboration.members.manage` for owner invitations and removals. Group creation needs write and management. Inviting with history requires management and read. |
| Agents, governed agent chats and execution | `api.agents.read`, `api.agents.write`, `api.agents.execute`; recovery/reconciliation retains exact `api`; human recruiting review retains exact `agent-recruiting.review` |
| Agent and workspace voice | `api.agents.execute` plus the agent's voice permission where applicable. Workspace calls to explicitly configured inference services additionally require `api.providers.invoke`. |
| Direct inference and options | `api.providers.invoke`. Agent editor inference options instead use `api.agents.write` with access to the target agent. |
| Provider management | `api.providers.manage` for list, editor, writes, deletes, verification, availability and discovery. |
| Workflows | `api.workflows.read`, `api.workflows.write`, `api.workflows.execute`; durable external responses and response-operation reads require exact `api.workflows.respond` |
| Processes | `api.processes.read`, `api.processes.write`, `api.processes.execute`; launch/check, launch, dispatch, cancel and rework use execute |
| Prompt Gallery | `api.prompts.read`, `api.prompts.write`. Private suite mutations require both. Provider experiments also require `api.llm-chats.execute`. |
| Prompt firewall policy, history, effects, simulation and training | Open management window plus a registered administrator session or registered machine token explicitly granted `api.prompt-firewall.manage`. Ordinary user accounts cannot receive this grant. |
| Expired firewall hosts and publication with nonempty `isolations` | Open window and a current human administrator session. A machine grant cannot list or retire hosts. |
| Direct decisions | `api.llm-chats.execute` plus `api.providers.invoke` for explicit or imported services. The optional `Idempotency-Key` additionally requires a registered credential. A replacement credential has a different key space. |
| CRM/HR | `api.crm-hr.read`, `api.crm-hr.write` |
| Plugins | `api.plugins.read`, `api.plugins.write` |
| Workspace settings | `api.settings.workspace.read`, `api.settings.workspace.write` |
| Runtime status | `api.runtime.read` |
| Project Structure, including reads | `api.project-structure.write` |
| Memory providers | `api.memory-providers.read`, `api.memory-providers.write`, `api.memory-providers.query` |
| Simple Chats | Exact `api.llm-chats.read`, `api.llm-chats.manage`, `api.llm-chats.execute` |
| Version one shared providers | `api.shared-providers.catalog.read`, `api.shared-providers.invoke` |
| Version two shared services | Registered machine with exact `api.shared-providers.catalog.read` for its catalog, exact `api.shared-providers.v2.invoke` for checks and calls, and an assignment for this operation. |
| Version two assignments and import approvals | Configured administrator session on a management-enabled host. |
| Shared agent templates | Exact `api.shared-agent-templates.read` |
| Shared Simple Chat templates | Exact `api.shared-simple-chats.read` |
| Shared workflow templates | Exact `api.shared-workflows.read` |

Shared template catalogs are exposed when both the main API and JWT authorization
are enabled. Publication and ordinary API visibility are independent per definition.
See [remote instances and shared templates](remote-instances.md).

The compatibility `api` umbrella remains accepted only where the target policy supports
it; it never substitutes for an exact scope or administrator session. Request-history
and storage-recovery capabilities retain their additional owner, project and service
restrictions. Publication grants, tool approvals and domain ownership checks still apply.
A valid shared-provider JWT cannot read other API sections solely because it is signed.

## Manage accounts and registrations

Use the [access skill](../../candoitall-api-access/SKILL.md) for the operation sequence.
Account updates and password resets require the current `expectedVersion` from a read; deletion
sends it in the query. A stale version or duplicate username returns 409. Read and
reconcile after a conflict instead of overwriting another operator's change.

Profile, permission, password and enabled-state changes invalidate that user's existing
sessions at the next validation. Re-enabling does not restore old sessions; deleting and
recreating a username creates a new GUID. Account changes do not revoke unrelated machine
credentials. Rotating the administrator hash invalidates administrator sessions; changing
the signing key invalidates all tokens signed with it.

The token list defaults to machine metadata. `kind=UserSession` or
`kind=AdministratorSession` selects session registrations. Revoke or delete the exact
registration requested by the operator; neither operation reveals the original token.
Accounts and registrations live under the private control-plane root and survive a
workspace database-profile switch. Do not emulate management by editing their files.

## Handle failures and active streams

Use status and the operation's documented JSON envelope. Distinguish unauthenticated 401,
authenticated-but-forbidden 403, disabled/missing 404, stale/duplicate 409, login throttling
429 (with `Retry-After`), infrastructure 503 and unexpected 500. API transport failures
return safe JSON; preserve domain-specific errors and Problem Details rather than assuming
one envelope for every operation. A 403 is not permission to broaden grants.

Active event streams revalidate credentials before sensitive frames and at most every
15 seconds while idle. Expiry, account changes and registry revocation can close a live
stream. Obtain an authorized session before reconnecting, then follow that API's cursor,
retention and canonical read-back rules. Never silently replace an expired user session
with an administrator or broad machine token.
