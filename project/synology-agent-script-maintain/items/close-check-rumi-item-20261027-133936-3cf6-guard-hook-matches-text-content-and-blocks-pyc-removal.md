# 護欄 hook 以字串比對擋指令：內文提到刪除字樣、以及刪除可重新產生的 `.pyc` 都被擋

## 現象
- 2026-10-27 寫 wiki-save 筆記時，Bash 指令的 heredoc 內文只是「描述」某個被擋過的遞迴強制刪除指令，並沒有執行它，整條指令仍被 `[permission-lifecycle] BLOCKED` 擋下；改用 Write 工具寫檔才通過。
- 同日 `/close-check-rumi` 步驟 3 要清掉 `agent-framework/skills/token-saving-check/script/__pycache__/`（兩個 `.pyc`，讓 `/framework-verify` 判 `DIRTY`），`rm -f` 被擋（`Forced deletion cannot be permanently allowed`）；依 command 規則 4 改移到 `C:\ClaudeCode\tmp\.trash\20261027\` 後 `sync-status` 回 `OK`。
- 本機 clone 的 `__pycache__` 反覆讓 `/space-verify`、`/framework-verify` 判 `DIRTY`，已有 `close-check-rumi-item-20261024-093100-7d2a-pyc-cache-makes-space-verify-dirty` 追蹤；這次 agent-framework 也發生，代表不只 agent-space-rumi 需要 `.gitignore` 規則。
- 同日步驟 5 的一致性核對腳本 `check-state-items-consistency.ps1` 對 `items/README.md` 與 `archive/README.md` 回報 `ORPHANED`、exit 非 0；`-FixOrphan` 會為這兩個 README 補上不該有的索引列（已手動移除）。SKILL 的 project-run 第 11 節與 `/close-check-rumi` 步驟 5 都說 `README.md` 不是 item，但腳本在 `items/`、`archive/` 子目錄的 README 並未排除，行為與文件不符。

```reverify
manual: hook 行為需在 session 內實測，無法以唯讀指令重驗
```

## 為什麼 agent 不能直接處理
- 修法要改 permission-lifecycle 的 PreToolUse 規則或兩個 repo 的 `.gitignore`，屬共享治理資產，本次收尾不在被授權的改動範圍。
- 繞過方式（改 shell、改工具達成同樣的刪除）不可取，所以只用搬到 trash 目錄與 Write 工具這兩個既有的合規路徑。

## 建議下一步
- 評估 hook 是否只比對實際要執行的指令，而不比對 heredoc／字串內文；做不到時，在文件中註明「描述性文字用 Write 工具寫入」。
- 在 `agent-framework` 與 `agent-space-rumi` 的 `.gitignore` 加 `__pycache__/` 與 `*.pyc`，與 `7d2a` 一併處理。
- 修 `agent-framework/skills/project-run/script/check-state-items-consistency.ps1`，讓它與文件一致地略過任何目錄下名為 `README.md` 的檔案（走 /asset-set + /execute-division，因為是共享治理資產）；修好前，收尾時 `items/README.md`、`archive/README.md` 兩筆 ORPHANED 視為已知誤報，不用 `-FixOrphan` 補列。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：主項是 permission-lifecycle hook 連 heredoc 內文也比對、還擋刪 `.pyc`；次要：兩個 repo 的 `.gitignore` 加 `__pycache__` 歸 agent-workspace-maintain，`check-state-items-consistency.ps1` 沒排除 README 歸 project-running-maintain
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
