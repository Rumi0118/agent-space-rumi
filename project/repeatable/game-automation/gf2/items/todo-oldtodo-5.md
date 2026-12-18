# 舊 TODO.md 第 5 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 5–16 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][使用者] GF2 10-07 驗證與 known-good 快照（需使用者操作；Claude 沒有 CRD 畫面、不能代跑）** <sonnet>
  Notes:
  背景：10-07 `GF2.py:409` 改 `<=`、Market 每周免費改動皆已部署但未 commit；動 live 前沒拍快照（`sop-known-good-snapshot.md` §3 要求）。`known-good.ps1 -Action list -Script GF2` 目前無任何快照。
  1. 拍快照——前置：GF2 沒在跑（semaphore 空閒），且今天 `0AutoLog\GF2_*_Log.txt` 有 `GF2_End` 無 Traceback（12:51–13:53 輪已符合）。
     `& <WORK-SCRIPT>\sikulix-known-good\known-good.ps1 -Action snapshot -Script GF2`
     預期：`D:\GameKnownGood\GF2\<日期_時間>\` 出現並含 `KNOWN-GOOD.txt`；無證據會拒絕（不要 `-Force`，除非另有證據）。
  2. 遊戲內看今天「活動每天三場資源」是否已消耗／領到（10-07 是活動最後一天）。回報：有／沒有。→ 才能結 `items/todo-f3-special-event-dates.md`。
  3. 遊戲內大廳看「遠航巡錄」入口是否還在。回報：在／不在（在的話哪個位置）。→ 對應 `items/todo-getreward-voyage-enterpage-force-break-1007.md`。
  4. 10-07 晚上輪（約 21:10）跑完後，叫 Claude 查：主 log 的 `LimitEvent_Complete LimitEvent daily mission`／`LimitEvent_Guild end`、`EnterPage_WhileForceBreak` 是否再現、Market 第三個樣本。
  完成定義：1 有快照；2、3 有使用者回報；4 有 log 查證結果寫回 STATE。
  邊界：GF2 正在跑時不要拍快照；`GF2.py`／`1791303854742.png` 的 commit 仍待使用者裁示（兩個 commit 用 HEAD 快照隔離），不在本項內。
