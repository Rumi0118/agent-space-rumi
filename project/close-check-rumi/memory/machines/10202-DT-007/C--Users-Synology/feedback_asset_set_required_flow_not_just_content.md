---
name: feedback-asset-set-required-flow-not-just-content
description: 建立/更新 SKILL asset 時 asset-set §Required 流程 4 條（type / baseline-diff / remote-upload / local-apply）必須跑完；本地 CHECKLIST 內容形狀通過不代表已交付
metadata:
  type: feedback
---

**規則**：asset-set 自身 CHECKLIST 的 Required 分兩層：**流程完整性**（每次建立/更新都要跑）+ **內容形狀**（PURPOSE / SKILL / KNOWLEDGE / CHECKLIST 四檔骨架）。這輪很容易只顧內容形狀、跳過流程完整性。

流程完整性 4 條：
1. 動手前確認 asset 類別（skill / command / script / cowork-skill / plugin / desktop-tool）
2. 修改之前讀取遠端最新版做 diff——本機與遠端 drift 已解，未在 stale baseline 上直接覆寫
3. 修改後已上傳備份到遠端（skill → `03-skills/skills-manage/<name>/` 或 `03-skills/behaviors/<name>/`；command → `04-commands/<name>/`；其他依 pointer）
4. 修改後已套用到本地執行位置

**Why**：2026-08-10 這輪處理 4 份 SKILL（start-mission / delegation-planning / delegation-enhance / delegation-maintenance）時，全部本地 CHECKLIST 內容形狀跑完就報「收工」，完全忘記走 §Required 流程 items 2 + 3。使用者問「每一個 skill 都有通過 asset-set 的 checklist 嗎?」才發現：本地過了 ≠ 交付完成，remote baseline diff + push 才是真正的交付門檻。

**How to apply**：
- 每次 asset 建立/更新結束前，明確走一次 asset-set §Required **流程完整性** 4 條 checklist
- baseline diff 步驟：pull remote v(current) → diff local → 確認 drift 只含本次預期變更
- upload 步驟：`git-write` × N 個檔案（`git-push-files` 在 Windows 因 tar drive-letter bug 掛掉，見 [[feedback-git-push-files-windows-tar-c-drive-bug]]）→ `git-publish` 一次 commit
- 沒讀遠端 baseline / 沒 push 到 remote = **未交付**，本地全綠不等於完成
