---
name: feedback-skill-body-cjk-belongs-in-knowledge
description: SKILL body 若含使用者面向 zh-TW 樣板／訊息，應搬到 KNOWLEDGE.md 作為 slug 條目，SKILL body 只 `[[slug]]` 引用；否則會撞 asset-set §Language 規則導致 CHECKLIST fail
metadata:
  type: feedback
---

**規則**：SKILL.md body 保持英文；使用者面向的 zh-TW（或任何非 English）樣板／訊息／欄位標籤一律搬到 `KNOWLEDGE.md` 作為條目，SKILL body 用「Use the template in KNOWLEDGE [[slug]] verbatim」引用。

**Why**：asset-set §Language rule 明示「CJK inside SKILL.md is permitted only inside verbatim user-quote blocks」。使用者面向的 zh 樣板既非 verbatim quote 也非 frontmatter 描述，直接寫在 SKILL body 會失敗 CHECKLIST。start-mission v1.0.0 初次上稿時把「任務啟動 ON / 中段主線 / 權限稽核 / 收尾」四行入口回報樣板寫在 SKILL §2③，2026-08-10 收尾檢查才發現、要搬到 KNOWLEDGE `[[entry-report-format-zh]]`。

**How to apply**：
- 新增/檢查 SKILL 時 grep 非 frontmatter、非 trigger literal 的 CJK：`grep -nE '[一-鿿]' SKILL.md`
- 有中文 prose / 樣板 → 搬到 KNOWLEDGE 作 `<template-purpose>-zh` 或 `output-format-zh` 等 slug；SKILL body 只留 `[[slug]]` 指標與 English 描述
- 功能性字面值（trigger phrases 如 `開始任務`、cross-reference 如 `/close §實作 D`、MEMORY section header 如 `本機實體位置`）算 data 不算 prose，可留 SKILL body
- 相關但不同層次的坑：[[feedback-write-tool-cjk-md-shipping-mojibake]]（byte 層編碼）、[[feedback-cjk-bom-strip]]（.ps1 需 BOM）
