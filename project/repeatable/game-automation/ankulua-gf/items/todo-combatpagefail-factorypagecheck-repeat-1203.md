# 12-03 `CombatPageFail:FactoryPageCheck.png` 連續發生、每次走 ExitGame

**狀態**：待辦（open）
**發現日期**：2026-12-03（第29輪 log review，只查記錄、未改程式碼）

## 事實
- `Detail\GirlsFrontline_Dec_03.txt` 共 5 次，兩串：07:51:03、07:59:38、08:07:12；17:42:41、17:49:31。每次後面接 `ExitGame`。
- 07:51 那次前面：07:50:44 `WaitClickRandom: FactoryIcon.png` → 07:51:03 該快照。
- 兩串前後有 `GFTitle Round` 10 圈以上（`GFTitleLoop10` 0748／0755／1739）；0755 截圖是標題畫面「遊戲開始」，1739 截圖是標題畫面「正在登入」。
- 兩串之後腳本有繼續跑（08:30 CombatMoni、18:03 GetReward）。
- 程式路徑：`GirlsFrontline.lua:240`（`k>5` → Snapshot＋`GFExitGame()`）。
- 次數對照（Detail log 字串數）：11-28 1、11-29 2、11-30 0、12-01 0、12-02 0、12-03 5。
- 相關舊記錄：`done-team2-leader-dialog-stuck-since-1315.md` 第 45 行（10-02 18:26 同快照一次）。

## 不能說
- 失敗當下畫面是什麼（沒看到該快照的圖檔）、為何進不了工廠頁。
- 與 07:19～08:54 GF2 同時在跑是否有關（17:42 那串未查當時的其他腳本）。

## 第 34 輪（12-06，唯讀）
- 07:33、07:40 各 1 次 `CombatPageFail:FactoryPageCheck` → ExitGame（本段僅有的 2 次失敗型 ExitGame）。前面反覆點 `FactoryIcon`、GFTitle 0 秒就回，一直進不了工廠頁。
- 該快照在 `0AutoLog` 與 `Detail` 都找不到圖檔；快照名稱含 `:`（`GirlsFrontline.lua:240` `"CombatPageFail:"..check`），推測是檔名不合法而沒存成（推測，未實測）。圖沒存到＝失敗畫面一直看不到。


## 2026-12-06 game-fix --all gf 查證（未改碼）
- 12-06 當天共 6 次（07:33、07:40、12:43、12:51、13:59、14:05），每次 ExitGame＋GFTitle Round 約 4～5 分鐘。
- FactoryIcon.png 對目前主畫面離線比對 0.997（x=1187,y=255），樣板沒壞；問題是點了之後工廠頁沒開。
- 證據缺口確認：GirlsFrontline.lua:240 的 Snapshot 名稱含「:」，圖檔沒存下來。已用 adb 守候下一次失敗截圖，30 分鐘內沒再發生（間歇性）。
- 待裁示（不是 simply 限制，是改使用者程式碼）：把該 Snapshot 名稱的「:」拿掉，下次失敗就能看到畫面。

- 2026-12-06 使用者裁示「拿掉「:」(建議)」：GirlsFrontline.lua:240 的 Snapshot 檔名 "CombatPageFail:" 改為 "CombatPageFail_"（只改診斷截圖檔名，邏輯不動；備份 evidence/known-good-2026-12-06-inforoom/GirlsFrontline.lua）。下次發生時查 Detail 下 GirlsFrontlineCombatPageFail_FactoryPageCheck*.png 看工廠頁點擊後的畫面；此版尚未實跑看到截圖，item 維持開啟。

## 12-06 23:50~23:54 新證據：大廳畫面凍結
- 登入完成（23:51:00，BackToTitle 5min）後，FactoryIcon 連點 6 輪（23:51:04→23:53:15）無效。
- 腳本期間 adb 截圖（scratchpad/sched/s_5_*、s_6_*）md5 完全相同（7325110780f2），23:52:44~23:53:18 畫面一個 byte 都沒動（大廳有 Live2D 角色，正常會動）；程序 tw.txwy.and.snqx 存活、焦點在 UnityPlayerActivity。
- 23:53:16 第 6 輪失敗 → Snapshot CombatPageFail_FactoryPageCheck → GFExitGameNew 重開，畫面恢復變動（md5 46cf97e4c121）。
- 判讀：此次失敗成因是遊戲畫面凍結，不是樣板圖或點擊位置；既有 GFIntoPage 的 k>5 重開機制有救回來。
- 未知：為何登入後凍結（Nox 剩餘記憶體僅 536MB，Facebook 常駐）；是否能在 Lua 內低成本偵測凍結（偵測只能省約 1.5 分鐘/次，不改變重開成本）。待查：同類事件是否都在登入完成後立刻出現。

