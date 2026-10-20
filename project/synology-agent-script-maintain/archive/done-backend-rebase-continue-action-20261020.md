# synology-git-backend 補 rebase-continue action：NAS 主工作樹卡在 rebase 時正規收尾（v2.18.0）

- 建立／完成：2026-10-20
- 類型：機制（backend 缺 NAS 側 git 收尾動作 → agent 只能請使用者允許原生 ssh）
- 相關：[[todo-backend-merge-ff-action-20261015]]（同類缺口：缺 merge action，仍待辦）、[[todo-sgb-publish-contract-spec-20261020]]（Plan (4) 治根因：`-IgnoreNoise` 不再跑 `pull --rebase --autostash`）、project-running-maintain `items/todo-synology-git-backend-no-merge-action.md`

## 使用者原話（2026-10-20）

> 他做完了
> 我有一點不滿意
> 沒有完成的事情要好好把它完成
> 有問題的流程要把它改正好
> 待辦事項要存成 ITEM
> 而不是慫恿使用者允許違規

## 現象

2026-10-20 另一個 session 跑 /gate-qa（project-running-maintain 的 self-tests item）後，以 backend publish 寫回 agent-workspace，`git pull --rebase --autostash` 在 `asset-maintain/project-running-maintain/items/todo-gate-qa-round-can-not-finish.md` 衝突停住，NAS 主工作樹留在 rebase 中途（UU）。衝突檔已可用 `write` 改好，但 backend 沒有任何 action 能做 `git add` + `rebase --continue` + push，該 session 於是問使用者「要不要用原生 ssh 補完」——等於請使用者允許違規。主工作樹卡在 rebase 期間，其他 session 對 agent-workspace 的發布也會失敗。

## 機制缺口

backend 對 NAS 側 git 的「收尾」動作（rebase 續行、ff-merge）沒有覆蓋，wrapper 缺 action 時 agent 只剩繞道（原生 ssh）或把決定丟回使用者。

## 處理（v2.18.0）

- 新增 mutating action `rebase-continue`（取遠端鎖）：要求 rebase 進行中；`-Paths` 必須剛好等於 `git diff --name-only --diff-filter=U`；檔內不得殘留 `<<<<<<<`／`>>>>>>>` 衝突標記行；通過才 `git add -- <paths>` + `GIT_EDITOR=true git rebase --continue` + `git push origin <branch>`；再次衝突時列出新的未合併檔並以非 0 結束。
- 已登記於 ValidateSet、`$mutatingActions`、describe capabilities；版本 header／describe／SKILL 三處 v2.18.0；README、SKILL（含「用它取代請使用者允許原生 ssh」）、USER-PROMPT 已更新。
- 測試：`tests/rebase-continue.tests.ps1`（live，NAS `/tmp/sgb-rc-*` 拋棄式 repo）R1 無 rebase 拒絕、R2 `-Paths` 不符拒絕、R3 殘留標記拒絕、R4 正常收尾並推送——2026-10-20 實跑 `GREEN: all scenarios passed`，exit 0；`tests/self/synology-git-backend-rebase-continue-v2180.ps1` 新增；`call-convention-v2171`、`pull-autostash-v2170` 兩支改為「版本 >=」寫法（同 `identity-defaults-v2160`）；`tests/self/*` 與 `check-asset-shape`／`check-version-and-publish-scope`／`hook-version-check` 全數 exit 0。

## 與 sgb publish contract 的關係

本 action 是 contract 起點（v2.17.1）之後新增的 mutating action，contract AC1（DryRun）、AC2（單一結果輸出 JSON）實作時要一併涵蓋它；根因（publish 在髒主樹上跑 `pull --rebase`）由 contract Plan (4) 處理，本 action 只負責「已經卡住時」的正規收尾。已在該 item 文末追記。

## 未完成

- ff-merge 仍缺，見 [[todo-backend-merge-ff-action-20261015]]。

## 追記 2026-10-20（v2.18.1）

- 實際用在 agent-workspace 時，rebase 收尾成功但 push 被拒（卡住期間上游前進了 c0e663a2），重跑則因「已無 rebase」被拒——等於又卡住。
- 修正：push 被拒時照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`。
- 測試：`tests/rebase-continue.tests.ps1` R1-R6 live GREEN（新增 R5 上游前進、R6 只剩推送）。
- 回歸 runner 35 檔中 2 檔失敗（`check-remote-sync`、`nas-sync-actions` 寫死 `C:\Users\Synology` 路徑），既有問題，已由 [[todo-sgb-publish-contract-spec-20261020]] AC15 涵蓋。
