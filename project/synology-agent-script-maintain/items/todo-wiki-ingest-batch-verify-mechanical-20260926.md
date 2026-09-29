---
source: STATE.md
source_heading: "2026-09-26 新增待辦：wiki-ingest 多批次收尾驗證，純機械檢查應固化為腳本"
original_date: 2026-09-26
status: todo
---

## 2026-09-26 新增待辦：wiki-ingest 多批次收尾驗證，純機械檢查應固化為腳本

**來源**：`C--ClaudeCode` session `3f9e5993`，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示「不需要 LLM 介入的固定動作」記錄到本專案。

**現象**：本 session 對 `00-SNQ-wiki` 執行一次 184 筆 backlog 全量 ingest，拆成 10 個背景 subagent 批次（每批約 20 筆來源），橫跨多次 context 自動壓縮週期（2026-09-25～26）。每個批次 subagent 回報完成後，協調端（本 session）都要手動下一輪原生 `ssh` 指令去核對：

1. `git log --oneline` / `git status` 確認該批次的 commit 確實已 commit 且已 push（無殘留 unpushed commit）
2. `log.md` 尾端是否出現該批次預期筆數的新 ingest 條目
3. `index.md` 是否同步更新
4. inbox 剩餘未處理筆數是否符合預期遞減

這四項全部是「拿實際狀態去對照一個已知的預期值」的是非題，不需要 LLM 判斷內容品質或做任何裁量——純粹的機械核對，但本次 10 輪都是逐次手打 ssh 指令重新做一次，且每次都要重新組合 `git log`/`tail log.md`/`wc -l inbox` 等指令。

**建議方向**：固化成一支小型可重用腳本（例如 `wiki-ingest-batch-verify.sh` 或 `.ps1`），介面比照：

```
wiki-ingest-batch-verify.sh --repo-root <remote path> --expect-new-log-lines <N> --expect-inbox-remaining <N> [--base-commit <sha>]
```

內部邏輯：SSH 一次性跑完 `git log --oneline -1`（確認 HEAD 已前進且 working tree clean、無 unpushed commit）、`log.md` 新增行數核對、`inbox/` 檔案數核對，回傳單一 PASS/FAIL 摘要，取代逐次手動組 ssh 指令。

**判斷這是可預期會再發生的模式**：`wiki-ingest` 的 README 本身寫明「觸發方式是使用者手動下指令才批次跑一輪」（非自動），代表未來只要 inbox 再累積到需要清 backlog 的規模，就會重複這種多批次派工模式，每次都會重新需要同一組驗證動作。

**待辦動作**：評估是否值得走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI）後再實際新增這支 work-script，不跳過稽核直接寫死。

**disposition**：待評估（是否固化需要 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low（純屬效率優化，非事故性缺陷；發生頻率取決於未來 backlog 累積速度，非高頻但單次成本不低——本次 10 輪各自手動組指令）。

---
