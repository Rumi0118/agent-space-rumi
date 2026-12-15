# synology-git-backend 在 10206-DT-016 沒有 identity config，每次呼叫都得明示連線參數

來源：/close-check-rumi 收尾（2026-12-15）

## 現象

2026-12-15 在 10206-DT-016 跑 `/close-check-rumi`。這台機器沒有 `%APPDATA%\synology-git-backend\config.json`（`ls` 回 No such file），也沒設 `SGB_CONFIG_PATH`。

結果是 `synology-git-backend.ps1` 每一次 `write`／`publish`／`nas-rev-sync` 呼叫，都得手動帶 `-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:/Users/Synology/.ssh/id_ed25519`。backend v2.16.0 起，省略這些參數時會從 config.json 補齊，但這台機器沒有這份檔。

同一現象在 10202-DT-005 已處理過：`close-check-rumi/archive/close-check-rumi-item-20261124-095713-7d3e-sgb-identity-config-missing-on-10202-dt-005.md`，2026-11-27 建檔後解決。

```reverify
check: ls C:/Users/Synology/AppData/Roaming/synology-git-backend/config.json
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

- 這是固定動作：一行 `-Action init-identity-config`（backend v2.37.0 起提供），不需要 LLM 判斷。
- 依 `/close-check-rumi` 收尾要求 1，收尾只記錄這個動作，不代為執行。
- config.json 是機器本機的使用者層設定，裡面有 ssh key 路徑，不在任何 repo 內，也不隨 `/framework-install` 或 `/space-install` 部署。要不要在這台機器建立，由使用者決定。

## 建議下一步

1. 在 10206-DT-016 執行：
   ```
   synology-git-backend.ps1 -Action init-identity-config -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:/Users/Synology/.ssh/id_ed25519
   ```
2. 驗證：不帶連線參數跑 `-Action nas-rev-sync -RemoteRoot /home/jenkins/agent-space-rumi -BranchName master`，應回 JSON 且 `ok`。
3. 根治：同一缺檔已在兩台機器出現。評估把 config 建立納入部署項目（`type: skill-setup`），讓新機器在 `/framework-install` 時就補齊。
