# 孤兒掃描：agent-space-rumi 部署目錄有、manifest 沒登記的 11 個項目

來源：/close-check-rumi 收尾（機器 10401-DT-010，2026-12-08）。待分流：這些項目分屬 gate／grilling／tdd／token-saving-check 等不同資產，歸屬以各資產 README 為準，暫放本專案。

## 現象

步驟 5 `orphan-scan.ps1 -ClonePath <agent-space-rumi>` 回報 `DEPLOYED-ONLY`（本機部署目錄有、兩份 manifest 都沒登記）共 11 項：`commands/gate-maintain.md`、`commands/gate-qa.md`、`commands/sgb-spec-gate.md`、`commands/token-saving-check.md`、`skills/gate`、`skills/grill-me`、`skills/grilling`、`skills/qa-checklist-generator`、`skills/synoagentcli`、`skills/tdd`、`skills/token-saving-check`。本次只列出，沒有刪除或搬移。

```reverify
manual: needs a judgement per entry whether the deployed file is stale or intentionally local; the scan output alone does not say
```

## 為什麼 agent 不能直接處理

清單上的每項是該刪、該登記進 manifest 還是本來就只在本機，要看各資產的歸屬與是否仍被使用；SKILL 規定本步驟只列出，不刪不搬。

## 建議下一步

待分流：這 11 項分屬不同資產，歸屬須逐項對照各資產 README 才能定案。逐項對照後：已退役的從部署目錄移除，仍在用的補登記進對應 manifest（agent-framework 或 agent-space-rumi），再重跑 `orphan-scan.ps1` 確認剩下 `OK:`。
