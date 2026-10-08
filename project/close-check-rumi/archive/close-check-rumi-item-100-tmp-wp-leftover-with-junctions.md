# item 100：`C:\ClaudeCode\tmp\wp` 殘留 175 MB 暫存（含 junction）待封存或清除

**優先權**：低

來源：2026-10-08 `/close-check-rumi` 步驟 1（Intent 4）。

## 現象

`C:\ClaudeCode\tmp\wp` 約 175 MB，含 fw2 scratch clone、`fakehome` / `fakehome2`（內含指向真實目錄的 junction）、數十個 patch*.py、log 與 suite 輸出。要保留的證據（patch、bundle、測試輸出）已存在 `asset-maintenance/archive/done-framework-install-claude-md-section/execution/final/`，agent-framework 的內容已在 NAS master `f81f225`。

## 為什麼 agent 不能直接處理

`rm -rf` 被 hook 硬擋；fakehome 內的 junction 若用遞迴刪除可能穿透到真實目錄（`.claude/agent-framework` 等），誤刪風險高，需先逐一移除 junction 再清；改用 `archive-move` 也要先確認 junction 處理方式。

## 建議下一步

1. 先用 `cmd /c rmdir <junction>`（只移除連結本身）清掉 `fakehome*` 內所有 junction，確認真實目錄仍在。
2. 其餘用 `synology-agent-script` 的 `archive-move` 封存到 NAS 網路分享，核對雜湊後清空本機；或移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`。
