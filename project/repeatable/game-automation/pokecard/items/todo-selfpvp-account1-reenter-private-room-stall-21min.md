# TODO — self_pvp 第 2 輪 account1 重新進私人房耗時 21 分鐘（2026-10-07 發現，純記錄，未修）

使用者 19:22 反映「這個畫面卡好久」。畫面＝兩個 MuMu 視窗都停在「私人對戰賽」房間頁，左窗密碼欄是灰色「設定密碼」、「對戰！」鈕灰色；右窗已顯示 `zxcvbnml`、「對戰！」亮。

## 時間線（主 log／detail log，已核對）

RunSelfPVP(5)，18:56:56 開始第 1 場，19:01:03 account1 Finish → win count 1/5。之後第 2 場：

```
19:01:05  account2 battle self ready（account2 已在房內，密碼已設）／account1 not ready → account1 enter
19:01:08–19:02:57  unknown stage ×4、BackTitle ad found ×2（account1）
19:03:00–19:11:05  "detect Enter_battle" 每約 1.5 分鐘一輪，共 6 輪（account1 enter ↔ account2 battle self ready 交替）
19:12:37  Not Found pvp_private_pvp_btn.png
19:12:39  account1 ENTER timeout 10min -> STATUS_HOME
19:12:41–19:13:42  account1 home → BackTitle ad found → enter → unknown stage ×3
19:13:55  Found pvp_s1_ready_wanfa.png / pvp_others_battle_btn.png
19:15:43  Found pvp_private_pvp_btn.png
19:16:29  Found pvp_private_room_header.png（account1 進到私人房）
19:16:33–19:21:11  Self_pvp_password 連續 6 輪失敗（見下）
19:21:42  第 7 輪：Found pvp_password_input_host（4 秒）→ guest → ok_btn → 19:22:09 "Self_pvp_password setup check"
19:22:19  battle self start；19:24:20 Battle win，win count 2/5
```

account1 從 19:01:05 起沒準備好，到 19:22:09 才好，約 21 分鐘；account2 全程在房內等。

## 密碼設定 6 次失敗的現象（19:16:33–19:21:11，每輪約 57 秒）

每輪相同：`Found pvp_password_set_btn.png`（已點）→ `wait pvp_password_input_host.png` Failed（約 10 秒）→ `pvp_password_input_guest.png` Failed → 盲打 `zxcvbnml` → `pvp_password_ok_btn.png` Failed → `Enter_self_pvp_password fail` → 回 battle_self_ready。

失敗截圖（已開檔核對）`191935_pvp_password_in.png`（19:19:35）、`192005_pvp_password_ok.png`（20:05）、`192031/192102`（先前已看）：全螢幕截圖，左窗停在房間頁、**沒有跳出任何輸入密碼對話框**，密碼欄仍為「設定密碼」、「對戰！」灰色。第 7 輪（19:21:42）同一個 `pvp_password_set_btn.png` 點擊後，4 秒內就找到 `pvp_password_input_host.png`。

樣板（已開檔）：`pvp_password_set_btn.png`＝「設定密碼」灰字；`pvp_password_input_host.png`／`guest.png`＝「輸入密碼」；`pvp_password_ok_btn.png`＝藍底「OK」。

## 尚不知道（不下結論）

- 失敗輪裡 `set_btn` 的點擊為何沒有叫出輸入對話框（點擊沒生效／對話框被關掉／點到相鄰元件）——只有結果畫面，沒有點擊瞬間的畫面證據。
- 失敗輪盲打的 `zxcvbnml` 打到哪去了。
- 19:03–19:11 `detect Enter_battle` 6 輪各自卡在哪一步、為何 19:12:37 才 Not Found `pvp_private_pvp_btn.png`：detail log 尚未逐行追，未開該時段截圖。
- 與 [todo-selfpvp-surrender-battle-end-stall-13min.md](todo-selfpvp-surrender-battle-end-stall-13min.md)（投降後 battle_end 空轉）是不同現象，依方法論 5 不合併。
- 18:20:39 啟動→18:56:56 第 1 場開戰的 36 分鐘延遲另案，未查。

## 待裁示

純記錄，未改程式。需先在下一次重現時抓「點 `pvp_password_set_btn` 前後」的畫面（方法論 3：先分精準度／流程），再決定修法。

