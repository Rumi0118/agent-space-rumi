# item 32：sync-status.ps1 透過 git-bash 呼叫時同組參數出現 UNREACHABLE/DIRTY 不一致結果

> 遷移自 `agent-workspace/asset-maintain/close-check-rumi/items/todo-syncstatus-ignorepatterns-msys-flaky-20261001.md`（記錄日期 2026-10-01，含 2026-10-01 補充），依 [[close-check-rumi-item-19-todo-storage-location-split]] 使用者裁示「待辦記錄只保留本專案這一個位置」搬遷至此，內容逐字保留、未摘要簡化。

## 現象

本次 session 執行 `/space-verify` 時，透過 git-bash 以
`powershell -File script/sync-status.ps1 -ClonePath <path> -IgnorePatterns <array>` 呼叫
`agent-framework/skills/framework-lifecycle/script/sync-status.ps1`，兩次參數組合幾乎相同的呼叫
分別回報 `UNREACHABLE` 與 `DIRTY` 兩種不同結果，但對應的真實倉庫狀態應該只有一種（事後用
`git status --porcelain`／`git fetch` + `rev-list --left-right --count` 直接查證為 `DIRTY`）。
懷疑與 MSYS/bash 把陣列型參數（`-IgnorePatterns`）或路徑字串傳給 `-File` 呼叫時的解析不穩定有
關——同一組邏輯輸入，不同次呼叫的 shell 層轉譯結果不一致，導致腳本內部拿到的實際參數值不同。

此外，目前 `C:\Users\User\.claude\plans\conflict-lexical-stonebraker.md` 已有一份完整 plan，要把
`agent-space-rumi/install/script/sync-status.ps1`（複製品）與
`agent-framework/skills/framework-lifecycle/script/sync-status.ps1`（共用版）合併成單一份邏輯，
並把現有「不同步」判斷拆成 `OUT_OF_DATE`/`LOCAL_AHEAD`/`DIVERGED` 三種狀態、新增
`-IgnorePatterns` 參數。這份 plan 本身要處理的是「重複邏輯」與「落後/領先/分歧三態判斷」，並未
涵蓋本則記錄的「git-bash 呼叫 `-File` 時參數解析不穩定」這個獨立缺口——該 plan 完成後，若仍透過
git-bash 呼叫同一份合併後腳本，這個不穩定風險預期依然存在。

## 為什麼 agent 不能直接處理

這是呼叫層（git-bash → `powershell -File` 的參數轉譯）在特定環境下的不穩定行為，不是腳本邏輯
錯誤，也不是單次可重現的穩定 bug——需要專門設計重現步驟（例如固定迴圈呼叫比對輸出分佈）才能定位
是 MSYS 路徑轉譯、陣列參數序列化、還是其他環節的問題，超出本次 `/close-check-rumi` 執行範圍，也
不應該在不確定根因的情況下順手改動共用腳本的呼叫方式。

## 建議下一步

1. 先確認是否只在「git-bash 呼叫 PowerShell script 並帶陣列參數」這個組合下才出現，或者是否與前述
   plan 中提到的「同一倉庫多 session 並發讀取」等其他因素混雜；可以寫一支小型重現腳本連續呼叫 N
   次同一組參數觀察結果分佈。
2. 若判定與陣列參數序列化有關，可考慮把 `-IgnorePatterns` 改成逗號分隔字串由腳本內部 `-split`，
   或改用設定檔，避開經 bash 轉譯的陣列語法。
3. 不建議在根因未定位前，單靠「之後改用先 `git status --porcelain`/`fetch`+`rev-list` 直接查證、
   不要單靠一次腳本呼叫結果下結論」這種繞過方式長期沿用——這只是暫時的人工交叉驗證，不是修正。
4. 與 `C:\Users\User\.claude\plans\conflict-lexical-stonebraker.md` 的執行排在一起考慮：該 plan
   動到同一支共用腳本，若要修呼叫層穩定性，建議在同一次改動視窗內一併處理，避免兩次分別改動互相
   踩線。

## 補充（來自本機暫存草稿 `todo-sync-status-ignorepatterns-flaky.md`，已核對後整併、原檔刪除）

先前（2026-09-30）已有一次更精確的重現記錄，關鍵縮小點：**拿掉 `-IgnorePatterns` 只留其餘參數的
同一組 `-File` 呼叫是穩定的**，只有加上 `-IgnorePatterns` 這個 `string[]` 陣列參數後才出現
`UNREACHABLE`/`DIRTY` 不一致。這把懷疑範圍從「路徑轉譯」進一步縮小到「陣列型參數本身的傳遞」。

另需與既有 `todo-msys-arg-conv-excl-wildcard.md`（`synology-git-backend.ps1` 呼叫時
`MSYS2_ARG_CONV_EXCL="*"` 排除過寬、連本地路徑都被誤保留成未轉換 POSIX 形式）區分：本項呼叫的是
另一支腳本（`sync-status.ps1`），且**沒有**設定 `MSYS2_ARG_CONV_EXCL`/`MSYS_NO_PATHCONV`，純粹是
`-File` 呼叫加上陣列參數時解析不穩定，觸發條件與懷疑根因方向不同，先分開記錄，之後若查出是同一
根因再合併。

縮小範圍的具體下一步（取代原建議第 1 點）：先確認拿掉 `-IgnorePatterns` 是否仍穩定（已確認是），
再把陣列元素數量從多個減到一個，觀察是否仍不穩定，藉此判斷是「陣列本身」還是「陣列元素數量」造成
的問題。

## 補充（2026-10-03，重新執行 `/close-check-rumi` 核對）

重新核對：`C:\Users\User\.claude\plans\conflict-lexical-stonebraker.md` 已不存在；該 plan 要處理的
「`sync-status.ps1` 落後/領先/分歧三態判斷」重構已實際落地（`agent-framework` 歷史可見
`aab061e`/`a6b80f3`/`73047f4` 等 commit），目前共用版 `script/sync-status.ps1` 已在使用三態分類
（`OUT_OF_DATE`/`LOCAL_AHEAD`/`DIVERGED`，見 [[close-check-rumi-item-51-agent-space-rumi-diverged-real-conflict]]
記錄的 `git-sync-status` 實際輸出即含 `"classification":"DIVERGED"`）。「建議下一步」第 4 點
（與該 plan 排在同一次改動視窗內一併處理）因此已成過去式，不需要再等待或協調排程。

但本項核心懷疑（`-IgnorePatterns` 這個 `string[]` 陣列參數透過 git-bash `-File` 呼叫時解析不穩定）
本身尚未驗證或修正——重新核對 `script/sync-status.ps1` 原始碼，`-IgnorePatterns` 參數仍宣告為
`[string[]]$IgnorePatterns = @()`，未改為逗號分隔字串或設定檔等替代寫法（建議下一步第 2 點尚未
採納）。本項維持在 `items/`，待有人實際執行建議下一步第 1-2 點的重現/修正工作。

## 2026-10-04 已封存（使用者裁示：不值得花力氣處理）

使用者認為這個底層參數解析排查太瑣碎，裁示不處理，直接封存。往後若透過 git-bash 呼叫
`sync-status.ps1` 時再遇到 `-IgnorePatterns` 相關的不一致結果，沿用本項既有的暫時應對方式
（不單靠一次腳本呼叫結果下結論，改用 `git status --porcelain`/`fetch`+`rev-list` 直接查證），
不需要重新開項目討論根因。移至 `archive/`。
