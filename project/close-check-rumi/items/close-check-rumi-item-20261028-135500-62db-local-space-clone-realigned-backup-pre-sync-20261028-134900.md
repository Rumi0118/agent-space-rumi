# 本機 agent-space-rumi clone 本地獨有 14 commit：已建備份分支並對齊 origin/master（d93662d）

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 2：`C:/Users/rumilu/.claude/agent-space-rumi` 在 `/project-run`（sgb fetch-upstream-ref 真上游 tip）後是 14 ahead／33 behind，工作區乾淨。本地獨有 commit 是該 run 在本機 clone 先 commit、再經 `synology-git-backend` 以新 SHA 發布到 NAS 後留下的原稿，內容已全部在 origin/master。
- 依步驟 2 規則（本地 clone 是唯讀鏡像、本地獨有內容不自動發布）：先建備份分支 `backup/pre-sync-20261028-134900`（指向舊 HEAD `225838d`），再 `git checkout -B master origin/master`，現在 `master` = `origin/master` = `d93662d4db54616b7fbdeec2e5cac2e3783fe320`，工作區乾淨，`sync-status.ps1` 回 `OK`，部署項目 12 項皆 `OK`，hook 3 項皆 `REGISTERED`。
- 備份分支上的 14 個 commit（`git log origin/master..backup/pre-sync-20261028-134900`，10-28 10:41–13:26）：
  - Contract 階段：2c8513f（local-queue collect BLOCKED）、5a750c0（Contract）、323d0ac（item 轉資料夾）、95de18c、f6eea33（Contract 收緊）、055f60b、522cde5（Contract review 紀錄）。
  - 執行階段：0cc1943（baseline）、be40937（Reuse/Plan/branch split 與 lint reds todo）、844c000（b1）、1c332af（b2）、19ff40f（b3）。
  - 檢查階段：0581fe1（pre-gate 檢查紀錄）、225838d（gate 第 1 輪補記）。
- 這批內容在上游的對應是 58ec5fb（b1，含 item 與 Contract）、1da1fda（b2）、c11aa97（b3）、e5f79d7 起的 gate 與 todo 發布、d93662d（第 2 輪結果與 Handoff）。SHA 不同是 `synology-git-backend` 發布會產生新 commit 的結果。
- 唯一內容差異：Contract 作為獨立 commit 先於變更 commit 的順序只存在備份分支；上游歷史裡 Contract 首次出現在 58ec5fb 內（qa-15.15 第 2 輪答 no 的原因，已另有 `todo-sgb-contract-commits-not-ancestors-of-published-history-20261028`）。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi branch --list backup/pre-sync-20261028-134900
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
- 備份分支裡的 commit 是否還有價值（例如要不要保留獨立的 Contract commit 順序作為歷史證據）屬使用者價值裁示；步驟 2 規則不許自動發布本地獨有內容，也不許自行清除備份分支。
- 本地 clone 是唯讀鏡像，任何要保留的內容都得在 NAS 端經 `synology-git-backend` 重做發布。

## 建議下一步
1. 確認 `project/synology-agent-script-maintain/items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md` 的 Session Log 已含上述 14 個 commit 的對應（本輪已確認 b1／b2／b3 與兩輪 gate 結果都在上游）。
2. 若確定備份分支無額外價值，由使用者本人清除該分支；若 `todo-sgb-contract-commits-not-ancestors-of-published-history-20261028` 的處理需要獨立 Contract commit 的原始 SHA（5a750c0、95de18c、f6eea33），先留著。