## 2026-10-07 後續狀況（19:32 追加）

- 本次卡住**自行解開**：第 7 輪密碼設定 19:22:09 成功 → 19:22:19 開戰 → 19:24:20 第 2 勝（2/5）→ 19:25:42 雙方 Finish。第 3 場 19:29:32 開戰。全程沒有人為介入、沒有改程式。
- 這次是單次樣本：同一輪第 1 場（18:47:15 另有一次 `account1 ENTER timeout 10min -> STATUS_HOME`，即第 1 場開戰前，也屬 account1 進房階段耗時）也出現 account1 進房偏慢。兩次是否同因未知，不合併，只並列事實。
- 損失：第 2 場前 account1 進房 21 分鐘（19:01:05→19:22:09），其中 `Self_pvp_password` 6 輪失敗約 5 分鐘、`Enter_battle` 階段 19:03–19:16 約 13 分鐘。
- 仍待：下次重現時抓「點 `pvp_password_set_btn` 前後」畫面；`Enter_battle` 6 輪各自卡點仍未追（detail log 該時段尚未逐行讀、未開截圖）。

## 2026-10-07 之後的觀察（`/game-log-review`，純事實並列，不合併）

- **run C（20:03:11 啟動）**：`Enter_self_pvp_password` 失敗 1 輪（20:08:55，host／guest／ok 三個 wait 都 Failed；截圖 `200906_pvp_password_in.png`、`200917_pvp_password_in.png`、`200937_pvp_password_ok.png` 存在，這次沒開檔），下一輪 20:09:53 成功，20:10:28 `battle self start`；啟動到第一場約 7 分鐘。與本 item 的 19:16–19:21 六輪失敗是**同一組三個 wait 都 Failed 的型態**，但這次只 1 輪，所以是第 2 個樣本，不是同一件事的證明。
- **run B（約 18:20:39 啟動）**：detail log 的 `Enter_self_pvp_password fail` 共 7 行：18:52:57、18:56:06（第 1 場開戰前，本 item 先前沒記到）＋19:17:22～19:21:11 共 5 行（本 item 文內記「6 輪」，log 該窗只數到 5 條 fail 行，差 1 未查，不改原文）。18:52–18:56 的失敗截圖 `185218／185229_pvp_password_in.png`、`185248_pvp_password_ok.png`、`185538／185557／185623`（未開檔）。第 1 場開戰前啟動延遲約 36 分鐘（已知另案，尚未查）。
- 仍待：點 `pvp_password_set_btn` 前後的畫面證據（這次兩個時段的截圖仍都是失敗後的結果畫面）；`Enter_battle` 19:03–19:11 6 輪卡點仍未追。

## 2026-10-22 `Self_pvp_password` 歷史嘗試窮盡 audit 與 inner STATE FLOW 改寫（`plans/pokecard-selfpvp-password-state-flow`）

- **事實**：對 09-30～10-22 共 23 天（缺 log 0 天）的 `Self_pvp_password setup` 147 次嘗試重新分類：ALLOK 120（全成功）、host 與 guest 皆 Failed 14（全未成功）、host Failed guest 晚到 Found 4（全成功）、host Found guest Failed 4、三圖皆 Found 但 marker 缺 5。另有 441 次是 `set_btn` 快速 Not Found 後 outer fail（10-03 367、10-05 21、10-13 53）。見 `evidence/o1-findings.md`。
- **不能說**：本 item 的 21 分鐘卡住（10-07）成因仍**未知**；對話框為何有時不出現、`set_btn` 為何快速 Not Found，都沒有畫面證據（host Failed 的失敗截圖 0 張）。本次改寫只把 `Self_pvp_password` 內「兩個偵測圖皆缺」的失敗路徑算式縮短（47→23 秒，算式與離線 harness，未實跑），不宣稱解決本 item。
- **待裁示／後續**：被動觀察條件、取捨與待裁示見 [todo-selfpvp-password-state-flow-passive-observation.md](../archive/2026-10-30-done-items/todo-selfpvp-password-state-flow-passive-observation.md)。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 12-06～12-14 沒有任何帳號連續停在 `enter` 15 分鐘以上。最後發生日 10-07。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
