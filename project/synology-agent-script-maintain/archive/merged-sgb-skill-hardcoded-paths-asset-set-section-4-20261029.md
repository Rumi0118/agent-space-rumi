# synology-git-backend SKILL.md 本來就有具體路徑與外部名稱（asset-set §4）

來源：2026-10-29 `todo-sgb-sync-upload-ahead-auto-read-baseline-20261021` 的 /gate-qa qa-21 note。`skill/synology-git-backend/SKILL.md` 在本 run 之前就含具體路徑與外部名稱（約第 45 行的主機名、第 95 到 113 行的 `$env:USERPROFILE\.claude\skills\...`、第 192 行的 `C:\ClaudeCode\work-script\`），asset-set §4 不允許。本 run 沒有新增任何一處。要做：依 asset-set §4 改成抽象寫法（`[[slug]]` 或佔位符），走 /asset-set + /execute-division。

## State Tracker

- 2026-10-29：建立，未開始。

## 2026-10-29 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-skill-hardcoded-paths-asset-set-section-4-20261029.md:3 (rule cited only as "asset-set §4", source is a /gate-qa note); README.md:15 cites [[asset-set]] only for the index + items structure; Synology-git-backend-SPEC.md §8 line 128 asks only that the SKILL be kept in sync; the item records no user ruling words | deviation: the requirement to rewrite the paths and host name in SKILL.md (lines 45, 95-113, 192) as `[[slug]]` or placeholders points only to asset-set §4. That is not one of the named sources (SPEC section or user ruling words), so the limit has no source here.

## 本地佇列

2026-10-29 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-skill-hardcoded-paths-asset-set-section-4-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-skill-hardcoded-paths-asset-set-sect | `delegate/sp3-sasm-sgb-skill-hardcoded-paths-asset-set-sect/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：回收
- 回收前不要自行製作

## Session Log

- 2026-10-29 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-skill-hardcoded-paths-asset-set-sect

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-docs-messages-wording-20261028](../items/todo-sgb-docs-messages-wording-20261028.md)；理由：同一批 sgb 文件／訊息措辭修正。
