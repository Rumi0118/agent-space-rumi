# TODO — `ClaimAllRewardTracks`連續失敗多輪才成功，模式可疑但尚未查證（2026-09-24發現）

## 現況

2026-09-24某輪，account1進入`daily_reward`後，`ClaimAllRewardTracks`連續失敗**7次**（16:57:31、16:57:37、16:57:52、16:58:07、16:58:25、16:58:42，每次間隔約15-18秒）才在第8次成功、轉入`mail_receive`（16:59:34左右）。跟[done-dailyget-blank-screen-app-reload.md](done-dailyget-blank-screen-app-reload.md)/[done-mailreceive-claimallmail-confirm-not-found.md](done-mailreceive-claimallmail-confirm-not-found.md)记录過的「真的成功但確認機制沒抓到」同一類症狀外觀相似，但**這次沒有逐行核對`_claim_all_reward_tracks()`內部呼叫序列**，不確定是同一種根因還是純粹「四分頁獎勵軌道本來就需要多次點擊才能完成」的正常行為（`daily_reward()`本身設計是四分頁各自處理，可能單純是分頁還沒點完，不是判斷邏輯錯誤）。

## 待查證（尚未確認，不是結論）

1. 這7次失敗是「同一個分頁反覆點不進去」還是「每次都在推進到下一個分頁，只是分頁數量本來就多」——沒有逐行核對`daily_reward()`（`PokeCard.py:830+`）的實際FLOW/helper邏輯，不能下結論。
2. 是否跟`daily_get`/`mail_receive`那兩個已確認案例同一類「動作成功但確認check沒抓到」——外觀上「連續失敗後成功」的模式相似，但**沒有直接證據前不假設有因果關聯**（方法論5）。
3. 這輪account1最終確實成功了（沒有撞到`SECONDARY_TIMEOUT`），不算「卡住」事故，只是耗時偏長、模式看起來眼熟，值得記錄觀察但不算已發生的故障。

## 結案（2026-09-28逐行核對`daily_reward()`後排除同一bug家族）

讀完`daily_reward()`（`PokeCard.py:836-883`）完整程式碼，待查證三點都有了明確答案：

1. **不是同一種bug**。`daily_reward()`跟`daily_get()`當初那個「`run_flow()`回傳值被丟棄、外層另外做一次錯過時機的確認check」設計完全不同——它正確使用`run_flow()`的回傳值（`if not common.run_flow(FLOW,...): return False`），而且有一個`daily_get`/`mail_receive`都沒有的**持久化旗標**：`_claim_all_reward_tracks()`真正成功時設`acc["daily_reward_claimed"]=True`，FLOW兩個step的`check`都會參照這個旗標（`OpenRewardTrackPanel`：`region.exists(...) or acc.get("daily_reward_claimed")`；`ClaimAllRewardTracks`：`bool(acc.get("daily_reward_claimed"))`），確保重試時`detect_stage()`能正確識別「已經成功過」而跳過重跑action。

2. **7次失敗成本很低，不是重演`BackTitle()`過度呼叫**：`_claim_all_reward_tracks()`開頭`if not region.exists("1778061107345.png", 0): return False`——註解明寫「真的點到領取鍵前不呼叫BackTitle」（F10續修v2既有設計）。核對09-24的log，7次失敗之間確實沒有出現`BackTitle()`的廣告檢查清單log，證實每次失敗都是廉價的zero-wait重試，不是昂貴的完整BackTitle()循環。

3. **最可能的解釋**：四分頁（動章/社群週/牌組/每日）UI本身需要前置點擊才會讓「全部領取」變可點，7次重試比較像是在等分頁UI逐步就緒，不是判斷邏輯錯誤。這點沒有直接畫面證據，但根據程式碼設計（沒有發現任何時序/邏輯缺陷）+ 廉價重試的事實，優先度已經很低，不需要投入畫面查證。

**結論：排除跟daily_get/mail_receive同一bug家族，`daily_reward()`本身設計正確，不需要修復。**

## 追加（2026-10-19 16:21–18:58 run）
該輪仍有本項 fail 行（17:40–17:47），但 17:47–17:50 兩窗畫面顯示每日任務「已獲得所有報酬」、禮物盒皆空；本項對應的入帳畫面沒有證據，log fail 是否為真失敗未確認。詳見 [todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md](todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md)。

## 追加（2026-10-20 15:12–17:21 run）
**事實**：Detail log 仍有本項 fail 行（track 7 次；16:24–16:35）；16:30–16:36 兩窗畫面（`163043_account2DRClaim`、`163350_account1DRClaim`、`163612_account1MRDone`）顯示每日任務「已獲得所有報酬」、禮物盒皆「沒有可領取的道具」。這是 10-19 之後的第二次「log fail＋畫面已領完」樣本。程式碼自 10-19 起未變。證據整理見 [todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md](todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md)。
**不能說**：本項對應的入帳是否真的發生（沒有入帳畫面）；fail 行是真失敗還是誤判；`163043` 左窗禮物盒紅點是什麼（沒查）。
**待裁示**：在領取 fail 時加診斷截圖或補一張入帳畫面（程式碼修改；動手前須過 `sikulix-maintain-checklist.md`，尤其群組 3、5，且走 `/project-run`）；沿用上方既有待裁示。

