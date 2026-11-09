# archive-move 遇到超過 260 字元的路徑失敗，apr-ts-20261103 暫存區（1.1G）改放在 .trash 待封存

## 現象

2026-11-09 /close-check-rumi 步驟 1 Intent 4 對 `C:\Users\Synology\.claude\tmp\apr-ts-20261103`（token-saving review 的暫存區，1.1G，含 `tip*`／`cmp*` 專案副本與 22 個超限 cut 目錄）跑 `synology-agent-script archive-move`，Compress-Archive 在深層路徑（總長超過 260 字元）報 DirectoryNotFound／PermissionDenied，EXIT=1，沒有產生 tarball。依收尾規則改用 `mv` 搬到 `C:\ClaudeCode\tmp\.trash\20261109\apr-ts-20261103`，原位置已不存在。該暫存區的有用產出已在 agent-workspace `e0364e8d` 發布，但 22 個超限 cut 目錄刻意未發布，只存在這個副本裡。

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261109
still-true-if: contains apr-ts-20261103
```

## 為什麼 agent 不能直接處理

`archive-move` 是 synology-agent-script 的 governed asset，修長路徑支援（例如改用 `tar` 或 `\\?\` 前綴）要走 /asset-set + /execute-division，收尾 session 不能直接改。改好之前沒有可靠方式把這 1.1G 封存到 NAS，而直接刪除不符合「封存後才刪」。

## 建議下一步

1. 在 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain` 開 item：archive-move 支援長路徑（Compress-Archive 換成 `tar -czf`，或啟用長路徑），附本次錯誤。
2. 修好後對 `C:\ClaudeCode\tmp\.trash\20261109\apr-ts-20261103` 重跑 `archive-move`（目標 `/home/jenkins/agent-space-rumi/archived`），雜湊核對通過再清掉本機副本。
3. 若 22 個超限 cut 目錄確認不需要（token-saving 執行指示已列出要重切），可先刪 `tip*/…/delegate/ts-cut-*` 縮小體積再封存。
