---
name: feedback-plan-stale-halt
description: 發現 plan / SOP 已 stale 或執行時超出草案範圍 → 停下重規劃，不即興修草案繼續
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 62ce8c3a-2309-480a-af6a-17eb1e5718e3
  modified: 2026-07-31T07:07:01.411Z
---

**規則**：執行 plan / 走既有 SOP 時，若發現 plan 內任一 assumption 已 stale，或執行時發現超出草案分類矩陣的新事實 → **立即停下、不動任何檔案**，回頭重規劃或另立 subplan；不即興修草案繼續往下推。

**Why**：2026-07-28 asset-governance v1.3.1 CP2 事件——plan 檔 `plans/asset-governance-v1.3.1-cp2-local-migration.md` 用了過時路徑 `skills/tools/asset-governance/`（實際已搬 `behaviors/`），且 §本機遷移做法草案 假設「舊路徑=對、新路徑=空」，實務跑 Step 1 Discovery 發現三方（canonical 41324 B / 舊路徑 41348 B / 新路徑 42093 B）全部分歧、sha256 各異、皆純 LF 行尾（不是預期的 CRLF 差）。我當時想即興修草案「從舊複製 → 從 canonical 抓」，使用者直接制止：「這個部分是不是做 TODO 裡面的 [skill] 改進 asset-governance 與 plan／force-workflow-build 掛勾 然後依照流程正式再進一版會比較穩當 感覺你這樣無視流程改來改去 根據經驗都會出問題」。

**How to apply**：

1. 執行 plan 時若發現任一 assumption 不成立（路徑消失、目錄改名、狀態超出草案分類矩陣、數量/內容跟 plan 描述不符）→ 立即停下、不動任何檔案。
2. 判斷情境屬「plan stale」或「執行時發現新事實」：
   - **Plan stale**（路徑、目錄結構等 assumption 過時）→ 從 canonical 現況重擬 plan，或掛勾強制流程機制（例 asset-governance 的 Force-Step branch，見 asset-governance PURPOSE.md「設計依據：Meta Enforced Workflow」；原 force-workflow-build 於 2026-07-31 併入該處）再重跑；不即興修草案。
   - **執行時發現新事實**（超出分類矩陣的實際狀況）→ append 到當前 plan 或另立 subplan，跟使用者確認方向再繼續。
3. 「這修法看起來很合理」不是可以繼續的理由——使用者觀察：「發現→即興→再發現→再改」漂移根據經驗必出事。

**判斷邊界**：

- 這條不適用「單純資訊更新」（例 baseline sha 因遠端動過需 refresh）——那是同步機制的正常運作，不算 plan stale。
- 適用於「plan 對現況的描述已不吻合、繼續推進需要修改 plan 本身」——這時要停。

**歷史註記**：本 memory 建立時（2026-07-28）memory-manager.ps1 尚在 workflow-backup 模式、遇本機無 workflow-backup 就 fail；當時是直接 Write 檔 + 手動更新 `MEMORY.md` 繞過。2026-07-31 memory-manager 已升級到 v1.2 純 local-only 模式（workflow-backup 相關支援全部拿掉），此繞過情境已解決。
