# Sikulix-new 資料夾內累積大量測試／探測資料夾未清理（跨 Nikke／GF2／PokeCard）

建立：2026-11-22（使用者在 `/game-log-review gf2` 後指出）。狀態：未結案，只有事實記錄。本 item 放在 gf2 只是因為由此 session 發現，範圍是三個遊戲共用的 `Sikulix-new` 資料夾；對應通用規則是 game-fix 規則 15、規則 8(b)、流程步驟 8。

## 使用者要求（2026-11-22 原話）

- 「像現在 sikulix 資料夾裡面就多了很多測試資料夾都沒清理，要記錄一個 item 處理這件事情」
- 「要保持『正式執行環境』的整潔，內容要精煉只留最後做法」

## 事實（2026-11-22 列 `D:\Dropbox\ImageShare\Dropbox\Game\Sikulix.dota.v1.4\Sikulix-new` 第一層資料夾）

名稱看起來是測試／探測／截圖暫用的資料夾，共約 38 個（僅依名稱與最後修改時間判斷，**沒有逐個打開確認內容**）：

- Nikke 類 22：NikkeCheck、NikkeArkCap、NikkeMoneyTest、EBFixTest、NikkeSimRoomNewTest、NikkeBalalinkLoginTest、NikkeFixTest、NikkeArkProbeTest、NikkeMissionFlowTest、NikkeLauncherProbeTest、NikkeStallWatchdogTest、NikkeCap2、NikkeRecon2／3／4、NikkeTitleTest、NikkeMoneyBuyNewTest、NikkeBalalinkPostNewTest、NikkePCNProbeTest、NikkeBalaProbeTest、NikkeExitOnlyTest、NikkeEventRecon（最舊 2026-08-21，最新 2026-11-22 01:14）。
- GF2 類 7：GF2Cap、GF2WaterNewTest、GF2DiagTest、GF2BreakRoomTest、GF2HarvestTest、GF2Test、GF2Scout（最舊 2026-10-30，最新 2026-11-20）。
- PokeCard 類 9：PokeCardCap、PokeCardProbe、PokeCardProbeMail、PokeCardProbeO4a、PokeCardTest、PokeCardStoreTplTest、PokeCardPackTest、PokeCardBTTest、PokeCardRandTest（最舊 2026-09-12，最新 2026-11-19）。
- 另有 `MissionSpeFinderTest.sikuli`（11-22 09:01 建立、當下有 `java -r` 正在跑，是別的 session 的作業，**不動**）。
- 與正式腳本並列的還有：正式 `Nikke`／`GF2`／`PokeCard`／`Ankulua`／`Bahamut`／`GF`／`libs`／`SKL` 與用途未確認的 `RebootV4`、`ClaudeAllowOnce`、`MobiDownload*`、`Mp3Edit`、`module`、`sample`、`Sikuli`、`_archived`（用途不明，不列入清理候選）。
- 規則來源已有：game-fix 步驟 8「測試用 `<X>Test.sikuli` 等暫時資料夾」拿掉、規則 8(b) 舊內容一律封存到 `\\192.168.14.14\OldData` 不直接刪、先複製核對無誤才刪本機原檔。累積這麼多代表過去收尾沒做到。
- `\\192.168.14.14\OldData` 目前可連線（Test-Path 為 True）。

## 不能說

- 不能說這 38 個都沒用：`GF2Test.sikuli` 在 STATE／item 裡被指定為「待鎖空單跑」的標準測試資料夾，`GF2Scout`、各 `*Cap`／`*Recon` 用途與是否還有未收的資料沒打開確認。
- 不能說資料夾內沒有還被引用的圖或資料（沒掃過內容、也沒查 item／STATE 是否仍指向它們）。
- 不能說這些就是累積測試殘留的全部（只看了第一層資料夾；Detail 截圖、`0AutoLog` 暫存另算，沒查）。

## 裁示結果（2026-11-22）與重新規劃

- 使用者：重點是「怎麼避免問題再次發生」；「測試放別處只是掩耳盜鈴」「開工前先掃只是事後補救」，兩案都不接受，要求重新規劃。現有 38 個「留著等機制完成，來驗證是不是新機制有解決」，所以**現在不清**。
- 根因（事實）：現行規則靠「人／我記得收尾」，沒有任何東西在忘記時自己收掉。
- 新方向（待使用者確認，尚未實作）：**清理變成執行的一部分，不靠記憶**。測試資料夾的原始檔放在 workflow-backup（唯一來源），用一支測試執行器（`run-test`）跑：①把測試腳本複製到 `Sikulix-new` 暫時資料夾；②跑（含 ExitAPP→放鎖，規則 14）；③**無論成功失敗都在結束時**先複製到 `\\192.168.14.14\OldData`、核對後刪掉暫時資料夾與測試截圖。要保留的測試（如標準 `GF2Test`）由使用者指定，其餘執行完就消失；之後 `Sikulix-new` 不會出現測試資料夾，不需要有人記得清。
- 驗證成功的判準：用新執行器跑一次實際測試，跑完 `Sikulix-new` 第一層無新增資料夾、OldData 有對應封存、log 顯示 ExitAPP 先於放鎖。
- 已知風險（未驗證）：`-r ..\X.sikuli` 與 `libs` 的相對路徑在暫時資料夾下能否照常運作；執行器被中途殺掉時不會執行收尾，需另外處理。

