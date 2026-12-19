# Two-host acceptance checklist

Use fresh test data and HTTPS. Record the engine branch or build that supports these options.

| Where | Configure | Verify |
|---|---|---|
| Personal | WebHost__Collaboration__Mode=Personal, WebHost__Collaboration__Transfers__Enabled=true, optional WebHost__Collaboration__Transfers__DestinationOrigin set to the team's HTTPS origin | Leave InstanceId and ProfileId unset. Open /team and find Prepare transfer. |
| Shared | WebHost__Collaboration__Mode=Shared, stable WebHost__Collaboration__InstanceId, matching WebHost__Collaboration__ProfileId, distinct physical root, protected keys and recovery administrator | The shared host requires authentication. The same workspace can restart without changing its identity. |
| Shared intake | Under WebHost__Collaboration__Transfers set Enabled, LocalClamAvPort, and only the required EnableWorkflowDrafts and EnableTemplateDrafts | ClamAV must be reachable at loopback from the web process. Verify a rejected scan leaves no draft. |
| Publisher | Use the same host and database as the inbox. Set WebHost__Collaboration__EnableSharedProviderApi=true, enable API authorization and restart. Publish a priced model. Assign api.shared-providers.catalog.read and, if authorized, api.shared-providers.invoke to a dedicated managed token. | Sync the imported publication under Remote instances. Confirm the catalog publisher GUID. |
| Accounts | Give Alice api.transfers.submit and Bo api.transfers.manage. Grant Bo Create projects and the relevant project features. | Alice cannot review her own package. An agent or process requires an administrator-issued ticket. |

## Example

Alice builds an inspection plan with three dated tasks and a harmless document. Bo already has a company project with that name. Alice asks a question about her plan through a shared provider. On the publisher confirm that the request carries the local project ID. For a machine token dedicated to Alice, map its registry ID to her account ID in `WebHost__Collaboration__Transfers__DedicatedProviderCredentials__<credential-id-32-hex-digits>`. Never assign a pooled token to one user.

Use the 32 hexadecimal digits of the registry GUID without hyphens for the environment variable suffix (GUID format N). Shell entrypoints may drop variable names containing hyphens. Check that the application process received the mapping without printing secrets. Keep the account GUID as the value. After rotation, register the new credential separately. Preserve the old assignment while its history can still be reviewed. Never reassign it to another person.

Alice requests historical matching and downloads the ZIP. Bo enters its name, type, recipient and SHA-256 under **Transfer requests** at `/team/requests`. Alice uploads within 24 hours. Bo reviews the collision, scans the submission and reopens it. Before creating the separate project, Bo selects all approved files, resolves each proposed assignee and checks Manager Summary access. The scanner checks each attachment again. Reopen the draft as Bo and try its download as an ungranted reader.

If eligible cost was USD 0.025 and the shared project adds USD 0.012, the known total should be USD 0.037. Keep unpriced requests separate. Another person's charges and calls after the export cutoff must stay out. Reopening the ticket must not duplicate costs. If a request is missing, check that it was retained, scoped, complete and made under the expected credential within its validity window.

## Failure triage

- A changed ZIP, expired ticket or failed upload needs a new verified invitation. A ticket with an uncertain commit needs readback first.
- A missing mapping requires an active target person, workspace operation and CRM read/write, or an administrator. Do not synthesize a contact or guess based on a name.
- A newly granted user may need to sign in again. Grant on the new ID. Verify Read, Edit and Execute separately.
- Check that a newly transferred workflow has neither API publication nor template sharing enabled. Review older copies separately. For a private workflow, use **Review saved draft** then **Activate reviewed version** as the authorized operator. Check the resulting new version and run history. If unsupported steps are present, report them for operator review.
- A template does not carry over execution privileges. Recheck each destination provider, capability, tool, MCP server, required role and approval setting before an authorized launch.

### Rehearse with a local Ollama model

On the team side configure a chat provider whose endpoint is reachable from the server. Choose the model in the catalog and set it as default. For an intentionally unbilled model select the free tariff, save, then publish. In the personal workspace use **Agents → Providers → Connections**. Bind the short-lived dedicated credential to the HTTPS source. A private address needs explicit private network access as well as a trusted certificate. Discover, import and synchronize. Give a test agent read access only to this project and select the imported model. Ask it in the floating chat to list the tasks. Create a starter workflow with the same provider, validate it and run a preview with a distinct marker.

Confirm the model in server history and match only the project-scoped requests in transfer review. A single answer can take several calls. A free call must have a known zero price. Unknown prices and unrelated workflow calls must stay distinct. If a composite process is included, compare subprocess versions and the installed launch configuration before creating a separate draft. Keep it unpublished until reviewed.
