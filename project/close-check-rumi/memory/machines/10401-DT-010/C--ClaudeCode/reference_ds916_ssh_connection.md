---
name: reference-ds916-ssh-connection
description: DS916+ SSH 連線資訊與使用限制，config 路徑、sudo 模式，read-only 政策
metadata: 
  node_type: memory
  type: reference
  originSessionId: f69ef4f5-e6c7-44dc-8943-429aacec976c
  modified: 2026-08-20T04:03:43.300Z
---

DS916+ NAS SSH 連線資訊：

- **Host**：`rumi916p.synology.me`
- **SSH port**：`22`
- **SSH user**：`root`（直接以 root 登入，無需 sudo）
- **SSH key**：`~/.ssh/id_ed25519`（公鑰已加入 `/root/.ssh/authorized_keys`，免密碼登入已驗證）
- **Config 檔**：`~/.claude/tools/ds916-config.sh`（含 HOST / PORT / USER / KEY 四個變數）

**使用限制（Read-only policy）**：
- 只允許讀取指令（`cat`, `ls`, `find`, `grep`, `stat`, `df` 等）
- 不做任何寫入、修改、刪除操作

**呼叫範例**：
```bash
source ~/.claude/tools/ds916-config.sh
ssh -i "$DS916_KEY" -p "$DS916_PORT" "${DS916_USER}@${DS916_HOST}" "cat /path/to/file"
```

**Why**：用來讀取 DS916+ 上的系統資訊、log 或設定，補充 Jenkins host 沒有的資料。

**How to apply**：需要讀 DS916+ 上的檔案時，source config 後下 SSH 指令；若 permission classifier 擋住，提醒使用者到 Settings 加 allow rule for `ssh * rumi916p.synology.me *`。
