---
name: reference-qa-wiki-ai-notes-project-path
description: qa-wiki-ai-notes 專案本機路徑 pointer；先讀 MAP.md 定位，別直接讀 build/
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4bea5e02-c0d7-4ad2-b5e5-aa0b0cfbd3e5
  modified: 2026-10-02T04:28:23.716Z
---

qa-wiki-ai-notes（QA wiki「AI 使用筆記」內容專案）的本機實體路徑與入口。

- 專案根：`C:\AI_cowork\qa-wiki-ai-notes\`
- **入口：`MAP.md`**（跨 session 接手時**先讀這份**，用它定位 section 檔，不要直接 Read `build/`——會燒 token）
- Asset 4 檔（asset-governance 標準）co-locate 在 project root：`SKILL.md`、`PURPOSE.md`、`README.md`、`CHANGELOG.md`
- Build 產物：`build\ai-notes-wiki-page.dokuwiki.txt`（純 ASCII 檔名避開 PS 5.1 中文路徑問題）
- Section 檔目錄：`sections\`（10 個 `.dokuwiki.txt`）
- 組稿 script：`scripts\assemble.ps1`
- 排版慣例：`docs\wiki-layout-conventions.md`
- 章節映射：`docs\section-mapping.md`
- Wiki 目標頁：`http://wiki.synology.qc/doku.php?id=ai_使用筆記`

**為什麼記這條**：跨 session、跨機器要能立刻定位專案根，且提醒下一個 session「MAP-first」——先讀 MAP 找 section 檔、只 Read 那份，別把整份 build 拉進 context。

**Segment 進度**（2026-07-30 最新）：

- ✅ **Segment A**（探勘 + MAP + sections 草稿 + assemble）**完成**
- 🟡 **Segment B**（組稿 + 上稿到 wiki）**部分完成、中斷**
  - Task 7 completed：edit 頁已導入、base64 已切 chunks
  - 中斷原因：Chrome extension bridge 斷線、disable/enable/reinstall 都無效
  - 續做見 `C:\AI_cowork\qa-wiki-ai-notes\docs\segment-b-handoff.md`（完整 SOP）
- ✅ **Segment C**（`qa-wiki-editing` SKILL）**完成 + 已 sync**
  - Asset 位置：`C:\Users\Synology\.claude\skills\qa-wiki-editing\`
  - Remote：`03-skills/docs/qa-wiki-editing/` in `git.synology.inc:rumilu/claude-skills.git` (commit `6d0238e`；原 `02-skills/docs/`，2026-08-03 一級目錄後推一號)
- 🟡 **Segment D**（映射 SKILL）**Director aborted at Step 9，draft 保留**
  - Draft + 8 step evidence + aborted state 保留於：`C:\Users\Synology\.claude\plans\qa-wiki-mapping-skill-draft\`
  - 續做見 plan file § Segment D「⏸ 中斷狀態」block
- ✅ **Segment E**（`qa-wiki-ai-notes-content` doc-type asset）**完成 + 已 sync**
  - Asset 位置：project root（`C:\AI_cowork\qa-wiki-ai-notes\{SKILL,PURPOSE,README,CHANGELOG}.md`）
  - Remote：`03-skills/docs/qa-wiki-ai-notes-content/` (commit `62e8e06`；原 `02-skills/docs/`)
- 完整 plan：`C:\Users\Synology\.claude\plans\merry-questing-planet.md`

**遠端 sync 狀態**（更新自 2026-07-30）：
- `git.synology.inc:rumilu/claude-skills.git` sync 走通了（透過 synology-git-sync.ps1）
- 之前 Segment C/E evidence 記的「TODO backend 不通」是 todo-manager 對 TODO.md 的 anchor drift 問題，跟 git repo 本身無關——git sync 一直是好的
- 三 asset 中兩個已 sync（qa-wiki-editing + qa-wiki-ai-notes-content），映射 SKILL 待 Segment D 完成後補
- 兩個 remote 位置在同一 domain（`03-skills/docs/`）+ qa-wiki-* 前綴，方便聚集查找

**2026-09-17 上游遷移註記（歷史，已被下方取代）**：上方提到的 `git.synology.inc:rumilu/claude-skills.git`（commit `6d0238e` 等）是遷移前的歷史事實記錄，維持原樣不改；當時記錄 claude-skills 真上游已遷移至 `git@git.synology.inc:snq/agent-workspace.git` 的 `Rumi` branch。

**2026-10-02 更新：claude-skills repo 本身已退役**（清空至只剩 `.git`/`.gitignore`），使用者改用新四庫架構（`agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi`）。本機專案根 `C:\AI_cowork\qa-wiki-ai-notes\` 與其內容**不受影響**（純本機檔案，未曾依賴 claude-skills 存在）。但上方「遠端 sync 狀態」提到的兩個 remote 位置（`03-skills/docs/qa-wiki-editing/`、`03-skills/docs/qa-wiki-ai-notes-content/`，皆掛在舊 claude-skills 路徑下）**現狀未知、未重新驗證**——是否已隨內容遷移進新架構（例如 `agent-knowledge` 或 `agent-workspace`）尚待 SSH 現查，不要照抄本檔舊路徑假設還能用。需要重新 sync 這兩個 asset 前，先確認新架構下的正確落點，可參考 [[reference-synocam-test-env]] 記錄的新四庫路徑慣例類推，但本專案本身尚未逐一核對。

**邊界**：本 memory 只是專案路徑 pointer + Segment 進度總覽，不記 asset 內容細節、不記 wiki 編輯 how-to、不記映射邏輯。細節屬各自 asset。
