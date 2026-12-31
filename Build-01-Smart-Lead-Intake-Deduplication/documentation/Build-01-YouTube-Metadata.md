# Build 01 — YouTube Metadata

- **YouTube Link:** https://youtu.be/m9vcQv99_Dc

## Recommended Title
`Smart Lead Intake & Deduplication Router | n8n, Supabase, Google Sheets & Telegram`

### Alternate Titles (Optional)
- `Automated Lead Intake, Validation & Deduplication in n8n (Supabase + Sheets + Telegram)`
- `How I Built a Deduplicated Lead Router with n8n & Supabase PostgreSQL`

---

## Description

Incoming form and webhook leads often arrive messy — extra whitespace, uppercase emails, formatted currency strings like `"  $1,500  "`, or missing fields. Without automated validation and deduplication, teams end up with dirty CRM data, duplicate records for repeat contacts, and slow follow-up on qualified leads.

This portfolio demo walks through a **Smart Lead Intake & Deduplication Router** built in **n8n** that handles the full intake pipeline end to end using deterministic rules and PostgreSQL constraints.

### What It Does
- **Webhook intake (`POST`)** — receives incoming JSON lead payloads and normalizes whitespace, email casing, and currency strings (`"$1,500"` → `1500`, invalid inputs safely fall back to `0`).
- **Validation gate** — rejects empty payloads or invalid email formats before touching the database, spreadsheet, or alerts.
- **Idempotent Supabase deduplication** — checks `public.leads` by normalized email (`UNIQUE (email)` constraint in PostgreSQL). New emails create a row; repeat emails update the existing row in place instead of creating a duplicate.
- **Budget-based routing** — routes both new and updated leads against a `$500` threshold:
  - `>= $500` → logged as **Qualified** in Google Sheets + instant **Telegram** notification.
  - `< $500` → logged separately under **Nurture** in Google Sheets without triggering an alert.
- **Error Watchdog hook** — workflow settings include an `errorWorkflow` slot wired for a global Error Trigger notification workflow.

### Tech Stack
- **n8n** (Webhook, Edit Fields/Set, IF, Supabase, Google Sheets, Telegram)
- **JavaScript** expressions inside n8n nodes
- **Supabase (PostgreSQL)** — `public.leads` table
- **Google Sheets** (OAuth2)
- **Telegram Bot API**

### Demo Walkthrough
- Empty Supabase table and empty Google Sheet (`0 records` / `0 rows`)
- Sending a messy lead payload via PowerShell API request
- Green n8n execution path and live Telegram alert toast *(bot ID redacted)*
- Saved Supabase row (`public.leads`) and Google Sheets `Qualified` log
- Instant Telegram alert message
- Sending the same lead a second time — routed to `07_Update_Lead`, keeping the database at `1 record`
- Before vs After comparison and synced-apps summary

### Project Files & Repository
- Sanitized workflow export (`workflow.json` — `active: false`, all IDs/secrets replaced with `YOUR_*` placeholders)
- PostgreSQL table schema (`schema.sql` — 10 columns, `PRIMARY KEY (id)`, `UNIQUE (email)`)
- Full documentation & screenshots inside the portfolio repository (`Build-01-Smart-Lead-Intake-Deduplication/`)
- GitHub: `https://github.com/dakshitdhiman08-dotcom/n8n-automation-portfolio`

### Notes & Disclaimer
- This is a **portfolio demonstration** recorded in a local/test n8n environment using sample lead data.
- Webhook authentication (such as Header Auth) is left off in the sanitized template for local testing and should be enabled before exposing any endpoint publicly.
- This workflow uses **deterministic normalization, regex validation, and rule-based routing** — it does not call an AI/LLM model.

---

## Suggested Tags
`n8n`, `automation`, `lead intake`, `deduplication`, `supabase`, `postgresql`, `google sheets`, `telegram bot`, `webhook`, `workflow automation`, `javascript`, `portfolio`
