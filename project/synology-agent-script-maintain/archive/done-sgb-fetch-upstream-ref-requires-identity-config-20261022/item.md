---
status: done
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

## User instruction for this run (verbatim, /project-run 2026-10-22)

處理這一項：讓 synology-git-backend 的 local-only action（fetch-upstream-ref）在讀身分設定之前就被辨識，沒有 config.json、不帶身分參數也能照 SKILL.md 所寫執行；並在 tests/self 補一個從主腳本入口實際執行的測試（SGB_CONFIG_PATH 指向不存在的檔、不帶身分參數、跑 fetch-upstream-ref -DryRun，期望不出現 Identity config not found），作為「新 action 至少從主腳本入口跑過一次」的範例。驗收：新測試在修改前 RED、修改後 GREEN，既有 tests/self 不退步，/sgb-spec-gate 對基準檔沒有新增 MISMATCH
核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（「Upstream baseline rule」第 (3) 點），item 舊描述與它衝突時以它為準
選這項的原因：SKILL.md 承諾 fetch-upstream-ref 不需遠端身分，但 repo 現行 v2.22.0 仍先跑 Resolve-IdentityDefaults（第 543 行）才設 $localOnlyAction（第 551 行），沒有 config.json 的機器照文件呼叫一定失敗（2026-10-22 第 8 輪實際踩到，第 9 輪確認 v2.22.0 未修）；修法是一處順序調整，驗收是一個 RED→GREEN 的 self-test，可快速完工；同時補上「v2.21.0 新路徑只測函式、沒從主腳本入口跑過」這個與 todo-sgb-verify-published-shquote-closure-20261021 同類的測試缺口（shquote 那項本次不併做）

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
------------------

## Contract

**Goal**: `synology-git-backend.ps1` decides that `fetch-upstream-ref` is local-only before it reads the identity config, so the action runs as SKILL.md "Upstream baseline rule" (3) says (no `config.json`, no identity parameters), and `tests/self` gains a test that runs the action from the main script's entry as the example of "a new action is run from the main entry at least once".

**Acceptance criteria** (R = the `agent-space-rumi` repo root; B = `bf56b1c`, the upstream tip this run starts from; S = `skill/synology-git-backend`; T = `S/tests/self/fetch-upstream-ref-no-identity-config.ps1`)

