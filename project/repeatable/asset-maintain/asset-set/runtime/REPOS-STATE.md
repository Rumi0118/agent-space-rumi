# 三個 repo 的安裝來源與現況（2026-12-18）

NAS 位址、帳號等個資不寫在這裡，實際值見本機 `asset-maintain/machine-env/ENV.md`（占位符對照表）。

## 唯一資產來源

只使用 agent-framework、agent-knowledge、agent-space-rumi，皆在 `~/.claude/` 下。workflow-backup 已停用並卸載，不讀寫、不引用（CLAUDE.md「資產來源」）。

## 安裝來源

| repo | 安裝來源 | 部署方式 |
|---|---|---|
| agent-framework | NAS 分享資料夾 `claude-skills/agent-framework.tar.gz`，解壓到 `~/.claude/agent-framework`，走 `/framework-install` | 依 manifest 建 junction 到 `~/.claude/{skills,agents,commands,hooks...}`；manifest 中來源不存在的項目記為 SOURCE_MISSING |
| agent-space-rumi | NAS 分享資料夾 `claude-skills/agent-space-rumi.tar.gz`，解壓到 `~/.claude/agent-space-rumi`，走 `/space-install` | 同上；project 內容直接在 clone 裡使用 |
| agent-knowledge | 非框架 skill 由本機搬入（原本部署在 `~/.claude/skills`），無 tar 來源，不走 install 流程 | `~/.claude/skills/<name>` 為指向 `agent-knowledge/skills/<name>` 的 junction |

同名 skill 一律以框架版取代（使用者裁示）。

## 現況

| repo | 本機 HEAD | 分支 | 遠端 | 狀態 |
|---|---|---|---|---|
| agent-framework | 8c082fb | master | `github`（Rumi0118/agent-framework，公開）、`origin`（內部 GitLab，本機連不上） | 乾淨；與 GitHub 一致 |
| agent-knowledge | ad2fe9a | clean（推到遠端 master） | `github`（Rumi0118/agent-knowledge，公開） | 乾淨；本機歷史重寫成單一 commit，已去個資；舊本機 `master` 分支待手動刪除 |
| agent-space-rumi | 80e78839 | master | `github`（Rumi0118/agent-space-rumi，公開）、`origin`（內部 GitLab） | 乾淨；與 GitHub 一致；對 `origin` 顯示 ahead 3 是因為 origin 連不上、不再使用 |

- `~/.claude/{skills,agents,knowledge}` 是真資料夾；skills 內有 49 個 junction 加 `_inbox`、`_registry`。
- 三個 behaviors 來源（qa-execution-mode 的 command／hook、context-overflow-recovery 的 hook）本機沒有，列為 SOURCE_MISSING。
- 三個 repo 全是公開的：不得放 email、保單、NAS 位址、帳號、具體本機路徑。

## 已知未解

- `~/.claude/settings.json` 內還有兩條 `Edit/Write(workflow-backup\**)` 權限規則。
- 資料夾 `pokecard` 搬移時被未知程序占用，尚未搬。
- 需要重開 session 讓新 hook 生效。
- 後續工作見 `STATE.md` 待辦索引。
