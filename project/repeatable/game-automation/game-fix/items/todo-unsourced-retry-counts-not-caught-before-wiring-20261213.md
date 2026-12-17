# 沒有出處的重試次數上限在接入主流程後才被抓到（2026-12-13）

前案：`done-realtime-suggestion-unsourced-limits-20261124.md`（規則 15）。

## 事實
- 2026-12-13 gf2 `/game-fix --all`：`OpsClaimNew`、`LivingRoomWater`、`MissionPVPNew` 寫進重試次數上限（4 輪、成功／嘗試次數上限），沒有使用者原話或 SPEC 出處，也違反規則 10「跳出要有確實做不完的證據」。
- 改完當下沒擋住；事後跑 simply-check 得 `simply-1 | no` 才刪，改為「復原重試，超過 15 分重開遠端」。
- 規則 6 已要求「接入主流程前要經 /initiative 自檢與 simply-check」，這次是先接入、後跑。

## 狀態
觀察中（2026-12-14）。
- 已處理：`skills/game-fix/SKILL.md` 流程表第 3 列要求改碼後、上實機前完成 `/initiative` 與 simply-check（含改已接入函式），第 6 列迴圈回到第 3 列；規則 6、SPEC-game-fix.md 第 6 列與 §3 同步。
- 結案條件：下一次改腳本的 `/game-fix gf2`，在第一次上實機跑之前，該遊戲 item 尾端有 simply-check 回答行。同一條檢查併在 `todo-game-fix-rules-observation-check-gf2-20261128.md` 檢查清單。

## 2026-12-13 晚（gf2）同型第二次
- `utility.py` 已接入的 `_OpenRemoteListNew` 直接改成「啟動程式」並上實機，之後才跑 simply-check，答 `no`（無出處），已刪回。規則 6 要求接入前就過 simply-check；這次是改已接入的函式，順序又反了。
