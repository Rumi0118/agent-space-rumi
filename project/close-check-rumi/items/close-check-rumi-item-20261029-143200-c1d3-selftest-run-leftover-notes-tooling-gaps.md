# selftest-baseline-reds 這輪 project-run 留下的幾個小缺口（工具／文件／測試殘留）

## 現象

2026-10-29 `/project-run`（`todo-framework-lifecycle-selftest-baseline-reds-20261029`）過程中觀察到、且不在該 item 的 Contract 範圍內的事：

1. `~/.claude/scripts/synology-git-backend/synology-git-backend.ps1`（v1.6.0）沒有 `verify-published` 動作；該 run 的發布驗證得靠另一份 sgb 腳本與 `git fetch`＋`reset --hard @{u}` 手動完成。
2. 發布 agent-workspace 時，`guarded-replace`／`read` 留下 `*.basehash`，本機 clone 因此出現未追蹤的 `.basehash`（本輪已刪除，未提交）。
3. `skills/framework-lifecycle/commands/README.md` 沒有提到新增的「清除執行期中間產物」步驟（`clean-runtime.ps1`；SKILL.md:44 與 `commands/framework-install.md:10` 已有）。
4. `clean-runtime.ps1` 以比對 git 輸出的英文字串「Removing 」計算清除數量；git 在非英文語系輸出不同時，會顯示 `CLEANED: 0`，但實際已清除。
5. 改動前的基準線 per-test RED 名單（55 支）只存在 `C:\tmp\baseline.txt`（已不存在）；item 只保留數量 55。
6. 部分檔案的 LF／CRLF 在轉換過程中翻轉（`commands/framework-install.md`、`SKILL.md`、`execute-item-process-compliance-bundle.ps1`），造成雜訊 diff。
7. 兩個 `STATE.md` 索引列的欄位排版（`STATE.md:105`）與鄰近列不同（外觀問題）。

```reverify
manual: 七項都是文件／工具行為層面的觀察，沒有單一唯讀指令可判斷；重驗時逐項看對應檔案是否已處理（項目 3 看 skills/framework-lifecycle/commands/README.md 是否提到 clean-runtime）。
```

## 為什麼 agent 不能直接處理

- 項目 1、3、4：要改 `synology-git-backend` 或 `agent-framework` 的檔案，超出該 item 的 Contract，project-run 規定範圍外的需求另立 item 而不是順手修；而且 `~/.claude/agent-framework` 底下的編輯會被 hook 擋下，需走 clone＋發布流程。
- 項目 2、5、6、7：屬於流程習慣或已消失的暫存資料，沒有單一可驗收的修法。

## 建議下一步

1. 項目 1：在 `synology-agent-script-maintain` 查 `verify-published` 是否要補進 `~/.claude/scripts` 的那份 sgb（版本落差），並把 `*.basehash` 寫入後自動清除一併處理，與 [[close-check-rumi-item-20261028-160900-b3c7-local-aw-clone-pre-sync-backup-branches-from-state-link-rewrite-run]] 合併看。
2. 項目 3、4：開一個 framework-lifecycle 小 item——`commands/README.md` 補一行 clean 步驟；`clean-runtime.ps1` 改成不依賴 git 輸出文字（先 `git clean -n` 列清單再比對，或設定 `LC_ALL=C`）。
3. 項目 5、6、7：下次 project-run 開始前把基準線 per-test 名單寫進 item 本身，並以 `--ignore-cr-at-eol` 看 diff；STATE 排版由 `check-state-items-consistency.ps1 -FixOrphan` 的下一輪順手整理。
