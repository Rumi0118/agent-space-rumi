# check-read.ps1 讀錯 transcript：cwd 不同就 transcript-not-found，同 cwd 併發 session 時取到別人的 transcript

來源：/close-check-rumi 收尾（2026-12-15，10206-DT-016）

## 現象

2026-12-15 在 10206-DT-016 跑 `/close-check-rumi`，同一個 cwd `C:\AI_cowork` 另有一個 session 同時在跑。read gate `check-read.ps1` 出現兩種誤判：

1. 步驟 0：已用 Read 讀完所有檔，第一次跑仍回 `NO`。原因是它挑到另一個 session 的 transcript；重跑一次才回 `YES`。
2. 步驟 4：從 `C:/Users/Synology/.claude` 目錄執行，回 `NO transcript-not-found`；切回 `C:\AI_cowork` 再跑，回 `YES`。

成因在 `skills/asset-set/script/check-read.ps1` 的 `Get-TranscriptPath`：

- 它用目前目錄 `(Get-Location).Path` 推算 `~/.claude/projects/<名>` 目錄，所以執行目錄跟 session cwd 不同就找不到。
- 它從該目錄取 `LastWriteTime` 最新的 `*.jsonl`。同一個 cwd 有兩個 session 時，取到的是最近寫入的那個，不一定是自己的。

```reverify
check: grep -q "Sort-Object LastWriteTime" C:/Users/Synology/.claude/skills/asset-set/script/check-read.ps1
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

- `check-read.ps1` 屬 `asset-set` skill（部署自 agent-framework），不歸本專案維護。
- 要改它就得決定「怎麼辨識自己的 transcript」，例如改用 session id 環境變數或參數傳入。這會動到所有呼叫 read gate 的 command，屬跨專案的設計取捨。
- 收尾中沒有人可確認這個取捨。

## 建議下一步

待分流：agent-space-rumi 下沒有維護 `asset-set` 的專案，需確認 agent-framework 這支 skill 由哪個專案負責。

1. 確定負責專案後，把本 item 移過去。
2. 改法候選：讓 `check-read.ps1` 接受 `-TranscriptPath` 或 session id，取代「cwd 推算目錄 + 最新 jsonl」。
3. 改法候選：找不到時，遍歷所有 `projects/*/` 目錄，取含本次 Read 紀錄的 transcript。
4. 改完後的驗收方式：同一個 cwd 開兩個 session，各跑一次 read gate，結果都正確；從不同目錄執行，結果也正確。
5. 在改好之前的避法：從 session 的 cwd 執行；遇到 `NO`，先重跑一次確認不是讀到別人的 transcript。
