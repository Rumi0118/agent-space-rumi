# 本機 agent-framework 與 agent-knowledge 有兩筆 stash，內容與上游相同只差換行格式

## 現象
- 2026-10-22 收尾步驟 2，本機 `~/.claude/agent-framework` 落後上游 7 個 commit，工作區有 10 個已修改檔與 5 個未追蹤檔（asset-set、token-saving-check、cov-tsc 等）；`~/.claude/agent-knowledge` 落後 2 個 commit，有 5 個已修改檔（synology-office、office-slides-builder）。
- 逐檔用 `git diff origin/master --ignore-cr-at-eol` 核對，已修改檔與上游內容完全一致，只差 CRLF；未追蹤檔逐一與上游相同。判斷這些是本 session 與同伴透過 synology-git-backend 發布後，本機鏡像尚未同步所留下的工作區副本。
- 為了能 `merge --ff-only`，已各做一筆 `git stash`（說明為 `close-check-rumi 20261022 identical-to-origin`；agent-framework 含未追蹤檔，agent-knowledge 不含）。兩個 clone 已對齊到上游（e9fd0f7、0bc8860），工作區乾淨，三層 HEAD 一致。agent-knowledge 另有 5 個 `*.basehash` 未追蹤檔，屬 backend 工具產物，保留。

```reverify
manual: stash 內容與上游相同，可安全丟棄；agent-knowledge 的 stash 要到該 clone 內查
```

## 為什麼 agent 不能直接處理
收尾規則禁止丟棄本地未提交內容；雖然核對過內容相同，刪除 stash 屬於不可逆動作，且我無法排除另一個 session 在這段時間把不同內容寫進同名檔案。

## 建議下一步
1. 使用者確認後，在兩個 clone 內各跑一次 `git stash list` 核對說明字串，再 `git stash drop`。
2. 長期方向：本機鏡像應只經 fetch 與 ff-only 更新，避免發布後留下含 CRLF 的工作區副本；可併入既有的 sync 待辦。
3. 相關：[[close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash]]。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261022-134921-c3d4-local-fw-ak-stash-identical-to-origin.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-c3d4 | delegate/ccr-cls-c3d4/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-c3d4` 已上本地佇列，回收前不要自行製作。
