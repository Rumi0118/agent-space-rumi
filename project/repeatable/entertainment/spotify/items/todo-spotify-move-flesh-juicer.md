# spotify-move-flesh-juicer（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-move-flesh-juicer`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-move-flesh-juicer/`（2 個文字檔）。
- 個資已換成佔位符。

---

# spotify-move-flesh-juicer

> 起因：2026-09-25 使用者「那三首幫我改放去mandarin不要放到eng」——指上一輪 Metal→Eng 合併帶進 Eng 的 3 首中文歌（Flesh Juicer 相關）。
> 規則沿用：Mandarin 已有同 track id 就不重複加入。Metal 不動（3 首仍留在 Metal）。
> 執行前基準：`work-script/spotify/backup/2026-09-25T06-44-15/export.json`（Eng 363、Mandarin 759）。

| Eng 位置 | uri | 歌名 | Eng 內次數 | Mandarin 已有 |
|---|---|---|---|---|
| 356 | spotify:track:7tSQNEH85j8S3Z9vjEkQP0 | 打開太陽 - 美聲版 | 1 | 是 |
| 357 | spotify:track:1quWyVt14EILpUmzp6maUQ | 打開太陽 | 1 | 否 → 加入 |
| 358 | spotify:track:6zDezEszlIYJzpBXtqB7Tc | 關閉太陽 (Live in Roar Now! Bangkah) | 1 | 是 |

## Contract

objective: 3 首從 Eng 移除；Mandarin 含有這 3 首（僅補加原本沒有的）；其他任何歌單與已按讚歌曲不變。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-move-flesh-juicer/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料確認 3 個 uri 在 Eng 各恰出現 1 次、在 Mandarin 的有無，產出移動清單。
    scope: Eng 與 Mandarin 全部項目；基準 363 + 759 = 1122 項。
    verification: evidence 的 checked 等於即時兩歌單項目數總和；即時內容（uri+added_at）與基準不同、或任一 uri 在 Eng 次數 ≠ 1，即中止回報。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: Eng = 基準序列去掉這 3 項（其餘順序、uri、added_at 不變，共 360）；Mandarin = 基準序列 + 尾端補加 Mandarin 原本沒有的 uri（預計 1 首，共 760）。
    verification: 執行後重新匯出逐項比對上述兩個序列；任一不符即 RED。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 除 Eng、Mandarin 外所有歌單（含 Metal）名稱與 uri+added_at 序列不變；歌單數 37 不變；已按讚集合不變。
    verification: 執行後匯出與基準逐歌單 diff；任一差異即 RED。

completion: all outcomes GREEN

## 做法（非 Contract）

1. `spotify.js` 新增 `move-plan` / `move-apply` / `verify-move`。
2. 先加到 Mandarin，再從 Eng 刪（中途失敗時最多是兩邊都有，不會兩邊都沒有）。
3. 刪除用 `DELETE /playlists/{id}/items` `{ items: [{uri}], snapshot_id }`；因每個 uri 在 Eng 只出現 1 次，「以 uri 刪除是否刪全部出現」的未知行為不影響結果。
4. 驗證器先以套用前狀態跑一次，預期 RED（負向測試）。

## Evidence

- outcome: O1
  checked: 1122
  enumeration: "`evidence/move-plan.json`（即時抓取 Eng 363 + Mandarin 759 = 1122；與基準 06-44-15 逐項 uri+added_at 相同；3 個 uri 在 Eng 各 1 次；Mandarin 已有 2 首）"
  findings:
    - id: F1
      location: Mandarin
      issue: 打開太陽 - 美聲版、關閉太陽 已在 Mandarin → 不重複加入，只補 打開太陽 1 首
      disposition: accept
- outcome: O2
  evidence: "`move-apply`：Mandarin 加 1 首（snapshot AAACgMFI…）→ Eng 刪 3 首（snapshot AAABcKYy…）；重新匯出 06-47-22 → `verify-move` GREEN（Eng 360、Mandarin 760，其餘項目 uri+added_at 不變）。套用前同一驗證得 RED（負向測試）。見 `evidence/verify.txt`"
- outcome: O3
  evidence: "同一次 `verify-move` GREEN：Eng/Mandarin 以外 35 歌單（含 Metal）名稱與序列不變、歌單數 37、已按讚集合不變"
