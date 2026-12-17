# 12-04 `TakeBackSangvisFerriFail`：收歸檢查失敗（2 次）

**狀態**：待辦（open）
來源：2026-12-05 補查 12-04 log（只讀 Lua／log／截圖，未改碼、未跑腳本）。只查了本機現存的 12-04、12-05 主 log；12-05 查詢當下 0 次。

## 事實
- 12-04 時間：08:54:09、18:13:19（同日成功截圖 `Snapshot Alert: TakeBackSangvisFerri` 另有多次）。
- 程式：`GirlsFrontlineInfoRoom.lua:259-267`：點進後 25 秒內看不到 `TakeBackSangvisFerriStore.png` 就截圖。
- 截圖 `0AutoLog\Detail\GirlsFrontlineTakeBackSangvisFerriFail.png`（最後一次，18:13）：遊戲停在載入畫面（立繪＋宿舍電池提示文字）。

## 不能說
- 載入為何超過等待時間；08:54 的畫面；失敗那輪之後多久補收。

- 12-07 review：01:17:57 發生 1 次 `Snapshot Alert: TakeBackSangvisFerri`（該 session 無測試假函式，圖可用）。

## 2026-12-08
- 08:28:21 一次。快照 md5 f26a728e＝08:04～08:29 遊戲畫面凍結的同一幀（見 combatpagefail item），這次不是載入慢。12-04 那張（停在載入畫面）是否同類，沒有幀可比。

## 2026-12-09 review
- `TakeBackSangvisFerriFail`：12-08 1 次、12-09 到 09:13 0 次（`Snapshot Alert: TakeBackSangvisFerri` 是成功通知，不計）。

## 2026-12-17 log-review gf
- `TakeBackSangvisFerriFail` 截圖：12-14 1 次、12-15 未統計、12-16 2 次（15:44、23:07）、12-17 5 次（14:25、14:54、15:24、16:16、18:51）。12-17 在 14:25～15:24 之間每約 30 分鐘一次。成因未查。
