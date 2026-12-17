# 99 張未追蹤診斷截圖＋1 個已修改圖檔

**狀態**：待辦（open）；2026-10-15 已依 live 逐項核對 C1–C11（見檔尾「2026-10-15 查證記錄」）：計數與修改清單與 2026-10-01 原文已不同，`00*.png` 殘留原因未判定，處置待使用者決定
**發現日期**：2026-10-01

## 內容

`git status --short -- Ankulua`（repo：`D:\Dropbox\ImageShare\Dropbox\Game`）共 100 筆：`??` 99、` M` 1（`GirlsFrontline/image/0000.png`）；**無任何 `.lua` 變更**。

- 99 筆中 99 筆為 `GirlsFrontline/image/00*.png`（如 `00CombatEnterFail.png`、`00ExitGameFail.png`、`00GFMissionLongClickFail.png`）。這個 `00` 前綴與 `GeneralFunction.lua` `SnapshotCore` 一致：它先把截圖存成 `image\00<Name>.png`，再 `os.rename` 到 log 資料夾。image 資料夾裡還留著 `00*.png`，**原因未查**（可能是歷史殘留，也可能是 rename 沒成功；`SnapshotCore` 只檢查 log 檔能否開啟，不檢查 rename 結果）。
- `0000.png` 是被修改的樣板圖（`Auto1.lua` debugtest 內也有 `FindPicSet("0000.png")` 的註解呼叫），改了什麼未查。

**disposition**：open。

## 待使用者決定

- 這 99 張 `00*.png`：commit 進 repo、加 `.gitignore`、還是清掉？
- `0000.png` 的修改是有意的嗎？commit 還是還原？
- （後續可另立：`SnapshotCore` rename 失敗是否會殘留，需實測才能下結論）

> 提醒：commit 必須只 add 指定檔案，禁止 `git add -A`（見 `agent/AGENT.md` 規則 1）。

## 2026-10-15 查證記錄

