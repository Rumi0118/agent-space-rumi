---
status: todo
original_date: 2026-10-29
source: /project-run 2026-10-29（git-sync-upload-ahead v1.4.0，check-references 對照，範圍外）
---

# synology-git-backend 的 SKILL 還寫「wrapper 的 git-sync-upload-ahead 遇到 MAIN TREE LAGS UPSTREAM 會拒絕，要先手動 merge-ff」，v1.4.0 起 wrapper 自己走完

## 現象

`skill/synology-git-backend/SKILL.md`「Upstream baseline rule」一節（約第 91 行）寫：NAS 主樹落後上游時先跑 `merge-ff -BranchName origin/<branch>` 再 `git fetch origin`，`fetch-upstream-ref` 與 wrapper 的 `git-sync-upload-ahead` 在做完之前都以 `MAIN TREE LAGS UPSTREAM` 拒絕。synology-agent-script v1.4.0 起 `git-sync-upload-ahead` 會自己做 `merge-ff` 與 fetch，只有 backend 拒絕 `merge-ff`（例如 NAS 主樹有 peer 的未提交 tracked 檔）時才停下並回報原因；所以 wrapper 那半句已不符。`fetch-upstream-ref` 的行為不變。

## 為什麼不在本 run 改

本 run 的 Contract 範圍是 synology-agent-script，backend 本體與其 SKILL 不得更動（標準 8、SPEC §2.1）。

## 建議下一步

把那一句改成「`fetch-upstream-ref` 在做完之前以 `MAIN TREE LAGS UPSTREAM` 拒絕；wrapper 的 `git-sync-upload-ahead`（synology-agent-script v1.4.0+）自己做 `merge-ff` 與 fetch，只在 backend 拒絕 `merge-ff` 時停下」，同步 backend README 對應處與版本註記；走 `/project-run`。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-docs-messages-wording-20261028](../items/todo-sgb-docs-messages-wording-20261028.md)；理由：同一批 sgb 文件／訊息措辭修正。
