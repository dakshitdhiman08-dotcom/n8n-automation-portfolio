# Changelog — AI Invoice Triage & Validation System (Build #2)

## Backup

- Original exported JSON saved untouched before any edits at:
  `C:\Users\daksh\.gemini\antigravity\scratch\backups\AI_Invoice_Triage_Validation_System_ORIGINAL_BACKUP.json`

---

## Critical Bug Fixes

### 1. Eliminated Duplicate-Detection Race / Double-Execution Architecture
- **Problem:** The original workflow had two parallel Data Table check nodes (`Check New Invoice` using `rowNotExists`, and `Check Existing Invoice` using `rowExists`) wired simultaneously from an `If` node. Worse, the `If` node was placed directly after `Generate Invoice Fingerprint` (before any database lookup!), and `data table` (`get`) was left completely disconnected on the canvas.
- **Fix:** Replaced the parallel check design with a single sequential lookup and single IF gate:
  `09 - Generate Invoice Fingerprint` → `10 - Find Existing Invoice` (`get`, `limit: 1`, `alwaysOutputData: true`) → `11 - Invoice Already Exists?` (`if`) →
  - **TRUE (`main[0]`):** `12 - Mark Duplicate Invoice` → `14 - Send Duplicate Alert`
  - **FALSE (`main[1]`):** `13 - Register New Invoice` → `15 - Send Registration Confirmation`
- **Guarantee:** The TRUE and FALSE subgraphs are strictly disjoint; only one outcome can execute per invoice run.

### 2. Fixed Broken Human-Review Routing
- **Problem:**
  - `Requires Human Review?` TRUE branch (`main[0]`) was empty (`[]`), silently dropping flagged invoices without sending an alert.
  - `Send Human Review Alert` was erroneously connected downstream of `Register New Invoice`, causing valid new invoices to be registered and then immediately trigger a false human-review Telegram alert.
- **Fix:**
  - Wired `07 - Human Review Required?` TRUE (`main[0]`) directly to `08 - Send Review Alert`.
  - Made `08 - Send Review Alert` terminal (no outgoing connections), preventing flagged invoices from entering duplicate detection or automatic registration.
  - Disconnected `08 - Send Review Alert` from `13 - Register New Invoice`.

### 3. Hardened `11 - Invoice Already Exists?` Condition Type Safety
- **Problem:** The original draft `If` node checked `$json.id` with `operator.type: "string"`, `operation: "exists"`, and `typeValidation: "strict"`. Because n8n Data Table's system-managed `id` column is a numeric `bigserial` integer, strict string validation risks throwing a type error when a matching row is returned.
- **Fix:** Updated the condition to a strict boolean expression:
  `={{ ($json.id !== undefined && $json.id !== null && $json.id !== '') || Boolean($json.invoiceFingerprint) }}`
  with `operator: { type: "boolean", operation: "true", singleValue: true }` and `typeValidation: "strict"`.
  Cleanly returns `false` for the empty `{}` item emitted by `alwaysOutputData: true`, and `true` for numeric IDs, string IDs, `id === 0`, or rows containing `invoiceFingerprint`.

### 4. Fixed Downstream Empty-Item Data Loss on Registration & Duplicate Update
- **Problem:** When `10 - Find Existing Invoice` finds no row, `alwaysOutputData: true` outputs `{}`. Original `Register New Invoice` referenced `$json.invoiceFingerprint`, `$json.vendor`, `$json.invoiceNumber`, `$json.invoiceDate`, and `$json.total` directly, which would all be `undefined` after an empty lookup.
- **Fix:**
  - Updated all 5 dynamic column mappings in `13 - Register New Invoice` to reference `$('09 - Generate Invoice Fingerprint').first().json.<field>` (immune to `pairedItem` issues on synthetic empty items).
  - Updated the filter expression in `12 - Mark Duplicate Invoice` to `={{ $json.invoiceFingerprint || $('09 - Generate Invoice Fingerprint').first().json.invoiceFingerprint }}`.

### 5. Fixed Schema Column Typo in `12 - Mark Duplicate Invoice`
- **Problem:** The `columns.schema` array in `Mark Duplicate Invoice` contained `"id": "vender"` / `"displayName": "vender"` instead of `"vendor"`.
- **Fix:** Corrected to `"id": "vendor"` / `"displayName": "vendor"` (preserved `removed: true` so only `status` is updated).

---

## Nodes Added

