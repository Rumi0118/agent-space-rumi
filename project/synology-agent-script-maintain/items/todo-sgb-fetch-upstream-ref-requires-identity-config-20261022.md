---
status: todo
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 8 輪（盤點時呼叫 fetch-upstream-ref）
---

# backend v2.21.0 `fetch-upstream-ref` 文件說不需要遠端身分，但本機沒有 config.json 時直接失敗

## 觀察到的現象

- 2026-10-22 在沒有 `%APPDATA%\synology-git-backend\config.json` 的機器上，照 SKILL.md 寫法呼叫 `powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action fetch-upstream-ref -LocalRepo "<home>\.claude\agent-space-rumi" -BranchName master`，失敗：`Identity config not found: …\config.json. Create it with remoteHost, port, sshKey …, or pass -RemoteHost -Port -SshKey explicitly.`
- 加上 `-RemoteHost -Port -SshUser -SshKey` 後成功（`OK fetch-upstream-ref: refs/sgb/upstream/origin/master -> 7abfcbb`）。
- SKILL.md「Upstream baseline rule (v2.21.0, NEW)」(3) 與腳本第 9、542 行都寫這個 action 是 local-only、`no remote identity`。

## 原因（讀碼，部署副本與 repo `7abfcbb` 內容相同）

`synology-git-backend.ps1` 第 534 行 `Resolve-IdentityDefaults` 對所有 action 都先執行，config 不存在且有未帶的身分參數就丟錯；第 542–543 行才設 `$localOnlyAction` 並填假身分。豁免放在補預設值之後，所以從來沒有生效。

## 機制缺口

- 測試沒有「沒有 config.json、不帶身分參數」的 `fetch-upstream-ref` 案例；`tests/self/upstream-baseline-*.ps1` 只測 `upstream-baseline.ps1` 的函式，沒有走主腳本的參數處理流程。
- 與 [[todo-sgb-verify-published-shquote-closure-20261021]] 同類：v2.21.0 的新路徑只測了函式，沒有從主腳本入口實際跑過一次。

## 讓問題不再出現的方向

- 把 local-only 判斷移到 `Resolve-IdentityDefaults` 之前（local-only action 不讀 config）。
- 補一個 self-test：`SGB_CONFIG_PATH` 指向不存在的檔、不帶身分參數，從主腳本入口跑 `fetch-upstream-ref -DryRun`，期望不出現 `Identity config not found`。
- 檢討 v2.21.0 新 action 是否都有「從主腳本入口跑一次」的測試（與 shquote 項一起看）。

## 追加（2026-10-22，/auto-project-run 第 9 輪）

- repo 已升到 v2.22.0（`0bcda2f`，upload guard），順序問題仍在：`Resolve-IdentityDefaults` 在第 543 行、`$localOnlyAction` 在第 551–552 行（上方第 534／542 行是 v2.21.0 的行號）。修的時候以 repo 現行版本為準。
- 本機部署副本仍是 v2.21.0（`~/.claude/skills/synology-git-backend/SKILL.md` 第 4 行），repo 已是 v2.22.0；部署副本落後屬 [[todo-sgb-wrapper-docs-old-copy-sentence-20261022]] 一類，本項不處理。
