# git-fix 已用 bundle 關閉兩條 backup/pre-sync-20261202 分支，內容 master 已有較新版本，僅 WebFetch 舊措辭只在 bundle

## 現象

2026-12-02 /close-check-rumi 步驟 3（機器 10206-DT-016）處理另一台機器（10401-DT-010）留下的兩條備份分支，兩條都已不在三層，改存成可還原的 bundle：

- agent-knowledge `backup/pre-sync-20261202-021855`（`a4ab5169`）→ `/home/jenkins/git-bundles/agent-knowledge/backup__pre-sync-20261202-021855-a4ab516973e4.bundle`
- agent-workspace `backup/pre-sync-20261202-021912`（`15c5a932`）→ `/home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261202-021912-15c5a9324281.bundle`

關閉依據：兩條分支的主題（讀 workplus／office 一律直接走 synoagentcli）在 master 已有同主題的較新版本（agent-knowledge `synoagentcli` SKILL／USER-PROMPT、agent-workspace camera-verify 的 README／SPEC／USER-PROMPT，皆已發布）；舊分支的內容完整保存在 bundle，沒有遺失。舊 item `close-check-rumi-item-20261202-102043-2813-git-fix-backup-pre-sync-20261202-knowledge-workspace` 描述的是這兩條分支，其現象（分支存在）已不成立，但它的 reverify 路徑 `C:/Users/User/...` 在本機不存在、無法機械重驗，依步驟 6 規則 1 保留未封存，待可重驗的機器處理。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-knowledge branch --list backup/pre-sync-20261202-021855
still-true-if: empty
```

## 為什麼 agent 不能直接處理

master 的新版與舊分支措辭不同，舊分支裡有沒有新版漏掉的內容要由作者比對後決定；收尾 agent 只確認分支已安全關閉、內容可還原，不替作者決定要不要併回。

## 建議下一步

- 要補回就從 bundle 還原：`git fetch <bundle> backup/pre-sync-20261202-021855` 到暫存 repo，取出 `synology-office/synoagentcli/SKILL.md` 的 WebFetch 句，併入 agent-knowledge master 現有措辭。
- 不需要就不用處理，bundle 保留作為依據。
