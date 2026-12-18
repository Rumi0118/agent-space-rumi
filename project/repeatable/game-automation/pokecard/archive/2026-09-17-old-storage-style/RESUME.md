# RESUME — PokeCard 現況索引

## 目的

本檔案（`runtime/RESUME.md`）追蹤PokeCard專案的現況：已完成工作與待使用者裁示的待辦事項。**檔名維持不變**（既有Contract／流程文字直接引用此精確路徑，改名有斷鏈風險）。

**2026-09-17起改採index格式**（參考`project/repeatable/asset-maintain/claude-fail-count/INDEX.md`與另一台機器`project-running-maintain`專案的STATE.md架構）：本檔案只留摘要與索引，完整敘事移至`items/*.md`。`runtime/PROCESS_LOG.md`（2026-09-03～09-17，37個逐session段落）已**全數**濃縮進`items/done-*.md`（每則保留Contract連結、commit hash、關鍵根因與裁決，不重複貼Evidence已有的完整推導），`PROCESS_LOG.md`本身凍結保留供需要逐字原文時查閱，**不再新增內容**。

## 檔案結構

| 檔案 | 用途 |
|---|---|
| `runtime/RESUME.md`（本檔案） | Index：摘要表 + 連結，不含完整敘事 |
| `items/done-*.md` | 已完成項目，含Contract連結、commit hash、O3狀態 |
| `items/todo-*.md` | 待使用者裁示的待辦項目 |
| `runtime/PROCESS_LOG.md` | **已凍結**（2026-09-17起不再新增）：2026-09-03～09-17逐session原始逐字記錄，需要比`items/*.md`更完整的原文時查這裡 |

## 已完成索引（依時間順序，2026-09-03～09-17）

