---
name: feedback-check-skill-before-improvising-infra-commands
description: 執行測試/部署類基礎設施操作（如 SynoCI 指令、SSH 流程）前，先查對應領域的 SKILL 索引，不要憑記憶或單一 handoff 片段盲試
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 081c3863-f216-4df2-8684-80df9964110a
  modified: 2026-08-20T00:47:17.921Z
---

執行像 SynoCI 指令格式、SSH 連線流程這類「已有既定 SOP 的基礎設施操作」時，動手前先查對應領域的 SKILL 索引（例如 synocam 領域先查 `synocam-lib` 索引，依任務類型對照到 `synocam-test-env` 等具體 SKILL），不要只憑一般記憶或單一 handoff/memory 片段裡看到的指令範例就直接改造著跑。

**Why:** 2026-08-19 接手 synocam-release-test 專案時，看到 handoff memory 裡一段 SynoCI 指令片段，就自行组合 `nohup + run_in_background` 監控、`--reuse-container`、`--testmethods` 等變化去跑，結果一路踩雷（孤兒 task 風險、`--reuse-container` 跳過 before_run 導致 library 分支沒切換、`--testmethods` 容易 `Ran 0 tests`）。用戶當場糾正：「這些東西不懂請去讀 SKILL，應該都有導引，不要自己那邊盲目試，浪費我的 TOKEN 跟時間」。事後查 `synocam-test-env` SKILL，發現這些坑全部已有明文記載（含正確替代做法：`self.fail('Stop')` 逐項推進技巧）。

**How to apply:**
- 遇到專案內「跑測試」「SSH 連線」「部署」等基礎設施操作，第一步找該領域的 SKILL 索引（本例：`project_synocam_skills` memory → `synocam-lib` SKILL → 依任務對照表找到 `synocam-test-env`），讀完再動手，不要跳過。
- Handoff/memory 裡的指令片段可能只是「某次成功的組合」，不代表涵蓋所有已知陷阱——SKILL 才是累積過坑的權威來源。
- 與 [[workflow_skill_execution_discipline]] 的差異：那條講的是「已經讀了 SKILL 之後不要中途 drift」；這條講的是「動手前要先確認有沒有 SKILL 可查，不要略過查找這一步」。
