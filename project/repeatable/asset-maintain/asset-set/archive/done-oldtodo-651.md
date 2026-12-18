# 舊 TODO.md 第 651 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 651–656 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[maintenance][Claude] memory 資料夾規劃退場，跨機參考價值低**（2026-08-27 完成）
  Notes:
  執行結果：memory 資料夾已刪除。內容保存兩處——知識面 llm-wiki/inbox/session-20260827-2058-memory-full-archive.md（55 份逐字，含 MEMORY.md 索引），原始檔 archive/memory/memory-20260827.zip（100 份，SHA256 驗證 100/100 相同）。
  刪除前比對：52 份母本對照 llm-wiki/sources，46 份逐字相同、5 份僅差交互參照路徑、1 份 wiki 完全沒有；另發現 2 份根目錄孤兒與 MEMORY.md 索引未曾 ingest，這 4 項已補進 inbox。
  相依項已收尾：asset.ps1 v1.3.0 移除 memory-* 四個 action、DELEGATION-INDEX 移除四列 verb、claude-backup SKILL 改為退場註記、settings.json 移除 memory-index-size hook 與 3 條 stale allow rule、junction 已移除、hook 與 7 支測試移入 work-script/_retired/memory-retirement-2026-08-27/。
  未處理（使用者 2026-08-27 決定另議）：26 份 feedback/workflow 行為規範的強制力替代機制，另開項目追蹤。
