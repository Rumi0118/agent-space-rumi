# O1 audit table（redo；checked = 11；基準 B-item，item 21 行）

證據錨點：LC＝`evidence/live_checks.txt`（段名 (a)…(i)）；GS＝`git_status_Ankulua.txt`；RC＝`recount.txt`；LS＝`ls_00png_raw.txt`／`ls_00png.txt`。實測時點 2026-10-15 02:50:59（單一時點快照，redo）。

| # | item 原文片段 | live 核對 | disposition（J1''）與理由 |
|---|---|---|---|
| C1 | 第 1 行 標題「99 張未追蹤診斷截圖＋1 個已修改圖檔」 | GS：`??` 119、其中 `/image/00` 118、非 `00*` 1（`Desktop_orig_20180907.png`）、` M` 4（RC、LC(a)） | **fix**：標題數字為 2026-10-01 快照，追加段補現值（原行不動） |
| C2 | 第 8 行 `git status --short -- Ankulua` 共 100 筆：`??` 99、` M` 1（`0000.png`） | GS：共 123 筆，`??` 119、` M` 4（`GirlsFrontline.lua`、`GirlsFrontlineChangeTeam.lua`、`image/0000.png`、`image/Desktop.png`）；全 repo 263 筆（範圍外） | **fix**：補現值與 ` M` 清單 |
| C3 | 第 8 行 無任何 `.lua` 變更 | LC(b)：2 個 `.lua` 為 ` M`：`GirlsFrontline.lua` numstat 1/1（21614 B，mtime 2026-10-14 09:40:07）、`GirlsFrontlineChangeTeam.lua` 4/2（12648 B，2026-10-14 09:27:45）；J1'' 預先登記的 fix 條件（` M` 內仍有 `.lua`）成立 | **fix**：補現值；只寫檔名／行數／mtime，不解讀意圖 |
| C4 | 第 10 行前段 99 筆中 99 筆為 `image/00*.png`（三個例名） | RC：Sd 118、含 `0000.png` 119，`comm` 兩向差集皆空；Sd mtime 最早 2026-07-27 18:49、最晚 2026-10-14 21:50（LC(d2)）；`.png.png` 6 筆、`.png_<數字>.png` 82 筆；LC(c)：三個例名仍存在 | **fix**：補現值、mtime 範圍、雙副檔名筆數與例子、例名存在性 |
| C5 | 第 10 行中段 `00` 前綴與 `SnapshotCore` 一致，先存 `image\00<Name>.png`，再 `os.rename` 到 log 資料夾 | LC(e)：`GeneralFunction.lua:157` `A:save("00"..Name..".png")`、:160 `FileFrom=rootPath..ProjectName.."/image/00"..Name..".png"`、:161 `os.rename(FileFrom,FileTo)`；`Snapshot`（:167–177）組 `FileTo` 於 `LogPath` 或 `LogPath.."Detail/"` | **accept**：原文成立 |
| C6 | 第 10 行後段 `SnapshotCore` 只檢查 log 檔能否開啟，不檢查 rename 結果 | LC(e)：155–165 逐行貼出；:158 開 log（"a"）、:159 `file~=nil` 分支 `os.rename`→`os.remove`，兩者回傳值未檢查；:163 else 只 `LogFile("Snapshot Fail: "..Name)`；:157 有 `wait(5)` | **fix**：補函式逐行字面（155–165，item 追加段 C6 補充）與字面行為（不推論殘留路徑） |
| C7 | 第 10 行後段 image 資料夾仍留 `00*.png`，原因未查 | LC(f)(f2)：log 16 檔（本機 2、NAS 14；2026-09-30～2026-10-15）每檔 `Snapshot Fail` 計數 0；`GirlsFrontline2_*` 0 檔；Sd 無對應日期 log 81 筆、有 37 筆；LC(e2)：新舊 `SnapshotCore`（155–165／117–127）`diff` 相同 | **fix**：補現值與 log 對照；固定句已寫；殘留原因維持未判定 |
| C8 | 第 11 行 `0000.png` 是被修改的樣板圖（`Auto1.lua` debugtest 內有註解呼叫），改了什麼未查 | LC(g)：HEAD 1796 B（67×49 RGB，sha256 73aeebbb…）；工作樹 143746 B（1920×919 RGB，sha256 e0f2b433…，mtime 2026-07-21 20:10:44）；唯一 commit `d835f5c`；`Auto1.lua:56` 為註解（debugtest 45–245）、`GeneralFunction.lua:470` 註解、`GirlsFrontlineMissionFunction.lua:60` 未註解、`0ld Store\GeneralFunction250912.lua:418` 未註解 | **fix**：補機械層屬性與引用行；目視層未填（選填） |
| C9 | 第 13 行 disposition：open | 屬 2026-10-01 原文；追加段明寫「以本追加段為準」，狀態行（第 3 行）同步 | **accept**：原文行保留 |
| C10 | 第 17–19 行 待使用者決定 | 屬使用者待決事項；追加段沿用原選項，僅把數字「99」更新為現值並標錨點；不替使用者決定 | **accept**：原文保留 |
| C11 | 第 21 行 提醒：禁止 `git add -A`（`agent/AGENT.md` 規則 1） | LC(h)：`AGENT.md:22` 為規則 1「禁止 `git add -A` / `git add .`」 | **accept**：原文成立 |

列數 ＝ 11；C1–C11 各出現一次；disposition 與 J1'' 完全一致（fix＝C1、C2、C3、C4、C6、C7、C8；accept＝C5、C9、C10、C11；defer＝無）。

## 範圍外發現（不改任何檔）

- **F-OOS-1**：`STATE.md:92` 仍寫「99 張未追蹤診斷截圖＋`0000.png` 被修改」（LC(i)），本次未改。
- **F-OOS-2**：`.gitignore` 沒有涵蓋 `00*.png` 的規則，`git check-ignore -v` 對 `00CombatEnterFail.png` 無命中（LC(h)）；只記錄，不建議處置。
- **F-OOS-3**：`Desktop.png`（tracked）與 `Desktop_orig_20180907.png`（untracked）也出現在 `git status`；本 item 未提，只記錄於 C1／C2 現值。
