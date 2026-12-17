# 澆花右下「邀請人形」早輪沒完成（11-26 使用者回報）：盛放值 44 未達 45、log 無法區分

建立：2026-11-27（`/game-log-review gf2`）。狀態：未結案；review 不改程式。

## 使用者原話（2026-11-26／27）
「澆花右下選取人形協助沒有完成」

## 事實
- 11-26 早輪 06:13:18 與晚輪 18:49:46 皆 `Invite pick screen not open`（11-24、11-25 各輪亦同）。
- 截圖 `061335_WaterVerifyOk.png`（11-26 早）與 `184948_WaterVerifyOk.png`（晚）：右下「邀請人形」鈕帶鎖頭，文字「盛放值達45可邀請」；盛放值 44（+4/天）。11-25 早 40。
- 程式（`LivingRoomWaterNew4._Invite`）：只要找得到 `1793600000003.png` 就點三次、等 `1793600000004.png`（選人畫面）；沒出現就寫 `Invite pick screen not open`。鎖頭狀態與其他失敗用同一行 log。
- 依 +4/天推算，11-27 早輪盛放值約 48（推算，不是證據）→ 預期是邀請功能第一次可用的排程輪。上次實際走到 `Invite confirmed` 是 11-19（上一株植物）。

## 不能說
- 不能說 11-26 是「失敗」：畫面顯示條件未達（鎖頭＋44<45）；也不能說 11-27 一定成功（選人畫面與劇情跳過 `gf2-story-skip.png` 0.75 在 live 都還沒驗證，見 `todo-livingroom-water-tab-template-1101.md`）。

## 觀察判準（11-27 早輪）
- 看到 `Invite confirmed` 且之後 `Water verified`＝邀請路徑第一次 live 證據；若 `Invite pick screen not open` 仍出現但畫面已無鎖頭，才是真失敗，另記。
- log 區分鎖頭與失敗屬可改進處，但使用者沒要求，此處僅記錄，不提方案。

## 2026-11-27 12:1x 觀察結果（`/game-log-review gf2` #6，log 實測）
- 11-27 早輪（實際 10:36 起跑）Detail/主 log：10:57:27 `LivingRoom_Invite confirmed` → 10:57:53 `Water verified try 1` → `WaterNew4_Result ok=True already=False harvest=False`。符合上方觀察判準，**邀請路徑第一次 live 證據成立**；盛放值達 45 的推算（約 48）與此一致，但仍是推算，log 沒印盛放值。
- 這只證明 11-27 這一輪；晉升／結案仍要依 game-fix 規則 11 看連續排程日。log 仍沒有「鎖住」與「失敗」的區分輸出（本 item 原問題尚在），只是今天剛好沒碰到鎖。

## 2026-12-03 22:2x /game-log-review GF2：同型（門檻 75）
- `Invite pick screen not open` 06:25:40、08:24:25、18:50:48。`185051_WaterVerifyOk.png`（已開圖）：「邀請人形」帶鎖頭「盛放值達75可邀請」，盛放值 72（+4/天）。→ 18:50 這筆是條件未達，不是失敗；06:25、08:24 兩筆沒另開圖。
- 推算（非證據）：12-04 早輪盛放值約 76，應解鎖；屆時看是否 `Invite confirmed`。解鎖後仍 `not open` 才是真失敗。

## 2026-12-04 08:2x /game-log-review gf2：解鎖後確認事件出現
- 06:25:56 `Reward claimed` → 06:26:25 `Invite confirmed` → 06:26:43 `Water verified try 1`、`WaterNew4_Result ok=True already=False harvest=False`。
- `062642_WaterVerifyOk.png`（已開圖）：盛放值 76（+4/天，≥75）、澆灌 1/1、再澆灌 6 天可領取。
- 本 item 的判準（`Invite confirmed` 後 `Water verified`）本次符合。剩下的是 log 字樣分不出「鎖住」與「失敗」；是否收尾留給 `/game-fix`。

## 2026-12-04 結案（使用者指出「是否收尾留給 /game-fix」不符合 /initiative 後補查；唯讀）
- 主 log＋NAS 封存 11-24～12-03 的 `Invite pick screen not open` 共 19 筆：11-24 19:14、22:36；11-25 06:36、18:52、23:22；11-26 06:13、18:49；11-27 21:07；11-28 06:32、07:38；11-29 18:49；11-30 19:34；12-01 06:41、18:52；12-02 11:54、12:38；12-03 06:25、08:24、18:50。對應截圖全部是鎖頭（條件未達），真失敗 0 筆。
- 門檻與盛放值：45（36→44）、60（48→56、60 前）、75（64→72）。
- 每到門檻後第一輪都是 `Invite confirmed`：11-27 10:57:27（45）、11-30 06:37:00（60）、12-04 06:26:25（75）＝3/3。
- 結論：11-26 回報的症狀是盛放值 44 未達 45，邀請功能本身三個門檻都有 live 確認。**本 item 結案**。
- 鎖頭／失敗同一行 log、鎖住時多花約 40 秒：另開 `todo-water-invite-locked-detect-log-and-skip-1204.md`。

## 2026-12-04 更正
- 上一段「門檻 45／60／75、3/3」不完整：門檻是 15／30／45／60／75。11-23（30）、11-27（45）、11-30（60）、12-04（75）成功；11-19（15）印 `Invite confirmed` 但截圖 `062121_WaterVerifyNotY.png` 卡在劇情對話（當天換 `gf2-story-skip.png`）。結案結論不變。
