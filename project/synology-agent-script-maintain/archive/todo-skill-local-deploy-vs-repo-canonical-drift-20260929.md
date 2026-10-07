---
status: todo
---

# 2026-09-29 新增待辦：本機部署 Skill/Command 內容 vs repo canonical 缺乏自動 diff 檢查

- 本次（2026-09-29，close-session-check 收尾掃描）稽核發現：本機 `~/.claude/skills/synoagentcli/SKILL.md`
  比 repo `03-skills/tools/synoagentcli/SKILL.md` 多兩條 gotcha（`workplus issue get` 拒絕數字 URL
  格式、`office export --link-id ...#tid=N` 忽略 tid 片段），但兩邊版本號同為 `v1.0.0`——代表曾有
  本機修改沒回寫 repo，且沒有任何機制偵測到這個落差，直到這次人工稽核才發現。
- 這不是單一資產的偶發問題：wiki 歷史另外記載過**反方向**的同類事件（本機
  `permission-lifecycle-clean.ps1` 落後 repo，缺少 repo 已有的 `clean-project-rules` action）——
  兩次都是「本機部署副本與 repo canonical 各自漂移」同一種結構性缺口，方向可能是本機領先也可能
  落後，現有流程無法區分。
- 根因：`class: skill` / `class: command` 資產部署到本機（Copy-Item 或手動安裝）後，本機副本與
  repo 版本各自可被獨立編輯（本機直接修 SKILL.md、或 repo 端改完沒同步部署），沒有任何固定檢查點
  會回頭比對兩邊內容是否一致。
- 建議（機械式檢查，不需要 LLM 介入判斷細節，只需執行 diff）：對已知有本機部署路徑的 skill/command
  資產（可從各自 SKILL.md frontmatter 或 deploy contract 段落取得部署路徑），定期或於
  close-session-check 掃描時，用 `diff` 比對本機部署檔案 vs repo canonical 檔案內容，不一致就標記
  待覆核（不自動判斷哪邊該贏，只回報落差），版本號沒隨內容變動也一併標記。
- 狀態：待評估是否要固化成腳本（例如 `synology-git-backend` 新增一個 `diff-deployed` 類 action，
  或獨立 script），或維持人工於稽核類任務時順手 diff。