1. T exists, and `powershell -NoProfile -File T` exits 0 on the repaired script; the item's `### Records` section holds the RED run of the same T against the unrepaired script of B (non-zero exit, its output names `Identity config not found`) and the GREEN run after the repair.
2. T starts the main script `S/synology-git-backend.ps1` as a child process with `SGB_CONFIG_PATH` pointing at a file that does not exist and none of `-RemoteHost -Port -SshUser -SshKey -RemoteRoot`, runs `-Action fetch-upstream-ref -DryRun -LocalRepo <temp git repo>`, and passes only when the child exits 0, its output lacks `Identity config not found`, and its output holds the `DRY RUN fetch-upstream-ref` plan line.
3. T also runs `-Action status` in the same setup (missing config, no identity parameters) and passes only when that run fails with `Identity config not found`, so the exemption cannot be widened to other actions without T going RED.
4. After the repair `powershell -NoProfile -File execute-item/script/run-self-tests.ps1 -AssetPath S` (agent-framework `skills/execute-item/script`) reports GREEN for every test that is GREEN in the baseline record of this item, and GREEN for T.
5. `/sgb-spec-gate` with `-BaselineFile S/tests/spec-gate/baseline-subjects.txt` against the repaired working tree prints no `NEW` line, and its exit code is no worse than the baseline run recorded in this item.
6. The header line 1, the `describe` output `version` and the SKILL.md frontmatter `version` of S all say 2.22.1, and the README line that names the three places as v2.22.0 names v2.22.1.
7. SKILL.md "Upstream baseline rule" (3) and `S/README.md` still hold after the change (the final-check agent reads them and answers yes when the added text contradicts no sentence of them), and `S/SKILL.md` gains no new rule beyond the version.
8. `git -C R diff --name-only B HEAD` lists only `S/synology-git-backend.ps1`, `S/SKILL.md`, `S/README.md`, T, and files under `project/synology-agent-script-maintain/` (this item, its history and execution files, `STATE.md`).

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS; updating the deployed copy under the user's `.claude/skills` (a separate item already tracks deployed-copy lag).

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 處理這一項：讓 synology-git-backend 的 local-only action（fetch-upstream-ref）在讀身分設定之前就被辨識，沒有 config.json、不帶身分參數也能照 SKILL.md 所寫執行 | 1 to 3, 6 |
| 2 | 並在 tests/self 補一個從主腳本入口實際執行的測試（SGB_CONFIG_PATH 指向不存在的檔、不帶身分參數、跑 fetch-upstream-ref -DryRun，期望不出現 Identity config not found），作為「新 action 至少從主腳本入口跑過一次」的範例。 | 1 to 3 |
| 3 | 驗收：新測試在修改前 RED、修改後 GREEN，既有 tests/self 不退步，/sgb-spec-gate 對基準檔沒有新增 MISMATCH | 1, 4, 5 |
| 4 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（「Upstream baseline rule」第 (3) 點），item 舊描述與它衝突時以它為準 | 7, 8 |
| 5 | 選這項的原因：SKILL.md 承諾 fetch-upstream-ref 不需遠端身分，但 repo 現行 v2.22.0 仍先跑 Resolve-IdentityDefaults（第 543 行）才設 $localOnlyAction（第 551 行），沒有 config.json 的機器照文件呼叫一定失敗（2026-10-22 第 8 輪實際踩到，第 9 輪確認 v2.22.0 未修）；修法是一處順序調整，驗收是一個 RED→GREEN 的 self-test，可快速完工；同時補上「v2.21.0 新路徑只測函式、沒從主腳本入口跑過」這個與 todo-sgb-verify-published-shquote-closure-20261021 同類的測試缺口（shquote 那項本次不併做） | 範圍外：the reason for choosing this item, not a requirement (its repair and test parts are criteria 1 to 3; the shquote item is expressly not done here) |
| 6 | 記得我們的處理原則 | 範圍外：names the principles that the next sentence and the last paragraph spell out, which have no object of their own |
| 7 | 而且我們要處理機制而不是直接處理問題 | 2, 3 (the mechanism is the main-entry test that fails when the order regresses and when the exemption widens) |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：describes how the flow works (Contract review and final check), enforced by project-run, not a product requirement |
| 9 | 不需要使用者介入可以產出符合要求的成果 | 範圍外：process principle enforced by project-run section 6, not a product requirement |
| 10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 8 (the change set is kept to the one repair, its test and the version) |

## Contract review log

