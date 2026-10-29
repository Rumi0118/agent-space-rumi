---
name: feedback-force-workflow-state-outside-target
description: "force-workflow SKILL 用自己 workflow 修自己時，state 檔與 archive 位置若與 target 同目錄會在 atomic swap 時被消滅；state 必須放 target 外部路徑"
metadata:
  type: feedback
---

Force-workflow 型 SKILL（含 director script + state machine）若「用自己 workflow 修改自己」，state 檔位置若與 target 同目錄會在 atomic swap 時被消滅——state / 過程 archive 必須存 target 外部路徑。

**Why:** asset-governance v2.0.1 → v2.1.0 走自己的 workflow 時，Step 15 atomic swap（target → target-old-<ts>、newTmp → target、cleanup 刪 target-old-<ts>）連同 target/script/_state/<task-id>.json 與 target/archive/<oldVer>.tar.gz 一起殉葬——workflow 跑到 Validate-Step15 拋錯讀不到 archive、`-Action complete` 也讀不到 state。這是 **self-reference resource loss during self-modification** 的通用 anti-pattern，不只 asset-governance 會踩到。

**How to apply:** 設計 / 檢視 force-workflow 型 SKILL 時檢查：workflow 執行過程中會不會動到自己的 state 或 archive 位置？如果 target dir 有可能被 rename / delete / swap，state 必須放外部（`$env:USERPROFILE/.claude/<skill>-state/` 或 `$env:TEMP/<skill>-state/`）、過程性 archive 寫到 staging 而非 target。收集脈絡見 07-plans/workflow-observations-collector.md（觀察 A）。
