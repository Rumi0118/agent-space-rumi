# O1b Evidence — skeleton-files-baseline.md

執行日期：2026-09-22
稽核對象：`sikulix-maintain-method` 六檔骨架中會被 O4/O4b/O5 修改的 5 份檔案。
稽核項目：各檔案現況是否已提及「本次 SOP 搬遷」／「3 個新增 sop-*.md 檔案」／「使用者本次原始需求（含兩輪 AskUserQuestion 裁示）」。

## checked = 5

| 檔案 | 本次 SOP 搬遷 | 3 個新增 sop-*.md 檔案 | 本次原始需求(含 AskUserQuestion 裁示) | 現況摘要 |
|---|---|---|---|---|
| `INDEX.md` | 無 | 無 | 無 | 「這個專案管什麼」表格「不管」列仍是舊文字（排除特定樣板圖/座標/操作步驟，未區分跨腳本SOP）；「目的」段落（第12行）仍只寫bug pattern/診斷方法/修法設計原則；「檔案地圖」表格沒有 sop-*.md 相關列（`grep -c "sop-run-validate\|sop-template-recapture\|sop-nikke-limited-event\|搬遷\|consolidate-sop-skills"` = 0） |
| `requirements-raw.md` | 無 | 無 | 無 | 目前只有 2026-09-13（專案建立）與 2026-09-21（PROJECT.md重組+checklist）兩節，沒有 2026-09-22 本次任務的原始需求記錄 |
| `runtime/RESUME.md` | 無 | 無 | 無 | 最上方「最新」是 2026-09-21 PROJECT.md重組+checklist的摘要，沒有本次搬遷相關內容 |
| `runtime/PROCESS_LOG.md` | 無 | 無 | 無 | 最新一節（session：PROJECT.md重組）在第381行結尾，「未完成/交棒」提到「Contract commit後的執行後QA審核（第4步）尚未進行」，但這是指前一個 reorganize-checklist Contract，不是本次 consolidate-sop-skills 任務；沒有本次任務的 session 記錄 |
| `agent/AGENT.md` | 無 | 無 | 無 | §1 讀取順序第5點是指向 `commands/sikulix-maintain-checklist.md`（上次任務新增），沒有指向 sop-*.md 或 INDEX.md 檔案地圖的路由；§2「這個專案的定位」仍是舊文字：「具體的樣板圖、畫面座標、單一函式的邏輯問題，屬於 `../pokecard/`／`../nikke/`／`../gf2/` 各自管」，未區分「單一腳本樣板圖」vs「跨腳本通用抓圖SOP」 |

**結論**：5 份檔案目前全部是「無」，符合預期（本次任務尚未執行，這是 O4/O4b/O5 的執行前基準）。
