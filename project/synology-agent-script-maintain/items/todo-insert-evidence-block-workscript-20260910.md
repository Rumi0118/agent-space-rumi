---
source: STATE.md
source_heading: "2026-09-10 新增待辦：Evidence 段落塞逐字 `git show` diff 建議固化成 `insert-evidence-block.py` work-script"
original_date: 2026-09-10
status: todo
---

## 2026-09-10 新增待辦：Evidence 段落塞逐字 `git show` diff 建議固化成 `insert-evidence-block.py` work-script

**來源**：`C--ClaudeCode` session（`asset-set-state-slimming` Contract 執行）`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：本 session 兩次（另一個獨立任務「hook 治理規則建置」、以及本次 `asset-set-state-slimming`）都需要把大段 `git show` 逐字 diff（數百行）插入 Contract 的 `## Evidence` 段落，兩次都是臨時寫一支一次性 Python 腳本（`insert_evidence.py`：吃一份完整 Contract markdown、在指定 marker 字串前插入一段大塊文字後整檔寫回）做這件事，因為 Edit 工具的 old_string/new_string 機制處理這種量級（數百行、含大量重複相似的 diff 行）的插入不划算（容易因上下文不夠唯一而匹配失敗，或必須整段複製超大 old_string 才能定位）。

**判斷這是可預期會再發生的模式**：凡走 `CONTRACT.md` §G-2 remote-write-via-backend 驗收方法的 Contract，都要求把完整 `git show`/`git diff` 逐字輸出塞進 Evidence 供審核者核對，這個插入動作本身沒有捷徑可省，但「怎麼把大塊文字插進 markdown 指定位置」這個機械動作值得固化。

**建議方向**：固化成一支小型可重用 work-script（例如 `insert-evidence-block.py`），介面比照：

```
insert-evidence-block.py --file <目標md路徑> --marker <插入點的唯一字串> --content-file <要插入的內容檔案路徑>
```

內部邏輯與本次兩支臨時腳本相同（讀檔、在 marker 前插入 content-file 全文、整檔寫回），取代每次現場重寫；落地方式透過 `[[permission-lifecycle]]` 走完整治理流程掛進去（不是隨手丟一支散落的 script）。

**待辦動作**：評估是否值得走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再實際新增這支 work-script，不要跳過稽核直接寫死——與上方「『補待辦』五步序列建議固化成 script-steward.ps1 新 verb」待辦屬同一類「重複工具呼叫形狀固化候選」，處理時可一併評估排入同一輪稽核。

**disposition**：待評估（是否固化需要 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但凡走 §G-2 驗收方法的 Contract 都會重複踩到，長期發生頻率可觀）。

---

