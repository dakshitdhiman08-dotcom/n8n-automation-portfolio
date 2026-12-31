# Build 02 — AI Invoice Triage & Validation System

> **Demo video:** [Watch the Build 02 walkthrough on YouTube](https://youtu.be/SCnw1kQvRuQ) *(silent, 49.63s, 1080p60)*
>
> **Accuracy note:** Although named *AI Invoice Triage & Validation System* as part of the portfolio roadmap, the **current implementation is deterministic and rule-based** (regex field parsing, arithmetic verification, and pattern-based risk checks in JavaScript). It does **not** currently call an LLM or machine-learning model.
>
> **Sanitized public export:** [`workflow/AI_Invoice_Triage_Validation_System.json`](workflow/AI_Invoice_Triage_Validation_System.json) strips personal/internal IDs (`chatId`, credential ID, `instanceId`, `errorWorkflow`, Data Table ID/URL) and replaces them with `YOUR_*` placeholders. See [`documentation/SANITIZATION_NOTES.md`](documentation/SANITIZATION_NOTES.md).

---

## 1. Project Overview

An **n8n** workflow that ingests uploaded PDF invoices via a built-in form, enforces file validation rules, extracts text and structured fields, reconciles invoice math (subtotal, discount, taxable amount, 18% GST, total), flags risky or incomplete invoices for mandatory human review, prevents duplicate registration using a single-lookup Data Table gate, and sends outcome-specific Telegram notifications.

---

## 2. Problem It Solves

Manual accounts-payable triage is slow and error-prone. Common failure modes include:

- Uploading non-PDF or oversized files.
- Approving invoices with miscalculated totals or GST errors.
- Falling for embedded suspicious instructions (prompt-injection phrases) or urgent payment pressure.
- Registering the same invoice twice in the internal registry (a race condition present in the initial parallel-check draft — fixed in this version).

---

## 3. Main Features

- Built-in n8n **Form Trigger** accepting `.pdf` invoice uploads.
- File validation confirming binary presence, PDF MIME/extension, and a 5 MB size cap.
- Native PDF text extraction preserving `rawInvoiceText`.
- Structured field parsing (vendor, invoice number, invoice/due dates, subtotal, discount, taxable amount, 18% GST, total).
- Financial arithmetic verification with `±0.02` floating-point rounding tolerance.
- Rule-based risk detection across 5 risk categories (missing fields, untrusted instructions, unclear OCR markers, urgent payment requests, arithmetic failures).
- **Human-review circuit breaker:** Risky invoices alert Telegram and **stop** before registry lookup.
- **Single-lookup duplicate prevention:** One `get` query (`limit: 1`, `alwaysOutputData: true`) feeding one strict-boolean `IF` gate — eliminates double registration/marking bugs.
- Separate Telegram notifications for **Human Review**, **Duplicate Detected**, and **New Invoice Registered**.

---

## 4. Technologies Used

- **n8n** (Form Trigger, Code, Extract from File / PDF, IF, Data Tables, Telegram)
- **JavaScript (ES2020+)** for validation, parsing, math reconciliation, risk scoring, and fingerprinting
- **n8n Data Tables** (`invoice_registry`)
- **Telegram Bot API**

---

## 5. Workflow Architecture

![Valid New Invoice Execution](screenshots/01-valid-new-invoice-execution.png)

```text
A. INVOICE INTAKE & EXTRACTION
   01 - Invoice Upload Form
     └─► 02 - Validate PDF File
           └─► 03 - Extract Invoice Text
                 └─► 04 - Parse Invoice Data

B. FINANCIAL VALIDATION
   05 - Validate Invoice Arithmetic

C. RISK DETECTION & HUMAN REVIEW
   06 - Detect Invoice Risks
     └─► 07 - Human Review Required?
           ├─ TRUE  ─► 08 - Send Review Alert (Telegram)   [TERMINAL — stops auto registration]
           └─ FALSE ─► D. DUPLICATE DETECTION

D. DUPLICATE DETECTION
   09 - Generate Invoice Fingerprint
     └─► 10 - Find Existing Invoice (Data Table: get, limit 1, alwaysOutputData: true)
           └─► 11 - Invoice Already Exists? (strict boolean IF)
                 ├─ TRUE  ─► 12 - Mark Duplicate Invoice (DUPLICATE_DETECTED)
                 │             └─► 14 - Send Duplicate Alert (Telegram)
                 └─ FALSE ─► 13 - Register New Invoice (NEW_INVOICE)
                               └─► 15 - Send Registration Confirmation (Telegram)
```

---

## 6. How the Automation Works

1. **Intake & Validation (`01` → `02`):** Receives a single PDF upload via Form Trigger and throws an error if no file exists, if it is not a PDF, or if it exceeds 5 MB.
2. **Extraction & Parsing (`03` → `04`):** Extracts text from binary property `Invoice_PDF`, parses invoice metadata and monetary amounts using regex patterns, checks for embedded instruction text, and retains `rawInvoiceText`.
3. **Arithmetic Verification (`05`):** Checks all five numeric fields (`subtotal`, `discount`, `taxableAmount`, `gst`, `total`), recalculates `expectedTaxable`, `expectedGST` (18%), and `expectedTotal`, and flags discrepancies greater than `0.02`.
4. **Risk Triage & Gate (`06` → `07` → `08`):** Evaluates missing fields, suspicious instruction phrases, unclear OCR markers (`may read as` / `?`), urgent payment language (`urgent ... pay today`), and arithmetic failures. Any risk flag sets `requiresHumanReview = true`, sends a Telegram alert (`08`), and halts execution.
5. **Single-Lookup Duplicate Check (`09` → `10` → `11`):** Creates a normalized fingerprint (`lowercase(vendor)|lowercase(invoiceNumber)`), runs a single `get` lookup (`limit: 1`, `alwaysOutputData: true`) against `invoice_registry`, and checks row existence with a strict boolean IF condition.
6. **Exclusive Registry Update (`12`→`14` OR `13`→`15`):**
   - **TRUE (exists):** Updates status to `DUPLICATE_DETECTED` and sends a duplicate Telegram alert.
   - **FALSE (new):** Inserts a new row with status `NEW_INVOICE` (reading invoice fields from node `09` so empty `{}` lookups never cause missing values) and sends a registration confirmation.

---

## 7. Important Validation and Decision Logic

- **Why the original parallel design failed:** Having separate `rowExists` and `rowNotExists` checks allowed registering a new invoice and immediately marking it duplicate in the same run. Replacing them with **one `get` + one `IF`** makes the two outcomes mutually exclusive.
- **Strict boolean existence check (`11 - Invoice Already Exists?`):**
  `={{ ($json.id !== undefined && $json.id !== null && $json.id !== '') || Boolean($json.invoiceFingerprint) }}`
  Because n8n Data Table's system `id` column is numeric (`bigserial`), checking `id` as a strict `string` risks type errors. This boolean expression handles numeric IDs, string IDs, `id === 0`, `invoiceFingerprint` fallback, and empty `{}` items safely.
- **Empty-item preservation:** `13 - Register New Invoice`, `14 - Send Duplicate Alert`, and `15 - Send Registration Confirmation` reference `$('09 - Generate Invoice Fingerprint').first().json.<field>` to bypass empty `{}` output and avoid broken `pairedItem` metadata.

---

## 8. Error Handling and Edge Cases

- **File rejection:** Missing files, non-PDF MIME/extensions, and files above 5 MB throw explicit errors in `02 - Validate PDF File` and route to the configured `errorWorkflow`.
- **Human review isolation:** `08 - Send Review Alert` has zero outgoing connections, so risky or invalid invoices cannot enter `invoice_registry`.
- **Null/missing fields:** Missing required fields produce explicit `Missing <field>` risk flags and stop registration.
- **Data Table schema typo fixed:** Corrected `"vender"` → `"vendor"` in `12 - Mark Duplicate Invoice`'s column schema.

---

## 9. Testing Scenarios and Verified Results

Live n8n executions were captured across **4 scenarios** using the sample PDFs in [`test-results/sample-invoices/`](test-results/sample-invoices/). See [`test-results/TEST_RESULTS.md`](test-results/TEST_RESULTS.md) for full details.

| Scenario | Sample PDF | Verified Path in Screenshot | Result |
|---|---|---|---|
| **Valid New Invoice** | `01_Valid_New_Invoice_INV-2026-0901.pdf` | `01 → 07 (FALSE) → 09 → 10 → 11 (FALSE) → 13 → 15` | Verified via screenshot |
| **Duplicate Invoice** | `01_Valid_New_Invoice_INV-2026-0901.pdf` (2nd upload) | `01 → 07 (FALSE) → 09 → 10 → 11 (TRUE) → 12 → 14` | Verified via screenshot (with Telegram toast) |
| **Risky Invoice (Human Review)** | `02_Risky_Invoice_INV-2026-0902.pdf` | `01 → 07 (TRUE) → 08` (stopped) | Verified via screenshot (with Telegram toast) |
| **Invalid Arithmetic** | `03_Invalid_Arithmetic_Invoice_INV-2026-0903.pdf` | `01 → 07 (TRUE) → 08` (stopped) | Verified via screenshot |
| **Missing Invoice Info** | *(not yet captured in live n8n)* | Expected: `01 → 07 (TRUE) → 08` | Verified in standalone Node.js logic test only |

---

## 10. Screenshots

### Project Banner
![Build 02 Cover Banner](screenshots/00-project-banner.png)

### 01 — Valid New Invoice Registered (`NEW_INVOICE`)
![Valid New Invoice Execution](screenshots/01-valid-new-invoice-execution.png)

### 02 — Duplicate Invoice Detected (`DUPLICATE_DETECTED` + Telegram Alert)
![Duplicate Invoice Detection](screenshots/02-duplicate-invoice-detection.png)

### 03 — Risky Invoice Escalated to Human Review (+ Telegram Alert)
![Risky Invoice Human Review Alert](screenshots/03-risky-human-review-alert.png)

### 04 — Invalid Arithmetic Caught & Routed to Human Review (Clean Capture + Toast)
![Invalid Arithmetic Review Route](screenshots/04-invalid-arithmetic-clean.png)

### 05 — All Four Real Telegram Alerts (Valid, Duplicate, Risky & Math Error)
![All Telegram Outcomes](screenshots/05-telegram-all-outcomes.png)

---

## 11. Setup Requirements

- An n8n instance supporting **Data Tables** (`n8n-nodes-base.dataTable` v1.1) and **Form Trigger** v2.8.
- An n8n Data Table named `invoice_registry` with columns:
  - `invoiceFingerprint` (String)
  - `vendor` (String)
  - `invoiceNumber` (String)
  - `invoiceDate` (String)
  - `total` (Number)
  - `status` (String)
- A **Telegram Bot** credential and target chat ID.

---

## 12. How to Import and Use the Workflow

1. Create the `invoice_registry` Data Table with the 6 columns listed above.
2. Import [`workflow/AI_Invoice_Triage_Validation_System.json`](workflow/AI_Invoice_Triage_Validation_System.json) into n8n.
3. Re-select `invoice_registry` on nodes `10 - Find Existing Invoice`, `12 - Mark Duplicate Invoice`, and `13 - Register New Invoice` (replaces `YOUR_DATA_TABLE_ID` / `YOUR_DATA_TABLE_URL`).
4. Reconnect your **Telegram account** credential and replace `YOUR_TELEGRAM_CHAT_ID` on nodes `08`, `14`, and `15`.
5. Set your active **Error Workflow** under **Workflow Settings → Error Workflow** (replaces `YOUR_ERROR_WORKFLOW_ID`).
6. Test using the sample PDFs in [`test-results/sample-invoices/`](test-results/sample-invoices/) and [`documentation/TESTING_GUIDE.md`](documentation/TESTING_GUIDE.md).

---

## 13. Limitations and Future Improvements

- **Rule-based extraction:** Currently matches vendor `ACME FIELD & FACILITY SERVICES`, `INV-YYYY-NNN`, `DD/MM/YYYY` dates, and `GST (18%)`. Integrating an LLM structured-output node (with schema validation and existing arithmetic/risk guardrails kept intact) would generalize to arbitrary vendor layouts.
- **Scanned PDFs / OCR:** Native PDF text extraction works on digital PDFs; scanned image-only PDFs would require OCR preprocessing.
- **File size parsing edge case:** `02 - Validate PDF File` compares `Number(file.fileSize) > 5 * 1024 * 1024`. On n8n versions that supply human-readable strings (e.g., `"6.2 MB"`), `Number(...)` yields `NaN` and skips the size check.
- **Single-file assumption:** Expressions using `$('09 - Generate Invoice Fingerprint').first().json` assume one PDF per form submission.
- **Sticky note visual sizing:** n8n auto-sizes imported sticky notes tightly to text height in some versions; visual layout can be tidied by placing notes as header banners directly above each column.

---

*Additional docs:* [`documentation/CHANGELOG.md`](documentation/CHANGELOG.md) · [`documentation/TESTING_GUIDE.md`](documentation/TESTING_GUIDE.md) · [`documentation/SANITIZATION_NOTES.md`](documentation/SANITIZATION_NOTES.md)
