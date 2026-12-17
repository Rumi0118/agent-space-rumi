# RESUME — 最權威進度／下一步

**最後更新**：2026-09-08 ｜ session `claudecode-a3` 完成三個 skill 升版 + KNOWLEDGE.md 遷移

---

## 現況

**治理專案骨架 + 三個 skill 升版全部完成**：

1. **KNOWLEDGE.md → wiki 遷移**：3 份（asset-set 50 行、execute-division 27 行、execute-item 34 行）內容全數確認已遷移進 `llm-wiki/wiki/memory-and-skill-system.md`（commit `db652b4`）。原始檔已於 2026-08-20 就存在 `llm-wiki/sources/2026-08-20-002-skill-knowledge-import/`（immutable archive，逐位元組核對與現行 KNOWLEDGE.md 完全相同），本次補的是「合成進 wiki 頁面」這一步（先前只做了 asset-set 的 3/5 條）。
2. **`execute-division`**：v0.4.0 → v0.5.0（commit `a8f8e65`）。測試 7/7 GREEN。
3. **`asset-set`**：v0.7.5 → v0.10.0（commit `9a653e1`）。測試 22/22 GREEN（含 2 處在地化調整：`bullet-9-remote-backup-synced.ps1` 原版 SSH 進 R 的 Synology 遠端，改寫成檢查 git working tree 乾淨；`bullet-8-no-stale-baseline-sidecars.ps1` 需要 `.basehash` sidecar，跑 `script/update-basehash.ps1` 生成後通過）。
4. **`execute-item`**：v0.7.0 → v0.8.0（commit `09f7847`）。測試 `coverage-asset-set` 24/24 GREEN、`self` 16/16 GREEN；`hook-gate` 全數 RED（**預期行為**——hooks 隨資產出貨但未在 `settings.json` 註冊啟用，R 側自己的紀錄也明載這是需另外確認的後續步驟，不在本次範圍）。

**順手處理**：`.gitignore` 新增 `*.basehash`（per-machine sidecar，比照 R 慣例）；13 個先前意外進版控的 `.basehash` 檔案（全在 `execute-item/` 底下）用 `git rm --cached` 補回歸正確狀態（保留本機檔案，不再進版控）。

## 已知未處理項

- **`skills/execute-item/hooks/` 未在 `settings.json` 註冊**——沿用 R 側「hooks 出貨但不預設啟用」的原則，啟用 PreToolUse 硬擋是另一個需要明確確認的後續決定，本次刻意不做。
- **`project/repeatable/asset-maintain/asset-set/agent/PROJECT.md`「已知差異」段落已過期**——該段落是升版前寫的差異盤點，現在三個 skill 都已升版，內容已成歷史記錄；下次有人讀這個專案時應該先確認現況（`skills/*/SKILL.md` 的 `version:` 欄位）而非直接採信該段落數字。

## 相關

- 上游追蹤專案：`project/one-shot/20260907-apply-claude-skills-workflow/`（待辦 5）
- 上游參考倉庫（唯讀）：`R:\claude-skills\03-skills\behaviors\{asset-set,execute-division,execute-item}\`
- 姐妹專案：`project/repeatable/asset-maintain/claude-fail-count/`
- 相關 commit：`db652b4`（wiki 遷移）→ `a8f8e65`（execute-division）→ `9a653e1`（asset-set）→ `09f7847`（execute-item）

## 未提交的變更

無。本輪全部改動已分 4 筆 commit 完成（見上）。尚未 push。
