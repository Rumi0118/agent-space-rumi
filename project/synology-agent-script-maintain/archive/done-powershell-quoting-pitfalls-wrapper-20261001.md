## 2026-10-02 補充：第三種陷阱——MSYS 路徑轉譯導致 synology-git-backend.ps1 假成功

來源：`/close-check-rumi` 本輪執行中，發布 `synology-git-backend-canonical-path-correction`
wiki 筆記時實測踩到（見同主題 `00-SNQ-wiki/inbox/session-20261002-001900-synology-git-backend-canonical-path-correction.md`
與對應 MEMORY 更正 `reference-asset-storage-path-synology-git-backend-script`）。

### 現象

透過 git-bash 呼叫 `synology-git-backend.ps1`（canonical 路徑，`skills/` 底下）時，若未設定
`MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'`，MSYS 會把 `-RemoteRoot` 這類 POSIX 風格參數
（例：`/home/jenkins/agent-workspace`）靜默轉譯成 Windows 路徑並前綴 git-bash 安裝根目錄
（變成 `C:/Program Files/Git/home/jenkins/agent-workspace`）——`write` 動作在這種情況下仍回報
`OK write`，但實際完全沒有寫到真正的遠端路徑，是一個假成功，只有後續 `status`/`publish`
或改用原生 `ssh` 交叉驗證才會暴露。

更麻煩的是：設定 `MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'` 同時會讓 PowerShell 自己吃不到
`-File` 參數的 POSIX 風格路徑（例：`/c/Users/User/.claude/skills/.../synology-git-backend.ps1`）
——必須同時把 `-File` 參數本身也改成 Windows 風格路徑（`C:/Users/User/...`），兩個條件缺一
都會出錯或假成功。假成功發生後，因為已經在本機留下 stale 的 `.basehash` sidecar，下一次重試
`write`（即使參數已修正）會被 baseline-guard 以「sidecar exists but remote file is gone」拒絕
（exit code 2），需要先手動刪除本機該 stale sidecar 檔案（而非直接加強制覆寫參數——那個參數會
被 `permission-lifecycle` hook 攔下、要求使用者當下在對話中親自打字授權，在本 command「使用者
不會回覆」的前提下無法使用）才能重新成功寫入。

### 為什麼是「LLM-free 固定動作」

三個條件（① 設環境變數、②`-File` 必須是 Windows 風格路徑、③假成功後靠刪 stale sidecar 而非
強制覆寫參數復原）都是機械、確定性規則，不需要每次臨時判斷對錯——可以收斂成固定呼叫慣例：
一律用 Windows 風格 `-File` 路徑＋這兩個環境變數，並在任何疑似假成功（例如 `write` 後
`status`/`publish` 結果與預期不符）時，第一步用原生 `ssh` 直接核對遠端檔案是否真的存在，
而不是信任 wrapper 自己回報的 exit code/文字。

### 建議下一步

- 與本檔前一則（2026-10-01）「兩種常見 quoting 陷阱」同屬「呼叫 synology-git-backend.ps1 的
  已知陷阱」主題，建議收斂進同一份文件化慣例（例如 `synology-git-backend` 自己 README 的
  「呼叫慣例與已知陷阱」章節），或納入同一支未來可能設計的 wrapper script，不需要另開新主題。
  人工確認優先序與落地形式時可一併處理，本項僅記錄現象本身。

## 2026-10-02 補充：第四種陷阱——同一 MSYS 私用區編碼也會讓 `Compress-Archive` 原生工具整個失敗

來源：`/close-check-rumi-rumi` 本輪執行中，清理 `C:\ClaudeCode\tmp` 時實測踩到；詳細現象與排查
過程見 `agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-40-archive-move-msys-filename-corruption.md`。

### 現象（與上一則「假成功」不同，這次是整個操作直接失敗，且失敗訊息不指路）

這次的觸發源不是呼叫 `synology-git-backend.ps1` 本身，而是**更早一個獨立 bash 指令**（疑似某個
`$(echo ... | sed ...)` 子殼層沒被正確展開）把字面文字（含 `$(echo`、管線符號、`sed`）寫進了
目的檔名——MSYS 為了讓 Windows 原生禁止的字元（例如 `|`）能存在於檔案系統，會把它們轉成私用區
Unicode 替代字元存底層。這類檔名在 bash 裡（`mv`/`find`/`ls`）操作完全正常，但呼叫
`synology-agent-script.ps1 -Action archive-move`（底層用 `Compress-Archive`）壓縮含這類檔名的
目錄樹時，`Compress-Archive`/`ZipArchiveHelper` 不認得這個私用區字元對應，直接丟出不指路的
Zip API 例外（只說路徑不合法，不列出是哪個檔案），需要人工用 `find -type f -ls` 逐層枚舉、比對
位元組大小才能定位。

### 為什麼是「LLM-free 固定動作」

