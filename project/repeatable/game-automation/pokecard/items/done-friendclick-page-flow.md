# `friend_click()` PAGE-based FLOW重構

**狀態**：已完成（O1+O2 GREEN，O3 RED）
**記錄日期**：2026-09-13

## 內容

使用者裁示「先把friend_click也用頁面的方式做成STATE」，以`/project-run`正式觸發。合併`_enter_others_collection()`與`_process_friend_requests()`成單一函式`_open_others_collection_and_process()`，FLOW從3步收斂成2步，既有安全機制（backtitle_ok gate、dragged_count佇列耗盡判斷、OCFail/FCDone截圖、sec=30/sec=3）逐字保留（commit`ced16ac`）。

QA計畫審核兩輪核准（第一輪抓到account1根因描述用詞不符log時序、O1item4遺漏`detect_stage()`resume語意評估）。執行後審核第一輪CHANGES REQUIRED：抓到resume風險評估遺漏「社群標記消失→整個friend_click()直接放棄、零嘗試處理佇列」這個更嚴重的分支，用既有截圖佐證後者更可能發生。補完分支分析+O3新增專屬觀察指標後第二輪通過，不要求revert程式碼。

Contract依I-1規則拆成3個commit：`7a6ba7d`（Contract-only）→`4256b49`→`e183769`（補完Evidence）。O3維持RED，等下次真實排程觀察是否正常完成、以及是否出現resume新分支的失敗模式。
