# Sikulix-new 殘留的 PokeCard 類測試／探測資料夾（約 9 個，從 gf2 item 移入，2026-11-27）

來源：`gf2/items/todo-sikulix-folder-leftover-test-folders-1122.md`（2026-11-22 使用者：「像現在 sikulix 資料夾裡面就多了很多測試資料夾都沒清理，要記錄一個 item 處理這件事情」「要保持『正式執行環境』的整潔，內容要精煉只留最後做法」）。2026-11-24 起使用者裁示不屬本專案的 item 移到負責專案。

## 事實（2026-11-22，僅依名稱與最後修改時間，沒有逐個打開確認內容）
PokeCardCap、PokeCardProbe、PokeCardProbeMail、PokeCardProbeO4a、PokeCardTest、PokeCardStoreTplTest、PokeCardPackTest、PokeCardBTTest、PokeCardRandTest（最舊 2026-09-12，最新 2026-11-19）。11-24 另有別的 session 的 `PokeCardPinTest`、`PokeCardWheelDbgTest`，不動。

## 處理方式（GF2 部分的已做法，照同一做法）
- GF2 類 11-24 已：查內容、確認不再被引用，複製到 `\<NAS-IP>\OldData\sikulix-test-archive\legacy_20261124\`，核對相符才刪本機。
- 本專案：逐個打開確認內容與是否仍被 item／STATE 引用，再依規則 8(b) 封存。不能說這 9 個都沒用。

## 2026-11-27 處理結果（game-fix --all pokecard，階段 C）
**根因（新發現，直接證據）**：這些資料夾不是「忘了刪」，而是**刪了又被拉回來**。`C:\ClaudeCode\work-script\dropbox-game-bridge\pull-scripts.ps1` 把 `R:\CloudData\ImageShare\Dropbox\Game` 以 `robocopy /E /XO`（不 purge）複製回 `D:\...\Game`；`R:` 鏡像上保有測試資料夾，本機刪掉後下一輪就還原。證據：(a) STATE.md:378 與 items 明載 `PokeCardBTTest`（11-19）、`PokeCardRandTest`（11-19）、`PokeCardStoreTplTest`（11-19）、`PokeCardTest`（11-17）已封存並刪本機，今天卻都在本機；NAS 封存的檔數與位元組和本機一致。(b) 今天我自己的 `PokeCardAdTabTest`／`PokeCardAdTabFinal` 刪本機後兩度回來（建立時間 17:47:37），`R:` 上確有同名資料夾，刪 `R:` 後才不再回來。
**做法**：逐個打開確認內容（皆為一次性探測／測試 harness，沒有 `.bat`／`.skl`／`game-scheduler`／`PokeCard.py`／`libs` 引用；文件中的出現處都是歷史紀錄）。
- 已在 NAS 且位元組一致：`PokeCardBTTest`、`PokeCardRandTest`（`game-fix\pokecard\2026-11-19\`）、`PokeCardTest`（`2026-11-17\Sikulix.dota.v1.4`，183 檔）。
- NAS 上沒有、本次新封存（逐檔雜湊核對一致）：`PokeCardCap`、`PokeCardProbe`、`PokeCardProbeMail`、`PokeCardProbeO4a`、`PokeCardStoreTplTest`（本機 1260 B 版；11-19 那份是 576 B 的較早版），在 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-27\leftover\`（含 MANIFEST.txt）。
- 以上 8 個**本機與 `R:` 鏡像一併刪除**。
- **保留 `PokeCardPackTest.sikuli`**：STATE.md:373、`todo-mail-receive-unswipeable-promo-pack.md:312,320` 明載「等有包裹那天再單跑，驗證後依規則 8 封存」，`MailPackSwipeNew` 的 live 驗證尚未發生，所以是仍被引用的測試副本，不是遺留。
- 不動：`PokeCardPinTest`、`PokeCardWheelDbgTest`（別的 session 的，item 原文已註明）。
**常駐文件**：做法與「要連 R: 一起刪」已寫入 `runtime/OPERATION-DETAILS.md` §3。
**待確認**：過幾輪 pull 後再看一次，確認 8 個資料夾沒有第三次回來（見下方追蹤行）。

### 2026-11-27 18:34 追蹤（事實）
- 清掉 R:＋D: 兩邊後，`GameLogBridge_Pull` 又跑過數輪（最近一次 18:26:26）；D:、R: 的 `Sikulix-new\PokeCard*` 都只剩 `PokeCard.sikuli`、`PokeCardPackTest.sikuli`、`PokeCardPinTest.sikuli`、`PokeCardWheelDbgTest.sikuli`，8 個被清的測試資料夾與兩個 AdTab 資料夾都沒有回來。

## 2026-12-05 `/game-fix --all pokecard` → 結案

- 11-27 清掉的 8 個資料夾沒有再回來。
- `PokeCardPackTest.sikuli`（182 檔）：它要等的 `MailPackSwipeNew` 11-20 已接進主流程、改在正式流程驗證，且沒有任何 `.py`／`.bat`／`.skl`／`game-scheduler` 引用 → 封存到 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05\`（逐檔 SHA256 核對 182/182 一致，含 MANIFEST），D: 與 `R:` 鏡像一併刪除。
- 仍保留 `PokeCardWheelDbgTest.sikuli`：屬 `todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113` 的取樣用副本，由該 item 收尾時處理。
