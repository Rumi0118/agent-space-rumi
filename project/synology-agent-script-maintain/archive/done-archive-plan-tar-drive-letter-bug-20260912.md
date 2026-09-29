---
source: STATE.md
source_heading: "2026-09-12 新增待辦：`archive-plan` action 從 PowerShell 呼叫時，內建 tar 會誤判 Windows 磁碟機代號路徑為遠端主機語法"
original_date: 2026-09-12
status: done
---

## 2026-09-12 新增待辦：`archive-plan` action 從 PowerShell 呼叫時，內建 tar 會誤判 Windows 磁碟機代號路徑為遠端主機語法

**來源**：`C--ClaudeCode` session，`/project-run`（`wiki-todo-123-closeout` 收尾）執行 `archive-plan` 封存計畫檔時當場踩到，使用者指示記錄到本專案待辦。

**現象**：`synology-git-backend.ps1` 的 `archive-plan` action 內部呼叫 `& tar -czf $tempArchive -C $sourceDir $sourceName`，`$tempArchive`/`$sourceDir` 皆為 Windows 原生路徑（例如 `C:\Users\User\AppData\Local\Temp\...`）。從 PowerShell 直接呼叫時（無論是這個 action 內部呼叫，或手動在 PowerShell 裡執行同樣的 `tar -czf ... -C "C:\Users\..." ...`），Git for Windows 附帶的 MSYS `tar.exe`（`C:\Program Files\Git\usr\bin\tar.exe`，PowerShell 與 Bash 下 `Get-Command`/`which` 解析到的是同一顆執行檔）會把帶冒號的磁碟機路徑誤判成「遠端主機:路徑」的 rmt 遠端 tar 語法，直接失敗：
```
tar (child): Cannot connect to C: resolve failed
/usr/bin/tar: Child returned status 128
/usr/bin/tar: Error is not recoverable: exiting now
```
`archive-plan` 因此以 `tar failed (exit 2) packing <LocalFile>` 整個中止，尚未進到 SCP 上傳步驟。已實測確認：同一顆 `tar.exe`、同樣的 Windows 路徑參數，從 **Bash** 呼叫完全正常（不需要任何 `--force-local` 或路徑轉換），只有從 **PowerShell** 直接呼叫（包含這個 `.ps1` action 內部的呼叫方式）才會誤判——推測跟 MSYS runtime 對 argv 的路徑轉換行為只在從 MSYS/Bash 殼層啟動時才會生效有關，並非 tar 本身版本問題。

**目前繞過方式（已用於本次 `wiki-todo-123-closeout` 封存）**：不呼叫 `archive-plan`，改成手動重建同樣的三步驟：
1. 在 **Bash** 端執行 `tar -czf <archive>.tar.gz -C <sourceDir> <sourceName>`（等同 action 內部邏輯，但用 Bash 執行避開此 bug）。
2. 用 `scp -P <port> -i <key> <archive>.tar.gz <user>@<host>:<RemoteRoot>/08-archive/plans/<archive>.tar.gz` 手動上傳（等同 action 的 SCP 步驟）。
3. 其餘（remote 來源移除、`publish`）仍照常走 backend 既有 `remove`/`publish` action，不受此 bug 影響（這兩者不呼叫 tar）。

**待辦動作**：評估是否修正 `synology-git-backend.ps1` 本身的 `archive-plan`（以及未來任何呼叫 tar 的 action）——例如把傳給 tar 的路徑先轉成 MSYS 風格（`/c/Users/...`）再呼叫，或直接改用 `.NET` 的 `System.IO.Compression`（`System.IO.Compression.ZipFile`/手刻 gzip+tar stream）取代外部 `tar.exe`，徹底不依賴殼層差異。若評估後認為「只在文件記錄繞過法即可，不須改工具」，也需要在 `archive-plan` 的行內註解或 SKILL 文件補一句提醒，避免下次呼叫端又重新從頭偵錯這個 bug。

**disposition**：待評估（是否固化修工具本身或僅文件記錄，需 Six Dimensions 稽核裁決）。

**Priority**：Medium（`archive-plan` 是 `/close` intent-4 預設封存路徑的核心 action，目前在 PowerShell 呼叫情境下**完全無法使用**，等同功能性阻斷，不是單純效率優化；但已有簡單、已驗證有效的繞過法，短期不影響任務完成）。

**2026-09-16 第三次復發確認**：`C--ClaudeCode` session（`/project-run`，`todo-md-content-migration-closeout` 收尾）呼叫 `archive-plan` 封存 `07-plans/todo-md-content-migration-closeout/` 時再次踩到同一錯誤訊息（`tar (child): Cannot connect to C: resolve failed`），沿用上方記載的三步驟手動繞法成功完成封存，未再重新設計。本次由該 session 執行 `/close-session-check` Intent 2 掃描時查證發現本條目已存在（另有對應 wiki inbox 記錄 `00-SNQ-wiki-Rumi/inbox/wiki-inbox-20260915-synology-git-backend-paths-pitfalls.md`），故不新增獨立條目，僅在此記錄第三次復發事實——同一 disposition（待評估是否修工具本身）仍未有人排入實際執行，優先度可能應隨復發次數增加而提高。

