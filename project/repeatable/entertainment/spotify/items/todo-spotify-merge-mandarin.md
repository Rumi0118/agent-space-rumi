# spotify-merge-mandarin（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-merge-mandarin`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-merge-mandarin/`（2 個文字檔）。
- 個資已換成佔位符。

---

# spotify-merge-mandarin

> 起因：2026-09-25 使用者「先把1Sing和1Listen合併成Mandarin」。
> 使用者選擇（AskUserQuestion）：1sing 改名 + 併入 1Listen／1Listen 中 1sing 已有的歌跳過不加／合併完就刪掉 1Listen。
> 順序決定：合併 → 改名 → 最後才做 A 類去重複（`plans/spotify-dedupe-a/`，Contract 未 commit，待合併完成後依新狀態重寫）。
> 執行前基準：`work-script/spotify/backup/2026-09-25T06-12-54/export.json`（1sing 597 首、1Listen 189 首、同 id 重疊 26 首）。

## Contract

objective: 把 1Listen 中 1sing 沒有的歌依原順序接到 1sing 尾端，1sing 改名為 Mandarin，驗證無誤後刪除（取消追蹤）1Listen；其他歌單與已按讚歌曲不受影響。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-merge-mandarin/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料窮盡枚舉 1sing（3eElf6LPh3HhmJWS3ucv5H）與 1Listen（3xWU6Yc5amzrcf7Fd9toE9）全部項目，產出「待加入清單」= 1Listen 依原順序、排除 1sing 已有的 track id、排除清單內重複的 id。
    scope: 兩個歌單全部項目；基準 597 + 189 = 786 項。
    verification: evidence 的 checked 等於即時兩歌單項目數總和；若即時數量與基準（597/189）不同，中止並回報使用者重新確認，不執行 O2。待加入清單筆數與 id 列表存入 evidence。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 歌單 3eElf6LPh3HhmJWS3ucv5H 名稱為「Mandarin」，其項目序列 = 原 1sing 全部項目（順序、uri、added_at 皆不變）+ O1 待加入清單（順序、uri 一致）。
    verification: 執行後重新匯出；逐項比對：前 597 項 uri+added_at 與基準完全相同，其後項目 uri 序列與待加入清單完全相同，總數 = 597 + 待加入筆數；名稱 = "Mandarin"。任一不符即 RED。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 僅在 O2 GREEN 後，1Listen 從使用者歌單列表移除；其餘所有歌單（名稱、項目、順序）與已按讚歌曲不變。
    verification: 執行後匯出：/me/playlists 不含 3xWU6Yc5amzrcf7Fd9toE9；歌單數 = 基準 38 − 1；除 1sing/1Listen 外每個歌單 id、名稱、項目 uri+added_at 序列與基準相同；已按讚 uri 集合相同。任一差異即 RED。

completion: all outcomes GREEN

## 做法（非 Contract）

1. `spotify.js`：`auth --write`（加 `playlist-modify-public` `playlist-modify-private`）、`merge-plan`、`merge-apply`、`rename`、`unfollow`、`verify-merge`。
2. 加歌：`POST /playlists/{id}/items`，body `{ uris }`，每批 ≤ 100，不帶 position（附加在尾端）。
3. 加歌前比對 1sing snapshot_id 與 plan 時相同，不同即中止。
4. 改名：`PUT /playlists/{id}` `{ name }`。
5. 刪除 1Listen：`DELETE /me/library?uris=spotify:playlist:<id>`（2026-02 起取代 `/playlists/{id}/followers`）。僅在 O2 驗證 GREEN 後執行。Spotify 刪除的歌單 90 天內可從帳戶頁復原。

## Evidence

- outcome: O1
  checked: 786
  enumeration: "`evidence/merge-plan.json`（2026-09-25 06:3x 即時抓取：1sing 597 + 1Listen 189 = 786；與基準 export 逐項 uri+added_at 相同、1sing snapshot_id 相同）"
  findings:
    - id: F1
      location: 1Listen
      issue: 26 首與 1sing 同 id + 1Listen 內自身重複 1 首（披星戴月的想你）→ 共略過 27，待加入 162
      disposition: accept
- outcome: O2
  evidence: "`merge-apply` 加入 162/162（2 批），新 snapshot AAACfppCaJ0NPREIVdyQzkxlNhkFWj6/；`rename` 回讀名稱 = Mandarin；重新匯出 backup/2026-09-25T06-39-29 → `verify-merge` GREEN（前 597 項 uri+added_at 與基準相同、後 162 項 uri 序列與 plan 相同、總數 759）。輸出見 `evidence/verify.txt`"
- outcome: O3
  evidence: "O2 GREEN 後 `unfollow`（DELETE /me/library?uris=spotify:playlist:3xWU6Yc5amzrcf7Fd9toE9）→ 回讀列表 37 個、不含 1Listen；重新匯出 backup/2026-09-25T06-39-57 → `verify-merge --after-unfollow` GREEN（歌單數 38→37、其餘 36 歌單名稱與 uri+added_at 序列不變、已按讚集合不變）。輸出見 `evidence/verify.txt`"
