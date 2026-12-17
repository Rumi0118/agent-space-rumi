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
使用者當下的口頭回報／Spotify 帳號現況          ← 最高
  > agent/PROJECT.md
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **帳密/授權一律使用者自己來**——Spotify 登入、OAuth 授權同意畫面，Claude 不代填帳密、不代按同意。這是系統層級規則，非本專案自訂。
- **「整理」範圍已確認**（見 `PROJECT.md`「整理的定義」）：B 類／C 類重複**不要處理**；新的整理需求仍要先列清單給使用者確認再動。
- **刪除/ 覆寫類操作屬於「Explicit permission required」**——刪歌、清空歌單、覆寫既有歌單內容，即使使用者已授權整體「整理」，每次實際刪除/覆寫動作前仍要在對話中明確確認範圍（哪個歌單、刪哪些歌），不能把一次性授權當成全權代理。
- **存取方式已定為 Web API**（`work-script/spotify/spotify.js`）。**限流**：2026-09-25 一天大量呼叫後 `/playlists/*` 被封約 23 小時——避免重複全量 `export`，只在驗證需要時跑。
- **git 不准 `add -A` / `add .`**——本 repo 永遠有其他 session 的進行中修改混在 working tree，一律只 `git add` 當次真正改到的檔案。
- **接手先看 `runtime/RESUME.md`**：可能有中斷中的 plan（例如限流中斷），照其接續步驟做，不要重新規劃。
