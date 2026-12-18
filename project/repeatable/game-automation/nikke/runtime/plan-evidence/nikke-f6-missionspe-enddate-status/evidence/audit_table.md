# O1 audit table（checked = 8；基準 B-item，F6 item 18 行）

證據錨點：LC＝`evidence/live_checks.txt`（段名 (a1)…(f2)）；MD＝`evidence/missionspe_daily.md`（段名「逐檔計數」「逐事件」「生效值推導」）。

| # | F6 item 原文片段 | live 核對 | disposition（J1）與理由 |
|---|---|---|---|
| C1 | 第 8 行 `Nikke.py:36`：`MissionSpeEndDate = 2026-09-11` | LC(a1)：第 36 行現為 `datetime.date(2026,10,8)`；LC(a3)：工作樹相對 HEAD 有未 commit 差異，HEAD 值 `datetime.date(2026,10,1)`；LC(a4)：歷史值 07-23→08-12→07-30→08-06→08-20→09-11（74c6273，2026-09-07）→10-01（88845a0，2026-09-28）。行號 36 仍正確，值已不是 2026-09-11 | **fix**（與 J1'' 一致）：現值更新，原文保留 |
| C2 | 第 8 行 到期後 `MissionSpe()` 整段跳過 | LC(c3)：守門 `if MissionSpe and game_day < MissionSpeEndDate:` 不成立時走 `else: savelog(1,"MissionSpe","skip")`，整段挑戰／簽到不執行；MD 逐事件：10-08 起 skip 後無 Start／challenge／dailyget | **accept**：原文仍成立 |
| C3 | 第 8 行 跳過時「靜默、無 log 異常——不會有任何錯誤訊號」 | LC(c3)、LC(a6)：跳過時有一行 `MissionSpe_skip`（自 initial commit d835f5c 第 1038 行就存在）；MD 逐檔計數：skip 欄 10-01、10-02、10-08～10-14 共 14 筆（另窗外 06-25 檔 1 筆，見 LC (d1)）。該行不是錯誤訊號 | **fix**（與 J1'' 一致）：補充「log 有 `MissionSpe_skip` 一行」，仍非錯誤訊號 |
| C4 | 第 10 行 disposition accept；重抓圖走 `game-sikulix-nikke-limited-event-recapture` | LC(f1)：`skills/game-sikulix-nikke-limited-event-recapture/` 存在，含 README.md、SKILL.md | **accept** |
| C5 | 第 14 行 「已過期 6 天（今日 2026-09-17）」 | LC(f2)：2026-09-17 − 2026-09-11 ＝ 6 天；屬基準日 2026-09-17 的歷史敘述（`item_before.md` 第 14 行） | **accept**（基準日歷史，不改） |
| C6 | 第 15 行 Q1：到期前有沒有走該 SKILL 換下一輪樣板圖／`EndDate`？ | LC(a4)(a5)(a7) 只能列事實：`EndDate` 在 09-07（74c6273）為 9/11、09-28（88845a0）為 10/1、工作樹為 10/8；MissionSpe 樣板圖變數於 09-07、09-28 的 commit 亦有變動；`1790416638956.png` mtime 2026-09-26 17:57、`1790941405289.png` mtime 2026-10-02 19:43。這些事實不能證明「有走該 SKILL」或「已重抓」 | **defer**：缺的是 SKILL 執行紀錄／操作者說明（需使用者回答）；只列事實，不下結論 |
| C7 | 第 16 行 Q2：目前 `MissionSpe()` 是不是正在靜默跳過？ | MD 生效值推導：R3（10-03～10-14）max(下限)＝min(上限)＝2026-10-08，與工作樹現值一致；10-08～10-14（NAS 10-08～10-12、本機 10-13～10-14）每天都只有 skip，無 Start。09-11～09-30 無檔，無資料 | **fix**（與 J1'' 一致）：以 log 為準回答「10-08～10-14 跳過中」；「跳過≠停擺」，遊戲內有無活動本次未查（J2(e)） |
| C8 | 第 18 行 下次應核對 `Nikke.py:36` 現在的值是否已更新 | 提醒本身仍成立；現值見 C1（LC(a1)） | **accept**（現值記在追加段，指向 C1） |

列數 ＝ 8；C1–C8 各出現一次；disposition 與 J1'' 完全一致（fix＝C1、C3、C7；accept＝C2、C4、C5、C8；defer＝C6）。

## 範圍外發現（皆 defer，不改任何檔）

- **F-OOS-1**：`Nikke.py` 工作樹相對 game repo HEAD（d274376）有未 commit 差異——第 36 行 `MissionSpeEndDate`（10-01→10-08）與第 42 行 `MissionSpeMissionRepeat`（`1790416638956.png`／0.80 → `1790941405289.png`／0.90）（LC(a3)）。實際被執行的是工作樹（`SKL\Nikke.bat` 的 `-r ..\Nikke.sikuli`，LC(b)）。由逐事件表推得的生效值 10-08（MD R3）與工作樹值一致、與 HEAD 值 10-01 不同。既有紀錄僅 `runtime/PROCESS_LOG.md:953` 與 `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md:30`。是否 commit 這些差異屬 game repo 規則 6，待使用者決定。
- **F-OOS-2**：過期指標（不改）：`STATE.md` 第 15、121 行、`agent/PROJECT.md` 第 124 行（`datetime.date(2026, 9, 11)`）、第 132／135 行（引用行號 929／927，現況為 939／937）、F6 item 第 1 行標題「無異常訊號」（與 C3 的 live 結果不同）。
