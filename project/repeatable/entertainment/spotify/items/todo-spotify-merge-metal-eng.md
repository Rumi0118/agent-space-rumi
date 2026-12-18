# spotify-merge-metal-eng（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-merge-metal-eng`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-merge-metal-eng/`（2 個文字檔）。
- 個資已換成佔位符。

---

# spotify-merge-metal-eng

> 起因：2026-09-25 使用者「接著把metal加到eng，然後metal要保留」。
> 沿用上一次合併（spotify-merge-mandarin）的規則：Eng 已有的歌（同 track id）跳過不加；Eng 不改名；Metal 保持原狀不刪。
> 執行前基準：`work-script/spotify/backup/2026-09-25T06-39-57/export.json`（Eng 344 首、Metal 24 首、同 id 重疊 5 首 → 預計加入 19 首）。

## Contract

objective: 把 Metal 中 Eng 沒有的歌依原順序接到 Eng 尾端；Eng 名稱不變；Metal 與其他所有歌單、已按讚歌曲完全不變。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-merge-metal-eng/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料窮盡枚舉 Eng（2lCuqsAIUx5Jx4IldMCicr）與 Metal（0RGoykRRoRkzIDAbhjfhFY）全部項目，產出待加入清單 = Metal 依原順序、排除 Eng 已有的 track id、排除清單內重複 id。
    scope: 兩個歌單全部項目；基準 344 + 24 = 368 項。
    verification: evidence 的 checked 等於即時兩歌單項目數總和；即時內容（uri+added_at）與基準不同即中止回報，不執行 O2。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: Eng 名稱仍為「Eng」，項目序列 = 原 Eng 全部項目（順序、uri、added_at 不變）+ O1 待加入清單（順序、uri 一致）。
    verification: 執行後重新匯出；前 344 項 uri+added_at 與基準相同，其後 uri 序列與待加入清單相同，總數 = 344 + 待加入筆數。任一不符即 RED。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: Metal 仍存在且名稱、項目（uri+added_at 序列）不變；其餘所有歌單與已按讚歌曲不變；歌單數不變（37）。
    verification: 執行後匯出與基準 export 逐歌單 diff：除 Eng 外每個歌單（含 Metal）id、名稱、uri+added_at 序列相同；歌單數相同；已按讚 uri 集合相同。任一差異即 RED。

completion: all outcomes GREEN

## 做法（非 Contract）

1. `verify-merge` 補上「不刪來源時，來源內容必須不變」的檢查（先前版本在未 unfollow 時略過來源歌單內容比對）。
2. `merge-plan 2lCuqs… 0RGoyk… <evidence>/merge-plan.json Eng` → 確認與基準一致 → `merge-apply` → `export` → `verify-merge`。
3. 不執行 `rename`、`unfollow`。

## Evidence

- outcome: O1
  checked: 368
  enumeration: "`evidence/merge-plan.json`（即時抓取 Eng 344 + Metal 24 = 368；與基準 export 06-39-57 逐項 uri+added_at 相同、Eng snapshot_id 相同）"
  findings:
    - id: F1
      location: Metal
      issue: 5 首與 Eng 同 id → 略過；待加入 19
      disposition: accept
    - id: F2
      location: Metal #1/#8
      issue: I Need a Hero — Graveworm 兩個不同 track id（B 類版本差異），依規則兩首都加入
      disposition: accept
- outcome: O2
  evidence: "`merge-apply` 加入 19/19，新 snapshot AAABb7QqsaZr8vhAeQ+o7zzWAydLMYZI；重新匯出 backup/2026-09-25T06-44-15 → `verify-merge` GREEN，Eng 344→363。套用前對同一 plan 跑 verify-merge 得 RED（負向測試，確認驗證器會抓到缺項）。輸出見 `evidence/verify.txt`"
- outcome: O3
  evidence: "同一次 `verify-merge`（已補上來源不刪時的來源內容比對）GREEN：Metal 名稱與 24 項 uri+added_at 不變、其餘 35 歌單不變、歌單數 37 不變、已按讚集合不變"
