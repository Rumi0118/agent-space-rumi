# todo: skill-sync 孤兒動詞（第六案 F5）

**來源**：`asset-set/STATE.md` 原「待辦」段落
**狀態**：待辦

## 內容

- 待處理（副線，第六案 F5 記錄）：`skills-add` / `skills-sync-folder` / `skills-init` / `skills-show-config` 四個 `synology-git-tools` 動詞仍委派已消失的 `skillsManagerPath`，需另開分支處理

## 2026-10-28 移出（/auto-project-run 負責範圍檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`。
- 判定依據：本專案 `TARGET.md` §1 只負責線 A（資產本體）與線 B（wiki save／ingest／lint），不含 synology-agent-script 的動詞。這四個動詞委派 `skillsManagerPath` 的程式碼在 agent-space-rumi `skill/synology-agent-script/script/synology-agent-script.ps1`（第 11、164、247 行），屬於 synology-agent-script-maintain 維護的 asset。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。
