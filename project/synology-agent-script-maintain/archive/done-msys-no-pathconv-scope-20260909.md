---
source: STATE.md
source_heading: "2026-09-09 新增待辦：`MSYS_NO_PATHCONV=1` 只該包住呼叫 `synology-git-backend.ps1` 的指令，本機 `git clone`/`git mv` 等操作 Windows 本機路徑的指令不要套用同一個環境變數（與上方 2026-09-07 段落互為相反方向的同一根因） ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）"
original_date: 2026-09-09
status: done
---

## 2026-09-09 新增待辦：`MSYS_NO_PATHCONV=1` 只該包住呼叫 `synology-git-backend.ps1` 的指令，本機 `git clone`/`git mv` 等操作 Windows 本機路徑的指令不要套用同一個環境變數（與上方 2026-09-07 段落互為相反方向的同一根因） ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）

**來源**：`C--ClaudeCode` session 處理本機診斷用唯讀 clone（`~/.claude/claude-skills`）diverge 問題收尾，`/close` Intent 1 掃描，使用者指示記錄到本專案（而非本機 MEMORY）。

**現象**：本 session 踩到一個容易再犯的環境變數坑：`MSYS_NO_PATHCONV=1` 對 `synology-git-backend.ps1` 呼叫（SSH remote path 參數，見上方 2026-09-07「Git-Bash 傳 POSIX 路徑會被 MSYS 靜默轉成 Windows 路徑」段落）是必要的，但同一個環境變數若沿用到本機 `git clone` 的目標路徑參數，反而會讓 bash 不轉換 `/c/...` 成 `C:\...`，導致 `git clone` 回報成功（exit 0）但檔案其實沒有真的落在預期位置——第一次 clone 就這樣靜默失敗，直到第二次拿掉這個環境變數、改用 Windows 風格路徑字串才成功。

**根因**：`MSYS_NO_PATHCONV=1` 的作用是「關閉 MSYS/Git-Bash 對命令列參數的自動路徑轉換」。對 `synology-git-backend.ps1` 而言這是必要的（它的參數是要原封不動傳給遠端 SSH 的 unix 路徑字串，不能被轉換）；但對純本機 `git clone`/`git mv` 這類操作而言，目的地路徑本來就應該被轉換成 Windows 實際路徑，關掉轉換反而讓 bash 把 `/c/Users/...` 這種字串原樣傳給 `git clone`，`git clone` 在 Windows 上把它解讀成某個相對/不存在路徑、卻仍以 exit 0 回報成功，兩種呼叫情境需要相反的路徑轉換行為，混用同一個環境變數作用域會讓其中一種呼叫方式靜默壞掉。

**與 2026-09-07 段落的關係**：上方 2026-09-07「Git-Bash 傳 POSIX 路徑會被 MSYS 靜默轉成 Windows 路徑」段落記錄的是「呼叫 backend 時沒加這個環境變數會壞」；本則記錄的是完全相反的方向——「呼叫本機 git 時，若沿用呼叫 backend 用的同一個環境變數殼層/session 狀態，也會壞」。兩者合起來才是完整教訓：**`MSYS_NO_PATHCONV` 的作用範圍必須精確限定在呼叫 `synology-git-backend.ps1` 的那幾行指令本身**（例如用 `export MSYS_NO_PATHCONV=1 && <backend call>` 單行限定，或呼叫完立刻 `unset`），不能整個 shell session 全程設定，否則後續任何本機 `git clone`/`git mv` 等操作 Windows 本機路徑的指令都會被波及。

**待辦**：把這條「MSYS_NO_PATHCONV 只該包住 backend 呼叫、不要套用到本機 git 指令」的原則，補寫進上方 2026-09-07 對應段落（或 `synology-git-backend.ps1` 旁 README.md「呼叫慣例與已知陷阱」段落，比照該節其餘六則「已於本機 README.md 補充完成」的既有做法）——本次僅記錄到本檔案，是否要一併補進 README 由後續處理本工具的人評估。

**disposition**：純教訓記錄，非阻斷性；已知肇因單一（環境變數作用域過寬）且有明確迴避方式（scoped export，不要整個 session 沿用）。


