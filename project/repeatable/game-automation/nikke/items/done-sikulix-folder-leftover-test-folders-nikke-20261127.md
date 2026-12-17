# Sikulix-new 殘留的 Nikke 類測試／探測資料夾（約 22 個，從 gf2 item 移入，2026-11-27）

**狀態**：已結案（2026-11-30，21 個封存到 OldData、NikkeArkCap 保留）
來源：`gf2/items/todo-sikulix-folder-leftover-test-folders-1122.md`（2026-11-22 使用者：「像現在 sikulix 資料夾裡面就多了很多測試資料夾都沒清理，要記錄一個 item 處理這件事情」「要保持『正式執行環境』的整潔，內容要精煉只留最後做法」）。2026-11-24 起使用者裁示不屬本專案的 item 移到負責專案。

## 事實（2026-11-22，僅依名稱與最後修改時間，沒有逐個打開確認內容）
NikkeCheck、NikkeArkCap、NikkeMoneyTest、EBFixTest、NikkeSimRoomNewTest、NikkeBalalinkLoginTest、NikkeFixTest、NikkeArkProbeTest、NikkeMissionFlowTest、NikkeLauncherProbeTest、NikkeStallWatchdogTest、NikkeCap2、NikkeRecon2／3／4、NikkeTitleTest、NikkeMoneyBuyNewTest、NikkeBalalinkPostNewTest、NikkePCNProbeTest、NikkeBalaProbeTest、NikkeExitOnlyTest、NikkeEventRecon（最舊 2026-08-21，最新 2026-11-22 01:14）。

## 處理方式（GF2 部分的已做法，照同一做法）
- 新機制 `run-test.ps1` 已完成；GF2 類 7 個 11-24 先查內容（單檔探測腳本或 GF2.sikuli 複本）、STATE／item 不再引用後，複製到 `\192.168.14.14\OldData\sikulix-test-archive\legacy_20261124\`，檔數與位元組核對相符才刪本機。
- 本專案：逐個打開確認內容與是否仍被 item／STATE 引用，再依規則 8(b) 封存。不能說這 22 個都沒用。

## 處理結果（2026-11-30 /game-fix --all）
- 逐個打開確認：21 個資料夾各只有 1 個 .py（探測／單跑測試腳本，檔頭多註明「暫時測試腳本」）；`SKL\*.bat`、`game-scheduler.ps1` 內零引用。
- 封存：複製到 `\192.168.14.14\OldData\sikulix-test-archive\nikke_20261130\`，逐資料夾核對檔數與位元組一致後才刪本機（21/21 通過）。
- 保留：`NikkeArkCap.sikuli`（`SKL\NikkeArkCap.skl` 仍在，未確認可退役）。
- 現況：Sikulix-new 內 Nikke 類只剩 `Nikke.sikuli`、`NikkeArkCap.sikuli`。
- 狀態：結案。
