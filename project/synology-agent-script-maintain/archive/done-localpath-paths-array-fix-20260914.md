---
source: STATE.md
source_heading: "2026-09-14 新增待辦：`synology-git-backend.ps1` 呼叫端參數格式錯誤（`-LocalPath` 誤用、陣列 `-Paths`）——本次已直接在 script 端修正，非僅記錄"
original_date: 2026-09-14
status: done
---

## 2026-09-14 新增待辦：`synology-git-backend.ps1` 呼叫端參數格式錯誤（`-LocalPath` 誤用、陣列 `-Paths`）——本次已直接在 script 端修正，非僅記錄

**來源**：`C--AI-cowork` session（synocam-release-test test_0007 SSLEOFError 診斷任務收尾），`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者這次明確指示「嘗試用 script 端解決」，不要只記錄靜待 Six Dimensions 稽核。

**現象**：本 session 連續兩次因參數格式猜錯而呼叫失敗：(1) 誤用 `-LocalPath`（正確參數名是 `-LocalFile`），拋 `ParameterBindingException`；(2) `-Paths` 傳入 PowerShell 陣列（型別宣告是 `[string]`），拋 `Cannot convert value to type System.String`。兩者的正確格式都已經寫在 `reference_synology_git_backend_tool.md` memory 裡（分別是 `-LocalFile` 精確參數名、`-Paths` 逗號分隔單一字串），本次錯誤純粹是「呼叫前沒有核對既有 reference」，非知識缺口。

**處理方式（本次已完成，非待辦）**：直接修改 `06-utils/claude-tools/synology-git-backend.ps1`（commit `22fed4d`，接在另一 session 的 `5d40d2f` 之後 rebase+push）：
1. `-LocalFile` 加 `[Alias('LocalPath')]`——誤用 `-LocalPath` 現在會直接綁定成功，不再拋錯。
2. `-Paths` 型別宣告移除 `[string]` 限制，並在 `param()` 區塊結束後加一行正規化：`if ( -is [array]) {  = ( -join ',') }`——傳陣列現在會自動 join 成逗號字串，等同原本要求的格式。
兩者皆為純增量修改，對既有呼叫方（string `-Paths` / 正確 `-LocalFile`）零影響。已用本機 PowerShell parser 驗證語法（`ParseFile` 無錯誤），並用 `-Action describe`、`-Action status -LocalPath ... -Paths @('a','b','c') -DryRun` 兩次 smoke test 實際驗證兩個修正皆生效（不再拋參數錯誤）。

**與既有記錄的關係**：本檔案上方多筆（2026-09-08/09-09/09-12）`-LocalFile`/baseline 相關踩坑記錄，過去的 disposition 一律是「待 Six Dimensions 稽核後才決定是否固化」；本次是同一類別中**首次直接在 script 端落地修正**的案例，而非停留在記錄/待評估。後續若還有其他呼叫慣例陷阱，可參考本次「加 Alias／型別鬆綁+正規化」的模式評估是否直接修，不必每次都先走完整稽核才能動手（純加成、零破壞性的修正，風險足夠低時可以直接做）。

**disposition**：done（script 端修正已完成並驗證，非 defer）。

**Priority**：Low（純呼叫慣例強化，非阻斷性缺陷；但屬於本次少見的「直接修 script」案例，值得記錄供未來參考判斷模式）。

