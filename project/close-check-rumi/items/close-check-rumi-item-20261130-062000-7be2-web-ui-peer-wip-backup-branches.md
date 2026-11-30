# web-ui 專案他人未發布內容存成 4 個 backup/pre-sync 分支，需遷移到新版 items/ 結構

## 現象

2026-11-30 /close-check-rumi 步驟 3（電腦 10206-DT-016）發布 web-ui systematize（agent-workspace `9aeedcd1`，已 verify-published）時，NAS 主 working tree 一再出現 peer session「Synocam web UI autotest run [5b653a]」（`local_52e6e6f0-36b8-4626-a9fc-d3df28f7e9a0`）的未發布修改，皆在舊路徑 `synocam/synocam-web-ui-autotest/runtime/items/`。依 git-fix 步驟 2 已用 `snapshot-backup -Align` 備份後對齊，內容未遺失，四個分支都在三層 SYNCED（`git-sync-branches` missing 0、mismatch 0）：

| 分支 | 檔案 |
|---|---|
| `backup/pre-sync-20261130-053252` | `STATE.md`、`TARGET.md`、`agent/DECISION.md`、`agent/RESULT-CHECK.md`、`agent/VERIFY.md`、`runtime/items/todo-cc-legal-bitrate-table-device-verify.md`、`todo-fc600-substream-reset-live-replay-20261127.md`、`todo-p3-0045-fc600-403.md`、`todo-p3-svs-test_0001.md`、`todo-p3-svs-test_0003.md` |
| `backup/pre-sync-20261130-054523` | `runtime/items/` 的 `todo-p3-svs-test_0004/_0005/_0006/_0007/_0010`、`todo-p3-test_0011/_0012/_0017/_0021/_0022`（皆 M） |
| `backup/pre-sync-20261130-054709` | `runtime/items/todo-p3-test_0023/_0026/_0035/_0037/_0040`（皆 M） |
| `backup/pre-sync-20261130-054944` | `runtime/items/todo-p3-test_0041/_0044/_0049/_0059/_0060/_0061/_0062/_0063`（皆 M） |

另有 `backup/pre-sync-20261128-163418`、`-163606`、`-111900-clone`、`-113748`、`20261127-075014`、`-080020` 等同專案較早的備份分支，`PruneStale` 後仍存在且 SYNCED。

整理後的專案已無 `runtime/items/`（改為 `items/`），所以上述備份內容與新結構的路徑不符；peer session 下次寫入仍可能用舊路徑。已用 SendMessage 請它改用 `synocam/synocam-web-ui-autotest/items/`，未收到回覆。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261130-053252 backup/pre-sync-20261130-054523 backup/pre-sync-20261130-054709 backup/pre-sync-20261130-054944
still-true-if: contains backup/pre-sync-20261130-054944
```

## 為什麼 agent 不能直接處理

- 內容是 peer session（可能仍在執行）的未完成工作，歸屬不明、是否已完成不得而知；git-fix 規定這類內容只備份、不代為合併。
- 每個備份檔是舊路徑下的修改，要併入需逐檔對應到新 `items/` 的同名檔（其中部分已被整理改名或搬動），判斷「保留哪邊」屬原作者的價值判斷。

## 建議下一步

1. 原 session 或專案負責人逐一比對：`git diff master...backup/pre-sync-<ts> -- synocam/synocam-web-ui-autotest/runtime/items/<file>`，把仍有價值的修改套到 `synocam/synocam-web-ui-autotest/items/<同名檔>`（`STATE.md`、`TARGET.md`、`agent/*.md` 則併入新版對應檔）。
2. 併完用 `git-delete-branches -Bundle -Branches <分支>` 關閉備份分支。
3. 同 session 之後的寫入一律用 `items/` 新路徑；`runtime/items/todo-pass-requires-full-synoci-run-20261128.md` 的內容（備份在 `backup/pre-sync-20261128-105710` 的 tar：NAS `/tmp/git-fix-20261128/agent-workspace-20261128-105710.tar`）同樣要放到 `items/` 並補 STATE 索引列。
