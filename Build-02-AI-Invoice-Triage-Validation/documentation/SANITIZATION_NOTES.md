# Build 02 — Sanitization Notes

To match the public GitHub safety standard used by Build 01, personal and instance-specific identifiers were stripped from the public portfolio copy at [`../workflow/AI_Invoice_Triage_Validation_System.json`](../workflow/AI_Invoice_Triage_Validation_System.json).

**Zero workflow logic, JavaScript code, node names, node types, expressions, or connections were altered.**

| Field | Original Fixed Copy | Public Portfolio Copy |
|---|---|---|
| `settings.errorWorkflow` | Internal workflow ID | `YOUR_ERROR_WORKFLOW_ID` |
| `meta` (`instanceId`, etc.) | Instance hash | `{}` |
| `id` / `versionId` | Instance workflow IDs | Removed |
| Telegram `chatId` (nodes `08`, `14`, `15`) | Personal Telegram chat ID | `YOUR_TELEGRAM_CHAT_ID` |
| Telegram `credentials.telegramApi.id` (nodes `08`, `14`, `15`) | Internal credential ID | Removed (keeps `name: "Telegram account"`) |
| Telegram `webhookId` (nodes `08`, `14`, `15`) | Instance webhook UUIDs | `YOUR_TELEGRAM_WEBHOOK_ID_08` / `_14` / `_15` |
| Form Trigger `webhookId` (node `01`) | Instance webhook UUID | `YOUR_FORM_WEBHOOK_ID` |
| Data Table `dataTableId.value` (nodes `10`, `12`, `13`) | Internal table ID | `YOUR_DATA_TABLE_ID` |
| Data Table `dataTableId.cachedResultUrl` (nodes `10`, `12`, `13`) | Internal project/table URL | `YOUR_DATA_TABLE_URL` |

## Untouched Local Working Copies (Not in This Public Repo)

- Fixed importable copy (with your original IDs intact):
  `C:\Users\daksh\.gemini\antigravity\scratch\Build-02-AI-Invoice-Triage\AI_Invoice_Triage_Validation_System_FIXED.json`
- Original pre-fix backup:
  `C:\Users\daksh\.gemini\antigravity\scratch\backups\AI_Invoice_Triage_Validation_System_ORIGINAL_BACKUP.json`
- Post-test n8n export backup:
  `C:\Users\daksh\.gemini\antigravity\scratch\backups\portfolio-source-originals\AI Invoice Triage & Validation System.json`
