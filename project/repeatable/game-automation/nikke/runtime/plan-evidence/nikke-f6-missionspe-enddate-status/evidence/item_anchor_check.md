# item_anchor_check: 追加段（第 19 行起）每個非空、非標題行（含條列與非條列句）是否帶錨點〔…〕；NO_ANCHOR 數須為 0（重跑，擴及非條列句）
ANCHORED | 22:範圍：本 item 第 8、10、14–16、18 行的 8 個主張（C1–C8）逐項對 live 核對；上方原文各行保留不動，以下為現值更新／補充，不代表原文有誤。逐項判定表：plan 的 `evidence/audit_table.md`；錨點縮寫：LC＝`evidence/live_checks.txt`，MD＝`evidence/missionspe_daily.md`〔audit_table.md〕。
ANCHORED | 25:- （2026-10-14 實測）`Nikke.py:36` 工作樹值為 `datetime.date(2026,10,8)`〔LC (a1)〕。
ANCHORED | 26:- （2026-10-14 實測）game repo HEAD（d274376）的值為 `datetime.date(2026,10,1)`，與工作樹的差異是未 commit 的修改〔LC (a3)〕。
ANCHORED | 27:- （2026-10-14 實測）實際被執行的是工作樹，`SKL\Nikke.bat` 以 `-r ..\Nikke.sikuli` 啟動〔LC (b)〕。
ANCHORED | 28:- 歷史上的值：2026-09-07 的 commit 74c6273 為 9/11，2026-09-28 的 88845a0 為 10/1〔LC (a4)〕。
ANCHORED | 29:- 行號 36 仍是 `MissionSpeEndDate` 所在行〔LC (a1)〕。
ANCHORED | 32:- （2026-10-14 實測）跳過時 log 會印一行 `MissionSpe_skip`，不是完全沒有 log〔LC (c3)〕。
ANCHORED | 33:- 這一行自 initial commit d835f5c 就在程式碼裡〔LC (a6)〕。
ANCHORED | 34:- 09-11 之後的 log 快照內共有 14 筆 `MissionSpe_skip`（另有窗外的 06-25 檔 1 筆）〔MD「逐檔計數」、LC (d1)〕。
ANCHORED | 35:- 這一行只說明略過，仍不是錯誤訊號〔LC (c3)〕。
ANCHORED | 38:- （2026-10-14 實測，快照 19:45:36）game_day 10-08～10-14 每天只有 `MissionSpe_skip`、沒有 `Start mission`〔MD「逐檔計數」〕。
ANCHORED | 39:- game_day 10-03～10-07 每天有 `Start mission`〔MD「逐檔計數」〕。
ANCHORED | 40:- 由守門條件 `game_day < MissionSpeEndDate` 推得 10-03～10-14 區間的生效 EndDate 為 2026-10-08，與工作樹現值一致〔MD「生效值推導」R3、LC (c3)〕。
ANCHORED | 41:- 10-02 同日出現 skip（05:30:58）與 Start（23:06:30），兩者不能由同一個 EndDate 產生，表示兩輪 run 啟動時讀到的值不同；不判定是誰、為何、何時改的〔MD「生效值推導」R2〕。
ANCHORED | 42:- 10-01 只有 skip，只能推得 EndDate ≤ 2026-10-01〔MD「生效值推導」R1〕。
ANCHORED | 43:- 09-11～09-30 兩處來源皆無 log 檔，沒有資料可回答該段期間的狀況〔MD 開頭說明〕。
ANCHORED | 44:- 「跳過」不等於「停擺」：是否構成功能停擺取決於遊戲內目前有沒有限時活動，本次未開遊戲、未查證〔MD「生效值推導」末段〕。
ANCHORED | 47:- 缺少的證據：換圖與改 EndDate 是否依 `game-sikulix-nikke-limited-event-recapture` 執行的紀錄，或操作者的說明；需要使用者回答〔LC (a4)(a5)(a7)(a8) 只含 git 歷史與檔案 mtime，不含操作紀錄〕。
ANCHORED | 48:- 已收集的事實（不作結論）：EndDate 在 commit 74c6273（2026-09-07）為 9/11、在 88845a0（2026-09-28）為 10/1、工作樹為 10/8〔LC (a4)〕。
ANCHORED | 49:- 已收集的事實：這兩個 commit 都改了 MissionSpe 樣板圖變數行〔LC (a8)〕。
ANCHORED | 50:- 已收集的事實：`MissionSpeMissionRepeat` 現行引用的 `1790941405289.png` mtime 為 2026-10-02 19:43:25〔LC (a7)〕。
ANCHORED | 51:- 這些事實不能證明有沒有走該 SKILL〔LC (a4)(a7)(a8)〕。
ANCHORED | 54:- 提醒仍成立；`MissionSpeEndDate` 現值見上方 C1〔LC (a1)〕。
ANCHORED | 57:- F-OOS-1：`Nikke.py` 工作樹相對 game repo HEAD 有未 commit 差異，涉及第 36 行 `MissionSpeEndDate`（10/1→10/8）與第 42 行 `MissionSpeMissionRepeat`（`1790416638956.png`／0.80→`1790941405289.png`／0.90）〔LC (a3)〕。既有紀錄見 `runtime/PROCESS_LOG.md` 第 953 行與 `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 第 30 行。
ANCHORED | 58:- F-OOS-2：下列敘述與現況不同，本次不改：`STATE.md` 第 15、121 行；`agent/PROJECT.md` 第 124 行（`datetime.date(2026, 9, 11)`）、第 132／135 行（引用的行號 929／927，現為 939／937）；本 item 第 1 行標題「無異常訊號」（對照 C3）〔LC (a1)、LC (a6)〕。
ANCHORED | 61:- C6／Q1：EndDate 與樣板圖是否依 SKILL 換過？〔LC (a4)(a8)〕
ANCHORED | 62:- 是否要換成下一輪限時活動的樣板圖與 EndDate（走 `game-sikulix-nikke-limited-event-recapture`）？〔LC (f1)〕
ANCHORED | 63:- `Nikke.py` 未 commit 的差異是否 commit（game repo 規則 6，需使用者同意）？〔`agent/AGENT.md` 規則 6、LC (a3)〕
ANCHORED | 64:- `STATE.md`、`agent/PROJECT.md` 的過期敘述是否更新？〔audit_table.md F-OOS-2〕
ANCHORED | 67:- 本次只核 C1–C8；未開遊戲、未驗證目前是否有新活動；log 只查本機 0AutoLog 與 NAS Record 兩處，09-11～09-30 無檔〔MD 開頭說明、LC (d0)〕。
ANCHORED | 68:- 未改 `Nikke.py`、game repo、`STATE.md`、`agent/PROJECT.md`；本 item 與 `runtime/PROCESS_LOG.md` 只改工作區、未 commit〔evidence 的 `G1_game_repo_after.txt`、`post_edit_checks.txt`〕。
ANCHORED | 69:- 修改前全檔副本與 diff：plan 的 `evidence/item_before.md`、`evidence/item.diff`〔同左〕。
