---
source: STATE.md
source_heading: "2026-09-11 新增待辦：`.ps1` 一次性 driver 呼叫模式建議固化成可重用 wrapper script"
original_date: 2026-09-11
status: todo
---

## 2026-09-11 新增待辦：`.ps1` 一次性 driver 呼叫模式建議固化成可重用 wrapper script

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：本 session（含壓縮前）反覆出現「Write 一支 `.ps1` driver → Bash 執行 → 用完 `rm -f` 刪除」的一次性腳本模式（例如 `_sgb_land.ps1`、`_sgb_land2.ps1`、`_sgb_rename_done.ps1` 等），每次都要重新手打 `$backend` 變數與連線識別骨架（`RemoteHost`/`Port`/`SshUser`/`SshKey`/`RemoteRoot` 五個參數），再組出實際的 action 呼叫。

**建議方向**：在 `synology-git-backend` 底下固化一支可重用 wrapper script（例如 `script/run-action.ps1`），簽名類似：

```
script/run-action.ps1 -Action <action名稱> [-RemotePath ...] [-LocalFile ...] [-Paths ...] [其餘既有參數原樣透傳]
```

內部把連線識別骨架（`RemoteHost`/`Port`/`SshUser`/`SshKey`/`RemoteRoot`）寫死或讀取本機一份 identity 設定檔，呼叫端只需傳 action 名稱與該 action 特有參數，不必每次重新手打五個連線參數；取代每次現場寫一支一次性 driver 再刪除的模式。

**判斷路徑**：這是重複工具呼叫形狀的固化候選，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再走 `delegation-maintenance` 實際新增，不要跳過稽核直接寫死。

**disposition**：待評估（是否固化需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但「補一次性 driver script」這個動作本身在 `synology-git-backend` 相關操作中出現頻率高，固化後長期省下的 token/步驟量可觀）。

---

