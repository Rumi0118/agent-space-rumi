# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-09-09 · 建立六檔骨架

**使用者要求**：使用者手動建立空資料夾 `project/repeatable/entertainment/spotify/`，要求把專案補齊，並指定專案記錄方法比照 "Home Assistant 專案補齊" 這個對話視窗的做法。

**做了什麼**

1. 讀 "Home Assistant 專案補齊" session 的 transcript，確認六檔骨架格式（`INDEX.md` / `requirements-raw.md` / `agent/AGENT.md` / `agent/PROJECT.md` / `runtime/RESUME.md` / `runtime/PROCESS_LOG.md`）與新領域登記慣例。
2. 讀 root `TAXONOMY.md`／`CONTRACT.md`，確認登記規則與完成標準門檻（本次純骨架建立，不涉及需窮盡檢查的義務，不需開 `plans/`）。
3. 查 `TODO.md`、`llm-wiki` 有無 Spotify 相關背景資料——**沒有查到任何既有記錄**，本專案是完全空白起點，跟 home-assistant-maintain（有 TODO/wiki 背景可反推）不同。
4. 發現同一個新設 `entertainment` 領域下還有 `free-game`（免費遊戲領取提醒）專案，由另一個 session（「免費遊戲領取提醒」）同時在建立骨架與登記領域，目前該 session 卡在 session limit、尚未實際寫入任何檔案——本次操作與其無實質衝突，但兩邊都會碰 `TAXONOMY.md`/`TAXONOMY.rules.json`，之後若發現內容被覆蓋需重新核對。
5. 補上六份文件；`agent/PROJECT.md` 因無背景資料，內容以「待補充」問題清單為主，不硬湊內容。
6. 同步更新 root `TAXONOMY.md` 與 `TAXONOMY.rules.json`，登記新領域 `entertainment`（比照 2026-09-08 `home-assistant` 新增領域的登記方式）。

**沒有做的事**

- 沒有對 Spotify 帳號做任何實際操作、查證或存取方式的確認。
- 沒有假設「整理」的具體定義——使用者只給了一句話的目標，具體範圍留待下次確認。
- 沒有動 `free-game/` 資料夾內容——那是另一個 session 的範圍。


## 2026-09-24~25 · 選定 Web API、寫唯讀腳本

**使用者要求**：問「已經有方案了嗎」→ 回答無；問 API 怎麼取得 → 使用者給 Client ID。

**做了什麼**
1. 查證 Spotify 2026-02 Dev Mode 新規（Premium 必要、5 使用者、歌單 items 僅限自己擁有/共編、/tracks→/items 改名），記入 agent/PROJECT.md。
2. 建 work-script/spotify/spotify.js（auth/export/dupes，全唯讀）＋ config.json；.gitignore 加 token 與 backup/。
3. 背景跑 auth，5 分鐘內使用者未完成同意 → 逾時失敗。

**沒有做的事**
- 沒有任何寫入 Spotify 的動作；腳本也沒有寫入功能。
- 「整理」範圍（a–e）使用者尚未回答。

## 2026-09-25 · 首次匯出 + 合併 1sing/1Listen → Mandarin

**使用者要求**：只處理 A 類重複；另要歌單改名與合併；「先把1Sing和1Listen合併成Mandarin」。選擇：1sing 改名 + 併入、1sing 已有的歌跳過、合併完刪 1Listen。

**做了什麼**
1. 第二次 auth 成功 → export（38 歌單、2315 列）→ dupes（A 21 / B 121 / C 137）。
2. 決定順序：合併 → 改名 → 最後去重複（合併會把跨歌單重複變成同歌單重複）。
3. 開 `plans/spotify-merge-mandarin/`，Contract 先 commit（c769b4c）再改腳本。
4. auth --write → merge-plan（786 checked，加 162、略過 27）→ merge-apply → rename → export → verify GREEN → unfollow 1Listen → export → verify GREEN。

