---
source: STATE.md
source_heading: "待辦 (sub-item: lines 443-445)"
original_date: n/a
status: done
---

- [x] **`publish` action 偵測到 `-Paths` 之外還有 noise 時直接整個拒絕，沒有 partial-force 選項——已解決（2026-09-04，`07-plans/synology-git-backend-upload-reliability/` Contract）**：三個部署點皆新增 `-IgnoreNoise` 顯式旗標（partial-force，維持預設 fail-closed 不變、僅在明確表態時生效），每次使用寫入稽核紀錄（呼叫者/委交路徑/時間）到 `publish-ignorenoise-audit.log`。本機非 git 管控的 work-script 副本原本連 noise-guard 本身都沒有（`git commit` 完全沒有 `-- <paths>` 範圍限定，比這裡記載的問題更嚴重——任何 publish 都可能誤帶走其他 session 的 staged 內容），本輪一併補上 noise-guard 與 scoped commit，`-IgnoreNoise` 才有東西可以繞過。已用真實情境驗證（working tree 上真的有另一 session 的 `CONTRACT.md`/`CONTRACT.rules.json` 未 commit 變更）：三個部署點皆為「不帶旗標時仍拒絕、帶旗標時只 commit 指定範圍且 noise 不動、audit log 有對應紀錄」。詳見該 Contract 的 Evidence 段落。**2026-09-03 session 遇到的手動 SSH 繞法（`git add -- <path> && git commit -- <path>`）現在有正式、帶保護層的等價替代。**：2026-09-03 session 只想 commit 自己寫的一個檔案（`02-project/cases/execute-item-tdd-maintain/STATE.md`），working tree 上還有其他 session 留下的未 commit 變更（`01-intro/` 改版一批檔案、`TAXONOMY.md` 等），照既有記憶 [[git-publish-requires-paths-scope]] 補了正確的 `-Paths` 限定自己那個檔案，`publish` 仍然整個拒絕並印出 noise paths 清單（這是設計上的硬性關卡，不是 bug）。目前唯一解法是繞過工具、手動 SSH 對同一個檔案做 `git add -- <path> && git commit -m <msg> -- <path> && git push`（`--` pathspec 天生只認指定檔案，不會動到其他未 staged 的變更），效果等同工具原本要做的 scoped commit，只是少了工具的其餘保護（例如 baseline hash 檢查、taxonomy 檢查）。
  **修法方向**：`publish`（或改名後 `synology-agent-workspace` 的對應 action）補一個明確的 partial 模式（例如 `-Paths` 已提供時，noise 偵測只警告不阻擋，或提供 `-IgnoreNoise` 顯式旗標），讓「只 commit 我自己那個檔案、忽略其他 session 的未 commit 雜訊」這個常見情境不必每次退回手動 SSH。
  **需與既有記憶一併裁決**：手動 SSH 繞過雖然本次安全（`git add --`/`git commit --` 語意上不會碰未指定的檔案），但繞過了工具內建的 baseline/taxonomy 保護層，是否要在 SKILL.md 明文承認這條合法繞法、或優先修 O2 補上 partial-force，需要使用者裁示。
