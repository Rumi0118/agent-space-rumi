---
name: reference-credential-security-store
description: 本機 DPAPI SSH 憑證檔位置與已存項目（rumi1622/admin1），用 credential-security SKILL 時要帶 -StorePath
metadata:
  node_type: memory
  type: reference
  originSessionId: 47026006-e6e7-47c9-89a5-ad5579999a8b
  modified: 2026-10-30T06:55:17.483Z
---

- 本機憑證檔：`C:\ssh-creds\ssh-creds.enc.json`（非 SKILL 預設的 `%USERPROFILE%\.ssh-creds\`），用 agent-knowledge `tools/credential-security/script/ssh-run.ps1` 時加 `-StorePath C:\ssh-creds\ssh-creds.enc.json`。
- 已存項目：`rumi1622` → 帳號 `admin1`，主機 `Rumi1622.synology.me`（DVA1622，DSM 7.4.1），administrators 群組、非 root、無家目錄（連線會有 chdir 警告，無害）。2026-10-30 驗證登入成功。
- `C:\ssh-creds\` 內另有初版 set-ssh-cred.ps1 / ssh-run.ps1（中文訊息、BOM 版），以 agent-knowledge 版為準。
- Posh-SSH 已裝在本機 CurrentUser scope。
