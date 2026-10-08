# item：【預防方向】synology-git-backend 一律以固定入口形狀呼叫（`powershell -NoProfile -File "<入口>" -Action ...`），不外加 allow rule

**優先權**：中

來源：2026-10-08 逐條處理 items/ 時，彙整 item 76、88 剩餘的「8 個高頻無 allow rule pattern」。使用者裁示原話：「包成腳本:例如 synology-git-backend 的呼叫,改走固定入口,再對腳本路徑開 rule。」，確認最小計畫後：「照這個計畫走，進治理流程」。

## 現象

`/permissions-organize` 的 `analyze` 反覆列出 8 個無 rule 的高頻 pattern，其中 6 個是 synology-git-backend 的 shell 包裝呼叫（`powershell -Command "& '<路徑>'"`、`backend="..."` 變數前綴、`BACKEND=...`、`export MSYS_NO_PATHCONV=1 ...` 前綴）。既有 allow rule `powershell -NoProfile -File *synology-git-backend.ps1*`（及 `-ExecutionPolicy Bypass` 變體）已涵蓋「直接以 `-File` 呼叫入口」的形狀，只是被呼叫端寫成包裝形狀而沒命中。v2.13.1 起 `Resolve-RemoteRoot` 已自行還原被 MSYS 弄壞的路徑，`export MSYS_NO_PATHCONV` 前綴早已不需要。

## 為什麼 agent 不能直接處理

修改 `skill/synology-git-backend/SKILL.md` 是 governed asset，需走治理流程；「不為寬泛前綴（任意 powershell -Command／任意 cd && git）開 allow rule」是安全邊界，已由使用者裁示維持。

## 預防方向

不新增腳本、不新增 rule：在 SKILL.md 明文呼叫慣例，讓未來 agent 一開始就用會命中既有 rule 的形狀。

## Contract

範圍：`skill/synology-git-backend/`（SKILL.md、README.md、USER-PROMPT.md、版本三處、tests/self）；close-check-rumi item 76、88 與本 item 的結案。

驗收條件：
1. SKILL.md 新增「呼叫慣例」段：明文以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口；明文禁止變數前綴＋`-Command "& $backend"`、`& '<路徑>'` 包裝、`export MSYS_NO_PATHCONV`／`MSYS2_ARG_CONV_EXCL` 前綴，並說明理由（既有 `-File` allow rule 以前綴比對、v2.13.1 已自動還原路徑）。
2. SKILL.md 舊句「Use the absolute path or a single `$backend` variable」與新慣例不矛盾；SKILL.md 全英文、不含寫死的使用者路徑。
3. 不新增任何 allow rule（settings.json 不動）。
4. 版本 v2.17.0 → v2.17.1，ps1 標頭、`describe` 的 version、SKILL.md frontmatter 三處一致；README 版本 bullet 同步；USER-PROMPT.md 附加使用者原話；舊自測 `synology-git-backend-pull-autostash-v2170.ps1` 的版本斷言放寬為 `v2.17.x`，不破壞其他斷言。
5. `tests/check-asset-shape.tests.ps1` 與 `tests/self/*` 全部 PASS（含一支新的 call-convention 自測）。
6. item 76、88 與本 item 封存到 archive/，STATE.md 列附 evidence 與「剩餘未決：PreToolUse 執行記錄 hook 未註冊，analyze 資料停在 2026-09-30」；`check-state-items-consistency.ps1 -ProjectPath project/close-check-rumi` rc=0。

## Plan

Tier 1（改 governed SKILL.md）。單一 branch：NAS 樹以 python 精確字串替換改 SKILL.md／README.md／ps1 版本字串，append USER-PROMPT，放寬舊自測並新增 call-convention 自測；把資產目錄複製到本機暫存跑 PowerShell 測試（NAS 無 pwsh）；publish；QA 以 qa-coverage-verifier 對照 Contract；封存。

## State Tracker

- 目前階段：Contract/Plan 已寫
- 下一步：Execute
