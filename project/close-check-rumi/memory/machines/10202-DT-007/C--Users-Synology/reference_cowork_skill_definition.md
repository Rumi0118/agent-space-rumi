---
name: reference-cowork-skill-definition
description: 「COWORK SKILL」名詞定義——指桌面版 Claude App 的 Settings → Skills 頁面所安裝的 SKILL，與 Claude Code CLI 本地 skill 是完全不同的機制
metadata: 
  node_type: memory
  type: reference
  originSessionId: 2d7fc6a3-9b8e-4527-8440-2a89c5bbffb2
  modified: 2026-07-24T07:34:11.322Z
---

## 定義

**COWORK SKILL** = 桌面版 Claude App 的 **Settings → Skills 頁面**所安裝的 SKILL。

透過 Claude Desktop 的 Customize 介面匯入 zip 使用，供 Cowork / Chat / Desktop 場景使用。

## 對照

| 名詞 | 位置 | 機制 |
|------|------|------|
| **COWORK SKILL** | 桌面版 App Settings → Skills 頁面 | zip 匯入 Claude Desktop Customize |
| Claude Code skill | `~/.claude/skills/` | Claude Code CLI 自動載入 |

兩套系統**完全不互通**（2026-07-17 實測驗證）。

## 為什麼要區分

`meta-cowork-skill-manage`、`asset-governance`、`meta-skill-taxonomy` 等 SKILL 都會提到「COWORK SKILL」，未定義前容易與 Claude Code skill 混淆，導致誤用 API / 誤放位置 / 誤解流程。

## 相關 SKILL / 記憶

- [[meta-cowork-skill-manage]] — 打包與更新 COWORK SKILL zip 的完整 SOP
- [[meta-skill-taxonomy]] — 三個 surface × 三個功能的分類架構
- [[asset-governance]] — 建立/更新資產時 `classify-cowork` 步驟判斷用
