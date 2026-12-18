# videorganizer-asset-sync-20260816（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/videorganizer-asset-sync-20260816`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# VideoOrganizer Asset Files Sync — 2026-08-16

## Context

This session implemented three new features in VideoOrganizer.ps1:
1. Filename format: `{品番} {女優名} {片名}` -> `{品番} {片名} {女優名}`
2. Search button: queries javdb.com by code or title, fills actress/title/code fields; sync search + DoEvents
3. Batch progress bar + stop/continue/cancel controls (DoEvents-based pause loop)

Plus fixes:
- console window hidden via `-WindowStyle Hidden` in shortcut
- Find-ActressFolder handles space-separated multi-actress tokens
- Search fallback: no code -> use title, result backfills code

## Goal

Sync VideoOrganizer asset files (README.md, SKILL.md) to accurately reflect the current implementation. KNOWLEDGE.md and USER-PROMPT.md already updated during the session.

## Branches

### Branch 1: update-readme
Add 2 missing goal bullets to README.md:
- Batch progress bar with stop/continue/cancel
- Search by title when code is missing; result backfills code

### Branch 2: update-skill
Update SKILL.md:
- Architecture: add Search-JavDB, update Find-ActressFolder (multi-actress), add batch controls
- Add shortcut launch flag note (-STA -WindowStyle Hidden)
- KNOWLEDGE INDEX: verify all 5 current entries listed correctly
- Version bump to v1.1.0
