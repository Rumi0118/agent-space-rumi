---
name: reference-synoci-nas-machine
description: synoci 測試環境個人機器資訊（NAS 型號、SSH 落點、路徑）；共用專案 synoci-environment-build 刻意不放這些
metadata:
  node_type: memory
  type: reference
  originSessionId: e01e0665-9445-4883-9cdb-64f94d62878a
  modified: 2026-11-30T02:31:54.442Z
---

共用專案 `test-environment-maintain/synoci-environment-build` 只寫通用敘述；個人機器的對應寫在這裡。

- 機器：NAS Rumi_725p（DS725+），Docker daemon 在這台。
- `ssh -p 23231 root@rumi725p.synology.me`（見 [[reference-remote-git-host]]）連進去的 shell 在容器 `test_master-test_master-1` 內（hostname 是容器 ID），不是 NAS 主機；容器掛了 `/var/run/docker.sock`，所以 `docker ps` 看到的是 NAS 的容器。
- SSH port 22（NAS 主機）與 23231（`test_master` 容器）是慣例預設值，使用者 2026-11-30 同意寫進共用專案 `ENV.md` 的「SSH 連線慣例」；這裡不再重複，只留這台的對應。
- 本機尚未接受 port 22 的 host key（我連過一次被 `Host key verification failed` 擋下），NAS 主機端操作需使用者先手動連一次。
- 容器內 `/home/jenkins` 對應 NAS 的 `/volume1/@docker/volumes/test_master_share_volume/_data`；`/home/jenkins/agent-workspace` 是共用 workspace 的工作目錄。
- 2026-11-30 驗證：`/root/.docker/config.json` 存在、`test_master-test_master-1` 與 `cam_debug_master` 為 Up。
- Registry 帳號：`rumilu`（token 不記）。

**Why:** 使用者 2026-11-30 要求機器型號、路徑等個人內容不放共用區域。
**How to apply:** 更新 synoci-environment-build 時只寫通用敘述；需要連線或對應機器時看這份。