這是同一個 MSYS 私用區字元編碼平台特性的另一種症狀（上一則是 git 寫入假成功，這則是壓縮工具
直接失敗），可用同一套機械偵測邏輯處理：在任何呼叫原生 Windows 工具（`Compress-Archive`、或
其他非 MSYS-aware 的 .NET/PowerShell API）處理一個目錄樹之前，先做一次路徑預掃描，偵測檔名是否
含 MSYS/Cygwin 常用私用區 Unicode 範圍（`U+F000`–`U+F0FF`）字元；偵測到就先列出確切路徑（而非
讓下游工具丟出不指路的例外），或自動重新命名後再繼續，不需要每次臨時人工排查。

### 建議下一步

- 與本檔前三則同屬「MSYS 私用區字元編碼在不同下游工具上的不同症狀」同一根因家族，建議收斂進
  同一份文件化慣例或同一支偵測邏輯，不要分開各寫一套；`synology-agent-script.ps1` 的
  `archive-move`（或其呼叫的壓縮層）是下一個需要補這道預掃描的具體位置。

## 2026-10-02 補充：第五種陷阱——bash 管線把 JSON 餵進 PowerShell `$_` pipeline 會被 bash 先吃掉

來源：`/close-check-rumi` 本輪執行中，為了列舉 `install-items.json` 的 16 個 item id 逐一呼叫
`deploy-item.ps1 -Op check` 時實測踩到。

### 現象（與前四則不同根因——這次是 bash 管線語法本身，不是路徑/陣列/編碼問題）

嘗試用 `cat install-items.json | powershell -NoProfile -Command "$json = $input | Out-String |
ConvertFrom-Json; $json | ForEach-Object { $_.id }"`，意圖讓 PowerShell 端用
`ConvertFrom-Json` 解析從 bash 管線餵入的 JSON，再用 `ForEach-Object { $_.id }` 取出每個
item 的 id。結果 bash 在把整段 `-Command` payload 當雙引號字串展開時，把字串內的 `$_`（以及
`$json`）當成 bash 自己的變數展開（展開成空字串），PowerShell 收到的已經是殘缺指令，丟出
`ParserError: EmptyPipeElement`，錯誤訊息裡還混進一個看起來無關的 `unsetenv.id` 殘片（兩層
展開疊加後的亂碼化 token，不易第一時間判斷根因）。

### 為什麼是「LLM-free 固定動作」

這類錯誤的機械判準很明確：**任何要靠 bash 管線把資料餵進一段 PowerShell `-Command` payload、
且該 payload 內用到 `$_`、`$json`、`$input` 等會被 bash 字串展開規則觸碰到的變數語法時**，
一律不要用這種「bash pipe + 內嵌 PowerShell pipeline 運算式」的寫法，改用下列兩種機械替代
方案之一，不需要每次臨時除錯：

1. 先用 `Read`／`cat` 取得 JSON 的實際內容（讓呼叫端，例如 LLM 自己或呼叫腳本，直接看到
   明文資料），把需要的值轉成一個純字面、不含特殊字元的 bash 變數或迴圈清單，再用
   `powershell -NoProfile -File <script> -ItemId "$id"` 逐一呼叫，只把 `$id` 當成普通
   bash 迴圈變數傳進具名參數，完全不在 bash 字串裡嵌入任何 PowerShell pipeline 語法。
2. 若必須在 PowerShell 端解析 JSON，把運算式寫成獨立 `.ps1` 檔案（避免任何一層字串化傳遞），
   用 `-File` 呼叫該檔案，並用檔案自身的 `$args`/具名參數接收輸入路徑，而不是用 `-Command`
   內嵌整段運算式。

兩種替代方案都迴避了「bash 字串展開規則先吃掉 PowerShell 特殊變數語法」這個根因，不需要每次
臨時判斷哪個符號會被哪一層吃掉。

### 建議下一步

- 與本檔前四則同屬「bash 呼叫 PowerShell 時兩層語言的語法邊界沒有清楚切開」同一問題家族，
  建議收斂進同一份文件化慣例（`synology-git-backend` README 的「呼叫慣例與已知陷阱」章節，
  或未來的 wrapper script），不需要另開新主題；若裁示採文件化慣例路線，本則可直接追加為該
  章節的第五個條目。

## 2026-10-04 補充：第六種陷阱——外層改用雙引號包 `-Command` 時，陣列字面值其實不會被 bash 誤判

來源：`/close-check-rumi` 本輪執行 Step 4（`space-verify` 的 sync-status 同步層檢查）時實測；
已同步記錄一份獨立 wiki 筆記（`00-SNQ-wiki/inbox/session-20261004-202104-powershell-array-param-bash-quoting.md`，
commit `ecfc63c`，agent-workspace repo）。

### 現象（補充第一則「陣列字面值」陷阱的修法範圍，而非新根因）