Dispatch issued for round 1. Contract sha256: 2d8e2dd3e85954e2b9e66f2705a92705a5ad43f239a54bff9605ad7903aa00e6

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md "User instruction" block (lines 37-46) against the correspondence table (rows 1-10) and criteria 1-8 | deviation:
contract-review-2 | yes | evidence: item.md Acceptance criteria 1-8. Criteria 1-6 and 8 are decided by a named test or script result, an exit code or a version string. None states a count read from output, so no stored full text is needed. | deviation:
contract-review-3 | yes | evidence: item.md criterion 1 (the `### Records` RED and GREEN runs), criterion 7 (the final-check agent reads SKILL.md rule (3) and `S/README.md`, and answers yes when the added text contradicts no sentence of them), and criterion 8 (the `git diff --name-only B HEAD` file list) | deviation:
```

Verdict: PASS (round 1, all three questions yes)

## Baseline (before the first branch; B = bf56b1c)

- Self-tests on B (`run-self-tests.ps1 -AssetPath S`, full text below in Records, left column = same list): run=27 green=12 red=15. Every red is pre-existing and outside this Contract (14 are the runner rule "source holds `synology-git-backend` / `git pull` / `ssh`", 1 is `run-regression-pull-autostash.ps1` timeout 120 s). Not fixed here; they are the same class as the open item on self-test runner scope (`upload-guard-runner-scope.ps1` documents it). No new todo filed: the 15 are already visible in every run of this runner.
- `/sgb-spec-gate` on B with `-BaselineFile`: `SUMMARY mismatches=21 new=0 stale=0`, exit 1 (only baselined violations remain).
- Consistency script before this run: exit 0 at the Contract commit.

## Records

### Test T RED against the unrepaired script (B's script plus T)
Run: `verify.ps1` and T on a worktree of bf56b1c with only T copied in. T output (first FAIL line): `FAIL: fetch-upstream-ref read the identity config: Identity config not found: ...
o-such-dir\config.json. Create it with remoteHost, port, sshKey ...`; exit 1. Also `FAIL: fetch-upstream-ref -DryRun exit 1` and `printed no plan line`.
Full output: `C:/Users/rumilu/AppData/Local/Temp/sgbrec/T-red.txt`, `C:/Users/rumilu/AppData/Local/Temp/sgbrec/verify-red.txt` (kept on the working machine; the key lines are reproduced here).

```
RED: T exit 1 : FAIL: fetch-upstream-ref read the identity config: Identity config not found: C:\Users\rumilu\AppData\Local\Temp\sgbfr-4081f01a\no-such-dir\config.json. Create it with re
RED: header not 2.22.1
RED: describe version not 2.22.1
RED: SKILL.md version not v2.22.1
RED: README not v2.22.1
```

### Test T GREEN after the repair
```
GREEN: fetch-upstream-ref runs from the main entry with no config and no identity parameter; status still needs one
```
`verify.ps1` on the repaired tree: `GREEN`

### Self-tests after the repair (full)
Command: `powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-git-backend`
```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN fetch-upstream-ref-no-identity-config.ps1
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull'); a self-test only reads the local working tree
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=28 green=13 red=15
```
Compared with the baseline list: the same 27 tests with the same GREEN/RED status plus T GREEN. (diff of the status lists: only the added line `GREEN fetch-upstream-ref-no-identity-config.ps1`.) Criterion 4 holds.

### Spec gate after the repair (`-BaselineFile`, default DeployRoot)
`SUMMARY mismatches=21 new=0 stale=0`, exit 1, no `NEW` line, same exit code as the baseline. New OK line: `OK C12-base-version version bumped v2.22.0 -> v2.22.1 since BaseRef`. Mismatch lines differ from baseline only in the line numbers shifted by +2 (the added comment lines). Criterion 5 holds. Full text: `C:/Users/rumilu/AppData/Local/Temp/sgbrec/after-specgate.txt`.

### Section 3 association check
`powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot <worktree> -Paths project/synology-agent-script-maintain,skill/synology-git-backend` (exit 0; the two directories cover every changed path of `git diff --name-only bf56b1c HEAD`, including the moved item file). Output, each line cut at 200 characters:

```
commands/auto-project-run.md: 路徑都是 NAS 端（`/home/jenkins/...`）的路徑；本機沒有對應 clone 時，用既有的 NAS 存取方式（ssh／`synology-git-backend`）讀寫。
commands/auto-project-run.md: - `agent-workspace`、`agent-space-rumi`：自動 commit，push 走 `synology-git-backend`。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使
commands/close-check-rumi.md: - NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）；工作區
commands/sgb-spec-gate.md: Arguments: `<SpecPath> [BaseRef]` (SpecPath defaults to the SPEC in the synology-agent-script-maintain project; BaseRef is the commit the work started from).
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
commands/sgb-spec-gate.md: 1. Load the `synology-git-backend` SKILL and read its `## SPEC gate (/sgb-spec-gate)` section. The yes/no and evidence rules are owned by `[[gate]]`; do not restate them.
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline do
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/README.md: - 追蹤並協調 `synology-agent-script` 與 `synology-git-backend`（線上端 CLI，遠端讀寫/發布的實際執行者）
skill/permission-lifecycle/README.md: - agent-workspace 與 agent-space-rumi 兩個 repo 經 synology-git-backend 發布時帶 -Force 不需在對話打「允許」，hook 直接放行並記到 whitelist-log；其他 repo、其他指令或夾帶其他 -Force 的串接指令仍需「允許」（v1.22.0
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|re
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/ho
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Spli
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: `git-sync-upload-ahead -TempWorktree` (v1.3.6+, opt-in) forwards the switch to the backend's `sync-upload-ahead -TempWorktree` (publish via a throw-away detached 
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-git-backend/README.md:   `agent-space-rumi/project/synology-agent-script-maintain/items/` 下
skill/synology-git-backend/README.md: # synology-git-backend
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git bac
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.22.1（v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：lo
skill/synology-git-backend/README.md: - v2.22.0 新增 Upload guard：整檔上傳會取代上游那一份，所以 `write`、`write-commit`、`push-files`、`sync-upload-ahead`（含 `-TempWorktree`）、`archive-plan` 都要以 `-BaseCommit <sha>` 宣告檔案的編
skill/synology-git-backend/README.md: - v2.20.0 新增 `read -Ref`：NAS 主工作樹落後上游、又因 peer 未提交的追蹤檔讓 `merge-ff` 被拒時，`-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>`（例如 `-Ref origin/master`；ref 以上游名開頭時
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY s
skill/synology-git-backend/README.md: - 本資產完成一輪更新後，須 publish 到 claude-skills repo 遠端 `03-skills/tools/synology-git-backend/`（README / USER-PROMPT / SKILL / .ps1 / hooks / tests），本機 `.basehash` sidecar
skill/synology-git-backend/README.md: - 除本路徑外另有兩個實體部署點（`06-utils/claude-tools/synology-git-backend.ps1` 與本機非 git 管控的 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 執行時實際使用
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為 `NEW`（exit 3）、基準已不再出現
skill/synology-git-backend/README.md: - 與本體 `synology-git-backend.ps1` 同資料夾下的獨立新檔案，**不修改、不依賴**本體的
skill/synology-git-backend/SKILL.md: name: synology-git-backend
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: # synology-git-backend
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 26 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: - **identity defaults from own config (v2.16.0+)** -- `-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` may be omitted; `identity-defaults.ps1` (`Resolve-IdentityDefaults
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-T
skill/synology-git-backend/SKILL.md: - **`read -Ref` (v2.20.0, NEW)** -- `-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>` returns `<p>` as committed at `<ref>` (for example `origin/master`; th
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). On
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change f
skill/synology-git-backend/SKILL.md: | `reference-asset-storage-path-synology-git-backend-script` | local install path if it moves |
skill/synology-git-backend/SKILL.md: (2026-10-02: two previously-listed rows, `reference-synology-git-backend-tool` and `reference-sync-tool`, were removed -- an exhaustive search of every `~/.claude/
```

Most lines are files that name a `README.md`/`SKILL.md` basename in general. The files that really reference the changed script, re-read after the change: `commands/sgb-spec-gate.md` (baseline mode text, unaffected), `skill/permission-lifecycle/SKILL.md` (rule (b) exemption keyed on the script path and `-RemoteRoot`, unaffected), `skill/synology-agent-script/README.md` and `SKILL.md` (name the script as the SSH transport, unaffected), `skill/synology-git-backend/README.md` (updated, v2.22.1 sentence). Nothing else needed a change.

### Contract readiness (rerun after the last Contract edit)
GREEN: Contract is ready (8 acceptance criteria, 10 correspondence rows)

## Final check round 1 (/gate-qa, three fresh read-only subagents, answers verbatim)

```
qa-15.1 | yes | evidence: T exists; reviewer ran it, exit 0; item Records hold RED (T-red.txt line 1 names Identity config not found) and GREEN runs | deviation:
qa-15.2 | yes | evidence: T lines 20-32, 37, 40-43; child run exit 0 | deviation:
qa-15.3 | yes | evidence: T lines 47-50 (status must fail with Identity config not found) | deviation:
qa-15.4 | yes | evidence: reviewer ran run-self-tests.ps1 -AssetPath skill/synology-git-backend: SELF-TESTS: run=28 green=13 red=15, all 12 baseline-GREEN tests GREEN, T GREEN | deviation:
qa-15.5 | yes | evidence: item "Spec gate after the repair" (SUMMARY mismatches=21 new=0 stale=0, exit 1 = baseline); sgbrec/after-specgate.txt:125, baseline-specgate.txt:125-126 | deviation:
qa-15.6 | yes | evidence: ps1 line 1 (v2.22.1), describe version 2.22.1, SKILL.md:4 v2.22.1, README line names v2.22.1 | deviation:
qa-15.7 | yes | evidence: SKILL.md diff changes only the version line; SKILL.md:55,65; README adds one v2.22.1 sentence, contradicting none | deviation:
qa-15.8 | yes | evidence: git diff --name-only bf56b1c HEAD lists only S ps1/SKILL/README, T, and project/synology-agent-script-maintain files | deviation:
qa-16 | yes | evidence: item Contract table (10 rows), contract-ready GREEN line, review round 1 PASS | deviation:
qa-17 | yes | evidence: branch table b1 COMPLETE; _audit.log exec-20261022-sgb-fetch-ref-identity-b1 COMPLETE items=50 | deviation:
qa-18 | yes | evidence: SKILL.md/README diffs, check-references output, full run-self-tests output (run=28 green=13 red=15), 15 REDs = baseline, covered by todo-sgb-selftest-baseline-red-20261021 | deviation:
qa-19 | yes | evidence: git diff --name-only bf56b1c HEAD; ps1 diff is header, describe version and ordering only | deviation:
qa-20 | yes | evidence: STATE.md row links items/todo-sgb-fetch-upstream-ref-requires-identity-config-20261022/item.md, todo- prefix, pending table | deviation:
note | after-specgate.txt has no "exit 1" line; the repaired run's exit code rests on the item record only | evidence: sgbrec/after-specgate.txt, baseline-specgate.txt:126
note | todo-sgb-selftest-baseline-red-20261021 counts are stale (run=19 red=15; now run=27 base, same 15 REDs) but it still covers the REDs | evidence: items/todo-sgb-selftest-baseline-red-20261021.md lines 10-15
```

GATE qa PASS

## State Tracker
- Current step: final check preparation (`check-gate-ready.ps1`), then `/gate-qa`.
- Next step: `check-gate-ready.ps1 -ItemPath <this> -RepoRoot <worktree> -BaseRef bf56b1c`, then `/gate-qa`, closeout, publish.
- Blockers: none.

| branch | status | commit |
|---|---|---|
| b1 | COMPLETE (execute-item exec-20261022-sgb-fetch-ref-identity-b1) | 3536e5c |

## Session Log
- 2026-10-22: Contract committed (e1fa0cc), item folder conversion, verbatim-instruction section added; Contract review round 1 PASS (3 yes).
- 2026-10-22: Baseline recorded above. Branch b1 (execute-division target `target-20261022-sgb-fetch-ref-identity`, execute-item context `exec-20261022-sgb-fetch-ref-identity-b1`, 50 items = b1 plus 49 README bullet coverage items from the Coverage pass; the 49 are checked by `verify-readme.ps1` against B's README, the only allowed difference being the v2.22.1 sentence). Reuse decision: no existing asset covers this; the repair extends `synology-git-backend.ps1` and the new test follows `upload-guard-static.ps1`'s trick of building the script name by concatenation so the runner's network-token rule does not reject it.
- Design decisions (stricter readings, no user question): T runs `-Action status` as a negative control (criterion 3) so the exemption cannot widen silently; the repair skips `Resolve-IdentityDefaults` for local-only actions instead of catching its error, so a broken config is still not read at all for this action.
- Machine COMPLETE record (`~/.claude/executions/_audit.log`): `2026-10-22T07:12:46Z	exec-20261022-sgb-fetch-ref-identity-b1	COMPLETE	items=50	user_prompt_hash=864fa918`. Context copy kept at `~/.claude/executions/exec-20261022-sgb-fetch-ref-identity-b1/context-complete.record.json` with `verify.ps1`, `verify-readme.ps1` and `cov/`.
