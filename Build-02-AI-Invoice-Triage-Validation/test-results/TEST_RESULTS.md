# Build 02 — Test Results & Verification Summary

## Live n8n Execution Evidence (Screenshots)

| Test Case | Input PDF | Observed Execution Path | Screenshot Evidence |
|---|---|---|---|
| **Valid New Invoice** | `sample-invoices/01_Valid_New_Invoice_INV-2026-0901.pdf` | `01 → 02 → 03 → 04 → 05 → 06 → 07 (FALSE) → 09 → 10 → 11 (FALSE) → 13 → 15` | [`../screenshots/01-valid-new-invoice-execution.png`](../screenshots/01-valid-new-invoice-execution.png) |
| **Duplicate Invoice** | `sample-invoices/01_Valid_New_Invoice_INV-2026-0901.pdf` (2nd run) | `01 → 02 → 03 → 04 → 05 → 06 → 07 (FALSE) → 09 → 10 → 11 (TRUE) → 12 → 14` | [`../screenshots/02-duplicate-invoice-detection.png`](../screenshots/02-duplicate-invoice-detection.png) *(live Telegram toast shows `DUPLICATE INVOICE DETECTED`)* |
| **Risky Invoice (Human Review)** | `sample-invoices/02_Risky_Invoice_INV-2026-0902.pdf` | `01 → 02 → 03 → 04 → 05 → 06 → 07 (TRUE) → 08` (stopped; `09–15` unexecuted) | [`../screenshots/03-risky-human-review-alert.png`](../screenshots/03-risky-human-review-alert.png) *(live Telegram toast shows `INVOICE REQUIRES HUMAN REVIEW`)* |
| **Invalid Arithmetic** | `sample-invoices/03_Invalid_Arithmetic_Invoice_INV-2026-0903.pdf` | `01 → 02 → 03 → 04 → 05 → 06 → 07 (TRUE) → 08` (stopped; `09–15` unexecuted) | [`../screenshots/04-invalid-arithmetic-review-route.png`](../screenshots/04-invalid-arithmetic-review-route.png) |
| **Missing Invoice Info** | *(not yet run in live n8n screenshot)* | Expected: `01 → 07 (TRUE) → 08` | Verified in standalone Node.js logic test only (no live screenshot yet) |

## Note on Sample PDFs

The 3 synthetic invoice PDFs in `sample-invoices/` (`INV-2026-0901`, `INV-2026-0902`, `INV-2026-0903`) are exact reproducible copies of the PDFs generated for testing (matching byte sizes `59,699`, `59,311`, and `59,719` bytes).

## Static Workflow Verification (Local)

- Valid JSON syntax (`workflow/AI_Invoice_Triage_Validation_System.json`, 22 nodes: 15 executable + 7 sticky notes).
- All node IDs and names unique.
- All connections resolve cleanly; graph is acyclic; TRUE/FALSE branches are strictly disjoint.
- Sanitized: personal Telegram chat ID, credential ID, `instanceId`, `errorWorkflow`, webhook IDs, and Data Table ID/URL replaced with `YOUR_*` placeholders (no secrets exposed).
