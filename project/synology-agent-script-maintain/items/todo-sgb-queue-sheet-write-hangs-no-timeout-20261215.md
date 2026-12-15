# synology-git-backend `write` 卡在 git queue sheet 排隊機制，超過 `-LockTimeoutSec` 仍不回應、不印 FAIL

來源：2026-12-15 NANO-6270／VUL-2026-009348 收尾，寫 `runtime/ENV.md` 到 `agent-workspace` NAS working tree（`-Action write -RemotePath synology-office/snq-auto-verification/runtime/ENV.md ...`）時連續 3 次卡死。

現象：

1. 第一次（`-LockTimeoutSec 300`）：scp 已經成功印出（`ENV.md 100% ... 00:00`），但接下來完全沒有任何輸出——沒有 `QUEUE: waiting`、沒有 `OK write`、也沒有 `FAIL`。累計等過約 8/10/15/30/60/90/60 秒（總計超過 300 秒上限），process 仍無回應，最後手動關閉 terminal tab 結束。
2. 第二次重試（新 process，同參數）：這次有印出 `QUEUE: waiting behind 10202-DT-005:4740:b24587c8 in the git queue sheet`，等了約 150 秒後，正常印出 `FAIL: lock timeout -- the remote mutex is held by ... (age 487s)`，回傳結構化 JSON（`status:"BLOCKED"`, `code:"LOCK_TIMEOUT"`）。這次行為正常（有等待訊息、有在逾時後正確回報失敗）。
3. 第三次重試：印出 `QUEUE: waiting behind 10202-DT-005:4740:b24587c8` → `QUEUE: marked stale row 10202-DT-005:4740:b24587c8 (no heartbeat for over 600 s)` → `QUEUE: marked stale row 10206-DT-016:15660:ea78cd95 (no heartbeat for over 600 s)`，之後同樣完全卡住、無任何後續輸出，累計等待超過 570 秒（遠超 `-LockTimeoutSec 300`），既沒有 scp 開始的跡象、也沒有 `OK`／`FAIL`，最後手動關閉 terminal tab。

用 SSH 直接檢查遠端 `agent-workspace` 時，找不到任何本地 lock 檔或卡住的 git/ssh process（`ps aux` 只有背景常駐的 sshd/code-server），排除「遠端真的被某個 job 用 git 層面鎖住」；懷疑問題出在排隊機制本身依賴的「git queue sheet」（疑似類似 Google Sheets 的外部服務，見 script 內 `Enter-RemoteLock`／`Update-SgbQueueBeat`／queue-hold/queue-release 相關函式，約 line 989-1093、1673-1766），而非 NAS 端的 git mutex。

影響：`-LockTimeoutSec` 參數在「排隊中」會正常生效並逾時回報 `FAIL`，但在某些情況下（疑似卡在 claim 一個 row、或 heartbeat 寫入本身）完全不受 `-LockTimeoutSec` 約束，process 會無限期掛住，呼叫端（包含 agent 的 terminal 輪詢）無法分辨「還在正常排隊」與「已經真的卡死」，只能憑經驗法則手動判斷、關閉 process 重試。

要做：
1. 在 `Enter-RemoteLock`／queue-hold 相關邏輯中，確認每一個會對 queue sheet 發出請求的子步驟（claim row、heartbeat、release）本身都有獨立逾時（不是只在「輪詢等待別人持鎖」這個外層迴圈套用 `-LockTimeoutSec`），逾時要印出可辨識的訊息（例如 `QUEUE: claim-row timed out after Ns, retrying` 或直接 `FAIL`），不能靜默掛住。
2. 若 queue sheet 是外部服務（HTTP/API），其底層呼叫（`Invoke-RestMethod`/`curl` 等）要加明確的 `-TimeoutSec`，避免網路層面無上限等待。
3. 補一個可重現的壓力測試或至少手動重試腳本，驗證「queue sheet 暫時無回應」時（例如用防火牆規則模擬逾時）這條路徑確實會在合理時間內回報 `FAIL`，而不是像本次一樣卡超過 300~570 秒仍無反應。

驗收：模擬 queue sheet 端無回應（或刻意佔住同一個 row 超過正常心跳間隔）後呼叫 `write`／`write-commit`／`publish`，在 `-LockTimeoutSec` 到期的合理誤差內（例如 +30 秒緩衝）必定印出 `FAIL` 並回傳 JSON，不會無訊息掛住超過逾時值一倍以上。

範圍外：不是要在呼叫端（agent/session）加更多輪詢等待邏輯去「猜」卡住與否；根因必須在 script 內部補上逾時與錯誤回報，讓行為對呼叫端透明、可預期。
