---
source: STATE.md
source_heading: "2026-09-08 新增待辦：`synology-git-backend.ps1 -Action remove` 只刪檔案、不清空目錄本身，需手動 `rmdir` 才算真的清乾淨"
original_date: 2026-09-08
status: done
---

## 2026-09-08 新增待辦：`synology-git-backend.ps1 -Action remove` 只刪檔案、不清空目錄本身，需手動 `rmdir` 才算真的清乾淨

**來源**：另一 session（建立/整併 `02-project/one-shot/` 兩個新專案）`/close` Intent 2 掃描，使用者指示記錄到本專案待辦。

**現象**：對一個一次性 one-shot 專案（只有一個 `README.md`）呼叫 `-Action remove -RemotePath '.../README.md'` 並 `publish` 後，git 追蹤層面確實已刪除該檔案（commit diff 顯示 `delete mode`），但遠端工作目錄底下該專案的資料夾本身（此時已空）並未被一併清掉——因為 git 本身不追蹤空目錄，`-Action remove` 也沒有額外偵測「刪完這個檔案後，父目錄是否變空、變空的話順手 `rmdir`」這一步。導致使用者事後用 `list`／實際瀏覽仍看到該資料夾路徑存在，回頭問「這個還沒刪除？」，多花一次來回才用 `ssh ... rmdir` 手動清掉空目錄確認乾淨。

**待評估的工具層根治方向**（本項僅記錄方向，尚未執行、也尚未裁示採用哪個，與上方 J1 系列同屬待後續整體評估項目）：
- 在 `-Action remove` 成功刪除檔案後，偵測該檔案原本所在的父目錄在遠端是否已變空，若空則一併對該目錄執行 `rmdir`（可能需要往上逐層檢查，避免刪完子目錄又留一層空的上層目錄）。
- 若整個「刪除一個 one-shot 專案」是常見情境，也可以評估是否要開一個專門的高階動作（例如 `-Action remove-project -RemotePath <dir>`），一次刪光整個目錄底下所有追蹤檔案並清掉空目錄，而不是要求呼叫方自己針對每個檔案分別呼叫 `remove` 再手動處理殘留空目錄。
- 屬於機械可改的工具行為（consolidate 優先於 memoize），本次不寫 MEMORY，待後續有人專門處理這支工具時一併評估。



## Contract（輕量 Tier 2，2026-10-07；與 write-silent-failure 項同批處理，backend v2.14.0）

- AC-1：`remove`／`remove-commit` 刪檔後，變空的父目錄鏈被清掉，且不越過 RemoteRoot、不動非空目錄、不動 `.git`。
- AC-2：版本升 v2.14.0（header、describe、SKILL.md），README/SKILL 記載。

## Plan / Execute / QA

採用待評估方向 1（刪後 `rmdir` 往上逐層）；方向 2（remove-project 高階動作）不做，目前無實際需求。
- RED：`tests/remove-prune-and-write-verify.tests.ps1` R1/R2 先失敗（空目錄鏈殘留）。
- GREEN：新增 `Remove-EmptyParentDirs`，`remove`／`remove-commit` 呼叫。R1/R2/R3 通過。
- AC-1 PASS（R1 鏈全清、R2 非空父目錄保留 h.txt、R3 RemoteRoot 與 .git 不被刪）。
- AC-2 PASS（check-version-and-publish-scope 通過）。
