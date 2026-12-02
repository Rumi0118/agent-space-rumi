# git-fix 已用 bundle 關閉兩條 backup/pre-sync-20261202 分支：量測後確認內容 master 已涵蓋，無待併回項目

## 現象

2026-12-02 /close-check-rumi 步驟 3（機器 10206-DT-016）處理另一台機器（10401-DT-010）留下的兩條備份分支（各只有一個 `backup: snapshot of uncommitted NAS tree` 快照 commit，主題是同一則使用者裁示「讀 workplus／office 連結直接走 synoagentcli」）。依 `git-fix` Part A 步驟 9 量測後，兩條都以 `git-delete-branches -Bundle` 關閉（bundle 已驗證可還原，三層分支已刪）：

- agent-knowledge `backup/pre-sync-20261202-021855`（`a4ab5169`）→ `/home/jenkins/git-bundles/agent-knowledge/backup__pre-sync-20261202-021855-a4ab516973e4.bundle`
- agent-workspace `backup/pre-sync-20261202-021912`（`15c5a932`）→ `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261202-021912-15c5a9324281.bundle`

量測（從 bundle 取回分支，對 NAS master 逐檔比對快照新增的行是否逐字存在）：

- `branch-absorb.py`：兩條都 100%（`lines=0/0`，快照 commit 不計入）。
- 快照新增行 vs master：agent-knowledge 8 行中 6 行字面不同；agent-workspace 5 行中 4 行字面不同。逐行看過，沒有 master 缺少的內容：
  - agent-knowledge `synoagentcli/SKILL.md` 5 行：master 第 73 行（WebFetch 不可用）與第 81–84 行（`office export` 用法、`~/.bun/bin`、`-X utf8`、base64）已有同樣內容；`USER-PROMPT.md` 的使用者原話在 master 第 19 行。
  - agent-workspace `README.md`／`SPEC.md` 各 1 行寫「一律直接用 synoagentcli」：使用者之後又裁示「改 synoagentcli 優先」，master 的 README 第 10 行、SPEC 第 20 行寫「優先」，是較新的裁示，舊措辭不應併回。`USER-PROMPT.md` 2 行是日期標題與案例註記，原話在 master 第 78–79 行，案例已記在 camera-verify `STATE.md` 案例 2。
- `merge-tree` 兩條都有衝突，衝突點就是上述措辭差異，不是漏掉的內容。

結論：沒有需要併回 master 的內容，沒有需要人工裁示的項目。bundle 留作依據。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-knowledge branch --list backup/pre-sync-20261202-021855 backup/pre-sync-20261202-021912
still-true-if: empty
```

## 為什麼 agent 不能直接處理

不適用：已處理完畢，此 item 只留量測紀錄與 bundle 位置。

## 建議下一步

無。要重看舊分支內容時，`git fetch <bundle> <分支名>` 到暫存 repo 即可。
