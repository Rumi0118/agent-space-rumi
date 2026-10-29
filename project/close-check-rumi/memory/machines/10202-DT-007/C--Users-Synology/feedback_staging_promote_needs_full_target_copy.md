---
name: feedback-staging-promote-needs-full-target-copy
description: Staging-first atomic promote pattern：staging 必須用「target 全複製後 overlay」起手，不能空目錄 + 只寫 declared files
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6f9dfb5b-360d-4016-b770-f620ff26e274
  modified: 2026-08-03T13:47:04.711Z
---

任何走 staging → target atomic swap 的 workflow（asset-governance Step 12 write-to-staging 為典型例），staging 目錄**必須**從 target 全複製起手、再 overlay 本次要改的檔；**禁止**空目錄 + 只寫 evidence declared 檔。

**Why**：atomic swap 是 `Rename(target → target-old) + Rename(staging → target)`，cleanup 會刪 target-old。若 staging 只含新寫的檔，swap 後新 target 缺所有未 declared 檔（原本 target 底下的 subdir 檔、hooks/、tests/、archive/、create-flow/、slash-command.md 等），全被 cleanup 摧毀。這是 Step 15 誤刪 .ps1 型 bug 的通用根因，比「evidence schema 忘 declare」還前置。

**How to apply**：agent 執行 Step 12 (或任何 staging-based promote workflow 的 write-staging 步驟) 時：
1. 先 `Copy-Item -Path <target>\* -Destination <staging> -Recurse -Force`（不是 `New-Item -Directory` 起手）
2. 若 target 有不該進 staging 的檔（例：`.basehash` sidecar、當次要重建的 archive/、`_state/`）→ overlay 前先手動 Remove
3. 再 overlay 本次要改的 4 core md + declared extra_files
4. Step 12 evidence 的 `written_files` 陣列**要含全部關鍵路徑**（非只 declared，也含 target-copied 保留下來的） 供 Validate-Step12 完整驗證

**驗證**：Step 15 promote 後跑 `find <target> -type f | sort` 對照 promote 前的 target file list——除了預期的 archive/*.tar.gz 新增 + 4 md 更新，其他檔應完全存在。

**實例**：asset-governance v2.2.0 self-update 本 session 撞到——若沒 target-copy 起手，promote 後新 target 會只剩 4 core md，19 個 step-*.md / hooks / tests / create-flow / snippet json / slash-command.md 全消失。修法採此 pattern 通過。

**Owner SKILL 修法方向**：asset-governance 可考慮加 Validate-Step12 對 written_files 補「vs target 前 baseline diff」的完整性檢查、防止空 staging 過關；但這是 Step 12 schema 強化題、獨立 TODO。

參考：[[feedback-force-workflow-state-outside-target]]、[[feedback-changelog-declared-vs-actual-drift]]
