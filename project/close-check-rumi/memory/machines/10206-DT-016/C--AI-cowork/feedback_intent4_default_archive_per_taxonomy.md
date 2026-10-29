---
name: intent-4-default-archive-per-taxonomy
description: /close-session-check Intent 4 掃到 plan/evidence/draft 檔時的封存判準與 archive-plan verb 的正確用法（含遺漏的後續步驟）
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6c52e1ec-283c-4593-abf8-7a697c209888
  modified: 2026-09-16T02:07:54.457Z
---

**現象**：`/close-session-check` 執行到 Intent 4 掃到本 session 產出的 plan / evidence / draft 檔，agent 猶豫「留著、直接刪、還是搬去某處」。

**處理**：
- 有保存價值 → `synology-git-backend -Action archive-plan -LocalFile <本機檔案或目錄>`（tar + 上傳 `08-archive/plans/` + 刪本機來源，一次做完，用法細節見該 action 本身）。**唯一要注意**：這個 verb 只上傳 tarball，**不會**移除 remote `07-plans/<name>/` 的原始受版控檔、也不自動 commit——archive 完仍要另外對原始檔跑 `-Action remove`，跟新 tarball 路徑一起 `publish` 成同一個 commit。
- 無保存價值（scratchpad、純讀寫鏡像檔）→ 直接本地刪，不走 archive-plan。

**判準**：
- 有價值：走完的 plan 檔、evidence、reviewer 回饋草稿
- 無價值：單次 scratchpad 中介檔、純讀寫用的本機鏡像檔

**Why**：`08-archive/plans/` 是 TAXONOMY 訂的歸檔位置；`archive-plan` 只做「本機→tarball」這段，先前條目（[[feedback-close-session-check-intent4-and-wiki-save]]）沒點名這個 verb、也沒提「還要另外 remove 原始檔」，導致封存被誤認為一個動作就結束。

**How to apply**：往後 Intent 4 判定「有保存價值」要走封存時，完整跑兩步：`archive-plan` 上傳 tarball → 對 remote `07-plans/<name>/` 原始檔跑 `remove` → 兩者一起 `publish` 成同一個 commit。單獨跑 `archive-plan` 不算封存完成。

**後續接 /wiki-save**：四個 Intent 都處理完後自動接 `/wiki-save`，不用先自行判斷這次對話有沒有保存價值——那個判斷 `/wiki-save` skill 內部會做，外層再判一次是重複工作，直接執行就好（詳見 [[feedback-close-session-check-intent4-and-wiki-save]]）。

**與遠端 wiki KNOWLEDGE INDEX 同名條目比較（2026-09-15）**：遠端 wiki 也有一條同名 `intent-4-default-archive-per-taxonomy`，但內容偏向「判準原則」（何時該封存 vs 直接刪、以及封存後仍需二次確認的提醒），本機這份偏向「操作細節」。比較後確認本機這份的兩點價值，遠端版本沒有寫這麼細，予以保留：
1. `archive-plan` verb 的具體兩步流程（tarball 上傳 → remote 原始檔 `remove` → 兩者一起 `publish` 成同一 commit）——遠端版本只籠統說「用 backend 對應能力」，細節丟給連結的 SKILL，沒有本機這份寫得具體。
2. 「四個 Intent 都處理完後自動接 `/wiki-save`」這個後續步驟——遠端版本沒提，可能記在其他條目。

（遠端版本另外還有事故計數／編輯史等內容，判斷為該條目自己的維護紀錄，不併入本機這份，予以省略。）

**2026-09-16 補充同步（遠端 → 本機）**：重新比對遠端 `items/intent-4-default-archive-per-taxonomy.md`（source_version v1.0.7, saved_by_commit `11ca8e6`），補入以下遠端有、本機先前沒寫的判斷原則層資訊：

- 這是**已確立的本地端預設做法**（established local default），不是「多個選項之一」——`claude-fail-count`/`memory-directive-not-executed` 已累計 8 次同構事件（含 2026-09-13、2026-09-14 ×3、2026-09-15），2026-09-14 曾有一次編輯把措辭弱化成「選項之一」，導致同樣的失敗在後續多個 session 又重演，2026-09-15 已改回原判斷。
- 判準範圍明確包含：**已發布/已封存 Contract 的 Evidence 段落有引用其路徑當證據來源的檔案**——這類檔案若直接刪除，會讓已公開/已封存的內容留下失效引用，屬於「殘留檔」需要先封存的情形之一。
- 「遠端 canonical 路徑已經有 commit」本身**不足以**證明本機檔案無額外保存價值（`memory-directive-not-executed.md` 事故 #3、#8 都是這個替代判斷造成的重演）。
- README 層級的目標條列（goal-bullet）已依使用者 2026-09-14 指示移除，但那次移除**只針對 README 的目標敘述框架**，不影響這條 KNOWLEDGE INDEX 判斷規則本身的效力。
