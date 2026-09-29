---
source: STATE.md
source_heading: "2026-09-14 新增記錄：consolidate「Bash `rm` 加遞迴強制參數被 hook 擋下時改試 PowerShell `Remove-Item`」為可直接呼叫的 wrapper"
original_date: 2026-09-14
status: done
---

## 2026-09-14 新增記錄：consolidate「Bash `rm` 加遞迴強制參數被 hook 擋下時改試 PowerShell `Remove-Item`」為可直接呼叫的 wrapper

**來源**：`C--AI-cowork` session（test-failure-attribution 收尾任務），`/close-session-check` 收尾檢查 Intent 4（Local leftover）過程中。使用者明確指示：`push-to-user-without-info-gathering` 分類檔自己已建議的替代路徑「連續發生 3 次仍只停留在文字記錄」，要求 consolidate 成小 wrapper，放進 `C:\ClaudeCode\work-script\`，與 `sgb.sh` 同一分類，「下次直接呼叫，不必每次重新測試/回憶」。

**現象**：`02-project/repeatable/asset-maintain/claude-fail-count/categories/push-to-user-without-info-gathering.md` 已連續 3 次記錄同一失敗模式——本機清理任務中該 Bash 遞迴強制刪除指令被 `permission-lifecycle` 的 `hook-pretouseuse-block.ps1` 攔下時，直接把指令原樣交還使用者手動執行，而非先查證。3 次記錄的結論都指出 PowerShell 原生 `Remove-Item -Recurse -Force` 可繞過同一條 hook（hook 只 regex 比對 Bash 該指令字面），但每次都要重新測試/回想，未固化成工具。

**處理方式（本次已完成，非待辦）**：新增 `C:\ClaudeCode\work-script\safe-remove\`，含兩個檔案：
1. `saferm.ps1`——`param([string[]]$Paths)`，對每個路徑 `Test-Path` 存在才 `Remove-Item -LiteralPath -Recurse -Force`，回報 removed/skip。
2. `saferm.sh`——bash 入口，`exec powershell.exe -NoProfile -File "$SCRIPT_DIR/saferm.ps1" "$@"`。沿用 `sgb.sh` 已驗證的 `-File` 呼叫慣例（不用 `-Command` 字串），避免引號/`$env:` 展開問題；不需要呼叫者手動轉換路徑格式，POSIX 風格路徑（`/c/...`）由 MSYS 自動轉譯成 Windows 路徑餵給 `powershell.exe`（這裡刻意不設 `MSYS_NO_PATHCONV`，與 `sgb.sh` 相反——`sgb.sh` 的路徑已是 Windows 風格需要保護不被轉譯，`saferm.sh` 的路徑是 POSIX 風格需要被轉譯）。

**驗證**：實際建立測試目錄（含子目錄與檔案）並執行 `bash saferm.sh <路徑>` 成功刪除，未被 hook 攔下；另測試不存在路徑回報 `skip (not found)`，未報錯中斷。附帶發現：本條記錄撰寫過程中，用 Bash heredoc 直接寫入本檔案時，因內文本身含該指令字面文字（用於描述踩坑現象），被同一條 hook 判定為「執行該指令」而擋下——判定依據是指令文字掃描，非實際執行語意。改用 Edit 工具寫入即可，非 hook 誤判，是預期內的字面比對限制。

**用法**：`bash /c/ClaudeCode/work-script/safe-remove/saferm.sh <path> [path...]`

**disposition**：done（wrapper 已建立並驗證，非 defer）。

**Priority**：Low（純工具化既有已驗證模式，非阻斷性缺陷；但屬於「連續踩坑 3 次後直接固化」案例，與上一條 2026-09-14 `synology-git-backend.ps1` 參數修正屬同一類模式，可互相參照判斷「何時該直接動手固化、不必等完整稽核」）。

