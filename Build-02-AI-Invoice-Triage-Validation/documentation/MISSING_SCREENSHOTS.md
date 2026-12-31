# Build 02 — Optional Missing Screenshots & Polish Checklist

Four genuine live n8n execution screenshots are already included in `../screenshots/`:

- `01-valid-new-invoice-execution.png` (new invoice registered — full execution path)
- `02-duplicate-invoice-detection.png` (duplicate detected + Telegram toast visible)
- `03-risky-human-review-alert.png` (risky invoice stopped + Telegram toast visible)
- `04-invalid-arithmetic-review-route.png` (arithmetic mismatch stopped at human review)

Optional captures to further strengthen the Build 02 showcase:

1. **Missing-invoice-info execution** (upload a PDF omitting vendor/invoice number/total and capture `07 TRUE → 08`).
2. **Clean retake of `04-invalid-arithmetic-review-route.png`** without the Windows `"Desktop 1"` overlay at the bottom center (and showing the Telegram toast if desired).
3. **`invoice_registry` Data Table screenshot** showing the single row for `INV-2026-0901` updated to `DUPLICATE_DETECTED` (no duplicate row created) and confirming `INV-2026-0902` / `INV-2026-0903` were not inserted.
4. **Full Telegram chat view** showing all three distinct messages (`NEW INVOICE REGISTERED`, `DUPLICATE INVOICE DETECTED`, `INVOICE REQUIRES HUMAN REVIEW`), with any personal chat ID cropped out.
5. **Project cover banner** matching the style of Build 01's `01-project-banner.png`.
