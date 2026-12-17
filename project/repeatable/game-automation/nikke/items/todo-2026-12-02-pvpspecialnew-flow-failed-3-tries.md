# todo — PVPSpecialNew 12-02 `flow failed 3 tries`（2026-12-02）

## 事實
- `Nikke_2026-12-02_Log.txt` 14:09:57 `PVPSpecialNew_flow failed 3 tries`；12-01 同功能第 1、2 場有跑。成因未查（只有 log 一行，尚未對照當時畫面）。

## 待做
- /game-fix 時對照 14:09 前後 log 與畫面判定卡在哪個 state；本 item 只記事實。

## 不能說
- 不能說與 SimNew／GF2 視窗覆蓋有關；沒有證據，且與其他症狀分開記（不合併成同一原因）。

## 2026-12-04 /game-fix 查證（成因）
- 截圖 `\192.168.14.14\OldData\00 Old Game Log\Record\Detail\140905_PVPSpecialFlowF.png`：停在競技場大廳，SPECIAL 卡顯示「離下一賽季 13小時50分鐘」（賽季間，不能進）；新人競技場卡顯示「距離賽季結束」。
- 入口樣板 `PVPspecial_tile.png` 在該畫面仍命中 0.999 於 (1005,540)，點得到但進不去 `PVPspecial_list`，3 次都失敗。12-02 14:04–14:09 與 21:04–21:09 兩輪相同。
- 修法方向：SPECIAL 卡上的「離下一賽季」→ 本次略過（卡片範圍內判斷；冠軍卡也會出現同樣字樣）。樣板從上述截圖裁，另建新版函式；live 只能在下次賽季間看到。

## 2026-12-04 實作
- `PVPSpecialOffSeasonNew()`：競技場大廳的 SPECIAL 卡範圍內看到 `PVPspecial_offseason.png` → 印 `PVPSpecialNew_skip offseason` 後返回；否則呼叫 `PVPSpecialNew()`。已接主流程。
- 離線：6 張賽季間失敗截圖 0.981–1.0 命中，冠軍卡畫面無命中。
- 單跑（10:32–10:38，賽季中）：照常進清單、無 `flow failed`、鎖已放。
- 尚未驗：賽季間 skip 分支（要等下一次賽季間的排程 log）。

## 2026-12-12 /game-fix --all 查證
12-09～12-12 有賽季相關紀錄；賽季間 skip 分支仍待下次賽季間排程 log 確認。
