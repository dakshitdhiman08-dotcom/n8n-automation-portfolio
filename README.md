# n8n Automation Portfolio

Practical n8n automation workflows built while learning webhooks, REST APIs, JavaScript data transformation, error handling, and Supabase database integrations.

All workflow JSON files in this repository are sanitized for public sharing: no API keys, bot tokens, personal Telegram chat IDs, internal credential IDs, or `instanceId` values are committed.

---

## Featured Project — Build #1

### [Smart Lead Intake & Deduplication Router](week-04-build-01/)

Normalizes messy webhook leads, validates required fields, deduplicates against Supabase PostgreSQL, logs qualified/nurture leads to Google Sheets, and sends instant Telegram alerts for high-budget leads.

- **Stack:** `n8n` · `JavaScript` · `Supabase / PostgreSQL` · `REST API` · `Google Sheets` · `Telegram`
- **Deliverables:** [README](week-04-build-01/README.md) · [workflow.json](week-04-build-01/workflow.json) · [schema.sql](week-04-build-01/schema.sql) · [architecture.png](week-04-build-01/architecture.png)
- **Demo video:** Local silent demo edited (`61.8s`, 1080p60) — unlisted YouTube link pending upload.

---

## Repository Structure

```text
n8n-automation-portfolio/
├── week-01-foundations/
├── week-02-http-and-js/
├── week-03-supabase-and-database/
├── week-04-build-01/
├── .gitignore
└── README.md
```

---

## Week 01 — Foundations

| Day | Workflow | Concepts |
|---|---|---|
| Day 01 | `Day-01-Lead-Router.json` | Manual Trigger, Set fields, strict numeric `IF` routing |
| Day 02 | `Day-02-Webhook-Bell.json` | POST Webhook receiver, guarded field mapping, `IF` priority tagging |
| Day 03 | `Day-03-Lead-Router.json` | Webhook input normalization, dynamic expressions, `Switch` tier routing (`VIP` / `STANDARD` / `LOW`) |
| Day 04 | `Day-04-Order-Processor.json` | `Split Out` line items, line-total calculation, `Aggregate` back to array |
| Day 05 | `Day-05-API-Fetcher.json` | HTTP `GET`, JSON mapping with optional chaining, domain-based branching & tagging |
| Day 06 | `Day-06-GitHub-Authenticator.json` | Authenticated HTTP `GET` (`httpHeaderAuth`), `User-Agent` header, error-output handling |
| Day 07 | *GitHub & Cleanup Day* | Pushed Week 01 workflows to GitHub and fixed/cleaned configurations |

---

## Week 02 — HTTP & JavaScript

| Day | Workflow | Concepts |
|---|---|---|
| Day 08 | `Day-08-POST-Integration.json` | Webhook to HTTP `POST`, dynamic JSON body mapping, timeout & retry |
| Day 09 | `Day-09-Pagination-Loop-Pacer.json` | Paginated API fetch with explicit limit, `Code` slicing, `Split in Batches` + `Wait` pacing |
| Day 10 | `Day-10-API-Resilience.json` | Parallel requests, retries, `continueErrorOutput` fallback loggers (Open-Meteo + HTTPBin 503) |
| Day 11 | `Day-11-JavaScript-Processor.json` | HTTP `GET` + `Code` node aggregation with optional chaining |
| Day 12 | `Day-12-Lead-Cleaner.json` | Regex email validation, trimming/lowercasing, safe numeric tiering |
| Day 13 | `Day-13-Text-Currency-Normalizer.json` | Title casing, phone cleanup, currency detection (`USD`/`INR`/`EUR`/`GBP`), type verification |
| Day 14 | `Day-14-Guarded-Lead-Sanitizer.json` | Nested object access, guarded currency parsing, strict qualification rules |

---

## Week 03 — Error Handling & Supabase

| Day | Workflow | Concepts |
|---|---|---|
| Day 15 | `Day-15-Production-Lead-Sanitizer.json` | Webhook lead intake, header stripping, JS sanitization, `QUALIFIED` / `UNQUALIFIED` routing |
| Day 16 | `Day-16-Global-Error-Watchdog.json` | Global `Error Trigger` alerting to Telegram with fallback-safe message formatting |
| Day 17 | `Day-17-Chaos-Test.json` | Intentional HTTP 404 test workflow wired to Day 16's error watchdog |
| Day 18 | *Supabase Learning Day* | Studied Supabase tables, API credentials, filters, and database setup before building Days 19–20 |
| Day 19 | `Day-19-Supabase-Lead-Integration.json` | Webhook normalization, regex validation, Supabase insert with rejected-lead logging |
| Day 20 | `Day-20-Idempotent-Lead-Processor.json` | Lookup-or-create lead flow (insert vs update `last_seen_at`) with Telegram alert on new leads |

---

## Setup After Importing

1. **Import JSON files** into your n8n instance (exports use modern node `typeVersion`s and `binaryMode: "separate"`).
2. **Create & attach credentials** (internal credential IDs were stripped from the exports):
   - `Day-06`: **Header Auth** (`GitHub API Token`) with `Authorization: Bearer <YOUR_GITHUB_PAT>`
   - `Day-16` & `Day-20`: **Telegram API** (`Telegram account`) — replace `YOUR_TELEGRAM_CHAT_ID` with your own Chat ID
   - `Day-19` & `Day-20`: **Supabase API** (`Supabase account`)
3. **Re-link the Error Workflow** on `Day-15`, `Day-17`, `Day-19`, and `Day-20`:
   - Open **Workflow Settings → Error Workflow** and select `Day-16-Global-Error-Watchdog` (n8n generates fresh workflow IDs on import).
4. **Activate safely:** `Day-16` and `Day-17` are exported with `"active": false`. Only activate `Day-16` after configuring your Telegram credential and Chat ID.

### Supabase `leads` Table Schema (Days 19–20 / Build #1)

For the exact verified Build #1 table definition (`id BIGSERIAL`, `budget`, `budget_usd`, `is_qualified`, `status`, `PRIMARY KEY (id)`, `UNIQUE (email)`), see [`week-04-build-01/schema.sql`](week-04-build-01/schema.sql).

Use a `UNIQUE` constraint on `email` to guarantee idempotency even under concurrent webhook requests:

```sql
create table if not exists public.leads (
  id bigint generated by default as identity primary key,
  email text not null unique,
  full_name text not null,
  budget numeric,
  is_qualified boolean not null default false,
  source text default 'website_webhook',
  last_seen_at timestamptz default now(),
  created_at timestamptz default now()
);
```

*(For production race-condition safety on `Day-20`, pair the `UNIQUE (email)` constraint with an upsert or duplicate-key conflict handler instead of only check-then-insert.)*

---

## Security Notes Before Production Deployment

- **Webhook authentication:** All webhook workflows accept unauthenticated `POST` requests out of the box for easy local testing. Enable **Header Auth**, **Basic Auth**, or **JWT Auth** in the Webhook node before exposing any workflow publicly—especially `Day-15`, `Day-17`, `Day-19`, and `Day-20`.
- **Keep `Day-17-Chaos-Test` inactive** in production environments unless actively testing error alerts.
- **Sample data:** Mock emails and phone numbers use reserved `@example.com` domains and placeholder numbers.

---

## Tools & Technologies

- n8n (Webhooks, HTTP Request, Set, IF, Switch, Split Out, Aggregate, Split in Batches, Wait, Code, Error Trigger)
- JavaScript (ES2020+)
- REST APIs & JSON
- Supabase (PostgreSQL)
- Telegram Bot API
- Git & GitHub
