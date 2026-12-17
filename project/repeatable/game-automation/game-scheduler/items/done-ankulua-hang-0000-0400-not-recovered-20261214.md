# 00:00～04:00 GF 卡死沒有人救（2026-12-14 log-review gf 發現）

## 事實
- 12-14 GF Lua 最後一行 00:22:10（`Snapshot: MissionTeamOutResult`），下一行 04:17:43 重新載入，空窗 3 小時 55 分。
- 04:12:56 `Ankulua.py` 第一次執行就偵測到 `adb screencap returned 0 byte` 並重開 Nox。
- 期間排程每輪 `Tick skipped (hour < 4)`，Ankulua 一次都沒跑（外層 log 00:10～04:11 無執行）。README 第 77 行：Ankulua 觸發條件「時間 ≥ 04:00」。
- 同期間 00:19～01:04 排程記 `orphan lock + untracked java.exe` 警告，與本事件的關係未查。
- 12-13 凌晨沒有同樣空窗（03:00～07:00 每 29 分鐘有 round 紀錄）。目前只看到 1 次。

## 建議（未改，需使用者裁示）
- 讓 Ankulua 的存活檢查在 00:00～04:00 也跑（只做「Nox／腳本掛了就救回」），其他遊戲的觸發時段維持原樣。
- 先查 `hour < 4` 當初的使用者原話，確認是否刻意讓 Ankulua 夜間不被打擾。

## 2026-12-15 結案（log-review gf）
- 更正：寫本 item 時只看 README，沒看現行腳本。`hour < 4` 跳過已在 12-14 17:43 版的 `game-scheduler.ps1` 拿掉（見 todo-lock-hold-cap-force-recover-20261214 第 82 行）。
- 確認事件：12-15 排程 log 0 次 `hour < 4`，00:00～04:00 每 5 分鐘有觸發 Ankulua；01:36 凌晨白畫面由外層自行重開 Nox 救回。
- 殘留：`game-scheduler\README.md:77` 仍寫「時間 ≥ 04:00」，屬文件過時（歸 game-scheduler）。
