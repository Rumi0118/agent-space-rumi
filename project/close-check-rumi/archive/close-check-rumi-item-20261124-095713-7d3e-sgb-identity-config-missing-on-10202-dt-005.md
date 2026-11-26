# synology-git-backend 在 10202-DT-005 沒有 identity config，省略連線參數的呼叫會失敗

## 現象

2026-11-24 `/close-check-rumi` 步驟 3 在 10202-DT-005 呼叫 `synology-git-backend.ps1 -Action snapshot-backup`（省略 `-RemoteHost/-Port/-SshKey`）時失敗：`Identity config not found: C:\Users\rumilu\AppData\Roaming\synology-git-backend\config.json`，回 `BLOCKED / PRECONDITION_REFUSED`。補上 `-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:\Users\rumilu\.ssh\id_ed25519` 後同一動作正常。SKILL 描述 v2.16.0 起省略連線參數時由該 config 補齊，本機沒有這份檔，所以每次呼叫都得明示四個參數。

```reverify
check: ls C:/Users/rumilu/AppData/Roaming/synology-git-backend/config.json
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

config.json 是本機使用者層設定（含 ssh key 路徑），不在任何 repo 內、不隨 `/framework-install` 或 `/space-install` 部署；是否要在這台機器建立、以及其他三台是否已有，需要使用者確認每台機器的 key 路徑。收尾中無人可確認，不自行在使用者 APPDATA 建檔。

## 建議下一步

在 10202-DT-005 建立 `%APPDATA%\synology-git-backend\config.json`，內容 `remoteHost`=`rumi725p.synology.me`、`port`=23231、`sshUser`=`root`、`sshKey`=`C:\Users\rumilu\.ssh\id_ed25519`；之後不帶連線參數跑 `synology-git-backend.ps1 -Action nas-rev-sync -RemoteRoot /home/jenkins/agent-space-rumi -BranchName master` 確認成功。另可評估把 config 建立納入 framework 的部署項目（`type: setting` 或 skill-setup），讓新機器不用手動補。
