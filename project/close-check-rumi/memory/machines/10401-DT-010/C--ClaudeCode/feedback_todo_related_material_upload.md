---
name: feedback-todo-related-material-upload
description: 加 TODO 條目時，若原文引用了 plan/evidence/draft/檔案路徑，同步確認那些相關資料也已上傳到共用 git repo，不要只推 TODO 條目本身
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6b89e32e-6395-415c-a92d-740f397d331c
  modified: 2026-08-01T07:48:01.938Z
---

加 TODO 到 [[reference-todo-sync-target]]（claude-skills repo TODO.md）時，若原文引用了 plan 檔、evidence、draft、或任何本機路徑的支援資料，**必須一併確認那些資料也已上傳到同一個 git repo**（`06-plans/` 或對應資產目錄），不要只推 TODO 條目本身。

**Why**：截至 2026-08-01 已重複 3 次「TODO 條目在 git、但引用的相關檔案還在本機」——結果就是別台機器或未來 session 撿起 TODO 時，`原文` 裡的檔名指向不存在的東西，等於資訊斷鏈。使用者為此三次額外提出「幫我一起上傳」。

**How to apply**：新增 TODO 前先掃自己準備寫的 `原文` 內容——
- 有沒有引用 `C:\Users\User\.claude\plans\xxx.md` 之類的本機路徑？→ 先把該檔上到 git（例如 `06-plans/<有意義的名字>.md`），原文改引用 git 路徑而非本機路徑
- 有沒有引用 evidence、draft folder？→ 同上，先確認在 git 有對應位置
- 有沒有引用 SKILL 修改？→ 該 SKILL 的原稿本來就在 git，只需確認引用路徑正確
- 都沒有 → 直接推 TODO 就好

**執行時機**：新增 TODO 動作內建這一步——不是收尾時補、不是等使用者提醒。

**與 todo-management SKILL 的關係**：SKILL 本身目前沒明文寫這條檢查。已開 TODO 追 SKILL 補上（見 git TODO.md `[Skill] todo-management SKILL：新增流程加入相關資料上傳檢查` 項目）。SKILL 補完後這條 feedback 仍保留，因為 feedback 是 Claude 端的自律；SKILL 是流程明文——雙軌。
