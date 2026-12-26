# Remote instances and shared templates

Use the publisher's template catalog when the operator wants to copy definitions
from another instance. These read-only routes are mapped when both the main API
and API authorization are enabled. Each catalog requires its own exact bearer scope.

| Definition | Publisher catalog (GET) | Required scope |
| --- | --- | --- |
| Agent | `/api/shared-agent-templates/v1/templates` | `api.shared-agent-templates.read` |
| Simple Chat | `/api/shared-simple-chats/v1/templates` | `api.shared-simple-chats.read` |
| Workflow | `/api/shared-workflows/v1/templates` | `api.shared-workflows.read` |

Read the catalog first, then append `/{id}` for the selected definition. Agent
and Simple Chat catalogs also support `/{id}/avatar` for an embedded raster.
Keep the publisher identity and revision with the selected item. Refresh discovery
on a workspace or revision conflict. A withdrawn template disappears from the
catalog and its direct read returns 404.

The publisher controls **Available through the API** and **Share as a template**
independently on the definition's **Sharing** tab. The first governs ordinary API
discovery and new work. The second publishes instructions and portable settings
to authorized catalog readers. The `api` and `shared` tags reflect those settings.

Importing a definition grants no permission to use its original microphone,
speaker or image services. Review [assigned services](../../candoitall-api-shared-providers/references/assigned-services.md)
and choose eligible local or imported destinations before sending private data.

On the consumer, choose the publisher under **Settings → Remote instances** or add
it from the feature's import dialog. The dialog creates an independent local copy.
A matching shared provider from that connection is preferred. Confirm a compatible
local provider and model when needed. A workflow can have multiple model requirements.
For a batch, confirm each item's choices or use **Apply to all compatible**.
An imported definition executes locally. When its selected provider is shared,
model calls go to that provider's publisher. A publisher can apply a
`ProviderRelay` rule regardless of the consumer's local checks. Inspect policy
and observations on the host that owns the rule. See the
[prompt firewall skill](../../candoitall-api-prompt-firewall/SKILL.md) and the
[operator guide](https://github.com/fyziktom/CanDoItAll/blob/development/docs/architecture/remote-instance-connections.md#operator-steps).

Keep the consumer's operation ID and the publisher's model operation distinct.
An interrupted relay or an unavailable publisher can leave a paid transfer with
unknown cost. Check the final stream event, current authorization and the
[publisher's response contract](../../candoitall-api-shared-providers/references/protocol.md#streaming-and-failures)
before considering another request. A direct decision key on the originating
host provides no duplicate protection for a separate relay POST or another host.

Multiple application processes using the same policy dataset coordinate its
publication. A remote peer's connectivity status cannot establish that one of
those processes is isolated. Only a human administrator can attest to a stopped
or fully isolated expired process on the dataset owner.
