---
name: project-spotify
description: "用 Spotify Web API 整理使用者歌單：合併、改名、依語言分類、A 類去重複、刪空歌單；B/C 類不處理"
metadata:
  type: project
---

## 用途

協助使用者整理 Spotify 帳號裡的歌單。

## 整理的定義（使用者已確認，2026-09-25）

- **做**：A 類去重複（同一歌單內同一 track id）、歌單合併、改名、把歌依語言分類到既有歌單、刪除空歌單／已分類完的來源歌單
- **不做**：B 類（同名同歌手不同版本）、C 類（同一首在多個歌單）
- 語言對應既有歌單：Mandarin＝華語（含粵語、少數台語已在其中）、TWN＝台語、Eng、Jpn、Kor、Spn；演奏＝純音樂（人聲翻唱不放）
- 合併慣例：目標已有同 id 不重複加；新歌接尾端、保留來源順序；原有項目順序與 added_at 不動；驗證 GREEN 後才刪來源

## 存取方式

- **Spotify Web API（PKCE，無 Client Secret）**，腳本 `work-script/spotify/spotify.js`（Node，無依賴）；Client ID 在 `config.json`，token 在 `.token.json`（gitignore）
- 使用者帳號為 Premium（Dev Mode 必要條件，auth 成功已間接證明）
- 每次寫入走 `plans/spotify-*/`：Contract 先 commit → plan（即時抓）→ 負向測試 verify → apply → export → verify → 才刪來源

## Web API 取得條件（2026-09-24 查證）

- Dashboard `developer.spotify.com/dashboard` → Create app → 取得 Client ID（Client Secret 視授權流程）
- **Development Mode 自 2026-02-11（新 app）／2026-03-09（既有 app）起**：擁有者必須有 **Premium**（過期 app 即停擺）、每人僅 1 個 Dev Client ID、最多 5 個測試使用者
- 歌單內容只回傳「自己擁有或共同編輯」的歌單；別人的歌單（含追蹤的公開歌單）讀不到 items
- 端點改名：`/playlists/{id}/tracks` → `/playlists/{id}/items`，回應欄位 `tracks` → `items`
- Redirect URI：loopback 須寫 `http://127.0.0.1:<port>/...`（不接受 `localhost`，2025-04 規則；信心中，未於本次重新查證）
- **2026-09-25 實測**：`DELETE /playlists/{id}/items` 帶 `{uri, positions:[1]}` 時 **positions 被忽略、該 uri 全部出現都被刪**（臨時歌單 2→0）→ 無法只刪重複的其中一個；要保留一份只能「全刪再補加」，補加那份 added_at 變當天（`plans/spotify-dedupe-a/evidence/probe.txt`）
- 刪除歌單：`DELETE /me/library?uris=spotify:playlist:<id>`（實測可用）
- **2026-09-25 ~07:10 被限流**：當天累計約 12 次 export（每次全量翻頁數十個請求）+ 多次寫入後，`/playlists/*` 回 429 `Retry-After: 82482`（約 23 小時）；同時 `/me` 仍 200 → 限流是端點別、長時間的，不是 30 秒滾動視窗。對策：減少全量 export（只抓受影響歌單）、腳本遇 Retry-After > 120s 直接失敗不睡
- 來源：developer.spotify.com/documentation/web-api/tutorials/february-2026-migration-guide

## 關聯

- 執行紀錄：`plans/spotify-merge-mandarin/`、`spotify-merge-metal-eng/`、`spotify-move-flesh-juicer/`、`spotify-merge-anime-jpn/`、`spotify-dedupe-a/`、`spotify-distribute-wenqing-oldstyle-acoustic/`
- TODO.md、llm-wiki 無 Spotify 相關記錄（2026-09-09 查證）