**2026-09-19 第四次復發確認**：`C--ClaudeCode` session（`/project-run`，`sgb-readme-git-read-cjk-mojibake-caveat` 收尾封存）呼叫 `archive-plan` 封存 `07-plans/sgb-readme-git-read-cjk-mojibake-caveat/` 時第四次踩到同一錯誤訊息（`tar (child): Cannot connect to C: resolve failed`），沿用上方記載的三步驟手動繞法（Bash 端 `tar` 打包 → `write` 上傳 → `remove`+`publish` 收尾）成功完成封存。使用者本人在該次收尾對話中指示記錄到本專案待辦；查證後確認本條目自 2026-09-12 已存在且已記錄兩次復發，故同樣不新增獨立條目，僅在此累加第四次復發事實——四次復發皆用同一份手動繞法成功收尾，disposition／Priority 維持上方既有記載不變，但復發頻率已達每次呼叫 `archive-plan` 幾乎必中，值得納入下一輪 Six Dimensions 稽核時優先排入實際修復（例如上方建議的 MSYS 風格路徑轉換或改用 `.NET System.IO.Compression`）而非持續停留在「待評估」。

**2026-09-20 disposition：RESOLVED（`07-plans/archive-plan-tar-fix/` Contract，Plan QA Gate 第五輪 PASS 後執行）**：