## 待裁示

1. 清理範圍與順序：先全部候選逐個確認內容與是否仍被 item／STATE 引用，再依規則 8(b) 封存到 OldData（先複製、核對、才刪本機）；`GF2Test` 這類標準測試資料夾是否保留。
2. 新增防止再累積的做法由使用者指定；目前已寫入 game-fix 規則 15（測試不影響排程、收尾清乾淨）。
3. 正在跑中的 `MissionSpeFinderTest`（別的 session）待其結束後再納入。

## 2026-11-24 /game-fix --all GF2 盤點
- 新機制（run-test.ps1：temp 複本→跑→ExitAPP→finally 放鎖→封存 OldData→件數相符才刪）11-22 已實跑多次，OldData `sikulix-test-archive` 有 4 份 GF2RunTest 封存。
- 事實：`Sikulix-new` 仍殘留 `GF2RunTest.sikuli`（11-22 22:15 建）。核對：217 檔，與封存 `GF2RunTest_20261122_222146` 檔數相同、GF2RunTest.py 雜湊相同 → 已移除本機殘留（先核對後才刪）。
- 第一層資料夾現為 53 個；新增前次未列的 `PokeCardPinTest`、`PokeCardWheelDbgTest`（別的 session）。
- 使用者 11-22 的條件「留著等機制完成」已達成 → 是否現在清舊的 38 個，於本輪詢問使用者。

## 2026-11-24 處理（依 /initiative：不把能自己查證的事丟回給使用者）
- 使用者對「現在要不要清」的回覆是「依照 /initiative 應該怎麼處理」→ 條件（新機制完成）已達成，自己查證後執行。
- 查證：GF2 類 7 個資料夾內容為單檔探測腳本（GF2Cap／GF2WaterNewTest／GF2DiagTest／GF2BreakRoomTest 各 1 檔、GF2HarvestTest 3 檔）與 GF2.sikuli 完整複本（GF2Test／GF2Scout 各約 215 檔）；STATE 與未結案 item 不再以它們為標準測試資料夾（標準做法已是 run-test.ps1），僅歷史紀錄提及。
- 已執行（規則 8(b)）：7 個全部複製到 `\192.168.14.14\OldData\sikulix-test-archive\legacy_20261124\`，檔數與總位元組核對相符後才刪本機。
- 未動：Nikke 類 22、PokeCard 類 9（規則 2 不越權；已列在本 item，由各自 session 照同一做法處理）、別的 session 正在用的 MissionSpeFinderTest／PokeCardPinTest／PokeCardWheelDbgTest。
- 狀態：GF2 範圍完成；本 item 因 Nikke／PokeCard 部分仍在，保留未結案。

## 2026-11-27 拆分（使用者 11-24 裁示不屬本專案的 item 移到負責專案）
- Nikke 類 → `nikke/items/todo-sikulix-folder-leftover-test-folders-nikke-20261127.md`；PokeCard 類 → `pokecard/items/done-sikulix-folder-leftover-test-folders-pokecard-20261127.md`。本 item 只剩 GF2 範圍，GF2 類 7 個 11-24 已封存完成，本 item 可結案。

## 2026-11-28 `/game-fix --all GF2` 追加：11-24 已封存的 7 個 GF2 資料夾被還原
- 事實：11-24 封存並刪除本機後，7 個（GF2Cap／WaterNewTest／DiagTest／BreakRoomTest／HarvestTest／GF2Test／GF2Scout）今天又在 `Sikulix-new` 出現；R: 鏡像（`R:\CloudData\...\Sikulix-new`）仍有副本，排程器每 tick 的 Pull 步驟把它們還原回本機。runner 單跑後的 `GF2RunTest.sikuli` 也是同一原因（Dropbox 先同步到 R:，之後被 Pull 還原，擋住下一次單跑）。
- 處理：逐一核對 OldData `legacy_20261124` 內檔數與位元組與本機相符（1/37497、1/1395、1/640、1/1643、3/27634、217/2666934、215/2599741）後，**本機與 R: 兩邊都刪**。`GF2RunTest` 兩次單跑後同樣兩邊清（封存 218／217 檔核對後）。
- 結論：封存刪除必須連 R: 副本一起刪，否則會被還原。已寫進 `runtime/OPERATION-DETAILS.md`。
- 狀態：GF2 範圍已完成；Nikke／PokeCard 部分在各自專案 item。run-test.ps1 每次單跑後仍會在 R: 留副本，待下一次單跑前須手動清（未改 runner，改它屬共用工具，列為已知）。本 item 可結案。
## 結案（2026-12-05 /game-fix --all gf2）
- GF2 範圍已完成（封存刪除本機與 R: 兩邊，做法記在 runtime/OPERATION-DETAILS.md）；Nikke／PokeCard 部分已拆到各自專案。