**踩到的**
- bash `node -e "..."` 內含反引號會被 shell 當命令替換，寫 md 時弄壞內容 → 改用 Write/Edit 工具寫文件。
- 2026-02 起刪歌單改用 `DELETE /me/library?uris=spotify:playlist:<id>`，`/playlists/{id}/followers` 已移除。

**沒有做的事**
- A 類去重複尚未執行（Contract 需依合併後狀態重寫）。

## 2026-09-25 · Metal→Eng、3 首搬到 Mandarin、動漫歌曲→Jpn、A 類去重複、刪空歌單

**使用者要求**：「metal加到eng，然後metal要保留」→「那三首幫我改放去mandarin」→「動漫歌曲加到Jpn，然後動漫歌曲刪除」→「目前就這樣」→「空的歌單一併刪掉」→（探測後）「用A沒問題」。

**做了什麼**
1. 各自開 plan、Contract 先 commit：spotify-merge-metal-eng / spotify-move-flesh-juicer / spotify-merge-anime-jpn / spotify-dedupe-a。
2. 每次 apply 前先以套用前狀態跑 verify，確認得到 RED（負向測試），證明驗證器有效。
3. 合併後重掃 A 類：21 → 11 組（動漫歌曲 9 組、1Listen 1 組在合併時被「來源內重複只加一次」吸收），合併沒有產生新 A 類。
4. probe-remove 實測 positions 被忽略 → 依 Contract 中止回報 → 使用者選 A → `contract-amend:` commit（c2c7050）→ 全刪再補回 → GREEN，獨立 dupes 重掃 A=0。

**踩到的**
- verify-merge 原本在「來源保留」時沒比對來源內容，Metal→Eng 時補上。
- Edit 工具的 old_string 結尾空白會被吃掉（`const args =process...`），不影響執行。

**沒有做的事**
- B 類、C 類不處理（使用者決定）。
- 沒有 push。

## 2026-09-25 · 文青／OldStyle／Acoustic 依語言分類（限流中斷）

**使用者要求**：列出自建歌單 →「Acoustic加到演奏然後acoustic刪除／文青和oldstyle幫我把裡面的歌分類，這兩個我也想刪除」→ 看完方案「照你說的分沒問題／acoustic不要放演奏 也幫我分類」→「那先把現況記錄回專案 我之後再指示」。

**做了什麼**
1. 依語言指派 70 首（Mandarin 29、TWN 1、Eng 10、Jpn 2、已在目標 28），`evidence/assignment.json`；Acoustic 5 首為人聲翻唱，提醒後改依語言分類。
2. Contract commit（90b33c6）→ `distribute-plan`（checked 70、problems 0）→ 負向測試 RED。
3. `distribute-apply --add`：Mandarin +29、TWN +1 完成；Eng 時 429 `Retry-After: 82482`（~23h），腳本原本會睡 23 小時 → 手動停止。
4. 腳本修正：Retry-After > 120s 直接失敗；`--add` 可重跑（已加完的目標跳過）。
5. 單一請求探測：`/me` 200、`/playlists/*` 仍 429 → 端點別限流。

**沒有做的事**
- Eng +10、Jpn +2、刪 3 個來源歌單、O2/O3 驗證 → 等解封（約 2026-09-26 06:00）且使用者指示後再做（RESUME「進行中」有步驟）。


## 2026-09-26 · 限流解封後續跑分類

**使用者要求**：「應該已經解封了，再幫我試一次」。

**做了什麼**
1. `distribute-apply --add`（可重跑模式）：Mandarin、TWN 判定已加完跳過；Eng +10、Jpn +2（Eng snapshot 未變 → 證實 09-25 中斷時未寫入）。
2. export → `verify-distribute` GREEN（O2）→ 刪 文青/OldStyle/Acoustic → export → `verify-distribute --after-delete` GREEN（O3）。
3. 歌單 32 → 29；TODO 項目勾選完成。

**備註**：本次只跑 2 次 export，未再觸發限流。
