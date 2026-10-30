# local-ai-delegate v0.10.0 已實作並驗證，但未發布；agent-framework 本機 clone 因此是 DIRTY

## 現象

2026-10-30 的 session 透過 /asset-set + /execute-division，把 `local-ai-delegate` 從 v0.9.4 升到 v0.10.0。改動共 6 檔，只存在本機 clone `C:\Users\Synology\.claude\agent-framework` 的未提交異動中，NAS 與上游都還沒有：

- `skills/local-ai-delegate/script/setup.sh`：smoke 改用 `runner: ollama`，smoke 逾時預設從 180 改成 420 秒。
- `skills/local-ai-delegate/config/defaults.env`：`DELEGATE_MODELS` 改為使用者裁示的 5 個實測可用免費模型（`opencode/flint-40b-free,opencode/beam-free,opencode/nemotron-3.5-super-vl-free,opencode/deepseek-v4.1-flash-free,opencode/glm-5.3-flash-free`）。
- `skills/local-ai-delegate/tests/lib/setup-offline.sh`：新增兩條斷言。
- `SKILL.md`（v0.10.0）、`README.md`、`USER-PROMPT.md`（追加使用者原話）。

驗證都已通過：

- 真實執行端跑 `setup.sh` 回 OK。
- `tests/run-all.sh` 161 ok / 0 failed。
- `run-self-tests.ps1 -TimeoutSec 900` 2/2 GREEN。
- execute-item context `exec-20261030-lad-smoke-ollama` 4/4 GREEN。

連帶影響：

- 2026-10-30 /close-check-rumi 步驟 3 對本機 clone 做 `fetch` + `merge --ff-only`，HEAD 已到 `fe62a92`。上游新進的 commit 都沒動 `local-ai-delegate`，所以 6 檔異動原樣保留。
- 步驟 4 `/framework-verify` 回 `DIRTY`。`/framework-install` 的 `restore-published.ps1` 判定 6 檔都是 `UNPUBLISHED`（`KEPT: unpublished=6`），拒絕安裝。
- 結果是本機的 `local-ai-delegate-setup` 仍是舊版行為：用 big-pickle 做 smoke，免費額度用完時回 `UNREACHABLE`。

patch 備份：

- 位置：NAS `/home/jenkins/agent-space-rumi/archived/local-ai-delegate-v0.10.0-session-20261030.tar.gz`（sha256 `ca870680e90c958551ced92cd4e9813a74304c4bd3d0d24daff46ab1c5258d8a`）。
- 內容：`lad-v0.10.0.patch`（base `f59a09d073f16624ef1b0eed02b59fbdc0dff5d0`）、測試輸出，以及 wiki 筆記原稿。

```reverify
check: git -C ~/.claude/agent-framework status --porcelain
still-true-if: contains skills/local-ai-delegate/config/defaults.env
check: nas grep -c flint-40b-free /home/jenkins/agent-framework/skills/local-ai-delegate/config/defaults.env
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

agent-framework 沒有常駐發布授權（agent-workspace／agent-space-rumi 才有）。把治理資產的新版本推上上游、再部署到其他機器，屬於對外且不易撤回的動作，必須由使用者明確同意。/close-check-rumi 執行完使用者即關閉視窗、不會回覆，所以這一輪只能保留本機異動並備份 patch，不能發布，也不能為了讓 verify 變 OK 而清掉這 6 檔。

## 建議下一步

使用者同意發布後，依下列順序做：

1. 用 synology-git-backend 的 `sync-upload-ahead -TempWorktree -BaseCommit f59a09d073f16624ef1b0eed02b59fbdc0dff5d0` 上傳這 6 檔。只帶這 6 個路徑。
2. 依 [[reference_sgb_writecommit_after_tempworktree_needs_mergeff]] 先跑 `merge-ff`，再跑 `verify-published`。
3. 在執行端跑 `worker-ctl.sh deploy`。
4. 回本機跑 `/framework-install`，確認 `sync=OK`、`local-ai-delegate-setup: OK`。

若本機 clone 的 6 檔異動遺失，可從上面的 tarball 取出 `lad-v0.10.0.patch`，在 base `f59a09d` 上 `git apply` 還原。相關舊項：[[close-check-rumi-item-20261030-013300-a7b8-local-ai-delegate-setup-smoke-timeout-180s]]、[[close-check-rumi-item-20261029-143000-c1d1-local-ai-delegate-setup-stale-smoke-fails]]。
