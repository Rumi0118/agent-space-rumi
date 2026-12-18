# 最終報告：ankulua-gf-untracked-images-audit（2026-10-15，redo 版）

## 做了什麼

對 `project/repeatable/game-automation/ankulua-gf/items/todo-untracked-diagnostic-images.md`（2026-10-01 建立，21 行）逐項核對 C1–C11，對照 live 狀態；原文各行保留，檔尾追加「2026-10-15 查證記錄」（狀態行第 3 行同步改寫）。逐項對照見 `evidence/audit_table.md`。

第 1 次執行（Evidence `40e45fe`）經 QA 執行後審核退回，缺陷只在 V5：暫存檔曾寫入 `/tmp`、`PROCESS_LOG.md`／`STATE.md` 寫入前沒有獨立量測。本次為整個重做（不是修補）：Contract 以 `contract-amend:`（`b8588a2`）補記，驗收標準未改；evidence 全部重建，暫存檔只放 scratchpad，S1 在任何寫入之前取得並含那兩個檔。說明見 `evidence/redo_note.md`。

## 核對結果（單一時點快照 2026-10-15 02:50:59）

- 修正（fix）：C1、C2、C3、C4、C6、C7、C8。維持原文（accept）：C5、C9、C10、C11。延後（defer）：無。與 Contract J1'' 預先登記的分配相同。
- 計數：`git status --short -- Ankulua` 現為 123 筆：`??` 119（`00*` 118、`Desktop_orig_20180907.png` 1）、` M` 4（`GirlsFrontline.lua`、`GirlsFrontlineChangeTeam.lua`、`image/0000.png`、`image/Desktop.png`）。原文為 100 筆：`??` 99、` M` 1、無 `.lua` 變更。
- `00*.png`：`ls` 含 `0000.png` 119 筆，Sd 118 筆，與 git status 對帳兩向差集皆空；mtime 2026-07-27 18:49 至 2026-10-14 21:50；雙副檔名 `.png.png` 6 筆、`.png_<數字>.png` 82 筆。
- `SnapshotCore`（`GeneralFunction.lua:155–165`，item 內已逐行貼出）：`os.rename`／`os.remove` 回傳值未檢查；log 檔開不起來時只寫 `Snapshot Fail`。16 份 log（2026-09-30 至 2026-10-15）的 `Snapshot Fail` 計數皆為 0；Sd 中 81 筆沒有同日期 log、37 筆有。
- `0000.png`：HEAD 版 1796 B（67×49）、工作樹版 143746 B（1920×919）；`*.lua` 內有 4 處引用（2 處註解、2 處未註解）。

## 未判定（不寫成已查明）

- `00*.png` 為何仍在 `image\`：原文提的兩種可能都沒有證據，維持未判定。
- `0000.png` 為何被覆寫、兩個 `.lua` 修改的意圖：只記錄機械層屬性。

## 範圍與邊界（Contract J2、J5）

- 未蒐集：NAS 以外的封存位置、整個 repo 範圍外的 git status 項目（263 筆）、2026-09-30 之前的 log、`0000.png` 的目視比對、兩個修改中 `.lua` 的內容語意。
- 不在本次範圍（J5）：`todo-stray-root-log-files.md`、`todo-wiki-ankulua-section-stale.md` 等其他 item；同專案進行中的 GirlsFrontline 修改；Nikke／GF2／PokeCard／game-scheduler 的修改（屬其他 session）。
- 本次未刪除、搬移、改名、修改任何圖檔與原始碼；沒有對 game repo 做 `git add`／commit。唯讀證據見 `evidence/V4_untouched.txt`、`S1_snapshot.txt`、`S2_snapshot.txt`（S1 與 S2 一致，含 `PROCESS_LOG.md`／`STATE.md` 的 mtime 前後相同）。
- 揭露：redo 內 `redo_live.sh` 跑了兩次（第 1 次因環境變數指到 game repo 而在任何寫入前中止；第 2 次完成，但日期解析有誤，修正後整支重跑，採用最後一次結果）。第 1 次執行（`40e45fe`）留在 `/tmp` 的暫存檔未再碰。詳見 `evidence/redo_note.md`、`V5_boundary.txt`。

## 需使用者裁示

1. 這批 `00*.png`（Sd 118 筆）：commit、加 `.gitignore`，還是清掉。
2. `0000.png` 的修改是否有意：commit 或還原。
3. 是否補 `STATE.md` 第 92 行（仍寫 99 張）與 ankulua-gf 的 `runtime/PROCESS_LOG.md`；本次因另有 session 持續追加而未寫。
4. `.gitignore` 目前沒有任何規則涵蓋 `00*.png`（僅記錄）。
