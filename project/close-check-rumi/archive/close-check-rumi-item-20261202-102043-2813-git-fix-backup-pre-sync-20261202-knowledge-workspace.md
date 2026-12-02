# git-fix 把 agent-knowledge 與 agent-workspace 的 NAS 未提交異動存到 backup/pre-sync-20261202 分支後對齊

## 現象

2026-12-02 /close-check-rumi 步驟 3（機器 10401-DT-010）依 `/git-fix` Part A 步驟 2，以 `snapshot-backup -Align` 備份兩個 NAS tree 上不屬於本 session 的未提交異動，再把 tree 清乾淨。兩條分支已用 `git-sync-branches` 同步到三層，狀態均為 `SYNCED`：

- agent-knowledge：`backup/pre-sync-20261202-021855`（`a4ab5169`，parent `055f6908`）。
  - `FILE M synology-office/synoagentcli/SKILL.md`
  - `FILE M synology-office/synoagentcli/USER-PROMPT.md`
  - tar 副本：`/tmp/git-fix-20261202/agent-knowledge-20261202-021855.tar`
- agent-workspace：`backup/pre-sync-20261202-021912`（`15c5a932`，parent `d23b6aa9`）。
  - `FILE M svs/surveillance-device-pack-camera-verify/README.md`
  - `FILE M svs/surveillance-device-pack-camera-verify/SPEC.md`
  - `FILE M svs/surveillance-device-pack-camera-verify/USER-PROMPT.md`
  - tar 副本：`/tmp/git-fix-20261202/agent-workspace-20261202-021912.tar`

```reverify
check: git -C C:/Users/rumilu/.claude/agent-knowledge branch --list backup/pre-sync-20261202-021855
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

已查證（2026-12-02 10:24）：

- 兩條分支的內容都還沒進 master（共新增 16 行、刪除 2 行）。兩段都是同一則 2026-12-02 使用者裁示：「讀 workplus／office 連結一律直接走 synoagentcli，不要先試 WebFetch、不要問使用者」。
  - agent-workspace 那筆把 README、SPEC 的「預設用 Poka」改成「一律直接用 synoagentcli」，並在 USER-PROMPT 補上原話。
  - agent-knowledge 那筆在 synoagentcli SKILL 補上 WebFetch 必失敗的坑點與 `office export` 用法。
- 作者 session 仍在進行：camera-verify 專案的 `202e4007` 於 10:14:21 提交，備份時間是 10:19:03，中間只隔 5 分鐘，而且這次提交沒有帶上這幾檔。

收尾 agent 若替作者把內容併回 master，可能和作者之後的提交衝突或重複。

## 建議下一步

由原作者 session 或使用者處理：

- agent-workspace：先對 `backup/pre-sync-20261202-021912` 與 master 跑 `git diff master...backup/pre-sync-20261202-021912`，確認 `svs/surveillance-device-pack-camera-verify` 三檔的內容仍需要，再把該 commit `cherry-pick` 到 master，由 surveillance-device-pack-camera-verify 專案發布。
- agent-knowledge：`synoagentcli` 兩檔比照辦理。

併完或確認不要後，用 `synology-agent-script` 的 `git-delete-branches -Branches <分支>` 刪除該分支的三層。