- 本段為 live 核對結果（2026-10-15 實測）；原文各行保留不動，以本段為準。第 13 行 disposition 為 2026-10-01 原文，以本追加段為準。名詞：Sd＝`image\` 下符合 `00*.png` 的檔扣除 `0000.png`（`0000.png` 是 tracked 且被修改的樣板圖，見 C8）。〔plans/ankulua-gf-untracked-images-audit/evidence/audit_table.md〕

### C1、C2 現值更新：git status 計數

- （2026-10-15 實測，單一時點快照 02:50:59）`git status --short -- Ankulua` 共 123 筆：`??` 119、` M` 4；標題與第 8 行的「99」「100」「1」為 2026-10-01 的快照數字。〔git_status_Ankulua.txt；live_checks.txt (a)〕
- `??` 119 筆中，符合 `GirlsFrontline/image/00*` 的 118 筆、不符的 1 筆（`Ankulua/GirlsFrontline/image/Desktop_orig_20180907.png`）。〔git_status_Ankulua.txt；recount.txt〕
- ` M` 4 筆：`GirlsFrontline/GirlsFrontline.lua`、`GirlsFrontline/GirlsFrontlineChangeTeam.lua`、`GirlsFrontline/image/0000.png`、`GirlsFrontline/image/Desktop.png`。〔git_status_Ankulua.txt〕
- 整個 repo 的 `git status --short` 為 263 筆，屬範圍外，未分析。〔recount.txt〕

### C3 現值更新：`.lua` 變更

- （2026-10-15 實測）第 8 行「無任何 `.lua` 變更」在本次快照不成立：`GirlsFrontline.lua`（`git diff --numstat` 為 1/1，21614 B，mtime 2026-10-14 09:40:07）與 `GirlsFrontlineChangeTeam.lua`（4/2，12648 B，mtime 2026-10-14 09:27:45）為 ` M`。〔live_checks.txt (b)〕
- 只記錄檔名、行數與 mtime，不解讀改了什麼；這兩個檔不屬本 item 的 `00*.png` 議題，不與之合併成同一組事項。〔live_checks.txt (b)；Contract J1''-C3〕

### C4 現值更新：`00*.png` 的數量、時間與檔名樣式

- （2026-10-15 實測，單一時點快照）`ls image\00*.png` 含 `0000.png` 共 119 筆，Sd 為 118 筆，差 1 是 `0000.png`；以 `comm` 對帳「`git status` 的 `??` 且 `/image/00` 者」與 Sd，兩個方向的差集皆為空，兩個數字相等（118）。〔ls_00png_raw.txt；ls_00png.txt；recount.txt〕
- Sd 的 mtime 最早為 `00Wait_CombatIcon.png_1849.png`（2026-07-27 18:49），最晚為 `00Team9.png.png`（2026-10-14 21:50）。〔live_checks.txt (d2)〕
- 檔名帶雙副檔名者：`.png.png` 結尾 6 筆（例：`00RetireAll.png.png`、`00Team1.png.png`）、`.png_<數字>.png` 結尾 82 筆（例：`00Wait_Back.png_1522.png`、`00Wait_BattleFriendHelpSelectCheck.png_0326.png`）。〔recount.txt〕
- 原文所舉三個例名目前都還在 `image\`：`00CombatEnterFail.png`（456335 B，2026-09-15 18:53）、`00ExitGameFail.png`（2508 B，2026-10-09 00:59）、`00GFMissionLongClickFail.png`（404185 B，2026-10-14 02:49）。〔live_checks.txt (c)〕

### C6 補充：`SnapshotCore` 字面行為

- （2026-10-15 實測）`GeneralFunction.lua:155–165`（第 166 行為空行）：第 157 行 `A:save("00"..Name..".png"); wait(5);`；第 158 行以 `"a"` 模式開 `LogPath..LogName..os.date("_%b_%d")..".txt"`；第 159–162 行在 `file~=nil` 時 `FileFrom=rootPath..ProjectName.."/image/00"..Name..".png"`、`os.rename(FileFrom,FileTo)`、`os.remove(FileFrom)`，兩者的回傳值都沒有被檢查；第 163 行 else 分支只執行 `LogFile("Snapshot Fail: "..Name)`，不 rename 也不 remove。〔live_checks.txt (e)〕
- 逐行（縮排省略）：〔live_checks.txt (e)〕
  - 155：`function SnapshotCore(Name,FileTo)`〔live_checks.txt (e)〕
  - 156：`local A=Region(0,0,1280,720)`〔live_checks.txt (e)〕
  - 157：`A:save("00"..Name..".png"); wait(5);`〔live_checks.txt (e)〕
  - 158：`local file = io.open(LogPath..LogName..os.date("_%b_%d")..".txt", "a")`〔live_checks.txt (e)〕
  - 159：`if (file~=nil) then`〔live_checks.txt (e)〕
  - 160：`FileFrom=rootPath..ProjectName.."/image/00"..Name..".png"`〔live_checks.txt (e)〕
  - 161：`os.rename(FileFrom,FileTo)`〔live_checks.txt (e)〕
  - 162：`os.remove(FileFrom)`〔live_checks.txt (e)〕
  - 163：`else LogFile("Snapshot Fail: "..Name)`〔live_checks.txt (e)〕
  - 164：`end`〔live_checks.txt (e)〕
  - 165：`end`〔live_checks.txt (e)〕
- 只記錄程式碼字面事實，不推論殘留是哪一條路徑留下的。〔Contract J1''-C6、J3〕

### C7 補充：殘留的 log 對照（殘留原因維持「未判定」）

- （2026-10-15 實測）Sd 現存 118 筆（含 `0000.png` 的 `ls` 總數 119），mtime 範圍見 C4。〔ls_00png.txt；live_checks.txt (d2)〕
- 本機 `0AutoLog\GirlsFrontline_*.txt` 2 檔（`Oct_14`、`Oct_15`）與 NAS `Record\GirlsFrontline_*.txt` 14 檔（`Sep_30`、`Oct_01` 至 `Oct_13`）共 16 檔，每檔 `grep -c 'Snapshot Fail'` 皆為 0；本機與 NAS 的 `GirlsFrontline2_*.txt` 皆 0 檔。〔live_checks.txt (f)〕
- 這些 log 涵蓋的日期為 2026-09-30 至 2026-10-15（檔名無年份，年份取本次實測日的年）；Sd 中 mtime 的日期沒有對應日期 log 的有 81 筆（2026-07-27 至 2026-09-27），有對應日期 log 的有 37 筆（81＋37＝118）。〔recount.txt；live_checks.txt (f2)〕
- （`Snapshot Fail` 計數為 0 不構成對殘留原因的任何推論；沒有對應日期 log 的 Sd 張數沒有這項 log 證據）〔live_checks.txt (f)；Contract J1''-C7〕
- `GeneralFunction.lua:155–165` 與 `0ld Store\GeneralFunction250912.lua:117–127` 的 `SnapshotCore` 函式本體以 `diff` 比對為相同（exit 0）。〔live_checks.txt (e2)〕
- 原文『可能是歷史殘留，也可能是 rename 沒成功』兩項皆未判定，本次不寫成已查明。〔本檔第 10 行；Contract J1''-C7〕

### C8 補充：`0000.png` 與其引用處

- （2026-10-15 實測）`0000.png`：HEAD 版 1796 B（67×49，8-bit/color RGB，sha256 `73aeebbb12731c84715eaa6e1aefb2c0ced16b21e79f22b37156aced4435b2f9`），工作樹版 143746 B（1920×919，8-bit/color RGB，sha256 `e0f2b433e72a9849cc731083a8253e02ea328e285ea8cf36320b0adaca7de303`，mtime 2026-07-21 20:10:44）；HEAD 內該檔的唯一 commit 為 `d835f5c`。「改了什麼」只回答上述大小、尺寸與 sha256，不寫為何被改。〔live_checks.txt (g)〕
- `*.lua` 內 `0000.png` 的引用行（含子目錄）：`Auto1.lua:56` 為註解（在 `function debugtest()` 第 45–245 行範圍內）；`GeneralFunction.lua:470` 為註解；`GirlsFrontline\GirlsFrontlineMissionFunction.lua:60` 為未註解的 `local Pic="0000.png";`（第 8 至 11 行原文未提）；`0ld Store\GeneralFunction250912.lua:418` 為未註解的 `local PicB="0000.png"`。〔live_checks.txt (g)〕

### C5、C9、C10、C11 核對結果（原文成立，未改）

- C5：`GeneralFunction.lua:157–162` 的 `A:save("00"..Name..".png")`、`FileFrom=…/image/00"..Name..".png"`、`os.rename(FileFrom,FileTo)` 與原文第 10 行描述一致；`Snapshot`（第 167–177 行）以 `Path=LogPath..LogName..Name..".png"` 或 `LogPath.."Detail/"..LogName..Name..".png"` 組出 `FileTo`。〔live_checks.txt (e)〕
- C11：`agent/AGENT.md` 第 22 行為規則 1「禁止 `git add -A` / `git add .`」，原文第 21 行提醒成立。〔live_checks.txt (h)〕
- `R\.gitignore` 與 `Ankulua` 有關的行為第 10、43、46–51 行，沒有任何一行涵蓋 `00*.png`；`git check-ignore -v` 對 `00CombatEnterFail.png` 無規則命中（exit 1）。〔live_checks.txt (h)〕
- `STATE.md` 第 92 行仍寫「99 張未追蹤診斷截圖＋`0000.png` 被修改」，本次未改，屬範圍外記錄。〔live_checks.txt (i)〕

