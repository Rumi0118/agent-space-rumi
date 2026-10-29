---
name: dont-infer-rule-direction-from-slug-name
description: 使用者用 KNOWLEDGE INDEX / slug 名稱下指示要求補強 MEMORY 時，寫入前必須先讀 slug 來源全文，不能只憑 slug 字面猜規則方向
metadata:
  type: feedback
  originSessionId: eaef45cf-9fac-4b30-ab4e-9240f7854ac9
  modified: 2026-09-14T02:33:08.202Z
---

當使用者引用一個 SKILL/KNOWLEDGE INDEX 的 slug 名稱（例如 `intent-4-default-archive-per-taxonomy`）要求「把這個補進 MEMORY」時，不能只憑 slug 名稱字面意思猜規則方向就動手寫記憶。

**具體案例**：使用者說「intent-4-default-archive-per-taxonomy 把 MEMORY 補強」，我依 slug 字面（"default-archive-per-taxonomy"）直接寫成「Intent4 有價值就預設依 TAXONOMY 封存，不用先問使用者」。但緊接著執行 `/close-session-check` 讀到該 slug 在 `close-session-check` SKILL.md 的 KNOWLEDGE INDEX 原文，明確寫著：這只是「歷史上某位使用者的個人做法，不是固定政策」，且對應的 README 規則已在同一天依使用者裁示移除（理由：「不是通用的內容，其他同事並沒有想要這種處理方式」）。等於我把一個「已被更正為非固定政策」的紀錄，寫反成了「固定政策」，必須回頭更正 MEMORY 檔案和已推上 wiki 的 inbox 內容。

**Why**：KNOWLEDGE INDEX 的 slug 名稱是給人快速索引用的標籤，不是規則本身；slug 名稱經常保留歷史命名（例如帶著 "default" 字樣），但條目全文可能已經記載「這個 default 已被推翻／不是給所有人的」這類更正。只看名稱猜方向，容易把「使用者要求記住『這條規則已被否定』」誤解成「使用者要求把這條規則當成 default 執行」。

**How to apply**：
- 使用者用 slug 名稱（或任何簡稱）下指示要寫入/補強 MEMORY 時，若能找到該 slug 的原始定義（SKILL.md、KNOWLEDGE INDEX、CONTRACT.md 等），寫入前一定要先讀一次全文，特別留意「歷史上有一個人這樣做」vs「這是所有人的預設值」這類措辭差異。
- 若當下讀不到原文（尚未載入該 SKILL），先用最保守、最不下判斷的方式記錄（例如只記「使用者要求關注 X 主題」），或主動去讀該 SKILL 全文後再動筆，不要用字面猜測搶著寫死一條規則。
- 一旦後續讀到原文與已寫入內容衝突，要立刻回頭更正 MEMORY 檔案本身、以及任何已推上 wiki/git 的衍生內容（inbox 檔案等），不能放著兩份互相矛盾的記錄並存。

相關：本次連帶更正的 [[feedback_close_intent4_archive_then_delete_local]]。
