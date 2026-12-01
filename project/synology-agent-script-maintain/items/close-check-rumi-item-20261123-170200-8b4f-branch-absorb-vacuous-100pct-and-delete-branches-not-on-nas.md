# 工具缺口：branch-absorb「0/0＝100%」空洞結果會誘發誤刪；git-delete-branches 對僅本地分支回 not-on-nas

## 現象

2026-11-23 /close-check-rumi 步驟 3：`skills/git-fix/script/branch-absorb.py` 對只含 `backup:` snapshot commit 或 master 之上無獨有 commit 的分支輸出「100% lines=0/0」，這是空洞的 100%，卻與真正已吸收的分支同樣顯示。依此我誤刪 `backup/pre-sync-20261123-064350`（實際內含他人 synocam 檔案），事後靠 NAS 可抓回被刪 tip 才復原。另 `git-delete-branches -Bundle` 對本機獨有、NAS 已不存在的分支回 `not-on-nas` 並計入 failed，實際上本機分支也沒被刪成功的情形與已不存在的情形無法從輸出區分。

```reverify
manual: 檢查 `skills/git-fix/script/branch-absorb.py` 是否已把 lines=0/0 另標為 VACUOUS（不得顯示為 100%）；此為工具原始碼行為，不可用白名單指令機械判定。
```

## 為什麼 agent 不能直接處理

兩個都是共用工具（git-fix 的 branch-absorb、synology-agent-script 的 git-delete-branches）的行為缺口，修改屬共用 framework 變更，需另開 item 走 Contract／gate，收尾流程不得順手改。

## 建議下一步

1. branch-absorb：當 lines=0/0 時輸出 `VACUOUS`（並列出分支獨有檔案清單 `git diff --stat master...<b>`），git-fix SKILL 註明 VACUOUS 不得視為可刪。
2. git-delete-branches：對 `not-on-nas` 分辨「本機分支仍存在」與「本機也已不存在」，前者仍執行本機刪除並 bundle，後者標 `already-gone` 而非 failed。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：工具缺口：branch-absorb 0/0 顯示 100%、git-delete-branches 對僅本地分支回 not-on-nas；branch-absorb.py 目前仍無 VACUOUS 標示
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
