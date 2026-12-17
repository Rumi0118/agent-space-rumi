# 12-04 `GoInfoRoomFail`：進不了情報中心（2 次）

**狀態**：待辦（open）
來源：2026-12-05 補查 12-04 log（只讀 Lua／log／截圖，未改碼、未跑腳本）。只查了本機現存的 12-04、12-05 主 log；12-05 查詢當下 0 次。

## 事實
- 12-04 時間：08:47:08、16:55:00。
- 程式：`GirlsFrontlineInfoRoom.lua:39-48` `GFGoInfoRoom()`：等不到 `GetRewardPageInfoMission.png` 就 `GFTitleScheduleOpen()`＋點 `TeamScheduleCheckOpen2.png`，第 4 次 `break`。
- 截圖 `0AutoLog\Detail\GirlsFrontlineGoInfoRoomFail.png`（最後一次，16:54）：主畫面大廳，右上「情報中心」按鈕可見，仍未進入。
- 16:55 之後流程繼續（16:55:26 `InfoPointReceive` 記完成，用時 6 分 23 秒）。16:57:13 另有 `LivingRoomDataRoomNotMade`。

## 不能說
- 與 16:50:27 `GFTitleScheduleOpenFail` 是否同因（只有時間先後與程式呼叫關係）。
- `break` 之後的收取步驟是否真的有收到。

## 12-06 交叉參考
同時段發現大廳畫面凍結（證據見 todo-combatpagefail-factorypagecheck-repeat-1203.md 的 12-06 段落），此項失敗可能同因；下次發生時先比對失敗當下前後 adb 截圖 md5 是否相同再判斷。

## 2026-12-08 交叉證據：畫面凍結
- 08:04–08:29 的 `GoInfoRoomFail`、`Wait_GetRewardSearchPage`、`Wait_OpenQuickPath_0827`、`CombatPageFail_FactoryPage` 截圖是同一幀（md5 只有 246426b2／f26a728e 兩種）：遊戲凍結至少 26 分鐘，08:30 重開遊戲才恢復。詳見 todo-gftitle-schedule-open-fail-1204.md。

## 2026-12-09 game-fix --all gf：成因與改法
- 成因：舊 `GFGoInfoRoom` 用 `GetRewardPageInfoMission.png`（「解析」字樣）判斷到了情報中心，但該字樣只在有情報任務時才出現；沒任務時其實已在情報中心卻被當成沒到，重試 4 次後 `break` 跳過（`GoInfoRoom Finish,4`，12-09 00:45:48、11:34:25）。證據：實跑截圖，TeamSchedule→點開→畫面確為情報中心，但無「解析」。
- 改法：新增 `GFGoInfoRoomNew`（GirlsFrontlineInfoRoom.lua），到達判斷改用新裁圖 `InfoRoomPageCheck.png`（情報中心標題）或舊「解析」字樣；k>3 不再 break，畫面凍結（`GFScreenFrozenNew`）才存 `GoInfoRoomFail` 並 `GFExitGameStateNew` 重來。已接進「收情報點數」。舊 `GFGoInfoRoom` 保留。
- 實測：16:41:57 `TestRun End: success`，找到標題。ExitAPP、放鎖、測試檔與截圖已清。
- 待觀察：連續 5 個排程日 `GoInfoRoom Finish` 無 `,4` 後晉升（移除舊版、正名）。
- simply-check 修正：`GFScreenFrozenNew` 拿掉 3000 byte 下限與計數；`Ankulua.py` 的 `time.sleep(2)` 出處僅為「實測交付版」，非使用者原話，列為待使用者裁示是否刪除。

## 2026-12-09 log-review gf（22:53）
- 正式排程首次用 `GFGoInfoRoomNew`：19:58:19 進、19:59:56 `GoInfoRoom Finish`（無 `,4`，無 `GoInfoRoomFail`）。觀察期第 1 天（連續 5 個排程日才晉升）。

## 2026-12-10 log-review gf（08:55）
- 12-10 00:17:46 進、00:18:53 `GoInfoRoom Finish`（無 `,4`、無 Fail）。觀察期第 2 天（12-09 19:59 為第 1 天）。

- 2026-12-11 game-log-review gf：`GoInfoRoom Finish` 12-10 共 3 次（00:18:53、11:53:54、20:10:07）、12-11 01:05:56；12-10 起至 12-11 08:52 無 `GoInfoRoomFail`。連續日數：12-09、12-10 已有，12-11 已有 1 次，仍要連續 5 個排程日才可晉升。
