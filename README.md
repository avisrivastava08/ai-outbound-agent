# Outbound Agent Workflow Bundle

This folder contains an exported Rewst workflow bundle for `OS- Outbound Agent(main)`.
The workflow is built around HubSpot lead/deal events, ElevenLabs outbound calls and webhooks, OpenAI-based classification and summaries, HubSpot CRM updates, internal email notifications, and Microsoft Graph/SharePoint access.

## Files

- `workflow-019cb566-6e61-788f-a77f-6a0001e232ea_20260606_050028.bundle.json` - Rewst export bundle, version 2, exported on `2026-06-06T05:00:28Z`.
- `elevenlabs.json` - placeholder file for ElevenLabs-related configuration or sample payloads. It is currently empty.
- `summarize-bundle.ps1` - local PowerShell utility for summarizing the Rewst bundle without printing embedded request bodies or secrets.

## Utility Script

Run the summary script from this folder:

```powershell
.\summarize-bundle.ps1
```

To inspect a specific bundle file:

```powershell
.\summarize-bundle.ps1 -BundlePath .\workflow-019cb566-6e61-788f-a77f-6a0001e232ea_20260606_050028.bundle.json
```

The script reports bundle metadata, object type counts, workflow names, trigger status, and action references.

## Bundle Contents

- 1 workflow
- 3 triggers
- 66 workflow task IDs
- 9 action references
- 76 transition IDs
- 1 workflow note ID

## Workflow Entry Points

- `HubSpot-Deal Created Trigger` - enabled
- `ElevenLabs Webhook` - enabled
- `Email receive` - disabled

## Integrations

The exported workflow references these services and action types:

- ElevenLabs ConvAI/Twilio outbound call API
- HubSpot CRM contacts, tasks, and leads
- OpenAI chat completions
- Microsoft Graph / SharePoint
- Rewst email notifications
- Rewst transforms, JSON parsing, variables, delays, HTTP requests, and no-op routing

## Import and Setup Notes

1. Import the `.bundle.json` file through Rewst's workflow import process.
2. Review all environment-specific values before activating the workflow.
3. Confirm the required connections are configured for HubSpot, ElevenLabs, OpenAI, Microsoft Graph, and email sending.
4. Validate trigger URLs, ElevenLabs agent IDs, phone number IDs, HubSpot association IDs, and recipient email addresses.
5. Test with a non-production contact or deal before enabling live automation.

## Security Notes

Treat this export as sensitive. Workflow bundles can contain API keys, webhook settings, email addresses, organization IDs, endpoint paths, and other integration details. Do not publish or share this folder until secrets and environment-specific values have been reviewed and rotated if needed.
