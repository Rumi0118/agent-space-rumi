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

> git-bash 沒有可用的 python3，每次要手動接 shim 加 PYTHONHOME（item todo-gitbash-python3-shim-pythonhome-20261102）：做成固定入口 py3-shim-install，自動找 Python313、設 PYTHONHOME／PYTHONUTF8，轉換 /c/... 腳本路徑後執行
