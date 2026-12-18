# spotify-dedupe-a（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/spotify-dedupe-a`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/spotify-dedupe-a/`（4 個文字檔）。
- 個資已換成佔位符。

---

# spotify-dedupe-a

> 起因：使用者「我的預期只有處理A類」（A 類 = 同一歌單內同一 track id 出現多次），合併/改名完成後執行；以及「空的歌單一併刪掉」。
> 2026-09-25 合併後重新掃描：`work-script/spotify/backup/2026-09-25T06-51-22/`（36 歌單、自有 20）→ A 類 11 組（每組恰 2 次）、自有空歌單 4 個。清單已在對話中列給使用者並獲確認。
> 前一版草稿（21 組，合併前數字）從未 commit，已由本版取代。B 類、C 類不在範圍。

| 歌單 | 歌曲 | 保留位置 | 刪除位置 |
|---|---|---|---|
| Mandarin | 心愛的再會啦 — Wu Bai | 97 | 202 |
| TWN | 叫阮的名 — 巫啟賢 | 57 | 58 |
| Eng | Believer | 65 | 106 |
| Eng | Take on Me | 112 | 148 |
| Eng | Attention | 118 | 209 |
| Eng | We Don't Talk Anymore | 119 | 188 |
| Eng | Stand By Me — Ben E. King | 129 | 298 |
| Eng | Stand by Me — Seal | 131 | 299 |
| Eng | Hey, Soul Sister | 143 | 164 |
| Eng | Bubbly | 147 | 174 |
| Eng | Kiss Me | 169 | 191 |

空歌單：我地最愛（1moTAWsIc11lORM6v8RBYW，**不是** 88 首的同名歌單）、我的播放清單 #21（29sueTWHsCVXCBwT7QvGAr）、Windows Media Player（2xwZHLKnFjEytP0BZqDo2W）、iTunes（1Owi4A21HMz1Vtq0gjH6f1）。

## Contract

objective: 自有歌單內每組同 id 重複只留原始位置最前的一次；4 個空歌單刪除；其他任何歌單、項目、順序與已按讚歌曲不變。

inherits: project/repeatable/entertainment/spotify/agent/PROJECT.md

targets:
  - plans/spotify-dedupe-a/**
  - work-script/spotify/spotify.js
  - project/repeatable/entertainment/spotify/**

outcomes:
  - id: O1
    kind: audit
    statement: 以即時 API 資料窮盡枚舉所有自有（owner=本人或 collaborative）歌單，列出全部同 id 重複（歌單、uri、全部出現位置）與全部 0 項目歌單。
    scope: /me/playlists 中自有歌單，基準 20 個。
    verification: evidence 的 checked 等於即時枚舉到的自有歌單數；重複清單與空歌單清單須與上表逐筆一致（11 組、4 個），不一致即中止回報、不執行 O2/O3。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 上表 11 組各在所屬歌單內恰剩 1 次，位於原始最前那一次的位置；受影響歌單（Mandarin、TWN、Eng）uri 序列 = 基準序列去掉「刪除位置」那幾項。added_at 除這 11 個保留項外全部與基準相同（這 11 項因 API 限制為重新加入，added_at 允許變為執行當天——contract-amend，見下方 Amendment）。
    verification: 執行後重新匯出，對 Mandarin/TWN/Eng 逐項比對：uri 序列 = 基準扣除刪除位置；非保留項 uri+added_at 與基準相同；11 個保留項 added_at 為執行當天日期；20 個自有歌單中非空者同 id 重複數 = 0。任一不符即 RED。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 4 個空歌單不在歌單列表；其餘歌單（含 88 首的「我地最愛」）名稱與 uri+added_at 序列不變；歌單數 36 → 32；已按讚集合不變；測試用臨時歌單不殘留。
    verification: 執行後匯出與基準逐歌單 diff；列表不含 4 個 id；歌單數 = 32；無名稱以 `zz-probe` 開頭的歌單；已按讚 uri 集合相同。任一差異即 RED。

completion: all outcomes GREEN

## Amendment（2026-09-25）

- 探測結果：`DELETE /playlists/{id}/items` 忽略 positions，該 uri 全部出現都被刪（臨時歌單 2→0，`evidence/probe.txt`）。
- 依做法第 3 點中止並回報；使用者選方案 A：「用A沒問題」＝全刪該 uri 再於原保留位置補加一次，接受 11 個保留項 added_at 變當天。
- 變更範圍：僅 O2 的 added_at 條件對 11 個保留項放寬；scope、其餘驗證不變。

## 做法（非 Contract）

1. **探測**：`DELETE /playlists/{id}/items` 官方文件只列 `{uri}`，未說明是否刪掉該 uri 全部出現。建私人臨時歌單 `zz-probe-<時間>`，放同一首 2 次，送 `{ items:[{uri, positions:[1]}], snapshot_id }`，看剩 1 次（支援位置刪除）或 0 次（整批刪）。探測後刪除臨時歌單。
2. 支援位置刪除 → 每個歌單一次 DELETE，帶 plan 時 snapshot_id 與全部刪除位置。
3. **不支援** → 中止，回報使用者（替代方案會讓保留項 added_at 變今天，違反 O2），不自行放寬。→ 實際結果：不支援，使用者選方案 A（見 Amendment）：每歌單一次 DELETE 移除重複 uri 的全部出現，再依「最終序列中的位置」由小到大逐一 `POST {uris:[uri], position}` 補回。
4. 刪空歌單前即時確認仍為 0 項目；非 0 即跳過並回報。
5. 刪除的歌單 90 天內可從 Spotify 帳戶頁復原。

## Evidence

- outcome: O1
  checked: 20
  enumeration: "`evidence/dedupe-plan.json`（即時枚舉自有歌單 20 個：重複 11 組 = Mandarin 1、TWN 1、Eng 9，每組 2 次；空歌單 4 個；與上表逐筆一致；各歌單內容與基準 06-51-22 相同）"
  findings:
    - id: F1
      location: DELETE /playlists/{id}/items
      issue: positions 被忽略，同 uri 全部出現都被刪（evidence/probe.txt：2→0，臨時歌單已刪、無殘留）
      disposition: accept
- outcome: O2
  evidence: "`dedupe-apply`（evidence/apply.txt）：各歌單一次 DELETE 後依最終位置補回（Mandarin 97；TWN 57；Eng 65,111,117,118,128,130,142,146,166）；匯出 06-58-18 → `verify-dedupe` GREEN（Mandarin 760→759、TWN 184→183、Eng 360→351；uri 序列 = 基準扣刪除位置；非保留項 added_at 不變；11 保留項 added_at = 2026-09-25）；獨立重跑 `dupes` A=0。套用前同一驗證 RED（負向測試）。見 evidence/verify.txt"
- outcome: O3
  evidence: "同一次 `verify-dedupe` GREEN：4 個空歌單不在列表、歌單 36→32、其餘歌單（含 88 首的 我地最愛）序列不變、無 zz-probe 殘留、已按讚不變"
