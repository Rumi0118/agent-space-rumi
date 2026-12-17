# todo — 12-16 PVPNew 賽季間無出口，整天空轉 11 小時、當天沒完成（2026-12-17 /game-log-review 發現）

## 事實（log 證據，Nikke_2026-12-16_Log.txt）
- 11:39:49 `PVPNew_Start` → 之後每約 21 秒一圈 `PVPNew_flow failed, retry`（每圈都 `detect Lobby`＝到得了競技場大廳，進不了特殊競技場清單）；每約 15 分 `ExitAPP`＋`PVPNew restart game`（11:54、12:10、12:32 … 14:28）。14:55:26 `[pic_click][wait] Failed: PVPspecial_tile.png`。
- 15:05:16 排程器 Lock cap（Nikke 持鎖 241 分）→ 強制停止；15:35:23 重啟後再進 PVPNew，同樣空轉到 ~18:42；18:49／19:07／22:55 又被 Stop-GameScripts；21:50:49 再進 PVPNew 又空轉到 22:52。
- 當天 PVPNew 之後的功能全沒跑：Ark、Buy、Interception、GetMail、GetAchievement、MissionSpe、MissionPass、InfinitePass，沒有 `Nikke_End`、沒有完成檔。
- 12-17 05:03:48 `PVPNew_Start` → 05:05:37 `Finish`（程式 Nikke.py 12-14 15:07 後沒改）。12-17 05:24 截圖 `Detail\052412_PVPchampion Fai.png` 顯示 SPECIAL 卡「剩餘 12 天」（賽季中）。

## 成因（待證，信心：中低）
- 假設：12-16 特殊競技場在賽季間（「離下一賽季」），`PVPspecial_tile.png` 在賽季間仍命中 0.999 但進不了清單（12-02 item 已查證過同一畫面：`todo-2026-12-02-pvpspecialnew-flow-failed-3-tries.md`）；PVPSpecialOffSeasonNew 只保護舊的 PVPSpecialNew，PVPNew（Nikke.py:1270）沒有賽季間出口。
- 缺證據：12-16 本機沒有 Nikke 的 PVP 失敗截圖（`*pvp_s1_ready_wa*` 是 PokeCard 的）；log 沒記失敗畫面。

## 待做（走 /game-fix）
1. 先補證據：PVPNew List 失敗時存一張截圖（診斷用），確認 12-16 到底是不是賽季間。
2. PVPNew 卡在「到得了大廳、進不了清單」的出口：依規則 10，出口必須有「確實沒辦法完成」的證據（例如 SPECIAL 卡的「離下一賽季」字樣），不用次數或時間門檻；有證據時本次略過該功能，不再整天空轉。
3. 空轉時要讓排程看得出（目前只能靠 Lock cap 240 分才被強制處理，擋了其他遊戲）。
4. 動到多步驟函式依規則 18 用 state flow（PVPNew 已是 run_flow，補 offseason 的 state 即可）。

## 不能說
- 未驗證前不能說成因就是賽季間。
- 與 OpenRemote list 停 15 分（12-16 12:10:42→12:25:54）、排程器 12-16 00:00–09:35 暫停是各自獨立的症狀，分開記。
