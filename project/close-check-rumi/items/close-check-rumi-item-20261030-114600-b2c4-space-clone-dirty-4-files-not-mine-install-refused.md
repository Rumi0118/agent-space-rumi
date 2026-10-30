# agent-space-rumi 本機 clone DIRTY：auto-project-run 4 個他人檔案未發布，/space-install 拒絕

## 現象

2026-10-30 /close-check-rumi 步驟 5 與先前兩次單獨執行：`/space-verify` 帶 -IgnorePatterns 仍回報 `DIRTY`；`bootstrap-install.ps1` 回 `RESULT: REFUSED (sync-status=DIRTY)`，未動任何部署目標、未補授權規則。髒檔共 4 個（mtime 今日 10:24–10:29，非本 session 寫入）：`commands/auto-project-run.md`、`skill/auto-project-run/README.md`、`skill/auto-project-run/SKILL.md`、`skill/auto-project-run/USER-PROMPT.md`。本地 clone 另落後 NAS origin/master（3f1fe61）約 9 個 commit，hook 註冊檢查 3 項皆 REGISTERED。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi status --short
still-true-if: contains auto-project-run
```

## 為什麼 agent 不能直接處理

這 4 檔屬其他 session（auto-project-run 的修改者）的併發內容，歸屬不明且可能仍在寫；依步驟 3 規則不 commit、不 stash／checkout／reset、不 pull --rebase。本地 clone 為唯讀鏡像，這些修改理應在 NAS 端發布。

## 建議下一步

確認修改者 session 已結束後，由其經 NAS 端發布這 4 檔（或確認已在 NAS 有等價內容後還原本地），再本地 `fetch` + `merge --ff-only` 對齊，重跑 `/space-install`（含補兩條 synology-git-backend allow rule）。
