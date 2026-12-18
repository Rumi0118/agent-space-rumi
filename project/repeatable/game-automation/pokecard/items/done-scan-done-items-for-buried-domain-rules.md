# 掃描已完成／已封存 item，把埋在裡面的「領域規則」搬回常駐文件

**優先度**：中（2026-11-22 使用者要求）
**狀態**：已掃描並搬完（2026-12-05）；`items/todo-*` 只做關鍵字檢視
**發現日期**：2026-11-22

## 起因
2026-11-22 /game-fix missionspe：使用者告知「有些活動『快速戰鬥→進行戰鬥』中間多一張確認框，有些不用」。這條規則一開始只能寫進 todo item，使用者指出：item 解決後會被封存、封存後我不會再讀，下次又忘記。已改寫進常駐文件（nikke `agent/AGENT.md` 規則 3b、SOP、STATE.md），見 memory `feedback_domain_rules_go_to_agent_md_not_items`。
使用者要求：每個專案（nikke／pokecard／gf2）都掃一遍已完成的 item，看有沒有同類內容被封存在不會讀的地方，找到的要**搬回、整理歸類**。

## 掃描範圍（本專案）
- `items/done-*.md`（21 檔）。
- `archive/2026-10-26-done-items/`（26 檔）、`archive/2026-10-30-done-items/`（1 檔）、`archive/2026-09-17-old-storage-style/`（4 檔）。
- `items/todo-*`（67 檔）中標為已解決／已接受的，也一併檢視。
- 不含 NAS `OldData`。

## 找什麼（判準）
「領域規則」＝**事情解決之後仍然成立、下次動同一塊程式或同一個遊戲畫面還會用到**的事實，例如：
- 使用者告知的遊戲行為／各案不同的規則（「有些活動…有些不用」「這個畫面一定會…」）。
- 使用者裁示的長期原則（接受現況、不要動某函式、某日期怎麼填）。
- 已查證的踩雷：某樣板圖／畫面／時序的特性、預期的 Failed、環境依賴。
- 成因已定論、之後遇到同症狀可直接引用的結論。
不算：單次事件經過、已過期的日期／數字、已被後來裁示推翻的內容、純流程紀錄。

## 作法（每個專案走同一套）
1. 逐檔讀範圍內的檔案，每檔標：有／無領域規則；有的抄出「規則一句話＋原話＋來源檔與行」。
2. 先對照本專案現有常駐文件（`agent/AGENT.md`、`STATE.md`、相關 SOP／wiki），已寫就不重複，只補指標。
3. 搬去哪（依性質選，一條規則至少進 AGENT.md 或 SOP 其中一處，不能只留在 item）：
   - 動手前必知、違反會出事 → `agent/AGENT.md` 硬性規則
   - 某類操作的做法或判讀 → 對應 SOP（`~/.claude/skills/game-fix/references/` 或專案 `agent/`）
   - 目前狀態／預期現象 → `STATE.md`
4. 搬完在原 item 檔尾追加一行「已搬至 <檔案：規則編號>」（只 append，不改原內容、不刪原檔）。
5. 同一條規則多個 item 重複／互相矛盾時，以較新的使用者裁示為準，並在新規則裡寫明日期與來源。
6. 判斷不了是不是領域規則、或兩個來源衝突 → 寫進本 item 的 `待裁示`，結尾集中問（game-fix 規則 12）。

## 完成條件
- 範圍內每個檔案都有「有／無」結論記錄（本 item 追加表格）。
- 每條找到的規則：AGENT.md 或 SOP 內讀得到，且原 item 有「已搬至」指標。
- 追加一節「掃描結果（日期）」：掃了幾檔、搬了幾條、放哪裡、沒搬的原因。
- 不能說「沒有遺漏」，只能說「掃過這些檔，標出這些」。

## 不能說
- 不能說沒有遺漏；`items/todo-*` 沒有逐檔讀全文。（建檔時「尚未掃描」一句已由下方掃描結果取代）

## 待裁示
- 無。

## 掃描結果（2026-12-05）

掃過 `items/done-*.md` 32 檔、`archive/` 31 檔（10-26：26、10-30：1、09-17：4），全文讀過；`items/todo-*` 66 檔（含本檔）只用關鍵字抽出的裁示行檢視，沒有逐檔讀全文。只能說「掃過這些檔，標出這些」。

### 放置位置

- `agent/AGENT.md` 硬性規則 15～19。
- `agent/PROJECT.md` §7～§12。
- `runtime/OPERATION-DETAILS.md` §4。
- `STATE.md`：沒有新增。

### 沒搬的原因

