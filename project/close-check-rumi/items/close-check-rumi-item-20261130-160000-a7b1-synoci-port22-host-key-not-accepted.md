# 本機尚未接受 NAS 主機（port 22）的 SSH host key，Windows 端無法連 NAS 主機

## 現象

2026-11-30 在 synoci 排查中，從本機 `ssh -p 22 root@rumi725p.synology.me` 回 `Host key verification failed`。port 23231（`test_master` 容器）可連；port 22 是 NAS 主機本身（`synopkg`、`/root/.docker/` 操作都要在這裡）。

```reverify
manual: needs ssh (本機 known_hosts 是否已含 port 22 的 host key，無白名單唯讀指令可查)
```

## 為什麼 agent 不能直接處理

接受 host key 是信任決定；不能用 `StrictHostKeyChecking=no` 繞過（等於關掉驗證）。互動式的第一次連線需要使用者本人比對指紋後輸入 yes。

## 建議下一步

使用者在本機執行一次 `ssh -p 22 root@rumi725p.synology.me`，比對指紋後接受。之後 agent 才能做 NAS 主機端唯讀驗證（例如 `synopkg` 狀態、`/root/.docker/config.json`）。完成後把這筆 item 封存。個人機器資訊見 memory `reference_synoci_nas_machine.md`。
