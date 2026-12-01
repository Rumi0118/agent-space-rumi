# 部署層 skills/initiative 是手動建立的 junction，不在任何 manifest

## 現象

2026-11-28 /close-check-rumi 步驟 5：`/space-verify` 孤兒掃描列出 `skills/initiative`。它是 2026-11-28 18:21 建立的 junction，指向 `C:\Users\User\.claude\agent-knowledge\behaviors\initiative`；agent-framework 與 agent-space-rumi 的 manifest 都沒有這一項，agent-knowledge 也沒有安裝機制。其他機器不會自動得到 `/initiative`。與 [[close-check-rumi-item-20261127-230000-a1f3-deployed-only-skills-not-in-manifest]] 同類，但來源在同步 repo 內。

```reverify
check: ls C:/Users/User/.claude/skills/initiative
still-true-if: nonempty
check: grep -c behaviors/initiative C:/Users/User/.claude/agent-space-rumi/install/manifest/install-items.json
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

agent-knowledge 的內容要由哪個 repo 的 manifest 負責部署（framework 還是 space，或為 agent-knowledge 新增安裝機制），屬於部署歸屬的決定；在 manifest 新增跨 repo 的 junction 項目也要先確認 `deploy-item.ps1` 是否支援來源在另一個 repo。

## 建議下一步

確認 `deploy-item.ps1` 支援 junction 來源為 agent-knowledge 後，在 agent-space-rumi `install/manifest/install-items.json` 新增 `skills/initiative` 項目（同時涵蓋 `commands/initiative.md`），跑 `/space-install` 後 `/space-verify` 確認孤兒清單不再列出它；若不支援，先在 synology-agent-script-maintain 或 framework-lifecycle 開 item 補功能。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：skills/initiative junction 不在 manifest，建議在 agent-space-rumi install/manifest/install-items.json 新增項目並跑 /space-install
- 移往：`agent-space-rumi/project/space-install/items/`（檔名不變）
