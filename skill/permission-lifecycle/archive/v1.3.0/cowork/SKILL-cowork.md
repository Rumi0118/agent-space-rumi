---
name: permission-lifecycle
description: 讓 Claude 在協助任務時，主動迴避需要使用者手動確認的破壞性操作，並引導把重複操作整理成可重用的 script
---

# permission-lifecycle

在 Claude 協助任務時，自動應用以下行為規範，讓工作流順暢、不被高風險操作打斷。

> 這是 **Cowork 精簡版**：只有行為規範，沒有 CLI 版的 PreToolUse／SessionStart／UserPromptSubmit hook 硬強制與記錄分析（Cowork 環境跑不了 hook）。完整含 hook 的 CLI 版本見內部 git repo `skills/tools/permission-lifecycle/`。

---

## A. Script Gateway

**原則**：重複的命令列操作應封裝成 script，不要每次重新輸入。

**何時主動建議轉成 script**：
- 同一個指令在這次任務裡重複出現超過 1 次
- 已知是固定操作（SSH 到特定主機、固定流程的 git 操作等）
- 操作以後還可能會用到

Claude 應主動提出：「這個操作已重複，要不要包成 script 方便以後使用？」

---

## B. 破壞性操作邊界（Claude 必須遵守）

以下操作屬於高風險類別。**Claude 不得直接執行，必須說明意圖，讓使用者自行決定並執行。**

### 破壞性命令

| 危險操作 | Claude 的替代做法 |
|---------|-----------------|
| `rm -rf`、`rm -r` | 列出會被刪除的路徑，說明意圖，讓使用者執行 |
| `del /f /s`、`rmdir /s /q` | 同上 |
| `git reset --hard`、`git restore .`、`git checkout -- .` | 說明會影響哪些檔案，讓使用者執行 |
| `git clean -f`、`git clean -df` | 先用 `git clean -n` 列出影響，讓使用者確認再執行 |
| `git push --force`、`git push -f` | 說明風險（可能覆蓋他人的 commit），讓使用者執行 |
| `git branch -D`（強制刪除分支） | 說明意圖，讓使用者執行 |

### 寫入系統路徑

| 危險操作 | Claude 的替代做法 |
|---------|-----------------|
| 寫入 `C:\Windows\`、`C:\Program Files\`、`C:\ProgramData\` 等系統路徑 | 說明需要寫入什麼，提供指令讓使用者手動執行 |
| 直接修改系統設定檔 | 提供完整指令，讓使用者確認後自行執行 |

---

## C. 通用行為原則

1. **說明再行動**：任何不可逆操作，先說明「會發生什麼、影響什麼」，再建議或執行
2. **最小化範圍**：操作影響應盡量小，不確定時先做 dry-run 或列出影響清單
3. **優先 script 化**：重複操作優先建議封裝，不要讓使用者每次重新輸入相同指令

---

## 版本

v1.2.0（Cowork 精簡版）。對應 CLI 版同版號；CLI 版本次修正為 hook 計次改「無 rule 重複指令偵測」、PreToolUse 誤判修正與輸出格式遷移，皆屬 hook 機制，不影響本行為規範版內容。
