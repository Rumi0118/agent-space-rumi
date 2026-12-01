# 2026-11-24 步驟 1：synology-agent-script-maintain 的兩筆新待辦（__pycache__ 清除、TempWorktree 後 NAS 主樹快轉）因 LEFTOVER 誤報未發布，全文暫存於此

## 現象

`/close-check-rumi` 步驟 1 Intent 2 找到兩個不需 LLM 的固定動作，依收尾要求 1 寫成 `synology-agent-script-maintain` 的待辦，`-FixOrphan` 也補上兩列索引（表頭 86→88，base a05536e）。但腳本固定輸出 `LEFTOVER: items/README.md` 並 exit 1，依規則「exit 非 0 不發布」，所以沒有發布到 synology-agent-script-maintain。誤報原因與 [[close-check-rumi-item-20261116-170800-9d2a-consistency-script-leftover-false-positive-on-readme]]、[[close-check-rumi-item-20261123-170300-9d6e-consistency-script-leftover-readme-exit1]] 相同：2026-11-13 agent-framework `500f54e` 加入 LEFTOVER 判斷，沒有排除 `README.md`。四個專案的 items/ 和 archive/ 都各有一份 README.md，所以都會被判中，包括 close-check-rumi、space-install、synology-agent-script-maintain、todo-report。為了避免內容只留在本機，兩筆全文與索引列放在下方，本機工作區已還原，兩檔移到 `C:\ClaudeCode\tmp\.trash\20261124\`。

```reverify
check: test -f C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-clean-runtime-misses-pycache-20261124.md
still-true-if: exit-nonzero
check: test -f C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-tempworktree-publish-leaves-nas-main-tree-behind-20261124.md
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

發布前提是一致性腳本 exit 0。誤報來自 agent-framework 共用腳本 `skills/project-run/script/check_state_items_consistency.py`（LEFTOVER 段約第 102-114 行），屬於 governed asset，修改要走 asset-set 加 execute-division。收尾時不應為了讓 exit 變成 0 而去改共用腳本，或刪除、改名專案的 README.md。

## 建議下一步

1. 先修 LEFTOVER 誤報：讓 LEFTOVER 判斷和 ORPHANED 一樣排除 `README.md` 與 `_` 開頭的檔，並補自測。
2. 修好後，把下方兩段全文各存回 `project/synology-agent-script-maintain/items/<檔名>`，跑 `-FixOrphan`（或手動加下方兩列，表頭計數 +2），exit 0 後用同一個 commit 發布。發布後本 item 會由 reverify 轉為 RESOLVED。

應補進 synology-agent-script-maintain `STATE.md` 待辦索引表的列：

```
| 2026-11-24 | clean-runtime.ps1 沒清 `__pycache__`，clone 被判 DIRTY 時要手動刪 | [todo-clean-runtime-misses-pycache-20261124](items/todo-clean-runtime-misses-pycache-20261124.md) |
| 2026-11-24 | sync-upload-ahead -TempWorktree 發布後，NAS 主樹沒有快轉，每次都要手動 fetch + merge --ff-only | [todo-tempworktree-publish-leaves-nas-main-tree-behind-20261124](items/todo-tempworktree-publish-leaves-nas-main-tree-behind-20261124.md) |
```

### 待辦全文 1：todo-clean-runtime-misses-pycache-20261124.md

````markdown
# clean-runtime.ps1 沒清 `__pycache__`，clone 被判 DIRTY 時要手動刪

- 建立：2026-11-24（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：低

## 現象

2026-11-24 `/framework-install`：agent-framework 本機 clone 被 sync-status 判 `DIRTY`，原因只是未追蹤的 `skills/local-queue/script/__pycache__/`、`skills/project-run/script/__pycache__/`（跑 python 腳本自動產生）。`restore-published.ps1` 回報 `KEPT unpublished=2`，要手動 `rm -rf` 兩個 `__pycache__` 後 sync-status 才變 `OK`。

另外 `framework-lifecycle/script/clean-runtime.ps1` 第 19 行 `git clean -f -- @runtimeFiles` 在檔案不存在時印出一行錯誤（亂碼輸出），結果正確但訊息誤導。

## 建議下一步

`clean-runtime.ps1` 把未追蹤的 `**/__pycache__/` 一併列入清除（只刪未追蹤），並在 `git clean` 前先過濾掉不存在的路徑。這是 agent-framework 的 governed asset，動手要走 asset-set + execute-division，是否動手由使用者另行裁示（本項只記錄這個固定動作存在）。
````

### 待辦全文 2：todo-tempworktree-publish-leaves-nas-main-tree-behind-20261124.md

````markdown
# sync-upload-ahead -TempWorktree 發布後，NAS 主樹沒有快轉，每次都要手動 fetch + merge --ff-only

- 建立：2026-11-24（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-24 token-saving-check ts-12 發布（agent-framework 上游 `b3c6e73`）走 `git-sync-upload-ahead -TempWorktree`：commit 只推到上游 `git.synology.inc`，NAS 主樹 `/home/jenkins/agent-framework` 仍停在 `a408ca8`。本機 clone 的 origin 是 NAS 主樹，所以 `/framework-install` 看到的仍是舊版。每次都要在 NAS 端手打：

1. `cd /home/jenkins/agent-framework && git fetch origin`
2. `git merge --ff-only origin/master`
3. 本機 clone `git pull --ff-only`

整串沒有 LLM 判斷，只有 repo 名稱會變。NAS 主樹乾淨且是上游祖先時，快轉一定安全；不乾淨或分歧時才需要停下。

## 建議下一步

在 `git-sync-upload-ahead -TempWorktree` 推上游成功後，加一步：NAS 主樹乾淨且 `HEAD` 是 `origin/<branch>` 祖先時自動 `merge --ff-only`，否則只回報 `NAS_MAIN_BEHIND`（不動）。相關：[[todo-sgb-sync-upload-ahead-tempworktree-detached-head-no-branch-param-20261028]]。是否動手由使用者另行裁示（本項只記錄這個固定動作存在）。
````

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：__pycache__ 清除與 TempWorktree 後 NAS 主樹快轉兩筆待辦本應發布到 synology-agent-script-maintain，仍待補發；LEFTOVER 誤報原因已修
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