**修復方式**：`archive-plan` action 內部呼叫改為 `& tar --force-local -czf $tempArchive -C $sourceDir $sourceName`（在既有呼叫上加一個 `--force-local` 旗標，非第一輪草案考慮過的 `Push-Location` 相對路徑改法）。三份實體副本皆已套用：
- `03-skills/tools/synology-git-backend/synology-git-backend.ps1`（governed，commit `80044372`）
- `06-utils/claude-tools/synology-git-backend.ps1`（governed，已於本 Contract 之前的 commit `0b53f69d`，2026-09-14 修復；本 Contract 僅核對一致，未重複修改）
- `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（本機 non-git-tracked runtime copy，直接 Edit，非 git commit；SHA256 before `5d6c83b9e58919b8dcf6b5e2e8515312c3de88eae6b3ac0f32e131ecbb0eb898` → after `4c62ef8bf67d1b11a2f6351d3934cb788fb3dae2a5c57f5d9f019bf5a360e4a7`，backup 檔 `synology-git-backend.ps1.bak-20260919T195852Z`）

**根因重述（精確版，取代本節上方 2026-09-12 原始條目的概略敘述）**：Git for Windows 內建 GNU tar 1.35（`C:\Program Files\Git\usr\bin\tar.exe`，PowerShell 與 Bash 下 `Get-Command`/`which` 解析到同一執行檔）在**輸出路徑**（`-czf` 參數本身，不是 `-C` 的來源目錄路徑）為帶磁碟機代號的 Windows 絕對路徑時，誤判為 GNU tar 的 `user@host:path` 遠端主機語法，因而報 `Cannot connect to C: resolve failed`。`--force-local` 明確告知 GNU tar「即使檔名含冒號也視為本機檔案」，直接解除此誤判，無需改路徑格式或改用 `.NET` 壓縮 API。

**消歧本節與本檔案其他歷史記錄的關係**（依 Contract 直接核實，避免與另一獨立案例混淆）：
- 本節（1850-1870 行，2026-09-12 新增待辦）記載的正是本次修復的同一個 `archive-plan`/tar bug，非需要消歧的對象。
- 真正需要消歧、容易被誤讀為同一案例的是以下兩處記載**另一個工具（已退休的 `script-steward.ps1`）、另一個時間點、另一顆 tar.exe 執行檔**的獨立已結案案例，與本次修復不構成矛盾：
  - **655-667 行（2026-09-04 記錄）**：`script-steward.ps1` 的 `Do-GitPushFiles`（`git-push-files` 功能）當年踩到外觀類似的磁碟機代號問題，根因是當時本機 tar.exe 為 **Windows 內建 bsdtar**（不支援 `--force-local`），修法改用 `cmd.exe /c "... > file"` 重導向；同段落另記載「額外交叉核對」——當時對 `archive-plan` 的同類呼叫做過一次測試，在**當時的環境**下沒有重現（`bsdtar 3.5.2`，disposition: accept）。此 disposition 已被本次結論取代（見下）。
  - **834-835 行**：另一份 Contract（CRLF 修法）的記錄，記載的是同一個 `script-steward.ps1`/bsdtar 歷史案例的另一處記載——834-835 為該案例被發現並修復的原始記錄，655-667 為後續複核確認記錄；兩處指同一已結案案例，先後關係為 834-835 在前、655-667 在後。
  - 上述兩處與本次修復的 `synology-git-backend.ps1` `archive-plan` action（使用 GNU tar 1.35，`--force-local` 確認有效，見下方 O4 實測數據）是不同工具、不同 tar.exe 執行檔的獨立案例。
- **一併收掉 616 行的待辦**（確認現在 PATH 上實際被呼叫到的 tar.exe 是哪個版本）：本次 QA 實測已直接確認 `(Get-Command tar).Source` = `C:\Program Files\Git\usr\bin\tar.exe`，版本 **GNU tar 1.35**（不是 655-667 行猜測的 bsdtar）。以加註方式標記 655-667 行「disposition: accept」的判斷已被本次結論取代：現狀應理解為「環境包含至少兩顆 tar.exe，PowerShell 下 `archive-plan` 實際呼叫到的是 GNU tar 1.35 而非 bsdtar，且已確認會重現此 bug」，取代舊有「這台機器目前沒有重現」的過時結論。
- 以加註方式標記 667 行「bsdtar 3.5.2 does NOT reproduce this bug」一句已被取代：該結論僅在「當時呼叫到 bsdtar」的前提下成立，目前實測確認 PATH 上實際呼叫到的是 GNU tar 1.35，此版本**會**重現本 bug（PowerShell 呼叫情境下），已於本次修復。
- 以加註方式標記 1859 行範圍限定：「已實測確認：同一顆 tar.exe……從 Bash 呼叫完全正常……並非 tar 本身版本問題」這句話成立的範圍僅限於**從 Bash 呼叫**的情境，不否定「PowerShell 呼叫情境下 `--force-local` 有效」——兩者不衝突：同一顆 GNU tar 1.35，從 Bash 呼叫時 MSYS runtime 的 argv 路徑轉換行為已生效、不需要 `--force-local`；從 PowerShell 直接呼叫（含 `archive-plan` action 內部呼叫）時該轉換不生效，才需要 `--force-local` 顯式告知 tar 不要嘗試解析冒號後綴。

**O4 實測結果摘要**：修復後對兩個獨立呼叫點做真實 `archive-plan` 呼叫驗證，皆成功、皆經直接 SSH 交叉驗證（`tar -tzf`/`tar -xzOf` 確認檔名與內容正確）、事後皆已清除：
1. 本機 runtime copy（`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`）對本機 scratch 檔案呼叫 `archive-plan`，無誤判錯誤。
2. 新下載的已修復 03-skills 副本（SHA256 `a37c832151c823566fdc1d15d12bd4799931edf5f7ad61c432ff7cbccdfdea13`，對應 commit `80044372`）對另一個 scratch 檔案呼叫 `archive-plan`，同樣無誤判錯誤。

**O5 補充**：static diff-scope 核對（`git show --stat 80044372` 確認 `.ps1`/`SKILL.md` diff 皆恰好落在預期範圍，無額外 hunk）與 runtime copy 上真實 `write`+`list` regression 呼叫（皆成功，經 SSH 核對內容後清除）均已完成，未發現既有功能回歸。

**周邊文件同步**：`03-skills/tools/synology-git-backend/README.md`（O7，修正過期第三部署點路徑記載）與 `06-utils/claude-tools/README.md`（O3 §2，修正「逐位元組一致」過度樂觀敘述）已於本 Contract 一併校正並發布（commit `50ccb084`），經直接 SSH 交叉驗證內容與 commit 皆真實落地。

四次復發（2026-09-12 原始、09-16、09-19 共三次追記）自本次起不再需要沿用手動繞法；後續若再次呼叫 `archive-plan` 遇到同一錯誤訊息，應視為新的回歸而非本已知案例的延續，需另立新記錄。

**2026-09-21 Product QA Gate 與 J-5 收尾封存記錄**：`07-plans/archive-plan-tar-fix/` Contract 的 Execute 階段完成後送交 Product QA Gate（agentId `a569a5d41c8b53bff`）審核，第一輪判定 FAIL（3 項 blocking：F31 `USER-PROMPT.md` 附加未揭露於 targets、F32 附加內容小節標題版本號與實際落地不符、F33 O4 governed canonical copy 呼叫點缺完整終端輸出證據；2 項 non-blocking：F34 diff 誤植 `+6/-1`、F35 Commit ordering 提及 SKILL.md 於 C4 但實際落在 C2）；依 J-8/J-9 全部重做（非修補），重做結果發布為 commit `dffcb61b`（含 F32 修正的獨立 append-only 更正 commit `7233c06c`），重新送審後第二輪判定 **PASS**（QA 對 F31-F35 五項逐一獨立取證核實，零新增事實錯誤、零範圍外溢）。J-5 收尾封存隨即執行：Plan 文件本體透過**本次修復後的 `archive-plan` action 直接呼叫**（此為該 action 修復後的首次正式生產使用）封存為 `08-archive/plans/archive-plan-tar-fix-archived-20260921.tar.gz`，`07-plans/archive-plan-tar-fix/` 來源目錄清除，兩項變更合併發布為 commit `564f09ae`；本機 runtime copy 的 `.bak-20260919T195852Z` 備份檔已依 O2 保留政策刪除。至此本待辦（含四次復發追記）全部收斂完成，無殘留事項。

---

