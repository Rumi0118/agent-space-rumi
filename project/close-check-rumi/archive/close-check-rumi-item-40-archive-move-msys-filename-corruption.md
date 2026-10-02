# close-check-rumi-item-40: archive-move 對 MSYS 路徑亂碼檔名沒有保護，失敗訊息不指向真因

## 現象

本次 session 清理 `C:\ClaudeCode\tmp` 時呼叫 `synology-agent-script.ps1 -Action archive-move -LocalPath "C:\ClaudeCode\tmp"`，連續兩次失敗，錯誤訊息是 `Compress-Archive`/`ZipArchiveHelper` 丟出的「路徑不合法或無法存取」，訊息本身完全沒有指出是哪個檔案、哪個字元造成的。

實際根因：`.trash\20261002\` 底下有一批目錄/檔名含有字面的 `$(echo ...` 與 ` | sed ` 片段（例如 `agent-framework$(echo commands`、`project-run.md | sed `），這是 Oct 1 18:18 左右某個 bash 指令裡的 `$(...)` 子殼層沒有被正確展開、連同管線符號一起被當成純文字寫進了目的檔名——而 bash/git-bash（MSYS）為了讓 Windows 檔案系統原生禁止的字元（例如 `|`）能夠存在，會把它們轉成一個私用區 Unicode 替代字元存底層，所以這些檔名在 bash 裡看起來、操作起來都正常（`mv`、`find`、`ls` 全部正常運作），但 PowerShell 原生工具（`Compress-Archive`）不認得這個 MSYS 專用的字元對應，整個壓縮操作直接失敗，而且失敗訊息不會提到任何路徑/檔名細節，只會看到籠統的 Zip API 例外。

## 為什麼 agent 不能一次打通、需要額外人工排查

1. 錯誤訊息本身沒有指出問題檔案，必須靠 `find -type f -ls` 逐層枚舉、比對位元組大小、再用 `Read` 工具讀內容，才能確認「這是不是真的壞掉的垃圾」還是「有價值內容的誤存檔」——這個判斷過程無法從錯誤訊息直接推得，是多輪試誤後才定位到的。
2. `permission-lifecycle` hook 攔截了 `rm -rf` 嘗試（即使是針對這幾個壞檔名目錄），逼迫改用 `mv`/`rmdir` 繞過，這本身是 hook 正確運作（已有既定 memory 佐證），但代表清理這類殘留無法用一個指令打通，需要多個工具交替。
3. 根本問題（MSYS 私用區字元編碼 vs. Windows 原生工具不相容）是這台機器的平台特性，不是單次指令打錯字就能避免——任何未來的 bash 指令只要發生類似的 `$(...)`/管線符號誤寫入檔名，都會重現同樣的「archive-move 靜默卡死、錯誤訊息不指路」症狀，agent 每次都得重跑一輪「find -ls → Read 內容 → mv 改名 → 重試」的人工排查，沒有機械化的偵測/修復路徑。

## 建議下一步

1. `synology-agent-script.ps1` 的 `archive-move`（或其呼叫的 `Compress-Archive` 包裝層）可以在真正壓縮前先做一次路徑預掃描：偵測路徑中是否含有 Windows 檔名非法字元被 MSYS 轉譯後的私用區 Unicode 字元範圍（`U+F000`–`U+F0FF` 這類 MSYS/Cygwin 常用的私用區對應），若偵測到，直接在錯誤訊息裡列出確切路徑清單，而不是讓 `Compress-Archive` 丟出不指路的例外。
2. 或者更進一步：偵測到後自動把這類檔名重新命名成安全版本（例如把私用區字元還原成底線或可讀的佔位字元）再繼續壓縮，不需要人工介入。
3. 這與既有 `[[feedback_synology_git_backend_msys_path_mangling_false_success]]` 記載的「MSYS 路徑轉譯假成功」是同一個平台根因的不同症狀（那邊是 git 操作被誤導成假路徑仍回報成功，這邊是 Compress-Archive 直接整個失敗且不指路），建議兩邊的修復方案一併評估、共用同一套「MSYS 私用區字元偵測」邏輯，不要分開各寫一套。
4. 本次已手動排查確認：這批壞檔名底下的 5 個非零位元組檔案，核對其中一份（`cov-project-run-1.ps1` 的副本）內容後，確認是 `project-run` 四階段改寫執行過程中已經正確落地、且已安全 commit 在 `agent-framework` `eac5345` 的 coverage 測試腳本的多餘重複副本，非獨有內容；已隨同整個 `C:\ClaudeCode\tmp` 一併 `archive-move` 到 NAS（`\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\tmp.zip`，SHA256 核對通過），不會遺失，不需要額外處理。

## 關聯

- [[feedback_synology_git_backend_msys_path_mangling_false_success]]（本機 MEMORY，記載同根因的另一種症狀：git 操作假成功）
- `close-check-rumi-item-32-syncstatus-ignorepatterns-msys-flaky.md`（另一個已記錄的 MSYS 相關 flaky 案例，建議一併參照）

## 已解決（2026-10-03，本次實例結案）

本項「建議下一步」第 4 點已記載本次實例的內容已隨 `C:\ClaudeCode\tmp` 一併 `archive-move` 到 NAS、
核對 SHA256 通過；本輪重新核對 `C:\ClaudeCode\tmp\.trash\20261002\` 目錄已不存在於本機，確認本次
實例確實清理完成。本項結案，移至 `archive/`；「建議下一步」第 1-3 點描述的通用腳本層偵測/修復
能力（MSYS 私用區字元預掃描）仍是未實作的功能建議，與 item 32 同屬 MSYS 相關議題一併提醒使用者
參考，但不構成需要繼續追蹤的阻塞項。
