---
source: STATE.md
source_heading: "2026-09-10 新增待辦：「補待辦」五步序列建議固化成 script-steward.ps1 新 verb"
original_date: 2026-09-10
status: todo
---

## 2026-09-10 新增待辦：「補待辦」五步序列建議固化成 script-steward.ps1 新 verb

**背景**：`/close` 收尾檢查時發現，本次會話（確認 synology git 版本→追查 hook 缺漏→補寫三筆
待辦：0f667ca、f4e43bc、44bac7d）重複出現同一個五步操作序列：

1. `synology-git-backend.ps1 -Action read`（讀遠端 md，取得 baseline sidecar）
2. 本機用 `cat >>` 之類方式 append 新段落到讀回來的檔案
3. `synology-git-backend.ps1 -Action write`（寫回，靠 baseline 比對防止覆蓋別人並行修改）
4. `synology-git-backend.ps1 -Action publish -Message '...'`（commit + pull --rebase + push）
5. `git -C claude-skills pull --ff-only`（本機 clone 同步最新 commit）

三次都是手動逐步組 PowerShell 呼叫，且步驟 1→3 之間如果遇到並行寫入衝突（本次會話中曾發生過
一次 baseline sha256 mismatch），還要再手動重讀一次刷新 baseline。

**建議**：評估在 `script-steward.ps1` 新增一個 verb（暫定 `todo-append`），簽名類似：

```
script-steward.ps1 todo-append -RemotePath <遠端md路徑> -Text <要附加的內容或本機檔路徑> -Message <commit訊息>
```

內部包 read → append → write（baseline 衝突自動重讀一次再重試）→ publish → 本機
`git -C claude-skells pull --ff-only`（同步機器層面差異，可視需要跳過）一次做完，讓「補一筆
待辦到某個 STATE.md / items/todo-*.md」這類高頻操作不用每次手動組 5 段呼叫。

**判斷路徑**：這是重複工具呼叫形狀的固化候選，應走 `delegation-enhance` 做 Six Dimensions 稽核
（頻率、變異度、風險、現有覆蓋、ROI 等），確認值得固化後再走 `delegation-maintenance` 實際新增
verb，不要跳過稽核直接寫死。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但此類「補待辦」操作本身就是這幾個
asset-maintain 專案的高頻日常動作，固化後長期省下的 token/步驟量可觀）

**來源**：2026-09-10 `/close` 收尾檢查（Intent 2：token-saving opportunities）

---

