# Build 01 — Test Scenarios & Evidence Status

| Scenario | Input Summary | Expected Path | Evidence Status |
|---|---|---|---|
| **Qualified New Lead** | Valid name, fresh email, `budget_usd >= 500` (e.g., `"  $1,500  "` or `3500`) | `01 → 02 → 03 (TRUE) → 04 → 05 → 06 → 08 (TRUE) → 09 → 10` | **Partial evidence (earlier Day 22 version):** [`../screenshots/03-qualified-lead-test-day22.png`](../screenshots/03-qualified-lead-test-day22.png) (`neha.kapoor@example.com`, `3500`, Telegram `message_id: 20`). Re-capture recommended on final `01_`–`12_` version. |
| **Duplicate Lead Update** | Repeat email with different casing/spaces | `01 → 02 → 03 (TRUE) → 04 → 05 → 07 → 08` | **Partial evidence (earlier Day 20 version):** [`../screenshots/04-duplicate-lead-update-day20.png`](../screenshots/04-duplicate-lead-update-day20.png) (`idempotency.final@example.com`, `id: 13`, updated in place). Re-capture recommended on final `01_`–`12_` version. |
| **Nurture Lead** | Valid name/email, `budget_usd < 500` or invalid budget text (`0` fallback) | `01 → 02 → 03 (TRUE) → 04 → 05 → 06 → 08 (FALSE) → 11` (no Telegram alert) | **No screenshot captured** — documented in `MISSING_SCREENSHOTS.md`. |
| **Invalid Lead Rejection** | Empty payload `{}` or malformed email | `01 → 02 → 03 (FALSE) → 12` (DB & Sheets untouched) | **No screenshot captured** — documented in `MISSING_SCREENSHOTS.md`. |

## Static Workflow Checks Performed (Local)

- JSON syntax valid (`workflow/workflow.json`, 15 nodes).
- All 15 node IDs and node names are unique.
- All connection sources and targets resolve to valid nodes (`0` broken connections).
- Sanitized: contains only `YOUR_*` placeholders (`YOUR_WEBHOOK_PATH`, `YOUR_WEBHOOK_ID`, `YOUR_GOOGLE_SHEET_ID`, `YOUR_TELEGRAM_CHAT_ID`, `YOUR_TELEGRAM_WEBHOOK_ID`, `YOUR_ERROR_WORKFLOW_ID`); zero secrets or credential IDs present.
- `"active": false`.
