---
source: STATE.md
source_heading: "2026-09-06 — `07-plans/TODO.md` [tooling]/[maintenance] 4 項 script-steward 相關建議，核對後判定 moot（已刪除，不遷移）"
original_date: 2026-09-06
status: done
---

## 2026-09-06 — `07-plans/TODO.md` [tooling]/[maintenance] 4 項 script-steward 相關建議，核對後判定 moot（已刪除，不遷移）

使用者對 `TODO.md` 全面歸類時，指定這 4 項若已被本 STATE.md 涵蓋則標記 moot、不重複遷移。逐項核對如下（皆已刪除 `TODO.md` 對應行）：

1. **修復 permission-lifecycle hook 輸出與 script-steward.ps1 內 CJK 編碼亂碼**（原文含兩個子問題：hook stdout 未強制 UTF-8、`Do-TodoAdd` 內 CJK literal 損毀）——本檔案已記載 script-steward CJK/BOM 相關的根本問題（UTF-8 BOM 需求、CP950 環境下 lossy round-trip 的成因），且 `script-steward.ps1` 本身已於本節上方確認**已刪除**（v1.6.0 活體 → 使用者裁示直接刪除，commit `02631ce`），該檔案內任何損毀字串已隨檔案刪除一併消失，無需再修。permission-lifecycle hook stdout 的 UTF-8 問題與 script-steward 檔案本身無關，若仍存在應另立待辦（本次未在本檔案發現對應追蹤，需要的話應開新項而非算進這 4 項 moot 範圍——但使用者僅要求核對 script-steward 相關 4 項，故不在此展開）。
2. **script-steward todo-* 動作解析路徑仍指向舊 repo root `TODO.md`**——同上，`script-steward.ps1` 已刪除，該壞掉的 verb 已不存在，問題隨檔案刪除消失。
3. **追查 edda6cf CJK 編碼壞損根因（script-steward 前次 session 寫檔路徑）**——根因追查目的是「同一寫檔 bug 若還在，下次修 script 又會炸」；`script-steward.ps1` 已刪除，不會再有下次修改，追查動作失去對象。
4. **script-steward install-time 補 UTF-8 BOM SOP 沉澱到 KNOWLEDGE / install**——同上，`script-steward.ps1` 已刪除，無 install-time 可補丁；`[[feedback-ps1-utf8-bom-required]]` 這條通用 CJK/BOM 教訓仍有效，但屬本機 MEMORY 系統維護範疇，不在本 program 待辦。

**結論**：4 項均因 `script-steward.ps1` 已確認刪除而失去追蹤對象，判定 moot，已從 `07-plans/TODO.md` 刪除，不遷移實質內容進本檔案「待辦」。

---