| 日期 | 項目 | 檔案 |
|---|---|---|
| 09-03 | Session1：卡住事故診斷（F1）+ 專案骨架建立 | [items/done-session1-incident-and-project-setup.md](../items/done-session1-incident-and-project-setup.md) |
| 09-03 | F1部署 + 發現修復F4（daily_reward誤鎖）+ 發現F7（home卡死） | [items/done-f1-f4-f7-deployment.md](../items/done-f1-f4-f7-deployment.md) |
| 09-03 | F7根因確認 + 撰寫修復（三輪獨立審核） | [items/done-f7-root-cause-and-fix-draft.md](../items/done-f7-root-cause-and-fix-draft.md) |
| 09-03～04 | F7部署等鎖 + 真實驗證 + commit/push（session1結案） | [items/done-f7-deployment-verified.md](../items/done-f7-deployment-verified.md) |
| 09-06 | F8：self_pvp卡死修復 + common.py Semaphore原子化（跨專案） | [items/done-f8-selfpvp-exit-and-semaphore-atomic.md](../items/done-f8-selfpvp-exit-and-semaphore-atomic.md) |
| 09-07 | F9：Semaphore修復自身回歸 + 架構性重構 | [items/done-f9-semaphore-regression-fix.md](../items/done-f9-semaphore-regression-fix.md) |
| 09-08 | F10第3次重現：friend_click卡住 | [items/done-f10-3rd-recurrence.md](../items/done-f10-3rd-recurrence.md) |
| 09-09 | F10第4次重現：卡點換到daily_get | [items/done-f10-4th-recurrence-daily-get.md](../items/done-f10-4th-recurrence-daily-get.md) |
| 09-09 | F10根因重新定位：不是account1特有，是共用process週期性凍結 | [items/done-f10-root-cause-process-freeze.md](../items/done-f10-root-cause-process-freeze.md) |
| 09-09 | F10根因定案：BackTitle()回傳值未檢查 + 修復第一輪 | [items/done-f10-backtitle-reverify-fix-round1.md](../items/done-f10-backtitle-reverify-fix-round1.md) |
| 09-09 | F10修復第二輪審核：CORRECT-BUT-INCOMPLETE | [items/done-f10-fix-round2-review-incomplete.md](../items/done-f10-fix-round2-review-incomplete.md) |
| 09-09 | F10續修v2：daily_reward_claimed旗標 + friend_click逃脫呼叫補完 | [items/done-f10-fix-v2-daily-reward-claimed-flag.md](../items/done-f10-fix-v2-daily-reward-claimed-flag.md) |
| 09-09 | F10修復第三輪審核：CORRECT，邏輯面全部過關 | [items/done-f10-fix-round3-review-correct.md](../items/done-f10-fix-round3-review-correct.md) |
| 09-09 | 外部稽核：`/project-run`稽核F10三輪修復合規性 | [items/done-f10-fix-process-audit.md](../items/done-f10-fix-process-audit.md) |
| 09-09～10 | 兩起回歸事故（不同根因）+ 診斷截圖加強 + 方法論固化進command | [items/done-f10-ad-loop-regression-and-sop-hardening.md](../items/done-f10-ad-loop-regression-and-sop-hardening.md) |
| 09-10 | sec=0陷阱找到根因——過程中漏讀既有SOP的教訓 | [items/done-sec0-trap-found-missed-sop-lesson.md](../items/done-sec0-trap-found-missed-sop-lesson.md) |
| 09-10 | sec=0陷阱固化進SOP，通知Nikke/GF2套用 | [items/done-sec0-trap-sop-and-cross-notify.md](../items/done-sec0-trap-sop-and-cross-notify.md) |
| 09-10 | `daily-collection-verified` Contract起草——總目標正式立案 | [items/done-daily-collection-verified-contract-opened.md](../items/done-daily-collection-verified-contract-opened.md) |
| 09-10 | `daily-collection-verified`：O1五項風險核對 + O2修復落實 | [items/done-daily-collection-verified-o1-o2.md](../items/done-daily-collection-verified-o1-o2.md) |
| 09-11 | O2執行後審核APPROVED；O3撞到第三種全新卡點（私人對戰賽畫面） | [items/done-daily-collection-verified-o2-approved-new-stuck-point.md](../items/done-daily-collection-verified-o2-approved-new-stuck-point.md) |
| 09-11 | `pokecard-selfpvp-room-exit-missing`：私人對戰賽房間卡點修復 | [items/done-selfpvp-room-exit-missing.md](../items/done-selfpvp-room-exit-missing.md) |
| 09-12～13 | daily_reward/friend_click全鏈路——四份Contract（PAGE化前置工作） | [items/done-daily-chain-4-contracts-page-flow-prep.md](../items/done-daily-chain-4-contracts-page-flow-prep.md) |
| 09-13 | 三份Contract O3全部真實驗證GREEN + 發現daily_get同款確認閘bug | [items/done-three-contracts-o3-verified-and-dailyget-confirmgate-found.md](../items/done-three-contracts-o3-verified-and-dailyget-confirmgate-found.md) |
| 09-13 | `pokecard-dailyget-completion-timing`：daily_get確認閘有界重試修復 | [items/done-dailyget-completion-timing.md](../items/done-dailyget-completion-timing.md) |
| 09-13 | `pokecard-secondarytimeout-cross-account-margin`：600→780秒 | [items/done-secondarytimeout-cross-account-margin.md](../items/done-secondarytimeout-cross-account-margin.md) |
| 09-13 | 狀態檢查：daily_get修復尚未被跑到的process載入，同天第3次pre-fix案例 | [items/done-status-check-prefix-3rd-recurrence.md](../items/done-status-check-prefix-3rd-recurrence.md) |
| 09-13 | `friend_click()` PAGE-based FLOW重構 | [items/done-friendclick-page-flow.md](../items/done-friendclick-page-flow.md) |
| 09-13 | `friend_click()`成功後單次確認閘bug修復（post-success timing） | [items/done-friendclick-completion-timing.md](../items/done-friendclick-completion-timing.md) |
| 09-14 | 兩份Contract的O3同時真實驗證GREEN（process今晨全新啟動） | [items/done-two-contracts-o3-verified-2026-09-14.md](../items/done-two-contracts-o3-verified-2026-09-14.md) |
| 09-14 | `pokecard-personalenterlimit-wheeltarget-timeout`：WheelToTarget短等待修復 | [items/done-personalenterlimit-wheeltarget-timeout.md](../items/done-personalenterlimit-wheeltarget-timeout.md) |
| 09-14 | 狀態檢查：account1成功但account2再次撞上跨帳號飢餓殘留風險 | [items/done-status-check-account2-starvation-recurrence.md](../items/done-status-check-account2-starvation-recurrence.md) |
| 09-14 | `pokecard-completion-screenshot-reliability`：截圖時間點移到check確認完成時刻 | [items/done-completion-screenshot-reliability.md](../items/done-completion-screenshot-reliability.md) |
| 09-14 | 清理PokeCard.py塞爆的Contract修復長註解 | [items/done-comment-cleanup-a5c46bf.md](../items/done-comment-cleanup-a5c46bf.md) |
| 09-14 | `pokecard-friendclick-cross-account-starvation-root-fix`：status_time確認閘根本修復 | [items/done-friendclick-starvation-root-fix.md](../items/done-friendclick-starvation-root-fix.md) |
| 09-15 | `Enter_battle()`零等待pic_click間歇失敗修復 | [items/done-enterbattle-zerowait-fix.md](../items/done-enterbattle-zerowait-fix.md) |
| 09-17 | timeout+600秒無佐證異動還原＋method="find"精準度方法論 | [items/done-timeout-inflation-revert.md](../items/done-timeout-inflation-revert.md) |

