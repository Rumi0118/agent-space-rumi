# agent-framework 本機 clone 有他 session 進行中的 WIP：/framework-verify 判 DIRTY、/framework-install 依規拒絕

## 現象
- 2026-10-16 `/close-check-rumi`（session be23d32d）步驟 2／3 時，本機 `~/.claude/agent-framework`（HEAD 與 origin/master 皆 `6d4473e`，落後 0）工作區有不屬於本 session 的未提交內容：
  - ` M skills/gate/SKILL.md`（mtime 2026-10-16 14:24:47，+2/-2 行）
  - ` M skills/gate/tests/self/cov-gate-3.ps1`（mtime 2026-10-16 14:24:48，+10/-1 行）
  - `?? skills/project-run/tests/self/r9-contract-no-answer-accumulation.ps1`（mtime 2026-10-16 14:24:06）
- 判斷依據：本 session 未改這些檔；mtime 在檢查前幾分鐘內且兩次檢查之間仍在變動（14:23 → 14:24，期間又多了 `skills/gate/SKILL.md`），視為另一個 session 仍在寫。
- 結果：`sync-status.ps1` 回報 `DIRTY`；`/framework-install` 依 Install flow 對 `DIRTY` 拒絕執行，未動 clone 與任何部署目標，部署層檢查（deploy-item check）本輪未執行。NAS 端 agent-framework 經 backend status 為乾淨、無未推送 commit。
- 另觀察（關聯 [[merged-close-check-rumi-item-20261010-032900-a7d3-local-only-commits-backed-up-ps-lint-encoding]]）：該 item 所說的備份分支 `backup/pre-sync-20261010-032504` 已不在 `~/.claude/agent-space-rumi` 的分支清單中，`origin/master` 也找不到 `ps-lint-encoding Contract` commit；本輪保留該 item 未封存。
- 重驗方式：`git -C ~/.claude/agent-framework status --porcelain` 仍列出上述任一檔即成立；之後 `powershell -NoProfile -File ~/.claude/agent-framework/skills/framework-lifecycle/script/sync-status.ps1` 回 `OK` 即不成立。另 `git -C ~/.claude/agent-space-rumi branch --list 'backup/pre-sync-20261010-*'` 無輸出即上述另觀察仍成立。

## 為什麼 agent 不能直接處理
- `/close-check-rumi` 規定他人併發未提交內容一律不碰（不 commit、不 stash／checkout／reset、不 pull --rebase），判不準視為仍在寫；`/framework-install` 對 `DIRTY` 本來就規定拒絕。
- a7d3 的備份分支消失原因（他 session 清理或誤刪）無法由本 session 判定，該內容是否還需經 NAS 重做仍屬使用者裁示。

## 建議下一步
- 該 WIP 所屬 session（看內容應為 gate／project-run self-test 相關工作）完成並經 NAS 端發布後，於下次 `/close-check-rumi` 重跑 `/framework-verify`，確認 `OK` 並補跑部署層檢查，屆時封存本 item。
- 若日後 WIP 長期無人認領（mtime 停在 2026-10-16 且無對應 commit），由使用者決定採納（經 NAS 端重做）或捨棄。
- a7d3：用 `git -C ~/.claude/agent-space-rumi reflog` 查 `backup/pre-sync-20261010-032504` 指向的 commit 是否仍可取回，再由使用者裁示是否需經 NAS 端重做 ps-lint-encoding Contract。
