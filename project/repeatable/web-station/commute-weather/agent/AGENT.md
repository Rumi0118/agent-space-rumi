# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 讀 `PROJECT.md` —— 專案的基準資料 / 規格。
4. 非瑣碎工作 → 依 root `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
使用者當下的口頭回報／現實量測          ← 最高
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **不要在使用者沒明說狀態變更時，假設專案現況已改變。**
- **git 不准 `add -A` / `add .`** —— 本 repo 永遠有其他 session 的進行中修改混在 working tree，一律只 `git add` 當次真正改到的檔案。
- **CWA API key 不得抄進任何文件／回覆／log**：桌面工具 `config.json` 與 NAS `todo-app\config.json` 都有明文金鑰，只說「有金鑰」。
- 桌面工具與 NAS 天氣分頁是同一份功能的兩個載體；改路線或時段要兩邊的 `config.json` 都對。
- NAS 上的 `todo-app` 是使用中的服務，修改前先問使用者（總綱紅線）。
- **`agent/PROJECT.md` 尚未對現實校對**（2026-08-29 原封搬移）。引用具體數字、路徑、版本號前先實地確認，不要直接採信。
