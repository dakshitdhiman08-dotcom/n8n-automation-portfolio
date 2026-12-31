# Build 01 — Missing Screenshots & Capture Checklist

The screenshots currently included in `../screenshots/` are genuine captures found on disk, including two earlier learning iterations (`day-22.png` and `day-20.png`) before the final `01_`–`12_` node rename.

To make Build 01 completely airtight for recruiters and clients, consider capturing these screenshots on the **final renamed (`01_Catch_Lead` – `12_Log_Invalid_Lead`) workflow**:

1. **Updated workflow overview** showing the `07_Update_Lead → 08_Check_Budget` connection added after `architecture.png` was taken.
2. **Qualified new lead execution** (`>= $500`) showing `06_Create_Lead → 08_Check_Budget (TRUE) → 09_Log_Qualified_Lead → 10_Send_Telegram_Alert`.
3. **Nurture lead execution** (`< $500`) showing `08_Check_Budget (FALSE) → 11_Log_Nurture_Lead` with no Telegram alert.
4. **Duplicate lead execution** (repeat email with mixed casing/spaces) showing `05_Check_Duplicate → 07_Update_Lead → 08_Check_Budget`.
5. **Invalid lead execution** (`{}` or bad email) showing `03_Validate_Lead (FALSE) → 12_Log_Invalid_Lead`.
6. **Supabase `public.leads` table view** showing unique rows (no duplicates).
7. **Google Sheets Qualified / Nurture tabs** with logged test rows.
8. **Telegram alert message** (redact/crop your chat ID and bot token/ID if visible).

*(Note: `03-qualified-lead-test-day22.png` currently shows the top portion of a numeric Telegram bot `id` in the bottom-right output panel — consider cropping that panel before sharing publicly.)*
