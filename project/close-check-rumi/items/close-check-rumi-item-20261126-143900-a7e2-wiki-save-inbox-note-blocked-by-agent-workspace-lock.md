# 2026-11-26 wiki-save 筆記因 agent-workspace 遠端鎖被他機 session 佔住而未能寫入 inbox

## 現象

收尾第二層 /wiki-save 要把筆記寫到 agent-workspace `00-SNQ-wiki/inbox/session-20261126-143800-close-check-rumi.md`，`write-commit` 兩次都 `LOCK_TIMEOUT`：遠端互斥鎖被 `10206-DT-016:9872:7dd96e7c` 持有超過 7 分鐘（age 111s → 428s）。筆記全文保存在下方，本機副本 `C:\ClaudeCode\tmp\wiki-note.md`。

```reverify
manual: 需確認 agent-workspace inbox 是否已有該檔；遠端讀取不在 reverify 白名單
```

## 為什麼 agent 不能直接處理

鎖屬他機 session，強制清鎖會破壞其進行中的發布；收尾視窗關閉後無法續等。

## 建議下一步

鎖釋放後以 synology-git-backend `write-commit`（RemoteRoot /home/jenkins/agent-workspace，MSYS_NO_PATHCONV=1）把下方筆記寫入上述路徑，成功後本 item 封存。

## 筆記全文

---
---

### 關鍵問題
執行 /close-check-rumi 八步收尾：四 repo 三層同步、deploy 驗證、既有待辦重驗、permissions 稽核。

### 結論・決策・解法
- 四 repo 對齊乾淨；他人未發布內容存 backup/pre-sync-20261126-031333（agent-framework，僅 .pyc）、backup/pre-sync-20261126-031419（agent-workspace，synocam runtime／__pycache__）。
- framework / space deploy 重新部署漂移項目後 verify OK。
- 重驗封存 4 筆舊 item（3dbd、b7c3、d9f2、6f4f）；新增 3 筆待辦（bf10、8592、f5b7），與封存同一 commit 發布：space bdfed6c8。
- permissions-organize：list-stale 0、[NO RULE] 0、watermark 更新為 106 條；專案級 4394 條 consolidation 建議皆為任意執行 stem，只報告不合併。

### 長期事實
- 發布 agent-space-rumi 用 synology-agent-script 的 git-sync-upload-ahead，Git Bash 下必須 MSYS_NO_PATHCONV=1，否則 RemoteRoot 被改寫成 C:/Program Files/Git/... 而 NAS_UNREACHABLE。
- reverify block 白名單不含 git ls-remote，可用 git branch -a --list。

### 踩雷
- Git Bash 傳 /home/... 給 powershell → 被改寫成 Windows 路徑 → 上游無法驗證 → 加 MSYS_NO_PATHCONV=1。
- check-state-items-consistency.ps1 固定報 LEFTOVER: items/README.md（scaffold 假陽性），非本輪造成。
