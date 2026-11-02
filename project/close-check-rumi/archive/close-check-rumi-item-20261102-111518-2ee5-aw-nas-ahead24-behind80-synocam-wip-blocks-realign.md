# agent-workspace NAS 主樹 ahead 24／behind 80：新增兩筆獨有 commit 都已有上游對應，synocam peer WIP 仍擋住對齊

## 現象

2026-11-02 執行 `/close-check-rumi` 步驟 3 時，在 NAS `/home/jenkins/agent-workspace` 做 `git fetch origin`，之後 `status -sb` 顯示 `[ahead 24, behind 80]`，HEAD 是 `e1a166ec`，上游 `origin/master` 是 `af12d26e`。本 item 接續 [[close-check-rumi-item-20261031-135300-9e2d-aw-nas-ahead22-behind57-inbox-notes-published-remaining-token-saving-commits]]：

- 跟上一輪相比，多了兩筆獨有 commit，兩筆在上游都有對應：
  - `8c1a1c83`：改了 8 個檔，這 8 個檔的內容上游都已經有。
  - `e1a166ec`：上游有等價的 `ab4243cd`，之後還有 `de45f52a` 接續修改。
- 本輪發布的 2 份 wiki inbox 筆記（上游 `115d8a2`）走 `sync-upload-ahead -TempWorktree`，沒有寫進 NAS 主樹。
- 工作區 peer WIP（檔案與最後修改時間）：
  - 已修改（M）：
    - `synocam/synocam-web-ui-autotest/STATE.md`（2026-11-02 10:48）
    - `agent/DECISION.md`（11-02 10:01）
    - `runtime/items/INDEX.md`（11-02 10:48）
    - `runtime/items/todo-phase4-fc600-fisheye-probe/item.md`（11-02 09:49）
    - `runtime/items/todo-phase4-fc600-fisheye-probe/attribution.md`（10-31 13:42）
  - 未追蹤（??）：
    - fisheye-probe 目錄下 8 個 `attr_*`／`*_falsify.md`／`manual_restore_20261030.out`（10-30）
    - `runtime/items/todo-phase4-test_0073-audio-output-volume/`（11-02 10:48）
    - `runtime/round-202610{27a..29d}/ci.pid` 共 11 個（10-27～10-29）
    - `runtime/round-20261030a/`（10-30 09:53）
    - 根目錄 `home/`（10-29 21:23）
  - 判斷依據：`STATE.md`、`INDEX.md` 與 test_0073 在 11-02 10:48 還有寫入，距本輪執行（約 11:00）不到半小時，視為 synocam session 可能還在寫。
- 本輪沒有對 NAS 工作區做 stash／checkout／reset／`pull --rebase`。

```reverify
check: nas git -C /home/jenkins/agent-workspace status -sb
still-true-if: contains ahead
```

## 為什麼 agent 不能直接處理

- 依「他人併發未提交內容一律不碰」，synocam WIP 在今天 10:48 還有寫入，不能 `pull --rebase`，因為 autostash 會動到這些檔案；也不能 reset。
- NAS 與上游分岔：24 筆獨有 commit 中有部分內容已被上游後續修改，要以哪一版為準需要人判斷。
- 本 session 無法確認 synocam session 什麼時候結束。

## 建議下一步

1. 確認 synocam fisheye-probe 與 test_0073 的 session 都已結束，再請該專案的負責人處理 WIP：該 commit 的 commit，`ci.pid` 這類殘留刪除，根目錄 `home/` 先看內容再決定。
2. 工作區乾淨後，在 NAS 執行 `fetch` 與 `rebase origin/master`：上游已有等價內容的 commit 直接捨棄，內容不同的以上游為準。接著 `push`，確認 `status -sb` 不再顯示 ahead／behind。
3. 完成後，本 item 與 9e2d 及其前序 item 下一輪 reverify 會判為 RESOLVED，屆時一併封存。
