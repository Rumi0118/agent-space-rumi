---
name: feedback-close-session-intent4-cleanup-routine
description: close-session-check Intent 4（Local leftover）的三段式處理順序：有價值→封存、本地→刪、刪不掉→搬 tmp；含「remote 已有 commit 不代表無額外價值」的反面判準；全部處理完後接著跑 /wiki-save；含「給了判準還是問回去」踩雷與 wiki-save 發布證據要顯式列出的教訓
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6ae6b326-c70c-47df-b381-6ac811c6a25c
  modified: 2026-09-29T01:51:49.602Z
---

`/close-session-check` Intent 4（Local leftover to clean）發現本地遺留內容時，處理順序固定為（這是實際預設值，不是眾多選項之一 —— 2026-09-14 曾有一次編輯把它弱化成「一個選項」，導致同樣的失敗在多個 session 重演）：

1. 有保存價值的 → `synology-git-backend -Action archive-plan -LocalFile <本機檔案或目錄>`（tar + 上傳 `08-archive/plans/`，依 `[[TAXONOMY]]` 訂的歸檔位置）
2. 封存完成的本地檔 → 直接刪除
3. 無法刪除的內容（權限鎖定、程序佔用等）→ 移到 tmp 資料夾，不留在原地也不強行刪除

**判準（有價值 vs 無價值）：**
- 有價值：走完的 plan 檔、evidence、reviewer 回饋草稿
- 無價值（跳過封存，直接本地刪）：單次 scratchpad 中介檔、純讀寫用的本機鏡像檔

**反面判準（容易誤判的排除規則）：** 「remote 對應檔案已經有 commit」這個理由**不足以**證明本地遺留檔沒有額外價值，不能單憑這點就跳過封存直接刪除；曾因套用這個錯誤捷徑重複踩雷（對應 claude-fail-count / memory-directive-not-executed 的 incidents #3、#8）。

**Why:** 使用者明確要求把這個處理習慣記下來，作為 Intent 4 的標準收尾動作，避免每次都要重新確認「刪不掉怎麼辦」；後續補上「remote 已有 commit ≠ 無價值」這條反面判準與「這是預設值非選項」的強措辭，因為先前條目被弱化過，導致同一個誤判反覆發生。

**How to apply:** 執行 `[[close-session-check]]` Intent 4 或任何 session 收尾清理時，依此三段式順序處理，不要略過第 3 步（刪不掉時不要放著不管，也不要用 force 硬刪）；判斷是否可直接刪除本地檔時，不要只因為「remote 已經有對應 commit」就認定沒有額外價值，仍要依前述判準確認。

**收尾接續動作：** `/close-session-check` 四個 Intent 的待決定項目都處理完（使用者已裁示完畢、動作都執行完成）之後，主動接著執行 `/wiki-save`，把本次 session 值得留存的內容存進個人 LLM wiki inbox，不用等使用者再開口要求。

**接續 `/wiki-save` 不用先自行判斷有沒有價值：** 「值得留存」的判斷是 `/wiki-save` skill 本體內部會做的事（見 [[wiki-save]] 的四段濃縮流程），這裡不用重複做一次價值評估，收尾時直接呼叫 `/wiki-save` 即可，不要在呼叫前自己先篩選/省略內容。

**2026-09-29 補充 —「給了判準還是問回去」的具體踩雷：** 使用者在 `/close-session-check` ARGUMENTS 裡明確給了判斷測試（規則 3：只刪零價值本地檔，「遠端已有 commit」不算零價值理由），目的是讓執行者自己套用測試下結論，不用每次都再問。實際執行時對兩個殘留備份目錄（一個 664MB 含自己的 `.git`、一個已知用舊 taxonomy）只做到「描述事實＋列出兩個選項」，沒有真的套用規則 3 去查證（例如 diff 內容、比對 commit 歷史）並下結論，等於把使用者原本想關掉的開放式問題原樣丟回去——使用者因此認為「沒有照處理方式進行」。

**Why:** 當 ARGUMENTS/規範已經給出可套用的判斷測試時，「不確定，所以問使用者」是一個隱性繞過測試的捷徑；使用者給判準的目的就是要消除這個問句，不是多一個選項讓執行者偷懶回到原點。

**How to apply:** 遇到判準可套用但目前證據不足以下結論的項目，正確順序是：(1) 先做最小可行的查證動作讓判準可套用（例：抽樣 diff、比對檔案雜湊/commit 歷史、檢查修改時間），(2) 套用判準給出明確結論（含「查證後仍不確定，原因是 X」這種結論也算，但不能是空白問句），(3) 只有在判準本身沒有覆蓋到的情境（例如判準沒講怎麼分類）才能真的问使用者，且要具體指出判準沒覆蓋到哪裡，不能籠統問「要不要處理」。

**收尾報告要顯式列出 wiki-save 的發布證據：** 最終報告不能只用敘述句帶過「已做 wiki-save」，要逐筆列出每個觸發點的發布結果（remote 檔案路徑＋commit hash 或至少「status 乾淨、find 命中」的驗證方式），讓使用者不用重新確認就能從報告文字本身看出「這件事真的做了」；曾因報告只寫敘述、沒附證據，被使用者誤判成「沒有做 wiki-save」（事後用 backend `find`/`status` 驗證其實兩層都已發布），這是報告呈現方式的問題，不是執行漏做，但同樣需要改善避免使用者誤判。
