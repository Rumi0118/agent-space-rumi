# 本機 agent-framework clone 有 gate／project-run 未提交改動且落後 1 commit，framework-install 因 DIRTY 拒絕

## 現象
1. 本機 `~/.claude/agent-framework` 落後 origin/master 1 個 commit（8fce0f7 → 8dd877c），`merge --ff-only` 因本地未提交改動會被覆蓋（`skills/project-run/SKILL.md`）而中止。未提交已追蹤檔：`commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`。其中 gate-qa.md 與 gate/SKILL.md 最後修改 2026-10-21 09:49，執行本步驟時約 10:45，判斷為另一個 session 仍可能在改（內容與 gate SKILL v1.3.0 之後的調整相關）。
2. `/framework-verify` 同步層為 `DIRTY`，部署層因此短路未檢查；`/framework-install` 依規則拒絕，沒有動 clone 或任何部署目標。
3. 本機 `~/.claude/agent-workspace` clone 仍是 ahead 13／behind 323 且 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 有未提交修改（最後修改 2026-10-17 13:48），未對齊；已記於 [[merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged]]，本輪現況未變。

## 為什麼 agent 不能直接處理
1. 第 1 項的檔案歸屬不明且可能仍在寫入，stash／checkout／reset 會毀掉別人的工作，close-check-rumi 步驟 2 規定本地 clone 有未提交內容時不強制清除。
2. 本地 clone 是唯讀鏡像，這些未提交改動若有價值，需決定是否經 NAS 端重做；這是價值裁示。

## 建議下一步
- 先比對這 5 個檔案的 `git diff` 與 origin 最新 commit：若內容已被 origin 取代，備份後 `git checkout -- <檔案>` 再 `merge --ff-only`、`/framework-install`；若有獨有內容，經 NAS 端 `/asset-set` 重做。
- 第 3 項照 ea86 的建議處理。

```reverify
check: git -C ~/.claude/agent-framework status --porcelain
still-true-if: nonempty
manual: confirm the 5 modified files were committed upstream or discarded, then /framework-verify reports OK
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash.md](../items/close-check-rumi-item-20261022-130700-d1a7-local-fw-orphan-5files-reappear-identical-to-stash.md)。本機 af clone gate／project-run 未提交改動、落後 1 commit。
