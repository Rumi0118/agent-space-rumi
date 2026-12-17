# 工廠人形回收：含高星人形時回收失敗（2026-12-08）

使用者原話（22:34）：「工廠的人形回收／高星級的會回收失敗」「剛剛兩分鐘前就有一次」。

## 現象（log：Detail\GirlsFrontline_Dec_08.txt）

| 時間 | 事件 |
|---|---|
| 22:34:04 | `ExistClickRandom: RetireCheck.png`（選完按確定） |
| 22:34:10 | `WaitClickRandom: RetireDCheck.png`（按「拆解」） |
| 22:34:10–13 | `CancelSet End`：沒找到任何取消鈕，GunSell 當作完成 |
| 22:34:30 | `GFTitle` 的 `GFCancelSet` 按到 `Cancel5.png`（「✕取消」） |

- 22:24:17 按「拆解」→ 22:24:34 按 `Cancel5.png`，同一條鏈。
- 沒拆掉的證據：22:26:47、22:30:05 截圖軍營容量 511/510；四項資源 22:26 → 22:35 完全沒變。

## 成因

- 腳本本來就有處理：`GFGunSell` 按「拆解」後呼叫 `GFCancelSet(2)`（取消鈕往右 219 px＝確定），但在按下的同一瞬間就截圖比對，二次確認視窗還沒出現。12-07／12-08 共 48 次按「拆解」，沒有一次接到確定。
- 視窗畫面（22:49 實拍）：「當前選擇的目標中，存在高星級的稀有單位。即使如此也要拆解嗎？」按鈕「✕取消／✓確定」。
- `RetireDCheckHighLevel.png`（2017）與 `RetireCheck.png` 在這個視窗上實跑都比對不到（`RunFlow fail: sell`，22:49、22:53、23:00）。

## 裁示（2026-12-08 AskUserQuestion）

「現在修，一律按確定 (建議)」：另建 GFGunSellNew（舊函式保留），確認視窗出現就按確定；實跑看到軍營數下降才接上。要保留的人形請先上鎖。僅限本次修法。

## 修法（`GirlsFrontlineFactory.lua`）

- `GFRetireDismantleNew()`：按「拆解」→ 等 `Cancel5.png` 出現（5 秒內沒出現＝不需確認）→ `GFCancelSet(2)` → 視窗消失才 log `Retire high star confirm`；沒消失回 false 走重試。
- `GFGunSellNew(TYPE)`：state flow（retirePage → twoStar → sell），recover＝`GFTitle`。
- 改前快照：`D:\GameKnownGood\GF\2026-12-08_2243`。

## 完成判準

- [x] 有確認視窗的實際截圖
- [x] live：23:04:58 `Retire high star confirm`，軍營容量 511/510 → 499/510，`TestRun End: success`
- [x] 接進三個呼叫點後單跑最後版本：23:34:11 `Retire high star confirm`，23:36:53 `TestRun End: success`
- [ ] 正式排程跑到 `Retire high star confirm`；5 個排程日後移除舊 `GFGunSell`

## 最後版本單跑（2026-12-08）

- 第 1 次（23:09–23:24）：登入後畫面反應停住，`retirePage` 失敗一次、之後進不了工廠頁，撞到測試 900 秒上限（正式排程由 `GFIntoPage` 滿 5 次重開遊戲接手）。同型態見 `todo-combatpagefail-factorypagecheck-repeat-1203.md`（凍結為推測，未驗證）。
- 第 2 次（23:27–23:37）：進工廠頁重試 4 次後進入，回收完成；`GunSell` 2 分 55 秒。
- 23:37:42 切回 `Auto1.lua` 載入正式排程，鎖已釋放。

## 後果：22:38 進關跳過

- 倉庫滿時 `GFCombatEnter` 每次重進都呼叫 `GFMissionGunFull` → `GunPowerup`／回收；回收沒拆掉，倉庫一直滿。21:44、21:55、22:05、22:18、22:27、22:37 共 6 輪 `GunPowerup` 後，22:38:02 `CombatEnterFail`（`GirlsFrontlineMission.lua:165` 的 `tmp>5` break）。
- 之後 22:39、22:42 兩次 `GFMissionLongClickFail`（沒進到設置頁就往下做）。
- 12-08 稍早裁示這個跳過出口「下次發生再改」，本次即為發生。

## 2026-12-09 log-review gf（22:53）
- 正式排程確認事件：20:08:50 `Retire high star confirm`，20:08:55 `GunSell` 結束，無卡住。唯一未勾項（觀察正式排程）已看到一次；晉升仍需連續 5 排程日。

- 2026-12-11 game-log-review gf：`Retire high star confirm` 12-10 共 3 次（12:39:17、14:28:42、19:44:02），無失敗；12-11 至 08:52 尚無事件。連續日數累計中，晉升仍需 5 個排程日。
