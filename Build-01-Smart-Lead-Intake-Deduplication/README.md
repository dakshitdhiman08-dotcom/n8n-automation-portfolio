# Build 01 — Smart Lead Intake & Deduplication Router

> **Demo video:** [Watch the Build 01 walkthrough on YouTube](https://youtu.be/m9vcQv99_Dc) *(silent, 61.80s, 1080p60)*
>
> **Sanitized public export:** [`workflow/workflow.json`](workflow/workflow.json) contains no secrets, credential IDs, or personal identifiers (`"active": false`). Replace all `YOUR_*` placeholders and reconnect credentials before running in n8n.

---

## 1. Project Overview

An automated lead-intake pipeline built in **n8n** that receives webhook submissions, cleans inconsistent inputs, prevents duplicate records in **Supabase PostgreSQL**, routes leads by budget threshold, logs outcomes in **Google Sheets**, and notifies sales instantly via **Telegram** for qualified opportunities.

*(Note: This project uses deterministic normalization, regex validation, and rule-based routing — it does not call an AI/LLM model.)*

---

## 2. Problem It Solves

Incoming form and webhook leads frequently arrive with extra whitespace, uppercase emails, formatted currency strings (e.g., `"  $1,500  "`), or missing fields. Without automated guardrails, teams face:

- **Dirty CRM data** from unvalidated or malformed submissions.
- **Duplicate lead records** when the same contact submits more than once.
- **Slow response times** when high-budget leads wait in spreadsheets without alerts.

---

## 3. Main Features

- Webhook (`POST`) lead intake with automated field trimming and normalization.
- Required-field and email-format validation with an isolated rejection branch.
- Currency-safe budget parsing with fallback to `0` on invalid input.
- Idempotent Supabase deduplication (`UNIQUE (email)` constraint + lookup-then-insert/update).
- `$500` budget qualification router feeding separate Google Sheets logs (**Qualified** vs **Nurture**).
- Instant Telegram alert on qualified leads.
- `errorWorkflow` setting slot wired for a global Error Trigger watchdog.

---

## 4. Technologies Used

- **n8n** (Webhook, Set/Edit Fields, IF, Supabase, Google Sheets, Telegram)
- **JavaScript expressions** inside n8n nodes
- **Supabase (PostgreSQL)** — `public.leads` table
- **Google Sheets** (OAuth2 API)
- **Telegram Bot API**

---

## 5. Workflow Architecture

![Smart Lead Intake & Deduplication Router Overview](screenshots/02-workflow-overview.png)

*(Note: `02-workflow-overview.png` reflects the layout immediately before adding the `07_Update_Lead → 08_Check_Budget` connection present in `workflow/workflow.json`.)*

```text
01_Catch_Lead (Webhook POST)
  └─► 02_Normalize_Lead
        └─► 03_Validate_Lead
              ├─ FALSE ─► 12_Log_Invalid_Lead  [STOP — DB & Sheets untouched]
              └─ TRUE  ─► 04_Find_Existing_Lead (Supabase getAll by email)
                            └─► 05_Check_Duplicate (IF)
                                  ├─ TRUE (new email)      ─► 06_Create_Lead ─┐
                                  └─ FALSE (existing email) ─► 07_Update_Lead ─┴─► 08_Check_Budget (>= $500)
                                                                                     ├─ TRUE  ─► 09_Log_Qualified_Lead (Sheets)
                                                                                     │             └─► 10_Send_Telegram_Alert
                                                                                     └─ FALSE ─► 11_Log_Nurture_Lead (Sheets)
```

---

## 6. How the Automation Works

1. **Intake & Sanitization (`01_Catch_Lead` → `03_Validate_Lead`):** Accepts a JSON `POST` payload, trims/lowercases email, cleans name and budget string, and validates that name is present and email matches standard format.
2. **Database Deduplication (`04_Find_Existing_Lead` → `07_Update_Lead`):** Queries `public.leads` using the normalized email.
   - New email routes to `06_Create_Lead` (inserts `full_name`, `email`, `last_seen_at`, `budget`, `budget_usd`, `is_qualified`, `status`).
   - Existing email routes to `07_Update_Lead` (updates `last_seen_at`, `budget`, `budget_usd`, `is_qualified`, `status` without duplicating the row).
3. **Budget Routing & Notifications (`08_Check_Budget` → `11_Log_Nurture_Lead`):** Both newly created and updated leads pass through `08_Check_Budget`.
   - `budget_usd >= 500` logs to Google Sheets (`09_Log_Qualified_Lead`) and triggers Telegram (`10_Send_Telegram_Alert`).
   - `budget_usd < 500` logs separately to Google Sheets (`11_Log_Nurture_Lead`) with no alert.

---

## 7. Important Validation and Decision Logic

- **Email normalization:** `String($json.body.email ?? '').trim().toLowerCase()` before validation and database lookup.
- **Budget parsing:** Handles spaces, commas, currency symbols, and decimals (e.g., `"  $1,500  "` → `1500`, `"$2,500.50"` → `2500.5`). Invalid strings, empty values, negatives, and malformed multi-dot values (`"1.2.3"`) safely fall back to numeric `0`.
- **Budget gate (`08_Check_Budget`):** Evaluates `Number($('02_Normalize_Lead').item.json.budget_usd)` against `>= 500`.
- **Database integrity:** PostgreSQL enforces `UNIQUE (email)` on `public.leads` ([`workflow/schema.sql`](workflow/schema.sql)).

---

## 8. Error Handling and Edge Cases

- **Empty/malformed payloads** (`{}` or bad email) terminate at `12_Log_Invalid_Lead` before touching Supabase, Google Sheets, or Telegram.
- **Duplicate submissions with mixed casing/spaces** collapse to the same normalized email and update the existing row in place.
- **Invalid budget strings** coerce safely to `0` rather than throwing `NaN`/type errors during DB insert.
- **Global Error Watchdog slot:** `settings.errorWorkflow` (`YOUR_ERROR_WORKFLOW_ID`) supports linking an active `Error Trigger → Telegram` watchdog workflow.

---

## 9. Testing Scenarios and Verified Results

See [`test-results/TEST_SCENARIOS.md`](test-results/TEST_SCENARIOS.md) for the full evidence breakdown.

- **Qualified new lead (captured from earlier Day 22 version):** `03-qualified-lead-test-day22.png` (numeric Telegram bot ID redacted) shows `neha.kapoor@example.com` (`budget_usd: 3500`) completing insert, Google Sheets append, and Telegram delivery (`ok: true`, `message_id: 20`).
- **Live final demo captures (`05`–`08`):** Real frames from the Build 01 demo recording showing `public.leads` row creation, Google Sheets `Qualified` row, duplicate check still at `1 record`, and instant Telegram delivery.
- **Duplicate lead update (captured from earlier Day 20 version):** `04-duplicate-lead-update-day20.png` shows `idempotency.final@example.com` routing to `Update Existing Lead` (`id: 13`) without creating a second row.
- **Not yet captured on final renamed (`01_`–`12_`) workflow:** Qualified, nurture, duplicate, and invalid-lead execution screenshots plus Google Sheets row screenshots. See [`documentation/MISSING_SCREENSHOTS.md`](documentation/MISSING_SCREENSHOTS.md).

---

## 10. Screenshots

### Project Thumbnail
[![Build 01 — Smart Lead Intake & Deduplication Router](screenshots/Build-01-YouTube-Thumbnail.png)](https://youtu.be/m9vcQv99_Dc)

### Workflow Architecture (n8n Canvas)
![Workflow Overview](screenshots/02-workflow-overview.png)

### Qualified New Lead Execution *(earlier Day 22 iteration)*
![Qualified Lead Execution](screenshots/03-qualified-lead-test-day22.png)

### Duplicate Lead Update Execution *(earlier Day 20 iteration)*
![Duplicate Lead Update](screenshots/04-duplicate-lead-update-day20.png)

### Live Supabase Table (`public.leads` — 1 Qualified Row)
![Supabase public.leads Table](screenshots/05-supabase-public-leads-table.png)

### Google Sheets CRM Log (`Qualified` Row)
![Google Sheets Qualified Row](screenshots/06-google-sheets-qualified-row.png)

### Duplicate Check — Still 1 Row in Supabase
![Supabase Duplicate Still 1 Row](screenshots/07-supabase-duplicate-still-1-row.png)

### Instant Telegram Alert
![Telegram Qualified Alert](screenshots/08-telegram-qualified-alert.png)

---

## 11. Setup Requirements

- An n8n instance (self-hosted or cloud).
- A **Supabase** project with SQL Editor access.
- A **Google Sheet** with OAuth2 access connected in n8n.
- A **Telegram Bot** and target chat ID.

---

## 12. How to Import and Use the Workflow

1. **Create database table:** Run [`workflow/schema.sql`](workflow/schema.sql) in the Supabase SQL Editor to create `public.leads` (10 columns, `PRIMARY KEY (id)`, `UNIQUE (email)`).
2. **Import workflow:** Import [`workflow/workflow.json`](workflow/workflow.json) into n8n (imports inactive).
3. **Reconnect credentials:**
   - **Supabase API** (`Supabase account`) on nodes `04`, `06`, and `07`
   - **Google Sheets OAuth2** (`Google Sheets account`) on nodes `09` and `11`
   - **Telegram API** (`Telegram account`) on node `10`
4. **Replace all placeholders:**
   - `YOUR_WEBHOOK_PATH` and `YOUR_WEBHOOK_ID` on `01_Catch_Lead`
   - `YOUR_GOOGLE_SHEET_ID` (and cached URLs) on `09_Log_Qualified_Lead` and `11_Log_Nurture_Lead`
   - `YOUR_TELEGRAM_CHAT_ID` and `YOUR_TELEGRAM_WEBHOOK_ID` on `10_Send_Telegram_Alert`
   - `YOUR_ERROR_WORKFLOW_ID` in **Workflow Settings → Error Workflow**
5. **Secure before exposing publicly:** Enable **Header Auth** (or equivalent authentication) on `01_Catch_Lead` before exposing the webhook URL publicly.
6. **Test all 4 paths:** Qualified (`>= 500`), Nurture (`< 500`), Duplicate (same email, different casing/spaces), and Invalid (`{}` or malformed email).

---

## 13. Limitations and Future Improvements

- **Webhook authentication** is disabled in the template for local testing — enable Header Auth for production use.
- **Check-then-insert concurrency:** Under simultaneous identical requests, two executions could race before insert completes; PostgreSQL's `UNIQUE (email)` prevents duplicates, and switching to a native `UPSERT` / `ON CONFLICT` handler would eliminate failed-insert errors.
- **Static budget threshold:** `$500` is hardcoded in `08_Check_Budget`; moving thresholds and routing rules to a config table would make it multi-tenant.
- **Lead enrichment & scoring:** Future iteration could add optional company enrichment or AI-assisted intent scoring behind explicit human-review guardrails.

---

*Original Build 01 README preserved verbatim at [`documentation/ORIGINAL_BUILD_01_README.md`](documentation/ORIGINAL_BUILD_01_README.md).*