- 12-06 同一晚連續 4 輪「登入完成→FactoryIcon 失敗→GFExitGameNew→重登」：23:28:54、23:36:13、23:45:06、23:53:15 的 CombatPageFail_FactoryPageCheck，每輪約 8 分鐘（BackToTitle 4.6~6 分＋空轉約 2.3 分）。12-05 為 0 次；待查：12-06 為何每次登入後都凍結（Nox 剩餘記憶體 536MB 是候選，未證實）。

- 12-06 23:59 第 5 輪登入後 FactoryIcon 成功（scratchpad/sched/s_7_*：3 張 md5 皆不同），工廠流程完成（GunMade 4/4）。凍結為間歇性，非每次登入必發；既有 GFIntoPage k>5 重開機制 4 次皆救回。暫不另建凍結偵測：只能省約 2 分鐘/次，且頻率與成因未明（12-05 為 0 次），無依據的限制不加（規則 15）。後續觀察：每日 CombatPageFail_FactoryPageCheck 次數。

## 2026-12-08 交叉證據：畫面凍結
- 08:04–08:29 的 `GoInfoRoomFail`、`Wait_GetRewardSearchPage`、`Wait_OpenQuickPath_0827`、`CombatPageFail_FactoryPage` 截圖是同一幀（md5 只有 246426b2／f26a728e 兩種）：遊戲凍結至少 26 分鐘，08:30 重開遊戲才恢復。詳見 todo-gftitle-schedule-open-fail-1204.md。
- 14:38 正式再發生一次：登入完成（14:37:29）後連點 `FactoryIcon.png` 5 次都沒進頁面（每次約 18 秒），14:39:08 `ExitGame`。截圖 `Detail\GirlsFrontlineCombatPageFail_FactoryPageCheck.png.png` 是正常大廳畫面。單張截圖不能判定當下是否凍結；同日實測登入後自行恢復的停頓約 60～120 秒，本次重開發生在登入後約 100 秒。

## 2026-12-08 14:48～14:50（重開後登入的觀察）
- 14:48:43 回到標題完成後點 `FactoryIcon.png` 6 次（14:48:46、49:03、49:20、49:40、50:02、50:21），第 6 次才進頁面，距登入約 95 秒；期間畫面有在變（非凍結）。
- 重開門檻（點 5 次以上沒進就重開）與登入後停頓長度相當；一次重開本日實測約 9～10 分鐘（重新登入 8 分 43 秒）。樣本只有 14:39 與 14:48 兩次，門檻未改。

## 2026-12-08 追加

- 14:39:06、23:16:59 各一次 `CombatPageFail_FactoryPageCheck`。23:15–23:16 連按 5 次 `FactoryIcon.png` 畫面都停在大廳（`GFTitle` 1～2 秒即回到標題），走既有重開復原。
- 與 `runtime/OPERATION-DETAILS.md`「遊戲畫面凍結」的症狀相符；當下沒有做兩張截圖位元組比對，未證實。

## 2026-12-09 review
- 02:15:46 一次（冷啟動登入後，02:14:20～02:15:26 點 `FactoryIcon.png` 5 次），走既有重開復原。12-09 到 09:13 共 1 次。

## 2026-12-09 game-fix --all gf：改法與實測
- 12-09 共 4 次（02:15、13:34、14:25、14:33）。14:33 的 `CombatPageFail_FactoryPageCheck` 截圖（檔名已無「:」）是**點工廠後的「地鐵讀取畫面」**（提示文字＋隨機插圖），不是凍結的大廳；點 5 輪（約 100 秒）時讀取還沒完，就被當失敗重開（一次重開約 9～10 分鐘）。
- 改版：`GFScreenFrozenNew()`（連拍兩張，位元組完全相同＝凍結；12-06 23:52 實測凍結時 md5 相同）＋`GFIntoPageNew`（`GirlsFrontline.lua`）：點滿 5 輪未到頁面時，畫面有在變→記 Detail `GFIntoPageNew: screen changing, keep waiting` 並繼續等（不跳過）；畫面不變→才存 `CombatPageFail_` 快照並重開。已接入 `GirlsFrontlineFactory.lua:40`（FactoryPageCheck）與 `GirlsFrontlineInfoRoom.lua:7`（FactoryPage）；其他 `GFIntoPage` 呼叫點（戰鬥、編成、好友、研發）沒有失敗證據，暫維持舊版。
- 實測（單跑 TestMain）：畫面靜止（工廠頁／大廳）→ `true`（15:12:35、15:13:11）；登入轉圈期間畫面在變 → `false`（15:18:10）。**未實測真正的讀取畫面超過 100 秒的情況**（正常讀取約 1 秒，本機載入重時才會拖長，無法人為製造），待正式排程出現 `keep waiting` 才算看到確認事件。
- 注意：大廳在這台環境多數時候畫面是靜止的（30 張連拍位元組相同），所以「畫面相同」只代表「畫面沒變」，不等於遊戲當掉；這種情況維持原行為（重開）。12-06 判讀為「凍結」的 md5 相同證據同此限制。
- 觀察判準：Detail log 出現 `GFIntoPageNew: screen changing` 後，該次是否進到頁面（沒有隨後 `CombatPageFail`）。