| Node Name | Type | Purpose |
|---|---|---|
| `14 - Send Duplicate Alert` | `n8n-nodes-base.telegram` v1.2 | Sends duplicate notification (vendor, invoice number, date, total, fingerprint, status `DUPLICATE_DETECTED`) after `12 - Mark Duplicate Invoice`. Reuses existing Telegram credential reference and `chatId`. |
| `15 - Send Registration Confirmation` | `n8n-nodes-base.telegram` v1.2 | Sends registration confirmation (vendor, invoice number, date, total, fingerprint, status `NEW_INVOICE`) after `13 - Register New Invoice`. Reuses existing Telegram credential reference and `chatId`. |
| `Sticky 7 - INVOICE REGISTRY` | `n8n-nodes-base.stickyNote` v1 | Dedicated sticky note documenting the registry branch outcomes (TRUE duplicate / FALSE new). |

*(Note: `10 - Find Existing Invoice` and `11 - Invoice Already Exists?` reused the existing draft nodes `data table` and `If` to preserve original node IDs.)*

---

## Nodes Removed

| Removed Node Name | Original ID | Reason |
|---|---|---|
| `Check New Invoice` | `39705f9c-6e78-478b-aba1-8f75ae6b25b4` | Legacy parallel `rowNotExists` check replaced by single lookup + IF |
| `Check Existing Invoice` | `b71dd044-aa48-4cfd-888f-7a7031e6ab97` | Legacy parallel `rowExists` check replaced by single lookup + IF |

---

## Nodes Renamed (IDs Preserved)

| Original Name | New Name | Original Node ID |
|---|---|---|
| `Invoice Upload Form` | `01 - Invoice Upload Form` | `99000f13-bb1e-4099-8845-66ab4c6c7c1c` |
| `Validate Uploaded PDF` | `02 - Validate PDF File` | `caa34454-653d-4017-8fbd-25b5f7385adc` |
| `Extract PDF Text` | `03 - Extract Invoice Text` | `c29741b2-c905-4257-9aef-ae86f99dd59b` |
| `Parse Invoice Details` | `04 - Parse Invoice Data` | `56f9b49d-11d2-4d2c-a7f9-50c69edc6d10` |
| `Validate Invoice Arithmetic` | `05 - Validate Invoice Arithmetic` | `d63ccbd8-2f6d-4eba-86c3-07c9f25423a0` |
| `Detect Invoice Risks` | `06 - Detect Invoice Risks` | `722d4947-b19a-4bf3-81fb-6e3191e404e1` |
| `Requires Human Review?` | `07 - Human Review Required?` | `6483e57e-f543-46b6-8ab8-e0641d8caab7` |
| `Send Human Review Alert` | `08 - Send Review Alert` | `48596eff-9ec4-452a-9e4b-07c31ba3160b` |
| `Generate Invoice Fingerprint` | `09 - Generate Invoice Fingerprint` | `e94f023a-04f1-454c-8365-cd051bb64a9a` |
| `data table` | `10 - Find Existing Invoice` | `0c08ca45-f7e0-40ce-abd0-2f4bc9975407` |
| `If` | `11 - Invoice Already Exists?` | `051442ba-1613-4b22-9b11-ba86338b4831` |
| `Mark Duplicate Invoice` | `12 - Mark Duplicate Invoice` | `c7ecfd35-8842-4094-9f53-551bbba76b07` |
| `Register New Invoice` | `13 - Register New Invoice` | `48079873-9048-4634-b631-e858f99dc880` |

---

## Layout & Sticky Notes

- Reorganized all 15 executable nodes cleanly left-to-right across sections A–E with uniform spacing and non-overlapping visual lanes.
- Kept `08 - Send Review Alert` (Human Review TRUE) visually separated in the upper lane above the automatic path.
- Separated `12 -> 14` (Duplicate TRUE) and `13 -> 15` (New Invoice FALSE) into distinct upper/lower lanes inside Section E.
- Updated 6 existing sticky notes (preserving their IDs) and added 1 new sticky note (`Sticky 7 - INVOICE REGISTRY`), aligned uniformly at `y = -160`, `height = 740`.

---

## Preserved Without Modification

- All 5 JavaScript `jsCode` blocks (byte-for-byte identical to the original export).
- All original executable node IDs and `webhookId` values.
- Existing `invoice_registry` Data Table reference (`pHP9DtLp3sDsiL87`).
- Existing Telegram credential reference (`crzV1ihkZWfXfM2z`, `Telegram account`) and `chatId` (`9115394284`).
- Existing `08 - Send Review Alert` message template text.
- Workflow-level metadata: `name`, `active`, `settings` (including `errorWorkflow`), `versionId`, `meta`, `id`, `tags`.
