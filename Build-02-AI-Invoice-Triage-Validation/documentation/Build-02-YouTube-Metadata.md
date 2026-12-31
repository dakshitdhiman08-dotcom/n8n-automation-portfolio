# Build 02 — YouTube Metadata

- **YouTube Link:** https://youtu.be/SCnw1kQvRuQ

## Recommended Title
`Rule-Based PDF Invoice Triage & Validation System | n8n, JavaScript, Data Tables & Telegram`

### Alternate Titles (Optional)
- `Automating PDF Invoice Validation, Math Checks & Duplicate Blocking in n8n`
- `Invoice Intake, GST Math Verification & Human Review Workflow in n8n`

---

## Description

Manual invoice triage is slow and error-prone: non-PDF or oversized uploads slip through, miscalculated subtotals or GST totals get overlooked, suspicious instructions or urgent payment pressure go unnoticed, and the same invoice can be logged twice.

This portfolio demo walks through a **deterministic, rule-based PDF Invoice Triage & Validation System** built in **n8n**. It uses JavaScript parsing, arithmetic reconciliation, and pattern-based risk checks — **not an LLM or AI model**.

### What It Does
- **PDF upload & file validation** — accepts a single `.pdf` upload via n8n's built-in Form Trigger and checks file presence, PDF MIME/extension, and a 5 MB limit.
- **Native PDF text extraction & parsing** — extracts `rawInvoiceText` and parses vendor, invoice number, dates, subtotal, discount, taxable amount, 18% GST, and total using JavaScript regex rules.
- **Financial arithmetic check** — verifies `subtotal`, `discount`, `taxableAmount`, `gst` (18%), and `total` within a `±0.02` rounding tolerance.
- **Rule-based risk detection & human-review gate** — flags missing required fields, untrusted/suspicious instruction phrases, unclear OCR markers, urgent payment requests, and arithmetic mismatches. Any flagged invoice sends a **Telegram** human-review alert and **stops immediately** before touching the registry.
- **Single-lookup duplicate prevention** — builds a normalized fingerprint (`vendor|invoiceNumber`), runs a single `get` lookup (`limit: 1`, `alwaysOutputData: true`) against an n8n Data Table (`invoice_registry`), and branches with a strict boolean `IF` gate to eliminate parallel double-registration bugs.
- **Exclusive outcomes with Telegram notifications**:
  - **Valid new invoice** → saved as `NEW_INVOICE` + confirmation alert.
  - **Duplicate invoice** → marked `DUPLICATE_DETECTED` + duplicate alert (not registered again).
  - **Risky or math-mismatch invoice** → flagged for manual review + Telegram alert with exact risk reasons.

### Tech Stack
- **n8n** (Form Trigger, Code, Extract from File / PDF, IF, Data Tables, Telegram)
- **JavaScript (ES2020+)** — deterministic parsing, math verification, risk scoring, and fingerprinting
- **n8n Data Tables** (`invoice_registry`)
- **Telegram Bot API**

### Demo Walkthrough
- Uploading a sample PDF via the n8n Form Trigger
- Valid invoice registered (`INV-2026-0911`)
- Duplicate upload blocked (`INV-2026-0911`, 2nd upload)
- Risky invoice stopped at human review (`INV-2026-0912`, 3 risk flags)
- Arithmetic mismatch caught before registration (`INV-2026-0913`)
- Full Telegram alert thread showing every outcome and risk reason

### Project Files & Repository
- Sanitized workflow export (`AI_Invoice_Triage_Validation_System.json` — `active: false`, personal/internal IDs replaced with `YOUR_*` placeholders)
- Sample test PDFs, screenshots, testing guide, and sanitization notes inside the portfolio repository (`Build-02-AI-Invoice-Triage-Validation/`)
- GitHub: `https://github.com/dakshitdhiman08-dotcom/n8n-automation-portfolio`

### Notes & Disclaimer
- This is a **portfolio demonstration** recorded in a local/test n8n environment using synthetic sample invoices.
- Although the project folder retains its roadmap title (*AI Invoice Triage & Validation System*), **this current implementation is 100% deterministic and rule-based** — it does **not** use an LLM, OCR engine, or machine-learning model.
- Current regex rules target structured digital PDFs (`ACME FIELD & FACILITY SERVICES` sample format, `INV-YYYY-NNN`, `DD/MM/YYYY`, `18% GST`). Supporting arbitrary vendor layouts or scanned image-only PDFs would require additional parsing/OCR steps.

---

## Suggested Tags
`n8n`, `invoice automation`, `pdf extraction`, `accounts payable`, `workflow automation`, `javascript`, `data validation`, `duplicate detection`, `telegram bot`, `human in the loop`, `n8n data tables`, `portfolio`
