# synology-agent-script 的 archive-move 仍使用 Compress-Archive，超過 260 字元的路徑會失敗，尚無對應的維護待辦

## 現象

[[close-check-rumi-item-20261109-133640-0df9-archive-move-fails-on-long-paths-apr-ts-in-trash]] 記錄的暫存區 `apr-ts-20261103` 已不在 `.trash`（其 reverify 因此顯示 RESOLVED），但造成失敗的程式缺陷沒有被修：`synology-agent-script.ps1` 的 archive-move 仍用 `Compress-Archive`，而 `synology-agent-script-maintain/items` 裡也沒有「長路徑」相關的待辦。暫存區是被誰、怎麼處理掉的，本 session 查不到紀錄。

```reverify
check: grep -c Compress-Archive C:/Users/Synology/.claude/skills/synology-agent-script/script/synology-agent-script.ps1
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

synology-agent-script 是 governed asset，修改要走 /asset-set + /execute-division；收尾 session 不直接改。

## 建議下一步

1. 在 `agent-space-rumi/project/synology-agent-script-maintain` 開 item：archive-move 支援長路徑（`tar -czf` 取代 Compress-Archive，或啟用長路徑），附 0df9 的錯誤紀錄。
2. 開好後，0df9 可連同本筆一起封存。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：synology-agent-script 的 archive-move 仍用 Compress-Archive，超過 260 字元的長路徑會失敗，待開 item 修
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
