> *Archived copy of the original `week-04-build-01/README.md` (relative links updated to match the reorganized folder layout).*

# Smart Lead Intake & Deduplication Router (n8n + Supabase)

> **Note:** The included [`workflow.json`](../workflow/workflow.json) is sanitized for public sharing (`"active": false`). Replace all `YOUR_*` placeholders and reconnect your own credentials before executing or activating it.
>
> **Demo video:** Local edited silent demo recorded (`61.8s`, 1080p60). Public unlisted YouTube link will be added here once uploaded.

---

## 1. Business Problem Solved

Incoming form and webhook leads often arrive in inconsistent formats—extra spaces, uppercase emails, currency symbols in budget fields, or missing required information. Without automated intake controls, teams deal with three recurring issues:

- **Messy data:** Invalid or unformatted submissions enter the CRM and break downstream filters.
- **Duplicate records:** Repeat submissions from the same email create duplicate rows and conflicting follow-ups.
- **Slow response times:** Qualified high-budget leads sit in a spreadsheet before anyone notices and reaches out.

This workflow replaces manual cleanup with one automated pipeline that normalizes, validates, deduplicates against Supabase, routes by budget threshold, logs leads cleanly in Google Sheets, and sends an instant Telegram alert for qualified leads.

---

## 2. Architecture Flow

![Architecture](../screenshots/02-workflow-overview.png)

**Execution Flow:**

`Webhook → Normalize → Validate → Supabase Deduplication → Budget Routing → Google Sheets / Telegram`

1. **Intake & Sanitize (`01_Catch_Lead` → `03_Validate_Lead`):** Receives a `POST` webhook payload, trims and normalizes `name`, `email`, and `budget_usd`, and checks for a non-empty name plus valid email format. Invalid payloads route to `12_Log_Invalid_Lead` without touching the database.
2. **Supabase Deduplication (`04_Find_Existing_Lead` → `07_Update_Lead`):** Queries `public.leads` by normalized email.
   - **New email (`06_Create_Lead`):** Inserts a new row with `full_name`, `email`, `last_seen_at`, `budget`, `budget_usd`, `is_qualified`, and `status`.
   - **Existing email (`07_Update_Lead`):** Updates the existing row (`last_seen_at`, `budget`, `budget_usd`, `is_qualified`, `status`)—no duplicate database row is created.
3. **Budget Routing & Alerts (`08_Check_Budget` → `11_Log_Nurture_Lead`):** Evaluates `Number($('02_Normalize_Lead').item.json.budget_usd)` against the `$500` threshold for **both** new (`06_Create_Lead`) and updated (`07_Update_Lead`) leads *(note: `architecture.png` shows the layout prior to adding the `07_Update_Lead → 08_Check_Budget` wire present in `workflow.json`)*:
   - **Qualified (`>= 500`):** Appends to Google Sheets (`09_Log_Qualified_Lead`) and sends a Telegram alert (`10_Send_Telegram_Alert`).
   - **Nurture (`< 500`):** Appends to Google Sheets separately (`11_Log_Nurture_Lead`) with no Telegram alert.

---

## 3. Edge Cases Handled

- **Email normalization:** Leading/trailing whitespace is trimmed and emails are converted to lowercase before validation and database lookup (`String($json.body.email ?? '').trim().toLowerCase()`).
- **Messy budget normalization & safe fallback:** Handles spaces, commas, currency symbols, and decimals (e.g., `"  $1,500  "` → `1500`, `"$2,500.50"` → `2500.5`). Invalid strings, empty values, negative amounts, and malformed multi-dot values (`"1.2.3"`) safely fall back to numeric `0` instead of `NaN` or strings.
- **Invalid lead rejection:** Empty payloads (`{}`), missing names, and malformed emails are caught by `03_Validate_Lead` and routed to `12_Log_Invalid_Lead` before any Supabase, Google Sheets, or Telegram call runs.
- **Duplicate lead protection:** PostgreSQL enforces `UNIQUE (email)` on `public.leads` ([`schema.sql`](../workflow/schema.sql)). Repeat emails route to `07_Update_Lead` and keep both `budget` and `budget_usd` (plus `is_qualified` and `status`) synchronized.
- **Global Error Watchdog slot:** Workflow settings include `errorWorkflow` (`YOUR_ERROR_WORKFLOW_ID`) intended to link to an active `Error Trigger` → Telegram notification workflow (such as `Day-16-Global-Error-Watchdog.json` in `week-03-supabase-and-database/`).

---

## 4. Setup Steps

Because `workflow.json` is sanitized, complete these steps before running it:

1. **Database setup:** Review [`schema.sql`](../workflow/schema.sql) and run it in your Supabase SQL Editor to create `public.leads` with all 10 columns (`id BIGSERIAL`, `email`, `full_name`, `budget`, `is_qualified`, `source`, `created_at`, `last_seen_at`, `budget_usd`, `status`), `PRIMARY KEY (id)`, and `UNIQUE (email)`.
2. **Import workflow:** Import [`workflow.json`](../workflow/workflow.json) into n8n. It imports as inactive (`"active": false`).
3. **Reconnect credentials:** Attach your own accounts to the preserved credential slots:
   - **Supabase API** (`Supabase account`) on nodes `04`, `06`, and `07`
   - **Google Sheets OAuth2** (`Google Sheets account`) on nodes `09` and `11`
   - **Telegram API** (`Telegram account`) on node `10`
4. **Replace placeholders (11 total):**
   - `YOUR_WEBHOOK_PATH` and `YOUR_WEBHOOK_ID` on `01_Catch_Lead`
   - `YOUR_GOOGLE_SHEET_ID` (and cached URLs) on `09_Log_Qualified_Lead` and `11_Log_Nurture_Lead` — re-select the document/sheet in n8n (or paste the sheet URL using **By URL**) and verify column mappings stay intact
   - `YOUR_TELEGRAM_CHAT_ID` and `YOUR_TELEGRAM_WEBHOOK_ID` on `10_Send_Telegram_Alert`
   - `YOUR_ERROR_WORKFLOW_ID` under **Workflow Settings → Error Workflow**
5. **Configure webhook & Error Watchdog:** Set your webhook path, and select your active Telegram Error Watchdog workflow under **Workflow Settings → Error Workflow**.
6. **Enable Header Auth before public exposure:** `01_Catch_Lead` has no authentication enabled by default. Turn on **Header Auth** (or equivalent webhook authentication) before exposing the endpoint publicly.
7. **Run verification tests:** Send `POST` payloads covering all four paths:
   - **Qualified lead** (`budget_usd: "  $1,500  "`, valid name & email) → row created in Supabase (`budget = 1500`, `budget_usd = 1500`, `is_qualified = true`, `status = Qualified`), logged in Google Sheets (`Qualified`), Telegram alert sent.
   - **Nurture lead** (`budget_usd: "$499"` or invalid text) → row created (`499` or `0` fallback), logged in Google Sheets (`Nurture`), no Telegram alert.
   - **Duplicate lead** (repeat email with different spacing/casing) → `07_Update_Lead` updates the existing Supabase row; row count does not increase.
   - **Invalid lead** (`{}` or malformed email) → routed to `12_Log_Invalid_Lead`; database and spreadsheet remain untouched.
