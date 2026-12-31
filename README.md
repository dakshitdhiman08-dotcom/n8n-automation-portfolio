# n8n Automation Portfolio

Two complete, documented **n8n** workflow systems built by **Dakshit Dhiman** — focused on webhook intake, data validation, idempotent database operations, deterministic risk checks, human-in-the-loop review, and Telegram alerting.

All exported workflow JSON files are sanitized for public sharing (`"active": false`, `YOUR_*` placeholders, no API keys, bot tokens, chat IDs, credential IDs, or `instanceId` values).

---

## Featured Projects

| Build | Project | Core Stack | Demo | Status |
|---|---|---|---|---|
| **Build 01** | [Smart Lead Intake & Deduplication Router](Build-01-Smart-Lead-Intake-Deduplication/) | n8n, JavaScript, Supabase (PostgreSQL), Google Sheets, Telegram | [Watch Demo](https://youtu.be/m9vcQv99_Dc) | Complete |
| **Build 02** | [AI Invoice Triage & Validation System](Build-02-AI-Invoice-Triage-Validation/) *(rule-based)* | n8n, JavaScript, PDF Extraction, n8n Data Tables, Telegram | [Watch Demo](https://youtu.be/SCnw1kQvRuQ) | Complete |

---

## Build 01 — Smart Lead Intake & Deduplication Router

[![Build 01 — Smart Lead Intake & Deduplication Router](Build-01-Smart-Lead-Intake-Deduplication/screenshots/Build-01-YouTube-Thumbnail.png)](https://youtu.be/m9vcQv99_Dc)

An automated `POST` webhook pipeline that normalizes incoming lead payloads, validates required fields and email format, deduplicates contacts against **Supabase PostgreSQL** (`UNIQUE (email)`), routes leads by a `$500` budget threshold, logs outcomes in **Google Sheets**, and sends instant **Telegram** alerts for qualified opportunities.

- **Key features:** Whitespace/case/currency normalization (`"  $1,500  "` → `1500`, invalid inputs fall back to `0`), email regex validation, idempotent insert-or-update deduplication, Qualified vs Nurture sheet routing, and a global Error Watchdog workflow hook.
- **Implementation note:** Deterministic normalization, regex validation, and rule-based routing (no LLM/AI model).
- **Demo video:** [Watch on YouTube](https://youtu.be/m9vcQv99_Dc) *(Unlisted, silent, `61.80s`, `1080p60`)*
- **Project files:** [README](Build-01-Smart-Lead-Intake-Deduplication/README.md) · [workflow.json](Build-01-Smart-Lead-Intake-Deduplication/workflow/workflow.json) · [schema.sql](Build-01-Smart-Lead-Intake-Deduplication/workflow/schema.sql) · [Architecture Diagram](Build-01-Smart-Lead-Intake-Deduplication/documentation/architecture.png) · [Screenshots](Build-01-Smart-Lead-Intake-Deduplication/screenshots/) · [YouTube Notes](Build-01-Smart-Lead-Intake-Deduplication/documentation/Build-01-YouTube-Metadata.md)

---

## Build 02 — AI Invoice Triage & Validation System

[![Build 02 — AI Invoice Triage & Validation System](Build-02-AI-Invoice-Triage-Validation/screenshots/Build-02-YouTube-Thumbnail.png)](https://youtu.be/SCnw1kQvRuQ)

A deterministic, rule-based PDF invoice processing workflow built in **n8n**. It validates uploaded `.pdf` files, extracts and parses invoice fields, reconciles subtotal/discount/18% GST/total arithmetic (`±0.02` tolerance), flags risky or invalid invoices for manual human review, prevents duplicate registration via a single-lookup **n8n Data Table** gate, and sends outcome-specific **Telegram** alerts.

- **Key features:** PDF MIME/extension & 5 MB size check, regex field parsing, arithmetic verification, 5-category rule-based risk triage, human-review circuit breaker (halts auto registration), single-lookup duplicate prevention (`get` + `alwaysOutputData` + strict boolean `IF`), and separate Telegram alerts for Registered, Duplicate, and Review outcomes.
- **Accuracy note:** Although the folder retains its roadmap title (*AI Invoice Triage & Validation System*), the current implementation is **100% deterministic and rule-based** — it does **not** call an LLM, OCR engine, or machine-learning model.
- **Demo video:** [Watch on YouTube](https://youtu.be/SCnw1kQvRuQ) *(Unlisted, silent, `49.63s`, `1080p60`)*
- **Project files:** [README](Build-02-AI-Invoice-Triage-Validation/README.md) · [workflow.json](Build-02-AI-Invoice-Triage-Validation/workflow/AI_Invoice_Triage_Validation_System.json) · [Sample PDFs](Build-02-AI-Invoice-Triage-Validation/test-results/sample-invoices/) · [Screenshots](Build-02-AI-Invoice-Triage-Validation/screenshots/) · [YouTube Notes](Build-02-AI-Invoice-Triage-Validation/documentation/Build-02-YouTube-Metadata.md)

---

## Automation Skills & Technologies

- **Orchestration:** n8n (Webhooks, Form Triggers, Code, Set/Edit Fields, IF, Extract from File / PDF, Data Tables, Error Trigger)
- **Languages & Data:** JavaScript (ES2020+), SQL (PostgreSQL), JSON, Markdown
- **Storage & Apps:** Supabase (PostgreSQL), Google Sheets (OAuth2), n8n Data Tables, Telegram Bot API
- **Engineering Practices:** Input normalization, regex validation, idempotent database writes, human-in-the-loop escalation, credential sanitization, and Git/GitHub version control

---

## Repository Structure

```text
n8n-automation-portfolio/
├── README.md
├── .gitignore
├── Build-01-Smart-Lead-Intake-Deduplication/
│   ├── README.md
│   ├── workflow/
│   │   ├── workflow.json
│   │   └── schema.sql
│   ├── screenshots/
│   ├── documentation/
│   └── test-results/
└── Build-02-AI-Invoice-Triage-Validation/
    ├── README.md
    ├── workflow/
    │   └── AI_Invoice_Triage_Validation_System.json
    ├── screenshots/
    ├── documentation/
    └── test-results/
        └── sample-invoices/
```

---

## Security & Public Export Standards

- Every workflow JSON uses `YOUR_*` placeholders for webhook paths/IDs, Telegram chat IDs, Google Sheet IDs, Data Table IDs, and error workflow IDs.
- Internal credential IDs and `instanceId` fields are stripped prior to publishing.
- Workflows are exported with `"active": false`. Enable authentication (such as Header Auth) before exposing webhook endpoints publicly.
- Test datasets and sample invoices use synthetic demo records.

---

## Contact

- **GitHub:** [github.com/dakshitdhiman08-dotcom](https://github.com/dakshitdhiman08-dotcom)
- **Questions or feedback:** [Open an issue](https://github.com/dakshitdhiman08-dotcom/n8n-automation-portfolio/issues)
