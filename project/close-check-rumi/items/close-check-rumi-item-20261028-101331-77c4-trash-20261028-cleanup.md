# 2026-10-28 收尾搬進 trash 的兩批目錄尚未清空（本機 C:\ClaudeCode\tmp\.trash\20261028、NAS /tmp/.trash/20261028）

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 1 Intent 4 清理時，`rm -rf` 會被 permission-lifecycle hook 擋下，依收尾要求第 4 條改搬到 trash：
  - 本機 `C:\ClaudeCode\tmp\.trash\20261028\tmp-apr-closecheck\`（原 `~/.claude/tmp-apr/`，23 項：apr dry-run 副本、各專案 out.*.txt、sas1 consistency 副本等；其中腳本已封存於 agent-space-rumi `archived/close-check-rumi-apr-20261025-scripts.tar.gz`，commit `f4b383d`）。
  - NAS `/tmp/.trash/20261028/aprdry`、`aprdry2`（/auto-project-run apr_apply.py 的 dry-run 用 agent-space-rumi 拋棄式 clone，共 45829 個檔）。
- 兩處都是零價值的拋棄式資料，只差實際刪除。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261028/tmp-apr-closecheck
still-true-if: exit0
manual: NAS /tmp/.trash/20261028 不在 NAS home 範圍，nas check 不允許，需另外 ssh 確認是否仍存在
```

## 為什麼 agent 不能直接處理
- 整個目錄刪除需要 `rm -rf`／`rmdir`／萬用字元刪除，permission-lifecycle PreToolUse hook 對這類指令一律攔截（只放行逐檔 `rm -f`）；45829 個檔逐檔刪不切實際，也不該為此繞過 hook。

## 建議下一步
1. 使用者在本機檔案總管刪除 `C:\ClaudeCode\tmp\.trash\20261028\`（或在不受 hook 管控的終端執行刪除）。
2. 在 NAS 執行 `rm -rf /tmp/.trash/20261028`（或等 NAS 重開機 /tmp 清空）。
3. 確認兩個路徑都不存在後，封存本 item。
