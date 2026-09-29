---
source: STATE.md
source_heading: "待辦 (sub-item: lines 75-78)"
original_date: n/a
status: done
---

- [ ] SKILL.md 補一條「`git-read` 下來的 CJK 檔用 Read 工具開，不要用 `Get-Content` 檢視」：`git-read` 落地的檔案本身是正確的 UTF-8，但 PowerShell console 以系統 codepage（本機 CP950）輸出，中文內容顯示成 mojibake。實務上的代價是**白花一個 round trip**——先用 `Get-Content` 看到亂碼，誤以為檔案有問題，再用 Read 工具重讀一次才確認內容正常。  
  注意與既有 `ps1-cjk-anchor-mojibake` 是**不同**問題：那條講的是 .ps1 腳本內的 CJK 字面值在**解析期**被誤譯（真的會壞），這條只是**顯示層**失真、檔案完好。兩者的修法不同，不要混為一談。  
  修法：`03-skills/tools/synology-git-tools/SKILL.md` 的 `git-read` 段落加一行輸出檢視注意事項。（發現於 2026-08-29 contract-check session 的第二次 /close scan；當時讀 `02-project/one-shot/20260828-contract-check-verification/` 三個中文檔踩到）
　→ 已於 2026-09-19 補上（見 `07-plans/sgb-readme-git-read-cjk-mojibake-caveat/`）：本項原文所指路徑 `03-skills/tools/synology-git-tools/SKILL.md` 已於 2026-09-02／09-04 架構裁決改名並移除 git-* 能力，現況正確路徑為 `03-skills/tools/synology-git-backend/README.md`、`06-utils/claude-tools/README.md`、本機 `C:\Users\User\.claude\tools\synology-git-backend\README.md` 三個部署點；三處「呼叫慣例與已知陷阱」段落均已補上本則 mojibake 顯示層陷阱說明。