## 2026-12-09 log-review gf（22:53）
- 今日 `CombatPageFail_FactoryPageCheck` 共 7 次；新版上線後 3 次（16:54、17:01、21:37），Detail 無 `keep waiting`，都走 ExitGame 重來。21:37 前 21:34 有 `GFTitleLoop10`（疑似登入後載入）。是否為真凍結需看對應 `GFFrz` 結果——目前 log 未記凍結判定結果，無法從 log 判斷（資訊不足，待 /game-fix 補一行判定 log）。

## 2026-12-10 game-fix --all gf（更正 12-09 22:53 的「資訊不足」）
- `GFIntoPageNew` 只有 `GFScreenFrozenNew()==true` 才會 `Snapshot("CombatPageFail_...")` 並 ExitGame；不凍結只寫 `keep waiting`。新版上線後的 3 次（16:54、17:01、21:37）都有 Snapshot、沒有 `keep waiting`，所以依程式路徑可確定 3 次判定皆為凍結，不需另加判定 log。
- 之後 12-09 22:53 至 12-10 12:37 無新 `CombatPageFail`。仍待：看到一次真的長載入被判「不凍結→keep waiting」的 live 事件，才能確認負向判斷。

## 12-12 10:20 舊版 GFIntoPage 仍在用（game-log-review）
- 10:20:17 `CombatPageFail_CombatMission.png` 後緊接 `ExitGame Start`。
- `CombatMission.png` 走的是舊 `GFIntoPage`（`GirlsFrontline.lua:322-325`，沒有凍結判斷），呼叫點 `GirlsFrontlineMission.lua:41,81,177,251,272`；`GFIntoPageNew` 目前只有工廠路徑使用。
- 建議（待 /game-fix）：這五個呼叫點改用 `GFIntoPageNew`，讓「讀取中」不重開。`GFIntoPageNew` 尚在晉升觀察期，仍需 live「畫面在變→keep waiting」事件（12-12 Detail 有 1 行 keep waiting，內容未逐行核對）。

## 2026-12-14 log-review gf（12-13、12-14）
- `CombatPageFail_FactoryPageCheck`：12-13 共 6 次（15:22、15:33、15:45、15:55、16:04、17:07），12-14 共 9 次（07:34、15:57、16:03、16:10、19:11、19:18、19:25、20:26、20:33）；另有 `CombatPageFail_EquipPowerupIcon` 16:16、20:05（12-13）與 20:42（12-14）。前幾日：12-10、12-11 為 0，12-12 為 1。
- 每次都走 ExitGame 重開重登；相鄰兩次 ExitGame 間隔 7～11 分鐘，是這兩天最大的時間損失。常成串發生（重開登入後第一個進工廠又失敗）。
- 20:32 Detail：`WaitClickRandom: FactoryIcon.png` 連 6 次（每次約 17 秒），表示樣板有對到且送出點擊，仍停在大廳（下一步 `GFTitle` 1 秒即認出首頁）。
- 失敗截圖是正常大廳；工廠按鈕上有「活動」角標。樣板仍對得到，角標不是「找不到圖示」的原因。
- `keep waiting` 兩天皆 0 次（`GFIntoPageNew` 晉升觀察：仍缺「畫面在變→繼續等」的確認事件）。
- 未知：點擊座標有沒有落在按鈕上、遊戲有沒有收到點擊（log 沒記座標）。
- 建議（待 /game-fix）：失敗前記 `FactoryIcon` 對到的座標，並在點擊後立即存一張截圖，先分清「點錯位置」「點了沒反應」「有反應但頁面沒載完」三者，再決定改法。

## 2026-12-17 log-review gf
- `CombatPageFail_FactoryPageCheck`：12-15 共 7 次（NAS 檔）、12-16 1 次（20:43）、12-17 1 次（15:54）。12-14 的 9 次之後明顯變少，原因沒有證據（程式未改，`GirlsFrontline.lua` 最後修改 12-09）。`keep waiting` 仍 0 次。
