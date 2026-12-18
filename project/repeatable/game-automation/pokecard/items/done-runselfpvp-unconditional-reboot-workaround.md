# TODO — `RunSelfPVP(5)` 後無條件 `utility.RebootRemote()`，不管成功失敗都重開整台遠端筆電（2026-09-19發現）

## ✅ 已處理（2026-09-20）

`/project-run`掃描全部待辦後判斷這項影響最大（每次跑完都會執行，跟其他條件式/低頻項目不同），已修復成有條件重開機。完整過程見 [done-runselfpvp-conditional-reboot.md](done-runselfpvp-conditional-reboot.md)，commit `36a7f3e`。本檔案保留原始記錄與3次觸發時間點的歷史，不刪除。

## 現況

`PokeCard.py` `__main__` 收尾區塊（folder mode 工作區檔案，**尚未 commit**）：

```python
RunSelfPVP(5)
utility.RebootRemote()  # 因為上面會 timeout 失敗，造成後面跑不下去，先 workaround
common.write_log("MAIN: RunSelfPVP done -> RunPool(limit,50)")
RunPool(target="limit", win_target=50)
```

這行 `utility.RebootRemote()` **不管 `RunSelfPVP(5)` 這輪成功還是逾時，每次跑完都無條件把整台遠端筆電（ASUS-BX303U）重開機**。使用者今天（09-19）實際觀察到「看似跑得好好的然後就重開了」，經核對確認：這次**不是** `BackTitle()` 內部的 15 分鐘 `reboot_count` escalation 機制觸發（該次 session log 完全沒有 `BackTitle WhileForceBreak_Reboot` 字樣），而是這行無條件的收尾 workaround。

## 已知觸發紀錄（純記錄實際發生時間，不推論因果關係）

log 核對出的 `RunCMD cmd: C:\Tools\Reboot.bat` 呼叫時間點：
- 2026-09-19 19:32:27
- 2026-09-20 01:18:31
- 2026-09-20 01:47:06

三次都緊接在一次 `RunSelfPVP COMPLETE` 之後。這裡只記錄「這行程式碼確實每次跑完 `RunSelfPVP(5)` 都會執行」這個既有事實，本項**不**討論這是否造成後續其他問題（例如某輪任務逾時、某個畫面卡住）——那些若有各自獨立的根因，各自記錄成獨立的 todo 項目，不在本項下面延伸推論或合併討論。

## 出處

`git diff` 核對這行**目前只存在於工作區、不在任何 commit 裡**——`pokecard-timeout-inflation-revert`（2026-09-17）Contract 的 Background B 段落已經記錄過它是「既有WIP，明確排除在該次範圍外」，本次只是重新確認它至今（09-19）仍原封不動留在工作區，沒有被任何後續 Contract 處理過。

## 影響

即使兩帳號 self_pvp 全部順利 5/5 完成、完全沒有逾時，這個 workaround 也一樣會讓整台遠端筆電重開一次——正常完成也要重開，浪費時間（`RebootRemote()`本身耗時數分鐘，且重開後`EnterGame()`要重新跑完整登入流程）。

## 待裁示

是否要改成「真的逾時/連線異常才重開」（比照 `BackTitle()` 內部既有的 `reboot_count` escalation判準），而不是無條件執行；或者使用者對這行有其他既定用意（例如刻意想每輪都重開一次筆電清狀態），需要先問清楚再動手，不能自作主張刪除或修改一個已經存在、但未經 Contract 審查的既有邏輯。

本項目前純記錄，未修復，未評估優先順序。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-24 /game-fix --all pokecard 重新判定（使用者取消 11-16「全部保留不動」裁示後）
### 事實（現況，以 live 為準）
- 原始碼：`PokeCard.py` 主流程 `RunSelfPVP(5)` 之後的 `utility.RebootRemote()` 是註解掉的（約 1931 行），沒有任何無條件重開機。
- log：11-22 `17:59:50 RunSelfPVP COMPLETE` → 同秒 `MAIN: RunSelfPVP done -> RunPool(limit,50)`；11-23 `18:19:41` 同樣直接進 RunPool，兩天都沒有緊接的 `Reboot.bat`（`Reboot.bat` 只在 RunSelfPVP 開始前的 15:27／17:27）。
- 本項描述的「無條件重開機」已不存在，後續處理見 [done-runselfpvp-conditional-reboot.md](done-runselfpvp-conditional-reboot.md)。
### 結果
- 依現況收尾，檔名改 `done-`。不能說是誰移除的重開機：只看到現況。
