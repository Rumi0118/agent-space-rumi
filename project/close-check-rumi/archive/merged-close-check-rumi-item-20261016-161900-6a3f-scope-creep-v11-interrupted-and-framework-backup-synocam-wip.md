# scope-creep 實跑中斷於 Contract 第 11 版；framework 本機獨有 2 commit 已備份；NAS agent-workspace 有他人進行中的 synocam 異動

## 現象
- 2026-10-16 `/close-check-rumi`（session e2c73c01）收尾時，`/project-run` 處理 `contract-contract-scope-creep-beyond-user-prompt` 被使用者中斷，停在 Contract 第 11 版：
  - 第 11 版 Contract 已寫入並 commit 於 agent-workspace `bb2c843`，但「Tier 1 判定紀錄」未寫入，`/gate-contract` 尚未對第 11 版執行；之後沒有 Plan / Execute / QA，agent-framework 沒有本 run 的變更。
  - 第 10 版 `/gate-contract` 只在 contract-3 判否（對照表把專案 USER-PROMPT 的 L1–L2089 整批標為範圍外）；第 11 版已改成逐段 P1–P42 加反向索引，結果未知。
  - 已知需在 gate 留意：第 11 版新增的 AC9（註記 `todo-qa-gate-enforcement`）可能被看成範圍擴張；對照表以區段合併行號，contract-3 可能仍有意見。
  - 暫存檔在本機 `C:\Users\User\AppData\Local\Temp\pr\`（`item.md`、`history.md`、`drafter11.md`、`tier11.py`、`gate10r1.txt`），不屬 git。
- agent-framework 本機 clone 有 NAS 沒有的 2 個 commit：`3ed1492`（gate v0.16.1）、`7fa758f`（contract-3 範圍界定、gate v0.16.0／project-run v2.26.0）。上游已有內容更新的 `9eb1c36`（gate v0.16.1 / project-run v2.26.0，含 r9／r10 self-test 與 USER-PROMPT），本輪依規建立備份分支 `backup/pre-sync-20261016-154245` 後把 master 對齊到 NAS，NAS 端與本機皆 `9eb1c36`、三層一致。
- NAS 端 agent-workspace 工作區有他人進行中的未提交異動，本輪未 commit、未 push、未動：`synocam/synocam-web-ui-autotest/runtime/batch-20261016/G1.patch`（mtime 15:44，約半小時前）、`G7diag.patch`（modified）、`runtime/ci-run-20261016b/`（untracked，mtime 14:34）。該 repo 本輪以「有他人 WIP，未完全同步」計；本機 clone 與上游 HEAD 一致（`13f2d5a`）。
- 範圍外發現已落在 [[dropped-close-check-rumi-item-20261016-142427-1345-scope-creep-run-permanent-stop-and-out-of-scope-findings]] 的發現 3（`skills/project-run/USER-PROMPT.md:25,34` 與 `todo-qa-gate-enforcement` 的 :44/:51/:149/:740 仍寫 QA subagent 起草 Contract），本輪不重複另立。
- 重驗方式：`git -C ~/.claude/agent-workspace log -1 --format=%h -- asset-maintain/project-running-maintain/items/contract-contract-scope-creep-beyond-user-prompt/item.md` 之後該 item 仍沒有「Tier 判定（Contract 第 11 版）」且沒有 `done-` 開頭的同名項目即第一點成立；`git -C ~/.claude/agent-framework branch --list backup/pre-sync-20261016-154245` 仍存在即第二點成立；`ssh -p 23231 root@rumi725p.synology.me "git -C /home/jenkins/agent-workspace status --porcelain"` 仍列出 `synocam/synocam-web-ui-autotest/runtime/` 下檔案即第三點成立。

## 為什麼 agent 不能直接處理
- 實跑是使用者親自中斷並改下 `/close-check-rumi`，且本 command 結束後使用者不會回覆；是否、何時接續 project-run 是使用者的決定。接續也需要使用者本次指令之外的 `/gate-contract` 等關卡與可能的 agent-framework 發布授權（發布 agent-framework 需使用者打字「允許發布 agent-framework」）。
- 備份分支內的 2 個 commit 內容已被上游 `9eb1c36` 取代，哪些細節仍要經 NAS 端重做是價值判斷，且本機 clone 是唯讀鏡像，不能直接 push。
- synocam 異動屬其他 session 正在寫的內容（近期 mtime、無對應 commit），依規「判不準視為可能還在寫」一律不碰。

## 建議下一步
- 接續 scope-creep：開新 session 跑 `/project-run` 指向 `items/todo-contract-scope-creep-beyond-user-prompt.md`，先補第 11 版 Tier 紀錄（回呼同一起草者 `a061e542b39b05221`，若已失效則走 §15 重新取得判定），再對第 11 版跑 fresh `/gate-contract`；沿用第 11 版，不要重起草，除非 gate 判否。
- 備份分支：用 `git -C ~/.claude/agent-framework diff backup/pre-sync-20261016-154245 origin/master -- skills/gate skills/project-run` 比對；若無需保留的內容即可由使用者決定刪除該分支。
- synocam：該 session（synocam-web-ui-autotest）完成並由 NAS 端 commit 後，下次 `/close-check-rumi` 重驗；若長期無人認領再由使用者決定採納或捨棄。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: unclear condition
manual: command not allowed
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md](../items/close-check-rumi-item-20261016-092000-5d1c-framework-local-only-694bbb5-backed-up.md)。framework 本機獨有 2 commit 的 backup 分支去留；scope-creep 部分已結案、NAS synocam WIP 已消失。
