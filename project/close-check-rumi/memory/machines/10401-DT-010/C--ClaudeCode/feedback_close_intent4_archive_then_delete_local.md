---
name: feedback-close-session-intent4-cleanup-routine
description: /close(-session-check) Intent 4（Local leftover）處理原則（封存/刪除/移tmp三段式）＋四個 Intent 都處理完後要主動接續 /wiki-save（不用先判斷有沒有價值，wiki-save 自己會判斷），不用等使用者再開口
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c3e7f023-dd29-4514-8030-7f8bc7c8541b
  modified: 2026-09-14T02:47:30.936Z
---

`/close`（`/close-session-check`）掃描 Intent 4（Local leftover）時，依內容價值分三種處理：

1. **有價值但尚未進 repo**：先依 `TAXONOMY.md` 的分類規則封存進 synology-git（claude-skills repo，如 `08-archive/plans/<name>-archived-YYYYMMDD.tar.gz`），不要留在本機當唯一副本；封存確認成功後，本地暫存檔案直接刪除，不留重複副本。
2. **單純 scratch／無價值**：直接刪除，不需要封存。
3. **想刪但刪不掉**（例如檔案被佔用、權限問題、worktree 殘留等）：移到 tmp 資料夾暫放，不要放著不處理也不要強行用破壞性手段（如 `rm -rf`/`Remove-Item -Recurse -Force`）繞過去。

**收尾接續動作（容易漏掉的一步）**：四個 Intent 的待裁決項目都處理完、使用者也裁示完之後，要**主動接著執行 `/wiki-save`**，把本次 session 浮現的新 caveat/教訓存進個人 wiki——不用等使用者再另外開口要求。這是 `close-session-check` 自己 `SKILL.md` §Completion 第 5 步明文要求的獨立義務，跟「Intent 2 把觀察寫進某個專案的 STATE.md／collector」是兩件分開的事：**把觀察寫進專案 collector 不能取代 `/wiki-save`**，即使該觀察已經被 Intent 2 路由到別處收斂了，只要是「新的 error/caveat」，`/wiki-save` 這一步都要單獨做一次。

**不要自己先判斷「這次有沒有價值該存 wiki」**：呼叫 `/wiki-save` 前不用先評估本 session 是否真的有新 caveat/教訓值得存——這個「有沒有實質內容」的判斷，`wiki-save` skill 自己的步驟 1（濃縮本對話）就會做（無實質內容時它會回「無重點可存」、不寫檔）。收尾時直接執行 `/wiki-save` 就好，不要在呼叫前重複做一次 wiki-save 本來就會做的價值判斷。

**Why**：使用者 2026-09-03 在 `/close` 收尾時明確裁示「先封存、後刪本地」這個順序，避免本機散落的 scratch/暫存內容長期無人管理、也避免封存和本地版本不同步；2026-09-11 進一步補充「無法刪除」情境的處理方式（移到 tmp）。2026-09-12 補上「收尾後要主動接 `/wiki-save`」這條，起因是同一天內連續兩次漏做：把「4-intent 掃描回報 0 項待決定」誤當成「整個 `close-session-check` SKILL 的 Completion 清單都做完了」，忽略了 SKILL.md 自己 §Completion 第 5 步是獨立、無論 Intent 2 路由結果如何都要做的動作；這件事同時也記錄在 `claude-fail-count` 的 `governance-skip-on-instruction` 分類（2026-09-12 兩筆）。

**How to apply**：`/close-session-check` 的 Intent 4 一節列出候選項目後：
- 若使用者確認「有價值」：走「封存到對應 TAXONOMY 路徑 → 驗證封存成功 → 刪除本地檔」；封存路徑不明確時才需額外詢問使用者。
- 若判定無價值：直接刪除。
- 若刪除動作本身失敗（權限/佔用等）：改移動到 tmp 資料夾，不強行繞過刪除限制，也在回報時如實說明「已移至 tmp，未能刪除」而非宣稱已清理乾淨。
- 四個 Intent 全部跑完、待裁決事項都處理完之後，**不要就地宣告收尾完成**——直接執行 `/wiki-save`（不用自己先判斷本 session 有沒有新 caveat 值得存，這一步 `wiki-save` skill 自己會判斷），再回報使用者「本 session 已收尾」。

**2026-09-14 二次更正（原「更正」方向錯了，這是個人 MEMORY，不受共用資產的 hedge 語氣約束）**：上一段「2026-09-14 更正」是錯的，予以撤銷。起因釐清：`close-session-check` 的 `README.md`／`SKILL.md`（跨使用者共用的治理資產）在 2026-09-14 經使用者裁示，把「Intent4 有價值預設依 TAXONOMY 封存」這類措辭從共用資產本體移除／改寫成「歷史裁示、非全員預設」的 hedge 語氣（詳見 `02-project/repeatable/asset-maintain/close-step-maintain/STATE.md` T3，commit `cc27b5b`）——這個改動的目的，是不要把**這位使用者自己的個人偏好**寫死進其他同事也會載入的共用資產裡。但這則記憶檔案是使用者**自己的個人 MEMORY**，本來就是用來記錄「這位使用者自己的既定做法」的地方，不受共用資產 hedge 語氣的約束——共用資產不預設、跟個人 MEMORY 有自己的預設，兩者本可並存，不是同一件事被改了兩次。因此本節第 1-3 點（「有價值→依 TAXONOMY 封存」）**回復為這位使用者的既定預設處理方式**，不需要每次都先問；上一段「2026-09-14 更正」段落的說法（要求當下判斷/先問）作廢。此教訓已記錄進 `claude-fail-count` 的 `memory-directive-not-executed.md`（2026-09-14 第二則，commit `1d71c56`），核心誤區是「讀到共用資產文字轉為 hedge 語氣，就反過來拿去覆寫使用者自己已經確立的個人 MEMORY」。

**`/wiki-save` 涵蓋範圍（維持有效）**：`/wiki-save` 每次執行都要涵蓋整個完整對話串（從 session 開始到當下），不是只處理最近幾輪或差量；即使 session 中途已做過一次，收尾時再做一次也要重新掃完整對話。這點未被更正，維持適用。

相關：[[reference_cross_machine_plan_doc_handoff]]、wiki 概念 `close-workflow-intents`。