- 已被較新裁示或現行程式取代：`selfpvp-unconditional-reboot` 系列、`secondarytimeout-cross-account-margin` 的數值、phase-b-round2 與 enterbattle-fail-step 的「只做診斷」裁示、`selfpvp-password-state-flow-passive-observation`。
- `entergame-account2-first-launch` 的「不改常數數值」查不到使用者原話（game-fix 規則 15）。
- 其餘標「無」的是單次事件經過或流程紀錄。

### 逐檔（done 與 archive）

| 檔 | 結論 | 位置 |
|---|---|---|
| `items/done-account1-window-x-position-shift.md` | 有 | agent/PROJECT.md §9 |
| `items/done-backtitle-home-recover-unify.md` | 有 | agent/AGENT.md 規則 16 |
| `items/done-battle-status-timeout-exit.md` | 有 | agent/PROJECT.md §11 |
| `items/done-capturepic-battle-not-found-overwrite.md` | 有 | agent/PROJECT.md §12 |
| `items/done-completion-screenshot-reliability.md` | 有 | agent/AGENT.md 規則 17 |
| `items/done-daily-chain-4-contracts-page-flow-prep.md` | 有 | agent/AGENT.md 規則 17（重複出處） |
| `items/done-daily-collection-verified-o1-o2.md` | 有 | runtime/OPERATION-DETAILS.md §4 |
| `items/done-daily-collection-verified-o2-approved-new-stuck-point.md` | 無 | |
| `items/done-dailyget-blank-screen-app-reload.md` | 有 | agent/PROJECT.md §10 |
| `items/done-date-changed-popup-ok-not-handled-20261116.md` | 有 | agent/AGENT.md 規則 15；agent/PROJECT.md §8 |
| `items/done-enterbattle-zerowait-fix.md` | 有 | agent/PROJECT.md §12 |
| `items/done-entergame-detect-accounts-and-per-account-launch.md` | 有 | agent/PROJECT.md §9 |
| `items/done-entergame-detect-per-account.md` | 有 | agent/PROJECT.md §12（重複出處） |
| `items/done-f10-fix-round3-review-correct.md` | 無 | |
| `items/done-f8-selfpvp-exit-and-semaphore-atomic.md` | 無 | |
| `items/done-folder-mode-deploy-liveness-check.md` | 無 | |
| `items/done-friendclick-collection-page-split.md` | 無 | |
| `items/done-friendclick-dailyget-state-precision-redesign.md` | 有 | agent/PROJECT.md §11 |
| `items/done-friendclick-page-flow.md` | 無 | |
| `items/done-friendclick-starvation-root-fix.md` | 有 | agent/AGENT.md 規則 17（重複出處） |
| `items/done-gamefix-logic-must-live-in-resident-docs-20261122.md` | 無 | |
| `items/done-personalenterlimit-wheeltarget-timeout.md` | 無 | |
| `items/done-region-none-guard-in-game-run.md` | 有 | agent/PROJECT.md §9 |
| `items/done-runselfpvp-conditional-reboot.md` | 無 | |
| `items/done-runselfpvp-unconditional-reboot-workaround.md` | 無 | |
| `items/done-selfpvp-private-room-newui-20261029.md` | 有 | agent/AGENT.md 規則 18；agent/PROJECT.md §7；runtime/OPERATION-DETAILS.md §4 |
| `items/done-selfpvp-room-exit-missing.md` | 無 | |
| `items/done-selfpvp-unconditional-reboot-after-runselfpvp-wip.md` | 無 | |
| `items/done-sikulix-folder-leftover-test-folders-pokecard-20261127.md` | 無 | |
| `items/done-timeout-inflation-revert.md` | 無 | |
| `items/done-unrecognized-screen-alert-mechanism.md` | 無 | |
| `items/done-waitwindows-all-shadowed-builtin-failure.md` | 有 | agent/PROJECT.md §12 |
| `archive/2026-10-26-done-items/done-comment-cleanup-a5c46bf.md` | 無 | |
| `archive/2026-10-26-done-items/done-daily-collection-verified-contract-opened.md` | 無 | |
| `archive/2026-10-26-done-items/done-dailyget-completion-timing.md` | 無 | |
| `archive/2026-10-26-done-items/done-f1-f4-f7-deployment.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-3rd-recurrence.md` | 有 | runtime/OPERATION-DETAILS.md §4 |
| `archive/2026-10-26-done-items/done-f10-4th-recurrence-daily-get.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-ad-loop-regression-and-sop-hardening.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-backtitle-reverify-fix-round1.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-fix-process-audit.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-fix-round2-review-incomplete.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-fix-v2-daily-reward-claimed-flag.md` | 無 | |
| `archive/2026-10-26-done-items/done-f10-root-cause-process-freeze.md` | 無 | |
| `archive/2026-10-26-done-items/done-f7-deployment-verified.md` | 無 | |
| `archive/2026-10-26-done-items/done-f7-root-cause-and-fix-draft.md` | 無 | |
| `archive/2026-10-26-done-items/done-f9-semaphore-regression-fix.md` | 有 | agent/PROJECT.md §11 |
| `archive/2026-10-26-done-items/done-friendclick-completion-timing.md` | 無 | |
| `archive/2026-10-26-done-items/done-friendclick-flow-simplify-comment-cleanup.md` | 無 | |
| `archive/2026-10-26-done-items/done-friendclick-queue-drain-live-evidence-refresh.md` | 有 | runtime/OPERATION-DETAILS.md §4 |
| `archive/2026-10-26-done-items/done-sec0-trap-found-missed-sop-lesson.md` | 有 | agent/PROJECT.md §12（重複出處） |
| `archive/2026-10-26-done-items/done-sec0-trap-sop-and-cross-notify.md` | 有 | agent/PROJECT.md §12（重複出處） |
| `archive/2026-10-26-done-items/done-secondarytimeout-cross-account-margin.md` | 無 | |
| `archive/2026-10-26-done-items/done-session1-incident-and-project-setup.md` | 無 | |
| `archive/2026-10-26-done-items/done-status-check-account2-starvation-recurrence.md` | 無 | |
| `archive/2026-10-26-done-items/done-status-check-prefix-3rd-recurrence.md` | 無 | |
| `archive/2026-10-26-done-items/done-three-contracts-o3-verified-and-dailyget-confirmgate-found.md` | 有 | agent/PROJECT.md §11（重複出處） |
| `archive/2026-10-26-done-items/done-two-contracts-o3-verified-2026-09-14.md` | 有 | runtime/OPERATION-DETAILS.md §4 |
| `archive/2026-10-30-done-items/todo-selfpvp-password-state-flow-passive-observation.md` | 無 | |
| `archive/2026-09-17-old-storage-style/INDEX.md` | 無 | |
| `archive/2026-09-17-old-storage-style/NOTE.md` | 無 | |
| `archive/2026-09-17-old-storage-style/RESUME.md` | 無 | |
| `archive/2026-09-17-old-storage-style/requirements-raw.md` | 有 | agent/AGENT.md 規則 17（重複出處） |

