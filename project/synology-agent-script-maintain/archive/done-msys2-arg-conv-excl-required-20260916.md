---
source: STATE.md
source_heading: "2026-09-16 新增待辦：`MSYS2_ARG_CONV_EXCL='*'` 仍為必要條件、非可選——本輪再次踩坑並補充 tar 案例，請評估能否由 script 端根治"
original_date: 2026-09-16
status: todo
disposition_note: README部分已補齊，script/wrapper根治仍待評估
---

## 2026-09-16 新增待辦：`MSYS2_ARG_CONV_EXCL='*'` 仍為必要條件、非可選——本輪再次踩坑並補充 tar 案例，請評估能否由 script 端根治

**來源**：`C--ClaudeCode` session（`project-running-maintain` 的 `project-run` QA-subagent-contract-workflow-spec 落地任務），Phase 5 QA 修正與收尾封存過程中連續兩次踩坑。

**與既有記錄的關係**：呼應本檔案 2026-09-07 段落（"`synology-git-backend.ps1` 呼叫時若用 Git-Bash 傳 POSIX 路徑…"）與 2026-09-09 段落（"`MSYS_NO_PATHCONV=1` 只該包住呼叫 synology-git-backend.ps1 的指令…"）——這兩則都已記載須設 `MSYS_NO_PATHCONV=1`，但 2026-09-07 段落自己也註記「⚠ 部分完成：只涵蓋單一環境變數，未涵蓋 `MSYS2_ARG_CONV_EXCL="*"` 這個第二變數（避免 `-SshKey` 路徑被誤轉）」。本次踩坑證實：**只設 `MSYS_NO_PATHCONV=1` 不夠**，`-SshKey`（或其他看似 Windows 風格的路徑參數）仍可能被誤轉換，必須兩個變數同時設定才穩定。

**本次踩到的兩種壞法（皆已修復並驗證）**：
1. `-Action read`/`write`（內部呼叫 `scp`）：只設 `MSYS_NO_PATHCONV=1` 時，遠端 `user@host:/path` 參數仍被誤轉，報 `SCP download failed (exit 1): C:/Program Files/Git/home/jenkins/claude-skills/... -> <local>`。
2. 呼叫端另需自組 `tar -czf` 封裝封存檔（J-5 收尾流程）：`tar -czf "C:/Users/..."` 這種 Windows 絕對路徑當 `-czf` 輸出參數時，MSYS 版 tar 會把 `C:` 誤判成遠端 host 前綴，報 `tar (child): Cannot connect to C: resolve failed`。此為 SKILL.md 已知文件記載的「tar 磁碟機字母 bug」，本次為第一次在遠端封存流程中親自重現、確認文件描述正確。修法：改用 POSIX 風格路徑＋相對檔名（`cd <source dir>; tar -czf /tmp/....tar.gz <relative filenames>`），不要用 `C:/...` 絕對路徑當 tar 的輸出或參照路徑。

**修法（本輪已再次驗證有效）**：所有從 Git-Bash 呼叫 `synology-git-backend.ps1` 的地方，指令前必須同時設定：
```bash
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'
```
缺一都可能踩坑（`MSYS_NO_PATHCONV` 缺了會壞 `-Action status/read/write`；`MSYS2_ARG_CONV_EXCL` 缺了會壞 `-SshKey` 這類看似 Windows 路徑的參數）。

**待辦動作（使用者本次明確指示）**：評估能否由 script 端（`synology-git-backend.ps1` 本體，或其 wrapper）根治，而非持續仰賴呼叫端每次記得手動設定這兩個環境變數。可能方向（供評估，非定案）：
- script 開頭自我偵測執行環境（是否在 MSYS/Git-Bash 底下呼叫），若偵測到就在 script 內部自行 `$env:MSYS_NO_PATHCONV`/`$env:MSYS2_ARG_CONV_EXCL` 設定後再繼續（但 script 是 PowerShell 進程，這兩個變數需在呼叫 `powershell.exe` **之前**、也就是 Bash 那一層就設好，script 本體內部設定是否來得及需要先驗證）。
- 比照既有 `sgb.sh`/`saferm.sh`（見本檔案 2026-09-14 段落）模式，提供一個固定的 Bash wrapper 入口，把這兩個環境變數固化在 wrapper 內，呼叫端只需呼叫 wrapper、不必自己記兩個變數。
- 若上述皆不可行，至少確認 README.md「呼叫慣例與已知陷阱」段落已同時列出兩個變數（不只 `MSYS_NO_PATHCONV`），並新增 tar 封存流程的對應提醒。

**修正註記（2026-09-17，O1 旁證查核結果）**：本條目上方 2019 行所稱「此為 SKILL.md 已知文件記載的『tar 磁碟機字母 bug』」，經 `07-plans/sgb-readme-msys-argconv-tar-caveat/` 的 O1 audit 以 `grep -n "磁碟機字母\|drive.letter\|drive-letter"` 對 `SKILL.md` 查核，**查無出處**——SKILL.md 目前並未記載此 bug。上述 2019 行敘述應視為未經證實的既有認知，非可查證的文件依據；本次踩坑的一手重現紀錄本身仍然有效、不受影響。

**disposition**：**部分結案**。待辦動作三個方向中第三項（README 固化：兩份 README「呼叫慣例與已知陷阱」段落補上 `MSYS2_ARG_CONV_EXCL` 必要性與 tar 磁碟機字母陷阱提醒）已完成，見 `07-plans/sgb-readme-msys-argconv-tar-caveat/sgb-readme-msys-argconv-tar-caveat.md`（Contract commit `fe8bb12`，README 修改 commit `6a3bf50`）。第一、二項（script 自我偵測、固定 Bash wrapper）**明確排除於本次範圍外**，維持待評估／待固化，未動手。

**本次 disposition 更新的授權來源說明（2026-09-17）**：先前 `sgb-readme-msys-argconv-tar-caveat` Contract 的 O3 曾嘗試做同樣的更新（commit `383e727`），但因該 outcome 的正式定義晚於其履行動作（違反「義務須先於被授權工作存在」原則），經使用者裁示於該 Contract 標記 `disposition: defer`、效力撤銷，並改由本 Contract（`07-plans/sgb-state-o3-disposition-reauth/sgb-state-o3-disposition-reauth.md`，C1 commit `825324b`）以正確時序（先定義 outcome、後執行）重新授權並執行本次等效更新，取代先前的同名嘗試。

**Priority**：Medium（非阻斷性缺陷，但屬於已知問題「只記錄一半」造成重複踩坑的案例，且本次新增 tar 案例佐證同一根因影響範圍不只 scp）——第三項已解決後，剩餘 script/wrapper 根治方向的 Priority 維持原評估，待日後另行裁示是否推進。



## 結案備註（2026-10-07）

MSYS 路徑轉譯部分已由 synology-git-backend v2.13.1 的 `Resolve-RemoteRoot` 解決（見 archive/done-backlog-msys-no-pathconv-unsolved/item.md）；經使用者裁示本項隨之結案。