## 追加（2026-10-21 17:32–21:02 run）
**事實**：Detail log 仍有本項 fail 行（track 7 次；18:44:26–18:45:56）。畫面：`184636_account2DRClaim`（18:46:36）左窗是「獲得道具」彈窗（兩個道具，數量 4、2）、右窗每日任務頁「已獲得所有報酬」且「全部領取」灰；`185238_account1MRDone`（18:52）兩窗禮物盒皆「沒有可領取的道具」。這是 10-19、10-20 之後的第三次「log fail＋畫面已領完」樣本，且第一次看到領取彈窗。程式碼自 10-19 起未變。證據整理見 [todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md](todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md)。
**不能說**：彈窗對應哪一個領取動作；本項對應的入帳是否真的發生（沒有逐項入帳畫面）；fail 行是真失敗還是誤判。
**待裁示**：沿用 10-20 追加的「領取 fail 時補診斷截圖或補入帳畫面」（程式碼修改；動手前須過 `sikulix-maintain-checklist.md` 群組 3、5，且走 `/project-run`）。

## 2026-11-01 Contract pokecard-claim-completion：舊 `daily_reward()` 出口的處置（PokeCard.py 未改）
證據：`plans/pokecard-claim-completion/evidence/dispositions.md` §2、`exits.txt`。
**事實**
- 舊 `daily_reward()` 內 5 個出口（L998 導覽步驟、L1001 無條件 `return True`、L1023／L1028／L1035 旗標 check／閘門，逐條說明見 `dispositions.md` §2）全部 accept（R4）：handler 自 1399 起呼叫 `daily_reward_v2`（使用者 R1 裁示「保留 v2 呼叫」），舊函式不在目前執行路徑；本次不改。
- 同一份現行路徑的 finding 與任務面板症狀已另記：[done-taskpanel-per-tab-completion-judgement-20261101.md](done-taskpanel-per-tab-completion-judgement-20261101.md)、[done-taskpanel-slow-open-20261101.md](done-taskpanel-slow-open-20261101.md)。
**不能說**
- 不能說舊函式的 `ClaimAllRewardTracks` 失敗已解決；只是它不在目前執行路徑。本 item 先前（2026-09-28）的結案內容不變。
**待裁示**
- 若日後有其他呼叫點或回復舊呼叫，須重新評估（屆時需任務面板亮態日的截圖＋log）。
## 2026-11-01 重做補記：L1014 判 fix、舊函式其餘出口 accept 數更新（PokeCard.py 未改）
證據：`plans/pokecard-claim-completion/evidence/dispositions.md` §1.2、§2。
**事實**
- 舊 `_claim_all_reward_tracks` 的 L1014（`pic_click("1780843837230.png", sec=10)` 失敗後 `return False`）取得同時間點三件套：10-31 16:10:25 account1 的 `161025_account1DRStuck.png`（本機 `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Detail\`，1771122 B；畫面為「必得」分頁、第3天 2/3、第4天 2/4、全部領取灰色、沒有「已獲得所有報酬。」字樣）、同秒 Detail log `16:10:25_account1 daily_reward timeout -> STATUS_EXIT`（L6370）與 `ClaimAllRewardTracks fail`（L6377）、`Not Found: 1780843837230.png`（L6378）、預測 P2 經 O4a 對照未被證偽。處置 fix，由既有 `daily_reward_v2` 承接（R1，handler 自 1399 起呼叫 v2），本計畫無新 diff。
- 同一組串在 16:01:29–16:10:25 之間重複 32 次（`ClaimAllRewardTracks` → Found 1789211972755.png → Found 1780563265646.png（灰色全部領取）→ Not Found 1780843837230.png → fail）。
- L1005（X 鈕不存在的失敗路徑）、L1033（run_flow 回假）原標「不適用」，理由不在 Contract 封閉清單，改標依據「無」成為 finding，accept（R4）。以本 item 為主 item 的 O2 finding 共 8 筆：L998、L1001、L1005、L1023、L1028、L1033、L1035 accept，L1014 fix。
**不能說**
- 不能說 fix 已被驗證有效：O4a 只有 1 次 run、2 帳號，現況無可領項目；v2 的 `final_ok` 靠未標定的青綠代理；O4a 判 RED。不能說 10-31 該日畫面為何停在「必得」分頁。
**待裁示**
- 無新增；沿用上方「若日後有其他呼叫點或回復舊呼叫，須重新評估」。
## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 盤點事實:ClaimAllRewardTracks 最後一次 10-23(2 筆),距今 18 天,不到一個月,所以只標觀察中。
- 使用者選「只封存純證據檔 (Recommended)」→ 症狀型舊項目標為「觀察中、本輪不處理」,檔案留原地;待裁示標為已裁示。若症狀再出現,從本項續記。


## 2026-11-20 補（`/game-log-review pokecard` 第二輪，觀察）
- Run D：account2 18:07:41 `daily_reward` → 18:11:34 `DRv2 end total_claims=6 final_ok=True`；account1 18:13:32 起 5 輪 pass，18:17:12 `DRv2 end total_claims=6 final_ok=False`，18:17:40 再進 `daily_reward` → 18:18:27 `DRv2 end total_claims=0 final_ok=True`。最後兩帳號都 `final_ok=True`。
- 不能說：`final_ok=False` 的原因（沒開那一輪的截圖）；不能說與同時段的 mail-pack account1 失敗有因果；本輪不提議改動，待裁示：無。若 `final_ok=False` 再出現，從本項續記。
