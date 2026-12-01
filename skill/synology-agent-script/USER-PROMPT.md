## 使用者原話（2026-10-29 /project-run，逐字）

```
處理這一項：讓 synology-agent-script 的 git-sync-upload-ahead 發布本機 commit 時，NAS 主工作樹落後上游（MAIN TREE LAGS UPSTREAM）或本機 clone 分岔都能用現有 backend 動作（fetch-upstream-ref、merge-ff、sync-upload-ahead、verify-published）一次走完並在結尾把本機對齊到已發布的 sha、head_sha 回報新 tip，不再把本機對齊到落後的 NAS origin；文末「2026-10-28 合併」段併入的 4 項（diverged-clone 序列、agent-framework 側分支、governed-asset 收尾 1–3、本機 framework commit 發布鏈）一起驗收
核心運作文件：Synology-git-backend-SPEC.md（§2.1 不另做平行 wrapper、§2.4 不重設或丟棄他人變更、§3 VERIFY、§4 動作表）與同目錄 TARGET.md，item 舊描述與它衝突時以它為準（只在 synology-agent-script 串接既有 backend 動作，不新增 backend 平行流程；遇到 peer 的未提交檔照 §2.4 停下回報）
選這項的原因：它是發布流程的機制 item，併入 4 項；2026-10-28 發布本專案時實際撞到 MAIN TREE LAGS，只能手動 merge-ff、合併上游再重試，每次發布都可能遇到；修法只需串接既有 backend 動作，驗證可用 verify-published 與 head_sha 比對
本地佇列已於 2026-10-29 撤下（task 已取消），不需要再跑 /local-item --handoff

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
遇到缺口先自己走現成的工具，不把工作轉給使用者
------------------
```

------------------
wrapper 的分支同步 action 現在就補

------------------
好，第 2、3 項現在就補

------------------
現在有很多分支，依照 simply-check 的方向，也是要讓他收斂

------------------
腳本放 synology-agent-script，只列出與搬移後壓縮，不直接刪。

## 2026-11-20

> 你下面說的這些問題都沒有記錄到表格上
> 你這樣之後想要改進就查不到資料找不到原因
>
> 先跟我說為什麼沒有記錄
> 怎麼改善可以讓下一次會有記錄
> 提案要先通過 simply-check 再給我

> 這些 git 操作問題也都沒有在表格上面

> 預檢失敗或對齊失敗 都是失敗
> 不要用 NOTE 粉飾太平

## 2026-12-01

> (item todo-gitbash-python3-shim-pythonhome-20261102, verbatim)
>
> ## 現象
>
> 這台 PC 的 git-bash 裡 `python3`／`python` 不能直接用（Windows Store alias 或找不到 stdlib）。2026-11-02 session 每次跑 framework／agent-space-rumi 的 Python 腳本（`archive_item.py`、`check_state_items_consistency.py`、local-queue 的 `cut-task.py` 等）都要先手動組這段：
>
> ```
> P=/c/tmp/lq1102/py; export PYTHONHOME=$(cygpath -m /c/Users/User/AppData/Local/Programs/Python/Python313) PATH="$P:$PATH" PYTHONUTF8=1 MSYS_NO_PATHCONV=1
> ```
>
> 其中 `/c/tmp/lq1102/py` 是臨時做的 `python3` shim 目錄；腳本路徑還必須寫成 `C:/tmp/...`（寫 `/c/tmp/...` 在 `MSYS_NO_PATHCONV=1` 下變成 `C:\c\tmp` 找不到檔），並加 `</dev/null`。
>
> ## 建議下一步
>
> 做成固定入口（例如 `synology-agent-script` 的一個 action 或 `~/.claude` 下的 `py3` wrapper），自動找 Python313、設 PYTHONHOME／PYTHONUTF8，轉換 `/c/...` 腳本路徑後執行；是否動手、放哪個 asset，由使用者另行裁示（本項只記錄這個固定動作存在）。
>
> ## 執行指示
>
> （2026-11-27，/auto-project-run review-7）
>
> # 第 1 段：git-bash 有可用的 python3，不必每次手接 shim 與 PYTHONHOME
>
> - 目標：git-bash 有可用的 python3，不必每次手接 shim 與 PYTHONHOME。
> - 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
> - 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
> - 做法：在 synology-agent-script 提供固定的 shim 安裝或呼叫方式（含 PYTHONHOME），裝好後用 `python3 -c` 驗證；補測試並更新 SKILL。
> - 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
> - 已裁決：
>   - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」。

## 2026-12-01

> (item todo-gitfix-final-check-four-repo-summary-action-20261110, verbatim)
>
> # git-fix 完成前的四 repo 機械核對要一個 action 一次輸出
>
> ## 現象
>
> /close-check-rumi 步驟 3～5 結束前，git-fix Completion 第 3 點要求對四個 repo 各自引用 `git status --porcelain`、`git rev-parse HEAD`、`nas-rev-sync`、`git-sync-branches`（branch_count／missing_count／mismatch_count）。2026-11-10 這一輪是手動逐 repo 呼叫 3～4 支指令（共約 16 次），輸出再人工比對 HEAD 是否相等。每輪收尾都重複同一組呼叫，不需要 LLM 判斷。
>
> reverify:
> manual: 無法機械重驗（需有人確認 synology-agent-script 是否已有彙總四 repo 的 action）
>
> ## 為什麼 agent 不能直接處理
>
> 新增 action 屬 synology-agent-script 腳本本體的改動（治理資產，走 /asset-set + /execute-division），收尾中不能直接改。
>
> ## 建議下一步
>
> 在 synology-agent-script 加 `git-fix-final-check` action：輸入四個 repo 名稱，逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、dirty 數、`git-sync-branches` 的三個計數，任一不一致時 exit 1 並列出該 repo。
>
> ## 再次出現
>
> - 2026-11-23（/git-fix 分支收斂 session）：最終核對又手動逐 repo 跑 porcelain／rev-parse／nas-rev-sync／git-sync-branches 共約 16 次；其中一次因同一 shell 設了 `MSYS_NO_PATHCONV=1`，`git -C /c/...` 全部失敗、需重跑，action 化可一併避開。