### 有規則的 todo 檔

| 檔 | 位置 |
|---|---|
| `items/todo-backtitle-forced-ad-not-recognized.md` | agent/AGENT.md 規則 16 |
| `items/todo-daily-reward-rerun-20261031.md` | agent/AGENT.md 規則 17 |
| `items/todo-dailyget-claim-gift-step3-fail-but-done-logged.md` | runtime/OPERATION-DETAILS.md §4 |
| `items/todo-find-games-timeout-recurring-20261110.md` | agent/AGENT.md 規則 16 |
| `items/todo-friendclick-stuck-on-correct-page.md` | agent/PROJECT.md §10 |
| `items/todo-longterm-total-runtime-reduction.md` | agent/PROJECT.md §8 |
| `items/todo-mail-receive-unswipeable-promo-pack.md` | agent/PROJECT.md §11 |
| `items/todo-mumu-store-window-covers-account2-startup-reboot.md` | agent/AGENT.md 規則 19 |
| `items/todo-personalenterlimit-crd-gone-runpool.md` | agent/AGENT.md 規則 15；agent/PROJECT.md §8 |
| `items/done-run-segment-e-runpool-limit-sequential-accounts-20261017.md` | agent/PROJECT.md §9 |
| `items/todo-selfpvp-matchmaking-searching-opponent-30min.md` | agent/PROJECT.md §7 |
| `items/done-selfpvp-password-typed-wrong-20261114.md` | agent/PROJECT.md §7 |
| `items/todo-selfpvp-surrender-battle-end-stall-13min.md` | agent/PROJECT.md §7 |
| `items/done-taskpanel-per-tab-completion-judgement-20261101.md` | agent/AGENT.md 規則 17 |

### 掃描範圍第三項（todo 中已解決／已接受者）

- 以「狀態」欄搜尋 `items/todo-*.md`：沒有檔案標為已解決／已接受／已結案。
- 另以關鍵字抽出裁示行檢視，找到上表 14 檔有規則；其餘不下「有／無」結論。

### 完成條件對照

| 條件 | 結果 |
|---|---|
| 範圍內檔案有「有／無」 | done 32＋archive 31 有；todo 無符合範圍者 |
| 規則在 AGENT.md／SOP 讀得到、原 item 有指標 | 有（`agent/PROJECT.md` 與 `runtime/OPERATION-DETAILS.md` 的段落由 `agent/AGENT.md` §1 指向） |
| 掃描結果一節 | 本節 |

## 結案（2026-12-05）

完成條件已對照（見上表），移入已完成索引。
