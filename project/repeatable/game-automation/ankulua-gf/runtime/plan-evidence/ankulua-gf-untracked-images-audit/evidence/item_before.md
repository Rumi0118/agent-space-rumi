# 99 張未追蹤診斷截圖＋1 個已修改圖檔

**狀態**：待辦（open）
**發現日期**：2026-10-01

## 內容

`git status --short -- Ankulua`（repo：`<DROPBOX-ROOT>\Game`）共 100 筆：`??` 99、` M` 1（`GirlsFrontline/image/0000.png`）；**無任何 `.lua` 變更**。

- 99 筆中 99 筆為 `GirlsFrontline/image/00*.png`（如 `00CombatEnterFail.png`、`00ExitGameFail.png`、`00GFMissionLongClickFail.png`）。這個 `00` 前綴與 `GeneralFunction.lua` `SnapshotCore` 一致：它先把截圖存成 `image\00<Name>.png`，再 `os.rename` 到 log 資料夾。image 資料夾裡還留著 `00*.png`，**原因未查**（可能是歷史殘留，也可能是 rename 沒成功；`SnapshotCore` 只檢查 log 檔能否開啟，不檢查 rename 結果）。
- `0000.png` 是被修改的樣板圖（`Auto1.lua` debugtest 內也有 `FindPicSet("0000.png")` 的註解呼叫），改了什麼未查。

**disposition**：open。

## 待使用者決定

- 這 99 張 `00*.png`：commit 進 repo、加 `.gitignore`、還是清掉？
- `0000.png` 的修改是有意的嗎？commit 還是還原？
- （後續可另立：`SnapshotCore` rename 失敗是否會殘留，需實測才能下結論）

> 提醒：commit 必須只 add 指定檔案，禁止 `git add -A`（見 `agent/AGENT.md` 規則 1）。