### 待使用者決定（沿用原選項，不替使用者決定）

- 這批 `00*.png`（現值：Sd 118 筆，另含 `0000.png` 的 `ls` 總數 119；原文為 99 張）：commit 進 repo、加 `.gitignore`、還是清掉？〔本檔第 17 行；recount.txt〕
- `0000.png` 的修改是有意的嗎？commit 還是還原？〔本檔第 18 行〕
- 『後續可另立：`SnapshotCore` rename 失敗是否會殘留，需實測才能下結論』（原選項不變）。〔本檔第 19 行〕
- 是否補 ankulua-gf 的 `runtime/PROCESS_LOG.md` 與 `STATE.md` 第 92 行？本次因另有 session 持續追加而未寫。〔Contract targets 說明〕

### 本次邊界

- 本次只核 C1–C11；殘留原因未判定；被修改的兩個 `.lua` 另有 session 在改（依開工前觀察；本次 S1／S2 期間兩檔 sha256 與 mtime 未變）、不在本 item 範圍；整個 repo 範圍外的 git status 項目未分析；NAS 以外封存位置未查；沒有刪除、搬移、改名或修改任何圖檔與原始碼，沒有 `git add`／commit game repo。〔evidence/V4_untouched.txt；S1_snapshot.txt、S2_snapshot.txt；Contract J2 末段、J5〕

## 2026-12-08 封存（/game-fix --all gf）
- `image\00*.png`（`0000.png` 保留）今天以前的 207 張，本機與 R: 鏡像各自複製到 `\192.168.14.14\OldData\GF-image-00-residue-2026-12-08\{local,r-mirror}`，雜湊比對 0 不符後刪除。
- 剩 4 張是今天 06:00～09:05 產生的（`00GFTitleLoop10_0600`、`00SearchStatus`、`00NoMissionRunning`、`00CombatPageFail_CombatMission.png`），同名快照在 log 資料夾也在。殘留原因仍未知：`SnapshotCore` 不檢查 `os.rename` 回傳值，本輪診斷改動一併記下失敗訊息後判定。

## 2026-12-08
- `GeneralFunction.lua` `SnapshotCore`：`os.rename` 失敗時寫 `Snapshot move fail: 名稱 原因`。
