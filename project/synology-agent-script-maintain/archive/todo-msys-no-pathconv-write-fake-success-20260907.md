---
source: STATE.md
source_heading: "2026-09-07 新增待辦：`synology-git-backend.ps1` 呼叫時若用 Git-Bash 傳 POSIX 路徑，MSYS 會靜默轉成 Windows 路徑並讓 `-Action write` 假成功 ⚠ 部分完成（2026-09-13）：`07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 已把「Git-Bash 需設 `MSYS_NO_PATHCONV=1`」寫入兩份 README.md（commit `d2a8c3e`/`7e8274d`），但**只涵蓋單一環境變數**，未涵蓋本節下方 `MSYS2_ARG_CONV_EXCL="*"` 這個第二變數（避免 `-SshKey` 路徑被誤轉）——該 Contract 執行後審核（Step 4 QA）已將此列為非阻斷 finding，待後續評估是否需要補寫進 README，本待辦不視為完全結案"
original_date: 2026-09-07
status: todo
disposition_note: 部分完成，MSYS2_ARG_CONV_EXCL尚未補
---

## 2026-09-07 新增待辦：`synology-git-backend.ps1` 呼叫時若用 Git-Bash 傳 POSIX 路徑，MSYS 會靜默轉成 Windows 路徑並讓 `-Action write` 假成功 ⚠ 部分完成（2026-09-13）：`07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 已把「Git-Bash 需設 `MSYS_NO_PATHCONV=1`」寫入兩份 README.md（commit `d2a8c3e`/`7e8274d`），但**只涵蓋單一環境變數**，未涵蓋本節下方 `MSYS2_ARG_CONV_EXCL="*"` 這個第二變數（避免 `-SshKey` 路徑被誤轉）——該 Contract 執行後審核（Step 4 QA）已將此列為非阻斷 finding，待後續評估是否需要補寫進 README，本待辦不視為完全結案

**來源**：`07-plans/20260907-knowledge-retire-merge` 執行 session 收尾 `/close` Intent 2 掃描，使用者指示記錄到本專案待辦。

**現象**：本輪從 Git-Bash 直接呼叫 `powershell -NoProfile -File synology-git-backend.ps1 -RemoteRoot /home/jenkins/claude-skills`（POSIX 風格路徑參數）時，MSYS 的自動路徑轉換會在 PowerShell 收到參數前就把它改寫成 Windows 路徑，兩種壞法都遇到過：
1. `-Action status` 直接壞掉，報 `cd: too many arguments`（實際是 `cd 'C:/Program Files/Git/home/jenkins/claude-skills'` 這種被誤轉的路徑）。
2. 更嚴重的一次：`-Action write` 印出「OK write」看起來成功，但檔案其實寫到被誤轉的錯誤遠端路徑，之後用 `-Action list` 才發現目標路徑根本沒東西；且因為本機留下了一份指向錯路徑的 `.basehash` sidecar，下一次重新對正確路徑 `write` 時反而被 baseline-guard 擋下（「Refusing to write ... sidecar exists but remote file is gone」），得先手動清掉那份 sidecar 才能重寫。

**修法（本輪已驗證有效）**：所有從 Git-Bash 呼叫本工具的地方，一律在指令前加：

```bash
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL="*"
```

例如：

```bash
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL="*" powershell -NoProfile -File "C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1" -Action write ...
```

**待辦**：把這段要求寫進 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 旁的 README.md「Installation」或使用說明段落（該檔已有講 Claude Code 權限規則的段落，可比照補一段「從 Git-Bash 呼叫本工具，必須加上述兩個環境變數，否則 POSIX 路徑參數會被 MSYS 靜默改寫」），避免下次又重新摸索、甚至又踩到「write 假成功」這種更難察覺的壞法。判斷完成的方法：README 有這段說明後，下次任何 session 在動手呼叫前先看一眼 README 就能直接照做，不必臨時試錯。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：README.md「呼叫慣例與已知陷阱」段落已明確記載此環境變數需求與具體指令範例。