第一則記錄的症狀是「`-Command` 內嵌陣列字面值 `@('a','b','c')`，若整段 payload 被外層 bash
雙引號包住，bash 會把括號誤判為 shell 語法而出錯」，當時給的建議修法是「整段 `-Command`
payload 一律改用 bash **單引號**包住」。本次實測發現：真正會踩雷的寫法其實是
`powershell -NoProfile -File "<script>" -IgnorePatterns @('a','b')`——用 `-File` 直接展開
陣列參數，此時 `@(` 完全不在任何引號保護內，bash 在呼叫 `powershell.exe` 之前就先用自己的
語法解析這個裸露的 `@(`，直接報 `unexpected token '('`，腳本連啟動都沒啟動。

改成 `powershell -NoProfile -Command "& '<script>' -IgnorePatterns @('a','b','c')"`——把整個
陣列字面值（連同 `& '<script>'` 呼叫本身）包進**雙引號**的 `-Command` 字串——實測是可以成功
執行的：bash 對雙引號字串只解析一層（`(` `)` 在 bash 雙引號內本來就不是特殊字元，只有在
**無引號**或單引號外的上下文才會被當 subshell 語法），陣列字面值本身原封不動留給
`powershell.exe` 自己解析。也就是說，只要陣列字面值整個被包進某一種引號（雙引號或單引號皆可）
裡、不要用 `-File` + 直接展開參數的寫法，就不會踩雷；第一則建議的「一定要用單引號」可能是
因為當時的案例同時還需要避免 `$env:` 類變數被 bash 展開（見第二則），才傾向單引號，不代表
雙引號本身不安全。

### 為什麼是「LLM-free 固定動作」

跟前五則同屬「bash 呼叫 PowerShell 時兩層語言的語法邊界沒有清楚切開」問題家族的同一具體症狀
（`-File` + 直接展開複合型別參數），機械判準明確：任何要從 Bash 呼叫帶陣列/雜湊等複合型別
參數的 PowerShell 腳本，一律改用 `powershell -NoProfile -Command "& '<script>' ...完整參數
含陣列字面值..."`（雙引號或單引號包住整段皆可，但不可用 `-File` 直接展開複合型別參數），
不需要每次臨時判斷。

### 建議下一步

- 與本檔前五則同屬同一問題家族，建議收斂進同一份文件化慣例（`synology-git-backend` README
  的「呼叫慣例與已知陷阱」章節，或未來的 wrapper script）；若裁示採文件化慣例路線，本則可
  直接追加為該章節條目，並順便澄清第一則「必須單引號」的描述其實可放寬為「雙引號或單引號
  包住整段皆可，重點是不要用 `-File` 直接展開」。

## 2026-10-06 補充：第七種陷阱——Bash 工具擷取 PowerShell 含 CJK 字元的 stdout 會變亂碼（純顯示層，非資料損毀）

來源：`/close-check-rumi` item 66 執行中，呼叫 `project-run` 的 `check-references.ps1`
（`-Paths "commands/close-check-rumi.md"`）核對關聯檔案時實測踩到。

### 現象（與前六則不同根因——這次是終端輸出編碼層，不是呼叫語法或路徑問題）

`check-references.ps1` 正確執行且回報了唯一一筆關聯（`project/close-check-rumi/README.md`
裡一行含中文的描述文字），但透過 Bash 工具擷取該 PowerShell 腳本的 stdout 時，中文部分被
顯示成亂碼位元組（類似 `\xE4\xB8\xAD` 這類沒有被正確重新解碼的 UTF-8 bytes 序列）。直接用
`Read` 工具重新讀取同一份來源檔案（`README.md`）即可看到正確的中文，證實這不是腳本輸出錯誤
或資料遺失，純粹是 Bash 工具這一層擷取/轉發 PowerShell 子行程 stdout 時的字元編碼轉換問題。

### 為什麼是「LLM-free 固定動作」

機械判準明確：任何 PowerShell 腳本的 stdout 若預期包含非 ASCII（CJK）字元，且需要讓 LLM
直接讀懂內容（而非只看 exit code／英文訊息），一律不要只信任 Bash 工具擷取到的那份文字；
改用以下兩種機械替代方案之一：
1. 讓腳本改寫入檔案（`Out-File -Encoding utf8`），再用 `Read` 工具讀取該檔案（`Read` 工具
   已確認能正確還原 CJK，見本次實測）。
2. 若只需確認「有沒有關聯」而非逐字閱讀內容，可用該輸出的英文/路徑部分（檔名本身是 ASCII）
   做初步判斷，實際語意核對時直接 `Read` 來源檔案本身，不依賴 PowerShell 轉發的那份文字。

### 建議下一步

- 與本檔前六則同屬「Bash 工具與 PowerShell 兩層語言/編碼邊界」同一問題家族的新症狀面向
  （這次是輸出方向而非輸入/呼叫方向），建議收斂進同一份文件化慣例或未來 wrapper script，
  一併記錄「輸出端一律重導向檔案＋用 Read 工具核對」這個機械替代規則。


## 結案備註（2026-10-07）

MSYS 路徑轉譯部分已由 synology-git-backend v2.13.1 的 `Resolve-RemoteRoot` 解決（見 archive/done-backlog-msys-no-pathconv-unsolved/item.md）；經使用者裁示本項隨之結案。
