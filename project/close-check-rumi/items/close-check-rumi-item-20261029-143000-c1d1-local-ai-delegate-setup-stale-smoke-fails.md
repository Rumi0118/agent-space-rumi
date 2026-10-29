# framework-verify：`local-ai-delegate-setup` 為 SETUP_STALE，`/framework-install` 重跑 setup 後 smoke task 仍失敗

## 現象

2026-10-29 /close-check-rumi 步驟 4：`/framework-verify` 的同步層為 `OK`，46 個部署項目中 45 個 `OK`，另一個非 OK：

- `local-ai-delegate-setup`（`type: skill-setup`）= `SETUP_STALE`（SKILL 升版後，本機記錄 `~/.claude/skill-setup-state/local-ai-delegate-setup.version` 的版本已過期）。

依步驟 4 接著執行 install（`deploy-item.ps1 -Op create -ItemId local-ai-delegate-setup`），腳本會跑 `skills/local-ai-delegate/script/setup.sh`；它沒有在 120 秒內結束（exit 124）。改為直接跑 `setup.sh`（`SETUP_SMOKE_TIMEOUT_SEC=60`），輸出：

```
setup: key exists, left untouched: /c/Users/rumilu/.ssh/id_ed25519_macmini
setup: connection ok: snq@10.17.54.20
setup: smoke did not pass (exit 1): RESULT FAIL task=setup-smoke model=opencode/cat-jam-free secs=5 reason=executor exit code 1 (see run.3.log)
UNREACHABLE
```

連線與金鑰正常，失敗的是 smoke task：執行端（opencode，模型 `opencode/cat-jam-free`）5 秒內以 exit code 1 結束。`run.3.log` 在腳本結束時隨暫存目錄被刪，本輪無法讀到原因。因為最後一行不是 `OK`，版本記錄沒有更新，狀態仍為 `SETUP_STALE`，其他項目不受影響。

```reverify
manual: 需要重跑 setup.sh（連線到 snq@10.17.54.20 並跑 smoke task），不在 reverify 白名單內；重驗時跑 /framework-verify，看 local-ai-delegate-setup 是否為 OK。
```

## 追記（2026-10-29 22:00～22:25，另一台 10206-DT-016 的 `/framework-install`）

原文是 `cat-jam-free` 5 秒 exit 1；這台機器 `agent-framework` pull 後（`skills/local-ai-delegate/config/defaults.env` 已被更新），模型已換成 `opencode/big-pickle`，現象變成**逾時而非 exit 1**：連續三次重跑 `deploy-item.ps1 -Op create -ItemId local-ai-delegate-setup`，每次都是 `connection ok: snq@10.17.54.20`，接著 `smoke did not pass (exit 1): RESULT FAIL task=setup-smoke model=opencode/big-pickle secs=182~185 reason=timeout 180s`，最後 `REFUSED: UNREACHABLE`。三次耗時幾乎一樣，不像偶發的網路問題。使用者在這台機器上表示「先不用」調查，所以只留這筆記錄；`local-ai-delegate-setup` 仍為 `SETUP_STALE`，其餘 45 項 `OK`。

## 為什麼 agent 不能直接處理

- 失敗點在遠端執行端（Mac mini 上的 opencode 與免費模型 `cat-jam-free`）的內部行為；本機只看得到 exit code 1，看不到原因（`run.3.log` 已隨暫存目錄清掉）。
- 改 `setup.sh`、換模型或登入遠端機器排查，都超出 close-check-rumi 的範圍，且「不得把 setup 的失敗當成通過、不得手寫版本記錄」——手動寫入 `skill-setup-state/*.version` 等於繞過驗證。

## 建議下一步

1. 另開一個針對 `local-ai-delegate` 的 item／session：保留暫存目錄跑一次 `setup.sh`（或在 `trap` 前先複製 `run.*.log`），查出 `cat-jam-free` smoke task exit 1 的原因（模型下架、額度、opencode 版本或設定）。
2. 若是免費模型已不可用，依 `local-ai-delegate` 的模型設定（`config/defaults.env`）換成可用的模型，再升 SKILL 版本。
3. `setup.sh` 失敗時把 `run.*.log` 的最後幾行印到 stdout，避免診斷資訊隨暫存目錄消失。
4. 修好後跑 `/framework-install` 讓版本記錄更新，再跑 `/framework-verify` 確認 46 項全 `OK`。
