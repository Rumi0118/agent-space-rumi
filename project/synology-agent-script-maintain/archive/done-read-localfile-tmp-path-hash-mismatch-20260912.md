---
source: STATE.md
source_heading: "2026-09-12 新增待辦：`synology-git-backend.ps1 -Action read -LocalFile` 給 Bash 風格 `/tmp/...` 路徑時，`scp` 靠 msys 轉譯成功下載、但 PowerShell 原生雜湊計算認不得同一路徑，導致 basehash sidecar 沒寫入、後續 `write` 才報出誤導性的「no baseline recorded」 ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）"
original_date: 2026-09-12
status: done
---

## 2026-09-12 新增待辦：`synology-git-backend.ps1 -Action read -LocalFile` 給 Bash 風格 `/tmp/...` 路徑時，`scp` 靠 msys 轉譯成功下載、但 PowerShell 原生雜湊計算認不得同一路徑，導致 basehash sidecar 沒寫入、後續 `write` 才報出誤導性的「no baseline recorded」 ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）

**來源**：`C--ClaudeCode` session（`close-step-maintain` 專案 README.md/STATE.md 治理更新任務執行過程），`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案待辦，而非直接修改 `synology-git-backend` 的 SKILL.md。

**現象**：從 Bash 呼叫 `synology-git-backend.ps1 -Action read -LocalFile <path>` 時，第一次把 `-LocalFile` 給了 Bash 風格路徑（`/tmp/close-step-maintain/README.md`）：
1. `scp` 這一段透過 Git Bash 的 msys 自動路徑轉譯成功，實際檔案確實下載到對應的 Windows 實體路徑（例如 `C:\Users\Synology\AppData\Local\Temp\close-step-maintain\README.md`）。
2. 但腳本自己的 `Get-LocalFileHash` 函式（`Test-Path` + `[System.IO.File]::ReadAllBytes`）是原生 PowerShell 執行，無法解析同一個 `/tmp/...` 字串，回傳 `$null`，腳本因此拋出 `Downloaded $LocalFile but hash computation returned empty`（非零結束碼）。
3. 關鍵是：這個失敗模式下，`.basehash` sidecar 檔案完全沒有被寫入——即使實際內容檔案已經成功下載到磁碟。
4. 這會讓後續對同一份檔案呼叫 `-Action write` 時，噴出一個看似無關的誤導性錯誤：「no baseline recorded for <path>」，讓人誤以為是別的原因，多花一次重新 `read` 才排除。

**與既有記錄的關係（近親但不同的坑）**：本檔案 line 1478-1490（2026-09-09，「Write 工具與 Bash 對同一個 `/tmp/...` 路徑解析不一致」）記錄的是 **`Write` 工具**產生的暫存檔在兩種殼層下對應到不同實體目錄（`C:\tmp\...` vs Git Bash 的 msys `/tmp` 映射）；本次是不同角度的坑——**同一個** `/tmp/...` 字串在 **`scp`（msys 轉譯有效）** 與 **PowerShell 原生檔案 API（無法解析）** 兩者之間表現不一致，前者靜默成功、後者靜默失敗且不留 sidecar，屬於「同一參數值對呼叫鏈中不同執行環境有效性不同」的新變體，非重複記錄。

**修法（本輪已驗證有效）**：一律用 `cygpath -w <bash風格路徑>` 先轉成原生 Windows 路徑，再把該 Windows 路徑傳給 `-LocalFile`，不要直接把 Bash 的 `/tmp/...` 字串傳給這個參數。

**待辦動作**：評估是否要把這條 caveat consolidate 進 `[[synology-git-backend]]` SKILL.md 的「呼叫慣例與已知陷阱」段落，補一句：`-LocalFile` 一律用原生 Windows 路徑（例如先 `cygpath -w` 轉換），不要用 Bash 的 `/tmp/...` 寫法；也可評估工具層根治方向（例如 `Get-LocalFileHash` 內部偵測到類 POSIX 路徑時自動嘗試 `wslpath`/`cygpath` 轉換，或至少在雜湊計算失敗時明確在錯誤訊息點名「路徑格式可能是問題根源」而非只說「hash computation returned empty」）。

**判斷路徑**：與本檔案上方已大量記載的其他 `-LocalFile`/baseline 相關踩坑（J1 系列、2026-09-08「write/baseline 呼叫慣例第三次踩坑」等）屬同一類「呼叫慣例陷阱固化候選」，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再走 `delegation-maintenance` 實際新增，不要跳過稽核直接寫死。

**disposition**：待評估（是否固化進 SKILL.md 或工具層需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬呼叫慣例陷阱，非阻斷性；已有明確、簡單的迴避方式 `cygpath -w`，但錯誤訊息本身具誤導性，容易讓人繞遠路排查）。

---