## 待辦索引（待使用者裁示，依發現時間排序）

| 項目 | 一句話 | 檔案 |
|---|---|---|
| `BattleEnter`失敗（型態B）無主 | `PersonalEnterLimit()`RED LIGHT型態B，7/18次，目前無任何Contract認領 | [items/todo-battleenter-unowned-failure.md](../items/todo-battleenter-unowned-failure.md) |
| `hoverPic`短等待（型態C）範圍歸屬 | 跟既有`wheeltarget-timeout`Contract同一缺陷家族，是否併入追加範圍 | [items/todo-hoverpic-shortwait-scope-decision.md](../items/todo-hoverpic-shortwait-scope-decision.md) |
| process靜默死亡根因未查 | 2026-09-15 17:42:49-17:56整支自動化無log解釋地停止，運維意義最大 | [items/todo-process-silent-death-investigation.md](../items/todo-process-silent-death-investigation.md) |
| 使用者原始總目標追蹤 | 「兩個帳號都確認收取成功」尚未在同一輪穩定達成，另有`friend_click()`佇列清空誤判為失敗的新發現待裁示 | [items/todo-daily-collection-verified-overall-goal.md](../items/todo-daily-collection-verified-overall-goal.md) |

## Blockers

- 無（workflow-backup repo自己的NAS push有既有12-commit backlog，被無關的`plans/game-wait-click-fail-reduction/`違規卡住，不影響PokeCard自己的game-automation repo commit/push）

## 新項目如何記錄

1. 判斷是「已完成」還是「待辦」，在`items/`下新建對應`done-<slug>.md`或`todo-<slug>.md`，內容以「Contract連結＋一段濃縮摘要（含commit hash與O3狀態）」為主，**不重複複述已存在於Contract自己Evidence段落的完整推導過程**。
2. 在本檔案對應的索引表新增一列（日期／項目／檔案連結，依時間順序排在最後）。
3. 若與既有項目有交叉關聯，用`[[wiki-link]]`（對應`items/`底下的檔名，不含副檔名）互相連結。
4. `runtime/PROCESS_LOG.md`已凍結，新的逐session過程記錄不再往那裡加。

## 範疇

本索引僅追蹤PokeCard腳本本身的Contract完成/待辦狀態，不含個別Contract的執行細節（那些活在各自的`plans/<name>/<name>.md`）；本索引的每一列都應能連回對應Contract的具體commit，不單獨複述已存在於Evidence段落的完整推導過程。
