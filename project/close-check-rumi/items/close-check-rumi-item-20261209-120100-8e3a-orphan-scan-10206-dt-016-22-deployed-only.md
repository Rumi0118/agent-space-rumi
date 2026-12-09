# 孤兒掃描：機器 10206-DT-016 部署目錄有、manifest 沒登記的 22 個項目

來源：/close-check-rumi 收尾（機器 10206-DT-016，2026-12-09）。待分流：與 `close-check-rumi-item-20261208-100200-1d5f-orphan-scan-deployed-only-11-entries` 同類但機器與清單不同，歸屬以各資產 README 為準，暫放本專案。

## 現象

步驟 4／5 的 `orphan-scan.ps1` 回報 `DEPLOYED-ONLY` 共 22 項：commands 的 `.command-install-manifest.json`、`contract-check.md`、`gate-contract/execute/maintain/plan/qa.md`、`local-queue-add.md`、`offload-plan.md`、`project-run-local.md`、`sgb-spec-gate.md`、`smb-update.md`、`token-saving-check.md`；agents 的 `synocam-test-workflow-runner.md`；skills 的 `grill-me`、`qa-wiki-editing`、`tdd`、`test-failure-attribution`；hooks 的 `background-git-pull`、`execute-core`、`poka-workplus-confirm`、`wiki-pull`。本次只列出，沒有刪除或搬移。同日另清掉一份過期的 `~/.claude/agent-knowledge-install-items.json`（兩個 initiative 項目已由 agent-framework manifest 部署，白名單改為空清單）。

```reverify
manual: needs a judgement per entry whether the deployed file is stale or intentionally local; the scan output alone does not say
```

## 為什麼 agent 不能直接處理

每項是該刪、該登記進 manifest 還是本來就只在本機，要看各資產歸屬與是否仍被使用；SKILL 規定孤兒掃描只列出，不刪不搬。

## 建議下一步

待分流：逐項對照各資產 README。已退役者從部署目錄 `Move-Item` 到 `.trash`，仍在用者補登記進 agent-framework 或 agent-space-rumi 的 manifest，再重跑 `orphan-scan.ps1` 確認剩下 `OK:`；與 1d5f 項目合併處理。
