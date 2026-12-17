# 免費快速殲滅（GetRewardQuickNew）在遊戲載入中就 skip，當天免費次數沒用到

## 症狀（2026-12-10 /game-log-review，只記事實）
- 05:09:54 `GetResourceQuick` 開始；05:15:53 `GetRewardOpenFa` 截圖是遊戲「LOADING…14%」畫面；05:15:59 `Failed: 1722241301137.png`；05:16:15 `GetResourceQuick skip`（沒按「進行殲滅」）。
- 05:21:55、05:27:42 又兩次 `GetRewardOpen` 失敗（`GetRewardDefense_Start` 重進）。尚未在 12-10 看到成功開出彈窗的紀錄。
- 12-10 04:00 重置後的第一次免費次數沒用到；`GetResourceQuick skip` 在這裡是「彈窗根本沒開」，不是新防護判斷付費而擋下。

## 與 12-09 的關係
- 12-09 14:24 冷啟動單跑也是同一種：`Failed: 1722241301137.png` → skip。這次是排程實跑再次出現，且發生在 EnterGame 之後的 BackTitle 重載。
- 新防護「按鈕置中才按」尚未在免費畫面驗證過。

## 待辦（依規則 10：不得跳過）
- `GetRewardQuickNew` 的前置失敗（`GetRewardOpen` 沒開出、`1722241301137.png` 找不到）目前出口是 skip；應改成復原後重試，確實做不到才留下證據離開。`/game-fix` 處理，且要轉 state flow（規則 18）。
- 另查 05:09 前後為什麼 BackTitle 後仍在載入（見 `todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md`、`todo-2026-12-09-backtitle-timer-includes-launcher-hang.md`）。

## 12-10 /game-fix --all 備註
- 本輪未重現（單跑未覆蓋 GetRewardQuickNew）；`GetRewardOpen` 本身已有 5 分鐘 BackTitleNew 重試迴圈。保持 open，觀察下一個排程日 `GetResourceQuick` 是否又 skip。

## 12-10 13:41–14:04 轉 state flow 並單跑
- 改法（規則 18）：`GetRewardQuickNew` 改成 `common.run_flow`，FLOW＝Defense（`GetRewardOpen` 到防禦頁）→ Dialog（開殲滅彈窗，取消鈕出現才算）→ Sweep（取消鈕與殲滅鈕間距吻合才按，不吻合記 `GetResourceQuick skip` 並截圖）。整個 flow 失敗時 `BackTitleNew` 復原後重試，不設輪數上限、不跳過（規則 10；2026-12-10 單跑版已拿掉 3 輪上限）。known-good 快照：scratchpad `Nikke.before-quickflow.py`。
- 單跑最後版：14:02:50 開始 → 14:02:59 recover 後從 Defense 起 → 14:03:22 Dialog → 14:03:26 Sweep → 14:03:34 命中完成圖 → ExitAPP → 14:03:43 放鎖。主 log 無 `skip`。dup-check 無本次新增重複，測試碼已移除（`SingleRun` 0 筆）。
- 單跑前遇 launcher 卡在「正在登入遊戲…」，15 分鐘自動關掉重開後正常進遊戲（見 launcher item）。
- 尚未驗到：「遊戲載入中」那種 05:15 失敗情境（單跑時遊戲已就緒）。維持 open，等排程日 log 出現 `GetResourceQuick` 且無 `flow failed`。
