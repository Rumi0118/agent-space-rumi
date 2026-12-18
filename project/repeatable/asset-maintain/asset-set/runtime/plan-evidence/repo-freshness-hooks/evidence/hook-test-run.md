# O2 / O3 驗證執行結果 — 2026-08-30

執行：`evidence/test-repo-freshness.ps1`
方式：建拋棄式 bare remote ＋ 兩個 clone（local / peer），以 `$env:REPO_FRESHNESS_REPO` 指向 local，跑**實際的 hook script**。

## O2 — SessionStart hook（三種情境）

| 情境 | exit code | stdout |
|---|---|---|
| A. 已同步 | 0 | `<empty>`（靜默，符合設計） |
| B. 落後 1 筆 | 0 | `{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"[repo-freshness] 已從遠端拉入 1 筆其他 session 的 commit（922096a -> 990788b）。變動檔案 1 個：b.txt。若其中有本次任務會用到的檔案，以拉入後的版本為準，不要沿用你先前的認知。"}}` |
| C. 分岔 | 0 | `{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"[repo-freshness] WARNING: workflow-backup 的 SessionStart pull 失敗 (exit 128)。最可能是本地與遠端分岔…這代表你手上的檔案可能是過期的——在讀取或修改 workflow-backup 內任何檔案前，先跑：…-Action pull…"}}` |

判定：三種輸出互相可區分（空 / 已拉入 / WARNING），exit code 皆為 0，未阻斷 session。**GREEN**

情境 C 時 git 自身的 `fatal: Not possible to fast-forward, aborting.` 走 stderr，未被 `2>&1` 捕捉——刻意如此，避免 PS 5.1 的 NativeCommandError 陷阱。

## O3 — UserPromptSubmit 漂移偵測

| 情境 | exit code | stdout |
|---|---|---|
| D. 首次執行、無先前 state | 0 | `<empty>` |
| E. HEAD 未變動 | 0 | `<empty>` |
| F. HEAD 前進 1 筆 | 0 | `{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"[repo-freshness] 工作樹已被其他 session 推進 1 筆 commit（ae5ef8c -> abffd82），共 1 個檔案變動：e.txt。若這些檔案跟你手上的任務有關，**先重新讀取**再繼續，不要沿用先前讀到的內容。"}}` |

- (a) 有漂移時輸出 commit 數與檔案清單 → PASS
- (b) 未變動時無輸出 → PASS（D、E 兩情境）
- (c) 靜態掃描可執行行內的 `git fetch/pull/push/ls-remote/clone` → **0 個** → PASS

判定：三項全過。**GREEN**

## 附帶檢查

| 項目 | 結果 |
|---|---|
| 兩支 script UTF-8 BOM（PS 5.1 CP950 需求） | 239,187,191 — PASS |
| 兩支 script 語法（`[ScriptBlock]::Create`） | OK — PASS |
| settings.json JSON 語法 | PASS |
| hook 註冊總數 | 6 → 7 |
| `llm-wiki-pull` 註冊殘留 | 已完全移除 — PASS |
