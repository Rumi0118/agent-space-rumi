---
name: reference-synocam-hw-reset-project
description: synocam_hw_reset 專案位置、用途摘要、接手入口；攝影機硬體 Reset 按鈕驗證 package
metadata:
  type: reference
  originSessionId: 181737a8-ef49-47cf-89b1-3e66fcf60de0
  modified: 2026-10-02T04:28:51.667Z
---

## 專案用途

`synocam_hw_reset` 是一個 Python package，驗證 Synology 攝影機實體 Reset 按鈕行為：
- `--opt set`：測前把攝影機設成非預設值
- `--opt chk`/`hard`：Hard reset（10 秒）後驗證恢復出廠預設
- `--opt soft`：Soft reset（4 秒）後驗證部分設定維持

## 接手入口【⚠️ 2026-10-02 雙重待驗證，不要照抄】

下方路徑記錄的是 claude-skills 時代、且還停留在 2026-09-03 taxonomy 遷移**之前**的 `02-project/programs/` 舊結構（該層命名已於 2026-09-03 廢除，改成 `02-project/repeatable/<bucket>/<name>/`，見 [[reference-synocam-test-env]]）。**claude-skills repo 現已進一步整個退役**（清空至只剩 `.git`/`.gitignore`），使用者改用新四庫架構（`agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi`）。比照 synocam bucket 已確認的搬遷模式，推測新路徑**可能**是 `/home/jenkins/agent-workspace/synocam/synocam-hw-reset/`，但本專案**完全未經 SSH 核對**，接手前務必先現查，不要直接套用下方任何路徑：

```
（已知過時，僅供歷史對照，不要照抄）
git@git.synology.inc:snq/agent-workspace.git (branch: Rumi)
02-project/programs/synocam-hw-reset/
  INDEX.md           ← 先讀這個
  agent/PROJECT.md   ← 完整規格
  runtime/RESUME.md  ← 當前狀態與下一步
```

## 原始碼位置

| 位置 | 路徑 |
|------|------|
| GitLab | `git@git.synology.inc:snq/synocam_hw_reset.git`（branch: master）|
| Jenkins 本機 | `/home/jenkins/SynoCam/source/synocam_hw_reset` |

## 支援機型

BC500、BC510、BC800Z、CC400W、CC410W、FC600、TC500、TC510
