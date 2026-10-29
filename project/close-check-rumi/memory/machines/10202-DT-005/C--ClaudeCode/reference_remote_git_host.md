---
name: reference-remote-git-host
description: 遠端 SSH 主機連線資訊（Synology NAS），用於 todo-management 等需要 SSH 存取的 SKILL
metadata: 
  node_type: memory
  type: reference
  originSessionId: bb529f14-a1fc-4b27-b063-405c29959dec
  modified: 2026-07-30T10:47:39.926Z
---

## SSH 連線資訊

- 主機：rumi725p.synology.me
- 埠：23231
- 使用者：root
- 認證：無密碼登入（已設定 SSH key）

## 連線指令模板

```powershell
ssh -p 23231 root@rumi725p.synology.me
```

## SCP 模板

```powershell
# 上傳
scp -P 23231 <local_path> root@rumi725p.synology.me:<remote_path>

# 下載
scp -P 23231 root@rumi725p.synology.me:<remote_path> <local_path>
```

## 遠端指令模板

```powershell
ssh -p 23231 root@rumi725p.synology.me "<remote_command>"
```
