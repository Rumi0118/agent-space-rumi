---
name: project-pretooluse-hook-dispatch-broken
description: "目前這個 Claude Code execution surface 的 settingSources 排除了 \"user\"，所以 ~/.claude/settings.json 裡註冊的 PreToolUse command hook 全部不會載入/不會觸發 — 2026-08-25 定位結果"
metadata: 
  node_type: memory
  type: project
  originSessionId: a29efea7-202b-4549-af60-4ea61cd46ff8
  modified: 2026-08-24T18:42:09.921Z
---

## 根因（已用對照實驗確認，不是猜測）

Claude Code / Claude Agent SDK 用 `settingSources`（省略時等同 `["user","project","local"]`）決定要不要讀取哪個層級的 `settings.json`：
- `"user"` → `~/.claude/settings.json`
- `"project"` → `<cwd>/.claude/settings.json`
- `"local"` → `<cwd>/.claude/settings.local.json`

目前這個 execution surface（本 session 啟動它的宿主）傳給底層的 `settingSources` **不含 `"user"`**，所以 `~/.claude/settings.json` 整份（含它的 `hooks.PreToolUse` 全部條目：permission-lifecycle、bash-metachar-hook、asset-workflow 的 read-deny、synology-git-backend 的 version-check、execute-core 的 pretooluse-guard）從來沒被載入過 —— 不是 dispatcher 壞掉，是這份設定檔沒被讀進來。這不是單一 hook 的邏輯錯誤，也不是需要重開 session 的 hot-reload 問題。

## 對照實驗（2026-08-25，過程中已完整還原，無殘留）

1. 讀已存在多輪的 `permission-lifecycle` hook 的 `execution-log.jsonl`（matcher `""`，理論上匹配所有工具）：本 session 內做了多次 PowerShell / Edit / Write / Glob 呼叫，完全沒有新紀錄。
2. 在 `~/.claude/settings.json`（user 層）暫時加一支獨立、無副作用的 liveness hook（matcher `Glob`）→ 觸發 Glob → marker 檔沒出現。
3. 手動用完全相同命令列直接執行該 liveness script → marker 正常寫入，證明 script 本身沒問題。
4. **關鍵對照**：把同一支 liveness hook 改註冊到 `<cwd>/.claude/settings.local.json`（local 層，即 `C:\AI_cowork\.claude\settings.local.json`）→ 觸發 Glob → **marker 立刻出現**（`{"ts":"2026-08-25T02:09:44.502","tool":"Glob","pid":9424}`）。

第 4 步證明 dispatcher 本身完全正常、command hook 機制沒有壞——只是 `~/.claude/settings.json`（user 層）這份檔案在目前這個 execution surface 下沒被讀取。`local`（也可能 `project`）層有被讀取。

## 最小修復方案（尚未執行，留給使用者決定）

排優先序（成本由低到高）：

1. **（最小）把需要在這個 execution surface 生效的 hook 條目，複製一份登記到 `C:\AI_cowork\.claude\settings.local.json`（或新建 `C:\AI_cowork\.claude\settings.json`）的 `hooks.PreToolUse`**，`command` 仍指向原本 `~/.claude/hooks/...` 底下同一支 script（不搬動、不複製 script 本體，只是多一個指向同一支 script 的登記點）。這是唯一不碰 execute-core / arm-state / enforcement 程式碼本體、且已用實驗證明會生效的做法。缺點：如果之後在別的專案目錄（cwd 不同）跑同一個 execution surface，這份 project-local 登記不會跟過去，需要每個專案各登記一次。
2. **（治本，但需要能碰到宿主的啟動設定）** 找到啟動這個 Claude Code session 的呼叫端（無論是 Agent SDK 的 `query()` 或某個包裝腳本）在哪裡設定 `settingSources` / `setting_sources`，把 `"user"` 加進去（或整個省略該參數，讓它用預設值 `["user","project","local"]`）。這樣 `~/.claude/settings.json` 才會在任何 cwd 下都生效，不用每個專案各登記一次。這一步不屬於 execute-core/arm-state 本身，是宿主的啟動組態，但我目前看不到、也沒有權限去改這一層——需要使用者或維運端確認宿主程式碼/啟動參數。
3. 若要再次驗證是否已修好：重跑同一套「獨立 liveness hook + 事後還原」對照實驗（步驟 2 vs 步驟 4），不要只看「有沒有跳出 deny」這種間接訊號。

## 適用範圍

以上結論僅限「目前這一次啟動這個 Claude Code session 的方式」。若之後這個環境改用互動式 terminal 直接 `claude` 啟動，或宿主改了 `settingSources`，這個 memory 的結論可能已經過期，需要重新驗證，不要直接外推。

## 2026-08-25 後續：已查證宿主是 Claude Desktop 的「Cowork」功能

`C:\Users\Synology\AppData\Roaming\Claude`（含 `cowork-enabled-cli-ops.json`、`claude-code-vm`、
`local-agent-mode-sessions`）證實這是 Anthropic 官方 Claude Desktop app 的 Cowork 功能，封閉 Electron
App，本機找不到任何可編輯設定檔會暴露 `settingSources`。方案 2（治本）目前**不可本機修復**，只能回報
Anthropic。

## 已執行的修復（方案 1，永久生效，非測試後還原）

把 `~/.claude/settings.json` 的 `hooks.PreToolUse`（6 條）鏡射進本專案的
`C:\AI_cowork\.claude\settings.local.json`，`command` 仍指向 `~/.claude/hooks/...` 底下同一批 script。
已用 permission-lifecycle 的 `execution-log.jsonl` 實際驗證 PowerShell 呼叫會被正確記錄——這不是測試，
是永久留在 `settings.local.json` 裡的真實修復。**注意**：這是 per-project 權宜修復，換到別的專案目錄
（不同 cwd）不會自動生效，需要重複同樣的鏡射步驟。

## 已同步的外部記錄

- TODO.md（GitLab claude-skills 根目錄）`[maintenance] Cowork 啟動的 Claude Code session settingSources
  排除 user` 條目，commit `081be45`；第三個子項已勾選，commit `7dcd08a`。
- `01-intro/execute-core-deploy.md` 新增 D2.5 — VERIFY HOOK DISPATCH 一節（liveness-hook 對照驗證法 +
  project-local 鏡射 fallback），並更新「確認」checklist 與「已知限制」，commit `88ed6a7`。

## 2026-10-29 更新：鏡射路徑已失效

`C:\AI_cowork\.claude\settings.local.json` 的 PreToolUse 鏡射仍指向 `~/.claude/hooks/permission-lifecycle/hook-pretooluse-block.ps1`，該檔 2026-10-17 已被 `/space-install` 收進資料目錄 `archive/`；現行程式碼在 `~/.claude/skills/permission-lifecycle/hooks/`。本機 execution-log 停在 2026-10-28 09:52。上面「已鏡射（永久）」不再成立，追蹤於 close-check-rumi item `close-check-rumi-item-20261028-113217-213f-permission-lifecycle-logs-silent-since-1014`。
