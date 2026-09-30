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


---

## 2026-09-30 第四次復發：`/close-check-rumi` framework-verify/space-verify 執行過程

**情境**：`C--ClaudeCode` session 執行 `/close-check-rumi` 步驟 3（`/framework-verify`）與步驟 4
（`/space-verify`）時，需要迴圈呼叫 manifest 內每個項目的 `deploy-item.ps1 -Op check`。三次嘗試
用 Bash 包一行 `powershell -Command "..."`（含 `foreach` 迴圈與 `$($i.id)` 巢狀插值）都因 Bash／
PowerShell 雙重轉義層互相干擾而失敗（不是 `$env:` 剝除，是 `$(...)` 插值語法被巢狀 quoting 破壞），
最終三次都改用本待辦已記載的 workaround——寫成暫存 `.ps1` 檔（`tmp-framework-check.ps1`、
`tmp-space-verify.ps1`、`tmp-space-check-items.ps1`）用 `-File` 呼叫、跑完立刻 `rm -f` 刪除。

**與既有記錄的關係**：不是新現象，是本待辦「一次性 driver 呼叫模式」的第四次具體復發實例（前三次
見 2026-09-11 原始記錄與 `todo-bash-powershell-escaping-20260910.md` 的 2026-09-29 復發記錄）。
本次額外確認：即使問題根源不是 `$env:` 展開（那份待辦記載的成因），而是迴圈內 `$(...)` 插值語法
本身，同一個「寫暫存 `.ps1` 檔＋`-File` 呼叫」workaround 依然是唯一穩定解法——佐證這個 wrapper
script 固化candidate 的涵蓋範圍應該包含「帶迴圈/插值邏輯」的呼叫形狀，不能只設計成單一 action
的簡單透傳。

**Priority**：維持 Low-Medium 不變（純效率優化，非事故性缺陷），但復發次數累計達四次，建議下次
處理本待辦時把此列入 Six Dimensions 稽核的頻率佐證。
