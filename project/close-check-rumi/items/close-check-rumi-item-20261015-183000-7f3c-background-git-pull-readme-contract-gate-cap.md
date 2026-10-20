# background-git-pull 使用教學 README item：Contract 第 5 輪 gate 仍 FAIL，需使用者裁示教學步驟放哪裡

## 現象

- 2026-10-15 `/project-run` 處理 `agent-workspace/asset-maintain/agent-workspace-maintain/items/contract-background-git-pull-usage-readme/item.md`（原 todo：把 background-git-pull 的使用教學整理成正式 README）。`/gate-contract` 跑滿 5 輪（安全上限）仍 FAIL：第 5 輪 contract-2 否（v5 貼入時漏記起草 agentId 與派工 prompt，已補記在同資料夾 `history.md`）、contract-3 否（漏 asset-set README「README 只描述目的、不夾帶操作步驟」規則，以及 item.md:9「逐字保留底稿」與 item.md:49 裁示「不可照搬底稿」的衝突）。§14/§16 停止紀錄已寫入 `history.md` 並發布。
- 核心衝突：使用者要的是「使用教學」，asset-set README 規則不允許 README 放操作步驟；v1–v5 在「納入 process 規則」與「漏掉 bearing 規則」之間擺盪。
- 另一個疑點（起草者回報，主 session 尚未自行驗證）：新架構的 `~/.claude/hooks/background-git-pull/` 目錄在本機不存在，與 item 內 2026-10-04 核實紀錄不符；Contract v5 的 AC8 以該目錄內的 `sessionstart-pull.ps1` 為對照基準。
- 若 README 最終落在 `agent-framework` 內，Tier 由 2 升為 1。

重驗方式：`git -C /home/jenkins/agent-workspace log -3 --format=%s -- asset-maintain/agent-workspace-maintain/items/contract-background-git-pull-usage-readme`，並看該資料夾 `history.md` 末段「§14/§16 停止紀錄」；`ls ~/.claude/hooks/background-git-pull`（不存在即疑點成立）。

## 為什麼 agent 不能直接處理

- gate 已跑滿 5 輪上限，規則禁止請使用者豁免否項，也不得超過上限自行再跑；要繼續需要使用者就「教學步驟的合法落點」做價值裁示（README 例外、或改放 command/skill），這不是 agent 能自行決定的取捨。
- 若落點是 `agent-framework` 的共用治理檔，屬 Tier 1 變更，需新的 Contract 起草與使用者核可範圍。

## 建議下一步

1. 使用者裁示：(A) README 只放目的，操作步驟與 prompt 放進 command 或 skill；或 (B) 此 README 明示豁免 asset-set 規則。並裁示底稿是否逐字保留為獨立區塊。
2. 依裁示重新 `/project-run`（新 fresh 起草者，Contract v6，輸入附本 item 與 history.md 第 5 輪 contract-3 否答案行；起草紀錄須含 agentId 與派工 prompt）。
3. 先自行驗證 `~/.claude/hooks/background-git-pull/` 是否存在，再定 AC8 的對照對象；另開 todo 處理 background-git-pull 未登記進 `install-items.json`（相關：`todo-framework-commands-stale-background-git-pull-ref`、`todo-01intro-install-update-repair-triad`）。
4. 本機 agent-workspace 舊備份分支 `backup/pre-sync-20261015-182231`（含 7 個本地獨有 commit，內容為同一 item 的 Contract v4/v5 與 gate 紀錄，已以 NAS 發布版本重做）可在確認後依封存規定處理。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: command not allowed
```
