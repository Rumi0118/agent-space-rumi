---
source: STATE.md
source_heading: "2026-09-11 新增待辦（兩則）：`publish -Paths` 陣列型別誤用、Bash 呼叫 `powershell.exe -Command` 需單引號包住 `$env:` 變數"
original_date: 2026-09-11
status: done
---

## 2026-09-11 新增待辦（兩則）：`publish -Paths` 陣列型別誤用、Bash 呼叫 `powershell.exe -Command` 需單引號包住 `$env:` 變數

**來源**：`C--AI-cowork` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

### 待辦一：`synology-git-backend.ps1 -Action publish` 的 `-Paths` 參數型別是 `String`，不是陣列——多檔案要用逗號分隔單一字串，不要用 PowerShell `@(...)` 陣列 ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）

**現象**：本次 session 對同一批新增檔案（`STATE.md` + 新建 `items/todo-*.md`）呼叫 `publish -Paths` 時連續踩雷兩次：第一次只給單一路徑字串（未涵蓋第二個新檔），noise-guard 判定範圍外變更太多而拒絕；第二次改用 PowerShell 陣列 `-Paths @('path1','path2')`，直接被 `ParameterBindingArgumentTransformationException` 擋下（錯誤訊息大意「無法將型別 System.Object[] 轉換為型別 System.String」）——才意識到這個參數在型別宣告上就是單一 `String`，並非陣列。第三次改用**逗號分隔的單一字串**（`-Paths 'path1,path2'`）才成功。

**待辦動作**：在 `[[reference-synology-git-backend-tool]]`（或本專案既有「呼叫慣例與已知陷阱」段落）明確補一條：`-Paths` 多檔案時傳「逗號分隔的單一字串」，不是 PowerShell 陣列語法——與本檔案已大量記載的「`-Paths` 目錄前綴/巢狀子目錄/單檔多檔」三個維度陷阱屬同一參數的不同角度盲點，值得一併整理進同一段落，避免下次又重新試錯型別。

**disposition**：待評估（是否需要工具層加型別容錯，或純文件記錄即可，由後續處理本工具的人裁決）。

**Priority**：Low-Medium（純屬呼叫慣例陷阱，非阻斷性；`-Paths` 相關踩坑本檔案已記載多次，長期發生頻率可觀）。

### 待辦二：Bash 呼叫 `powershell.exe -NoProfile -Command "..."` 時，若字串內含 `$env:VAR`，必須用單引號包住整段 `-Command`，雙引號會被 Bash 自己先展開成空字串

**現象**：本次 session 需要從 Bash 呼叫 `powershell.exe -NoProfile -Command "... $env:USERPROFILE ..."` 執行 `install-commands.ps1 -Force`。用雙引號包住整段 `-Command` 字串時，Bash 在傳給 `powershell.exe` 之前，會把字串內的 `$env:USERPROFILE` 當成 Bash 自己的變數插值來解析——因為 Bash 殼層裡沒有名為 `env` 的變數，結果被展開成空字串，PowerShell 實際收到的是 `& "\...\install-commands.ps1"`（`$env:USERPROFILE` 整段消失只剩冒號後綴），報 `CommandNotFoundException`。改用單引號包住整段 `-Command`（`powershell.exe -NoProfile -Command '& "$env:USERPROFILE\...\install-commands.ps1" -Force'`）後，`$env:` 完整未經 Bash 展開、原封不動傳給 PowerShell，執行成功。

**待辦動作**：這是通用的 Bash→PowerShell 呼叫慣例（不限於本工具），但因與本檔案已大量記載的其他 Bash/PowerShell/MSYS 呼叫慣例陷阱（`MSYS_NO_PATHCONV`、巢狀 quoting 等）同屬「跨殼層呼叫踩坑」主題，一併記錄於此供交叉參考。建議評估是否要收斂進本專案既有「PowerShell/cmd 呼叫慣例規範化」待辦（見上方 2026-09-10 條目）一併處理，或單獨補一條「Bash 呼叫 `powershell -Command` 含 `$env:` 一律用單引號」的簡短提醒。

**disposition**：待評估（是否併入既有待辦或獨立記錄，由後續處理者裁決）。

**Priority**：Low（純屬呼叫慣例提醒，已有明確、簡單的迴避方式）。

**2026-09-14 第三次復現，已由使用者裁示嘗試用 script 端解決，非僅停留在待評估** ✅：
`C--AI-cowork` session（test-failure-attribution Contract 收尾期間）再次踩到同一個坑，
經 `/close-session-check` Intent 2 掃描浮現、使用者這次明確要求「嘗試用 script 端解決」。
根因排查後發現：問題不在「要不要記得包單引號」這條使用慣例本身，而在於
`powershell.exe -NoProfile -Command "& '<script>' ..."` 這個呼叫形狀，只要字串內
含 `$env:`，就永遠對 Bash 雙引號不安全——真正的修法是換一種呼叫形狀，讓 Bash 完全
不需要把 `$env:` 語法傳給 PowerShell 解析層。已實作：
`C:\ClaudeCode\work-script\synology-git-backend-call\sgb.sh`，改用
`powershell.exe -NoProfile -File <script> -Action ... <其他具名參數...>` 取代
`-Command "& ..."`，本機路徑一律由 Bash 自己的 `$USERPROFILE` 算出（不依賴
PowerShell 的 `$env:USERPROFILE`），內部已固定 `export MSYS_NO_PATHCONV=1` 與
`MSYS2_ARG_CONV_EXCL="*"`，並將 5 個 identity 參數（RemoteHost/Port/SshUser/
SshKey/RemoteRoot）內建預設值、可用同名環境變數覆蓋，呼叫時不需每次重複輸入
（此點附帶觸及但不等同解決 2026-09-12 條目「synology-agent-workspace skill 尚未包住
身分參數」那個待辦——這裡只是 work-script 層級的呼叫便利，不是把身分參數收斂進
`synology-agent-workspace.ps1` 本體，兩者不算重複）。已用 `read` action 實測驗證：
`sgb.sh read -RemotePath "..." -LocalFile "C:\...\foo.md"` 成功寫回本機並記錄 baseline
sha256（見本次 STATE.md 更新本身即由此 wrapper 讀取）。此 wrapper 是**新增的獨立
work-script 檔案，未修改 `synology-git-backend.ps1` 本體**，刻意避開直接改動
asset-set 治理下的 `03-skills/tools/synology-git-backend/` 資產本身（該類直接改動
需走 execute-item，非本次 close-session-check 收尾動作的授權範圍）。
**disposition 更新**：由「待評估」轉為「已在 work-script 層完成第一版修法，
待下次呼叫時實測是否穩定沿用，穩定後可評估是否收斂進本工具 SKILL.md 的建議呼叫方式」。

---

