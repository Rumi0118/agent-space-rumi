# spotify-distribute-wenqing-oldstyle-acoustic（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-distribute-wenqing-oldstyle-acoustic`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-distribute-wenqing-oldstyle-acoustic/`（3 個文字檔）。
- 個資已換成佔位符。

---

# spotify-distribute-wenqing-oldstyle-acoustic

> 起因：2026-09-25 使用者「文青和oldstyle幫我把裡面的歌分類，這兩個我也想刪除」→ 看完方案「文青和oldstyle照你說的分沒問題」；Acoustic 原本要加到 演奏，改為「acoustic不要放演奏 也幫我分類」，之後刪除 Acoustic。
> 分類依語言對應既有歌單（Mandarin＝華語含粵語、TWN＝台語、Eng、Jpn）；目標已有同 uri 則不加。逐首指派見 `evidence/assignment.json`。
> 待確認項採預設（使用者未改）：Time To Say Goodbye→Eng；彼個所在 維持只在 Mandarin；背叛→Mandarin；李香蘭 2003 版加入 Mandarin（與 2010 版並存）。
> 執行前基準：`work-script/spotify/backup/2026-09-25T07-07-40/export.json`（32 歌單；文青 34、OldStyle 31、Acoustic 5）。

| 目標 | 加入 | 基準 → 預期 |
|---|---|---|
| Mandarin | 29 | 759 → 788 |
| TWN | 1 | 183 → 184 |
| Eng | 10（文青 7、OldStyle 1、Acoustic 2） | 351 → 361 |
| Jpn | 2 | 486 → 488 |
| 已在目標、不動 | 28 | — |

## Contract

objective: 文青、OldStyle、Acoustic 每一首都依 assignment 存在於指定目標歌單（新增者接在尾端、依來源順序），之後刪除這 3 個來源歌單；其他歌單與已按讚歌曲不變。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-distribute-wenqing-oldstyle-acoustic/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料窮盡枚舉 3 個來源歌單（文青 77bCGx…、OldStyle 6CKn1n…、Acoustic 0BD2mb…）與 4 個目標歌單全部項目；每一首來源歌曲都有指派（目標或已存在），產出各目標的待加入清單。
    scope: 來源 34 + 31 + 5 = 70 首；目標 Mandarin 759、TWN 183、Eng 351、Jpn 486。
    verification: evidence 的 checked 等於即時來源項目總數（70）；即時來源與目標內容（uri+added_at）與基準相同，否則中止；assignment 未涵蓋的來源 uri 數 = 0；標為「已存在」者實際存在於至少一個目標；各目標待加入數與上表相同。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 4 個目標歌單各 = 基準序列（uri+added_at 不變）+ 待加入清單（uri、順序一致）；70 首來源歌曲每一首都存在於其指派目標或既有目標。
    verification: 刪除來源前重新匯出比對 4 個目標序列；逐首檢查 70 首的 uri 出現在指派目標（或 found_in 的目標）；3 個來源歌單內容仍與基準相同。任一不符即 RED，且不執行刪除。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 僅在 O2 GREEN 後刪除 3 個來源歌單；其餘所有歌單與已按讚歌曲不變。
    verification: 刪除後匯出：列表不含 3 個來源 id；歌單數 32 → 29；4 個目標以外的歌單名稱與 uri+added_at 序列不變；已按讚集合不變。任一差異即 RED。

completion: all outcomes GREEN

## 做法（非 Contract）

1. `spotify.js` 新增 `distribute-plan` / `distribute-apply` / `verify-distribute`（apply 分兩段：`--add` 與 `--delete-sources`，中間必須 verify GREEN）。
2. 每個目標加歌前比對 snapshot_id。
3. 先負向測試 verify（套用前應 RED）。
4. 刪除的歌單 90 天內可從帳戶頁復原；`evidence/distribute-plan.json` 保有來源完整清單。
5. **狀態**：2026-09-25 被限流中斷，2026-09-26 續跑完成（見 Evidence F2）。

## Evidence

- outcome: O1
  checked: 70
  enumeration: "`evidence/assignment.json`（70 首逐首指派）＋ `evidence/distribute-plan.json`（2026-09-25 即時抓取：來源 34+31+5=70、目標 759/183/351/486，與基準 07-07-40 逐項相同；problems 0；待加入 Mandarin 29、TWN 1、Eng 10、Jpn 2）"
  findings:
    - id: F1
      location: Acoustic
      issue: 5 首皆人聲翻唱，不適合 演奏；使用者改為依語言分類（Eng 2、其餘 3 首已在 Jpn/Mandarin）
      disposition: accept
    - id: F2
      location: distribute-apply --add（2026-09-25）
      issue: Eng 前被 429 限流 Retry-After 82482s；Mandarin/TWN 已寫入、Eng/Jpn 未寫入；2026-09-26 以可重跑模式續跑（Mandarin/TWN 判定已加完而跳過，Eng snapshot 未變 → 證實先前未寫入）
      disposition: fix
- outcome: O2
  evidence: "續跑 Eng +10、Jpn +2；匯出 2026-09-26T10-14-29 → `verify-distribute` GREEN（Mandarin 788、TWN 184、Eng 361、Jpn 488；各目標原序列 uri+added_at 不變、新增序列正確；70 首全部在目標中；3 來源刪除前未變）。見 `evidence/verify.txt`"
- outcome: O3
  evidence: "O2 GREEN 後刪除 文青、OldStyle、Acoustic；匯出 2026-09-26T10-14-52 → `verify-distribute --after-delete` GREEN（歌單 32→29、其餘 25 歌單不變、已按讚不變）。見 `evidence/verify.txt`"
