# 本機缺 synology-git-backend 預設身分設定檔，每次呼叫都要手動帶五個身分參數

來源：/close-check-rumi 收尾（2026-12-15，主機 10206-DT-016，使用者家目錄 `C:\Users\Synology`）

## 現象

步驟 2 呼叫 `synology-git-backend.ps1` 時回 `Identity config not found`。`%APPDATA%\synology-git-backend\config.json` 不存在（backend 有 `init-identity-config` action，這台從未執行）。本輪靠每次手動帶 `-RemoteHost -Port -SshUser -SshKey -RemoteRoot` 繞過，且 `-RemoteRoot` 要隨 repo 換。

```reverify
check: test -f C:/Users/Synology/AppData/Roaming/synology-git-backend/config.json
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

- 設定檔是機器專屬的（主機、金鑰路徑），寫哪一組預設值（尤其 `RemoteRoot` 指哪個 repo）屬於使用者的機器設定決定。
- 收尾流程中沒有人可確認，也不該自行寫入機器設定。

## 建議下一步

1. 確認這台機器的預設 `RemoteRoot`，執行 backend 的 `-Action init-identity-config` 產生設定檔。
2. 之後 `/git-fix`、`/close-check-rumi` 可直接呼叫 backend，不必每次帶身分參數。
3. 若該設定應由 `/space-install` 部署，另開 item 給 `space-install` 專案。
