# 本 session 的 asset-maintenance review 產出留在 NAS agent-workspace 主樹未發布（主樹與上游分歧且有他人 synocam WIP）

## 現象

2026-11-03 00:20 /close-check-rumi 步驟 3 觀察：本 session 先前的 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance`（review 模式）寫入的檔案仍是 NAS `/home/jenkins/agent-workspace` 主樹上的未提交改動，另有一個未 push 的本地 commit 56951be0「asset-maintenance: execute-item hooks 現況不可啟用的確認結果，待裁決退役或重寫」。

- M（7）：`asset-maintain/asset-maintenance/STATE.md`，以及 items 下 t5-contract-k-dedup、execute-item-hooks-not-enabled、gate-qa-note-asset-set-cov-23-non-ascii、low-baseline-failing-tests-triage、project-systematize-guidance-doc-state-ref-single-file、template-state-index-link-format。內容是 2026-11-02 的「執行指示」段、無效待裁決標註、simply-check 結果與本地佇列列。
- ??（25）：`delegate/am-sp-*-1102/` 等分列 task 目錄、`delegate/am-split-gate-qa-note-cov-23-non-ascii-1030/`、2 個 archive 檔、8be2 資料夾 item，以及新 todo item（synocam-test-env、wiki-broken-links、wiki-index-undated、wiki-lint-semantic、wiki-missing-xref、wiki-mixed-eol、wiki-write-side-no-link-eol-check-20261102）。
- 本機備份：`C:/tmp/apr-am/e2`（完整複本）。
- [[close-check-rumi-item-20261102-234500-e2b2-nas-aw-peer-wip-ahead24-behind94-not-synced]] 把這批 asset-maintenance 改動算成他人 WIP；更正：asset-maintenance 部分是本 session 的產出，同一主樹上真正的他人 WIP 是 synocam 相關的 4 個 M 檔與 `home/` 等未追蹤項目。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains asset-maintenance/items/todo-wiki-write-side-no-link-eol-check
```

## 為什麼 agent 不能直接處理

- NAS 主樹與上游分歧（ahead 24 / behind 94 以上），要 push 必須先 rebase／merge；主樹上有他人 synocam 未提交改動，`pull --rebase` 的 autostash 會動到它們，步驟 3 規定不碰。
- 用 `sync-upload-ahead -TempWorktree` 另起乾淨分支發布時，這批檔案是以分歧主樹上的版本為基礎寫的（STATE.md 等含上游沒有的前置內容），直接覆蓋上游會把主樹獨有的 24 個 commit 內容一起帶上或與上游衝突，需要逐檔比對三方內容，非機械動作。

## 建議下一步

1. 先處理 e2b2：等 synocam session 結束、主樹他人 WIP 清空後，由 NAS 端把主樹與上游對齊（merge 或 rebase 獨有 commit）。
2. 對齊後，把 asset-maintenance 的 7 個 M 與 25 個 ?? 以 `--only` commit 發布（與 56951be0 一起 push），發布前用 `C:/tmp/apr-am/e2` 比對內容沒有被覆蓋。
3. 發布後跑 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance --run`。
4. 確認已發布後才刪 `C:/tmp/apr-am`。
