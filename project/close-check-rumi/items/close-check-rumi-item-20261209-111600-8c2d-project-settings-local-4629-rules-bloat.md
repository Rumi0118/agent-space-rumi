# C:\ClaudeCode\.claude\settings.local.json 累積 4629 條 allow rule，無法以合併收斂

來源：/close-check-rumi 步驟 7（機器 10202-DT-007，2026-12-09）。歸屬：本專案收尾待辦。

## 現象

專案層 `C:\ClaudeCode\.claude\settings.local.json` 有 4629 條 allow rule（本輪 `clean-project-rules` 只移除 4 條已被 user-wide 涵蓋者）。其中 877 條屬 `powershell -NoProfile -ExecutionPolicy Bypass ...` 一次性命令，工具建議合併成 `Bash(powershell -NoProfile -ExecutionPolicy Bypass *)`。

```reverify
manual: 在 10202-DT-007 讀 C:/ClaudeCode/.claude/settings.local.json 的 permissions.allow 長度，低於 1000 才算解決
```

## 為什麼 agent 不能直接處理

建議的合併是直譯器萬用字元，SKILL 禁止（會放行任意執行）；逐條歸納需要判斷哪些屬一次性（含 session UUID、暫存路徑）。專案層檔也不允許加入／合併規則，只能做移除型操作。

## 建議下一步

把重複出現的腳本改成固定路徑的窄規則寫進 user-wide，再重跑 `clean-project-rules` 移除被涵蓋者；或確認專案層檔可整份重置。
