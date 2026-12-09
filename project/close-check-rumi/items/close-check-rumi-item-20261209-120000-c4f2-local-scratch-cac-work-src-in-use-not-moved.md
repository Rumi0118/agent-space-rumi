# 本機 C:\AI_cowork\scratch\cac-work\src 收尾時被佔用，無法搬到 .trash

來源：/close-check-rumi 收尾（機器 10206-DT-016，2026-12-09）。歸屬：本專案（本機暫存待清理）。

## 現象

`claude-allow-click` 打包用的暫存目錄 `C:\AI_cowork\scratch\cac-work\src`（含 `.venv`、`build`、`assets`、`claude-allow-click.spec`、`build.ps1`、`build-run.ps1`）在步驟 1 想搬到 `C:\ClaudeCode\tmp\.trash\20261209\` 時，因目錄被佔用（打包流程或 `.venv` 內檔案仍被程序持有）而搬不動，仍留在原地。其餘 scratch 已處理。

```reverify
manual: needs a check of the local Windows path C:\AI_cowork\scratch\cac-work\src, which a NAS-side or git-based check cannot see
```

## 為什麼 agent 不能直接處理

目錄被本機程序佔用；收尾當下無法確認是哪個程序、是否仍有進行中的打包，強行刪除可能中斷別的 session 的工作，且 hook 禁止遞迴強制刪除。

## 建議下一步

確認沒有打包程序在跑（工作管理員或關掉相關終端機）後，把整個 `C:\AI_cowork\scratch\cac-work` 以 `Move-Item` 搬到 `C:\ClaudeCode\tmp\.trash\<當日>\`；搬之前先確認 claude-allow-click 的成品與原始碼已在 agent-knowledge 的 `utils/claude-allow-click`，再清除。
