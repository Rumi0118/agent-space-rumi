# close-check-rumi command 步驟 3 的備份腳本路徑寫死 C:\Users\User

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-11）。歸屬：收尾流程本身（command 文字）屬本專案。

## 現象

`commands/close-check-rumi.md` 步驟 3 的備份指令寫成 `C:\Users\User\.claude\agent-space-rumi\skill\close-check-rumi-scan\script\backup-repos.ps1`。本機使用者為 `rumilu`，該路徑不存在，照抄執行會失敗；本次改用 `C:\Users\rumilu\.claude\skills\close-check-rumi-scan\script\backup-repos.ps1` 才成功（四個 repo 打包完成）。

```reverify
check: grep -c Users.User C:/Users/rumilu/.claude/commands/close-check-rumi.md
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

`commands/close-check-rumi.md` 是部署鏡像，直接修改被 deploy-artifact-protection 擋；正本在 agent-space-rumi 的 command 資產，改文字屬治理資產異動，要走 asset-set 流程。

## 建議下一步

下個 session 對 close-check-rumi command 正本把路徑改成與使用者無關的寫法（例如 `$env:USERPROFILE\.claude\skills\close-check-rumi-scan\script\backup-repos.ps1`），重新部署後，`reverify.py` 會自動標為 RESOLVED。
