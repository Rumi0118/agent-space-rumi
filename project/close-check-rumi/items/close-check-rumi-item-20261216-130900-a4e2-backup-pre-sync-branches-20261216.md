# 2026-12-16 收尾留下四個他人內容的 backup/pre-sync 分支待合併

來源：/close-check-rumi 收尾（2026-12-16，機器 User 帳號）。歸屬：他人未發布 WIP、`backup/pre-sync-*` 分支待比對，本專案。

## 現象

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261216-130637
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-knowledge branch --list backup/pre-sync-20261216-050121
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261216-050148
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261216-132900
still-true-if: nonempty
```

收尾步驟 2 對齊三層時，把其他 session 尚未發布的內容原樣存成備份分支（三層已 `SYNCED`，四 repo `missing_count=0`、`mismatch_count=0`），再把各層對齊到上游主分支：

1. `agent-framework`：`backup/pre-sync-20261216-130637`，含本機 clone 獨有的一個 commit `088a3ce`（`fix(project-systematize): restore original CRLF on untouched README lines`，改 `skills/project-systematize/README.md`，14 行）。
2. `agent-knowledge`：`backup/pre-sync-20261216-050121`（NAS 樹未提交內容，兩個檔案）：`00-SNQ-wiki/wiki/entity/vpn-plus-upgrade-test.md`、`QA-wiki/pages/srm_vpnplus_upgrade_autotest.txt`。NAS 端 tar 複本：`/tmp/git-fix-20261216/agent-knowledge-20261216-050121.tar`。
3. `agent-workspace`：`backup/pre-sync-20261216-050148`（NAS 樹未提交內容，六項）：`srm/vpn-plus-server-upgrade-test/scripts/vpnplus_c2s_verify.py`、`vpnplus_s2s_lan_verify.py`、`scripts/__pycache__/vpnplus_enable_services.cpython-311.pyc`、`slides/build.js`、`slides/VPN Plus Server 升級測試自動化.pptx`、`verify/spec-check-round10.md`。NAS 端 tar 複本：`/tmp/git-fix-20261216/agent-workspace-20261216-050148.tar`。

4. `agent-workspace`：`backup/pre-sync-20261216-132900`（本機 clone 未提交的一處修改，已存成備份 commit `1ab7dba`）：`asset-maintain/asset-maintenance/archive/done-project-content-responsibility-boundaries-20261216/item.md`，內容為一行 `PROJECT-RUN-MARK: end kind=DONE at=2026-12-16T13:19:13+08:00`（該 item 的 project-run 收尾標記，負責 session 尚未提交）。

第 2、3 項看來都屬 `srm/vpn-plus-server-upgrade-test` 專案的進行中工作（檔名與 wiki 頁一致），負責 session 尚未提交；第 1 項屬 project-systematize 的 README 修正。

## 為什麼 agent 不能直接處理

四筆內容是其他 session 的作品，是否完成、要併入主分支的哪個版本，只有原 session 知道；直接併入可能把半成品發布，直接刪除會遺失內容。收尾只能「備份後對齊」，不能代為判斷內容。

## 建議下一步

由原 session 或使用者把上列四個備份分支的內容合併到各 repo 主分支（分支名與檔案清單見上）。
