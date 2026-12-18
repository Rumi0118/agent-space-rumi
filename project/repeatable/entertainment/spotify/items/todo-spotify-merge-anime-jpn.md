# spotify-merge-anime-jpn（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-merge-anime-jpn`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-merge-anime-jpn/`（2 個文字檔）。
- 個資已換成佔位符。

---

# spotify-merge-anime-jpn

> 起因：2026-09-25 使用者「接著動漫歌曲加到Jpn，然後動漫歌曲刪除」。
> 沿用規則：Jpn 已有同 track id 跳過；來源內自身重複只加一次；Jpn 不改名；驗證 GREEN 後才刪除 動漫歌曲。
> 執行前基準：`work-script/spotify/backup/2026-09-25T06-47-22/export.json`（Jpn 296、動漫歌曲 212，重疊 13、動漫歌曲內自身重複 9 → 預計加入 190）。

## Contract

objective: 把 動漫歌曲 中 Jpn 沒有的歌依原順序接到 Jpn 尾端，驗證無誤後刪除（取消追蹤）動漫歌曲；其他歌單與已按讚歌曲不受影響。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-merge-anime-jpn/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料窮盡枚舉 Jpn（5fxMLvFD80CkNTebIEp3MK）與 動漫歌曲（4HDYlEhvem7KQEGPaalO0F）全部項目，產出待加入清單 = 動漫歌曲依原順序、排除 Jpn 已有 id、排除清單內重複 id。
    scope: 兩個歌單全部項目；基準 296 + 212 = 508 項。
    verification: evidence 的 checked 等於即時兩歌單項目數總和；即時內容（uri+added_at）或 Jpn snapshot 與基準不同即中止回報，不執行 O2。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: Jpn 名稱仍為「Jpn」，項目序列 = 原 Jpn 全部項目（順序、uri、added_at 不變）+ O1 待加入清單（順序、uri 一致）。
    verification: 刪除來源前重新匯出並 `verify-merge`：前 296 項 uri+added_at 與基準相同、其後 uri 序列與待加入清單相同、總數 = 296 + 待加入筆數、動漫歌曲 內容不變。任一不符即 RED，且不執行 O3 的刪除。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 僅在 O2 GREEN 後，動漫歌曲 從歌單列表移除；其餘所有歌單與已按讚歌曲不變。
    verification: 刪除後匯出並 `verify-merge --after-unfollow`：列表不含 4HDYlEhvem7KQEGPaalO0F、歌單數 37 → 36、Jpn/動漫歌曲 以外每個歌單名稱與 uri+added_at 序列不變、已按讚集合不變。任一差異即 RED。

completion: all outcomes GREEN

## 做法（非 Contract）

1. `merge-plan 5fxMLv… 4HDYlE… <evidence>/merge-plan.json Jpn` → 與基準比對 → 負向測試 verify（預期 RED）。
2. `merge-apply` → `export` → `verify-merge`（O2）→ GREEN 才 `unfollow 4HDYlE…` → `export` → `verify-merge --after-unfollow`（O3）。
3. 刪除的歌單 90 天內可從 Spotify 帳戶頁復原；`evidence/merge-plan.json` 保有 動漫歌曲 完整清單。

## Evidence

- outcome: O1
  checked: 508
  enumeration: "`evidence/merge-plan.json`（即時抓取 Jpn 296 + 動漫歌曲 212 = 508；兩者與基準 06-47-22 逐項 uri+added_at 相同、Jpn snapshot 相同）"
  findings:
    - id: F1
      location: 動漫歌曲
      issue: 13 首 Jpn 已有 + 9 首來源內自身重複（原 A 類 9 組）→ 略過 22，待加入 190
      disposition: accept
- outcome: O2
  evidence: "`merge-apply` 190/190（snapshot AAABiceC…）；匯出 06-49-22 → `verify-merge` GREEN（前 296 項不變、後 190 項序列正確、動漫歌曲 未變）。套用前負向測試 RED。見 `evidence/verify.txt`"
- outcome: O3
  evidence: "O2 GREEN 後 `unfollow 4HDYlE…` → 列表 36 個；匯出 06-49-43 → `verify-merge --after-unfollow` GREEN（歌單 37→36、其餘 35 歌單不變、已按讚不變），Jpn 486 首。見 `evidence/verify.txt`"
