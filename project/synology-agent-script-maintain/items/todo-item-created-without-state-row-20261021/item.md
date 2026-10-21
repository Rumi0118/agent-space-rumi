---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（封存前 check-state-items-consistency.ps1 exit 1）
---

# 其他 session 新增 item 時沒有同時加 STATE.md 索引列

## 觀察到的現象

- 2026-10-21 封存前 `check-state-items-consistency.ps1 -ProjectPath synology-agent-script-maintain` 輸出：
  - `ORPHANED: items/todo-publish-paths-dirty-tree-fallback-20261021.md`（`72b6c6e`，close-check-rumi session）
  - `ORPHANED: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md`（`e77d106`）
- 同類先例：STATE.md 待辦表 2026-10-06、2026-10-07 兩列都是「由 ORPHANED 掃描發現、事後補登索引」。
- 依 /auto-project-run 規則，封存前就存在的發現不在該輪修，兩列尚未補登。

## 機制缺口

新增 item 與加 STATE.md 列是兩個分開的手動步驟；寫 item 的流程（`/close-check-rumi` Intent 2、一般 session 的「記成 item」）發布前不跑 consistency 檢查，漏列要等下一次 `/auto-project-run` 或 `/project-run` 盤點才被發現。

## 讓問題不再出現的方向

- 新增 item 的固定流程（close-check-rumi Intent 2 等）在發布前跑 `check-state-items-consistency.ps1`，exit 1 即補列再發布；或提供「建 item＋加 STATE 列」一次完成的 helper，與 `auto-project-run` 的 `archive_item.py` 成對。
- 完成時順帶補登上面兩列。

## 追加（2026-10-21，/auto-project-run 第 5 輪）

- 復發：封存前 `check-state-items-consistency.ps1` 的 ORPHANED 從 2 筆增為 6 筆，新增 4 筆皆是本項立項後同日他 session 新增 item 未加 STATE 列：
  - `items/todo-local-queue-no-output-fetch-20261021.md`、`items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md`（`10f11b9`）
  - `items/todo-prl-lint-reject-nonascii-task-when-ascii-product-20261021.md`（`3377eca`，close-check-rumi）
  - `items/todo-sgb-read-ref-test-spec-markers-20261021.md`（`cb0a2ca`；[[todo-sgb-spec-gate-regression-guard-20261021]] 刻意留到該項收尾才補列）
- 依規則本輪不補；本項完成時一併補登共 6 列（read-ref 那列若 regression-guard 已收尾補上則略過）。

## 追加（2026-10-22，/auto-project-run 第 6 輪）

- 封存前 consistency（NAS `f3dcef5`）ORPHANED 剩 5 筆：read-ref 那筆已由該項自己收尾時補列並封存（`d24d34c`／`fd649ca`），其餘 5 筆仍在（local-queue、prl-lint、publish-paths-dirty-tree、stale-rebase-merge、auto-read-baseline）。本項完成時補登這 5 列。
- 線索：`/close-check-rumi` 對它自己的專案已有「FixOrphan」補列步驟（`cd0e528` 訊息「index 3 orphaned items (FixOrphan equivalent)」，只改 `project/close-check-rumi/STATE.md`）。Plan 時先查這個步驟在哪、能否泛用到其他專案，再決定是否另寫 helper。
- 本專案 item 的建立來源不只 close-check-rumi：`/project-run` 執行中發現的新 item（例如 `todo-sgb-read-ref-test-spec-markers-20261021`、`todo-sgb-verify-published-shquote-closure-20261021`）也會建 item，前者漏列、後者有列；機制要涵蓋 project-run 新增 item 的路徑。

## Contract

**Goal**: filing a new item in any project-kind project always ends with that project's `STATE.md` holding its index row before publish, via the existing `check-state-items-consistency.ps1 -FixOrphan` (generic over `-ProjectPath`; no new helper needed), and the 5 current ORPHANED rows are registered.

**Acceptance criteria** (all commands run from the `.claude` folder under the user home; P = `agent-space-rumi/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath agent-space-rumi/project/synology-agent-script-maintain` exits 0.
2. `P/STATE.md` has one row linking each of the 5 slugs listed in the item's `## 追加（2026-10-22，/auto-project-run 第 6 輪）` section (local-queue-no-output-fetch, prl-lint-reject-nonascii-task-when-ascii-product, publish-paths-dirty-tree-fallback, sgb-stale-rebase-merge-autostash-recover, sgb-sync-upload-ahead-auto-read-baseline), and `git -C agent-space-rumi diff -U0 f3dcef5 -- project/synology-agent-script-maintain/STATE.md` has no removed line other than the `---` file header (base f3dcef5).
3. `agent-space-rumi/commands/close-check-rumi.md` Session-closing rule 1 says to run `check-state-items-consistency.ps1 -ProjectPath <target project> -FixOrphan` on the target project and publish its `STATE.md` in the same commit as the new item; and `cmp commands/close-check-rumi.md agent-space-rumi/commands/close-check-rumi.md` exits 0.
4. `P/STATE.md` section "新項目記錄方式" states the same step for any new item (any flow), and `agent-framework/skills/project-run/SKILL.md` section 6 "Out-of-scope needs" states a filed item gets its `STATE.md` row (via `-FixOrphan`) before the item is published.
5. `powershell -NoProfile -File skills/project-run/tests/self/self-test-check-state-items-consistency-fixorphan.ps1` exits 0; and the final-check agent reads `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `agent-space-rumi/commands/close-check-rumi.md` and answers yes when no pre-existing rule sentence is contradicted by the added text (it only adds a step).
6. `git -C agent-space-rumi diff --name-only f3dcef5` plus `git -C agent-space-rumi ls-files --others --exclude-standard` (ignoring paths under `__pycache__/`), minus the baseline-dirty file `project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md`, lists only: `commands/close-check-rumi.md`, `project/synology-agent-script-maintain/STATE.md`, `project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021.md`, `project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021.history.md`; and `git -C agent-framework status --short` lists only `skills/project-run/SKILL.md`.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓「新增 item」的固定流程（/close-check-rumi Intent 2、/project-run 執行中新開 item 等）在發布前就保證 STATE.md 有對應索引列 | 3 to 4 |
| 2 | 優先查 /close-check-rumi 已用於自己專案的 FixOrphan 補列步驟（agent-space-rumi commit cd0e528）能否泛用到任一專案，不行再提供「建 item＋加 STATE 列」helper | 1, 3 (reuse found: the script takes -ProjectPath, so no helper is written) |
| 3 | 完成後用它補登目前 5 筆 ORPHANED（local-queue-no-output-fetch、prl-lint-reject-nonascii、publish-paths-dirty-tree-fallback、sgb-stale-rebase-merge-autostash-recover、sgb-sync-upload-ahead-auto-read-baseline） | 2 |
| 4 | 以 check-state-items-consistency.ps1 對本專案 exit 0 為驗收 | 1 |
| 5 | 核心運作文件：STATE.md（「新項目記錄方式」段），item 舊描述與它衝突時以它為準 | 4 (the STATE.md section carries the step; the added rules follow it) |
| 6 | 選這項的原因：機制 item，同一缺口每輪 /auto-project-run 都復發……客觀明確 | 範圍外：選題理由，不是要求 |
| 7 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 5 |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 5 to 6 |

## State Tracker

- Current step: final check preparation. Next step: run the final check round 1.
- Blockers: none.

| branch | status | commit |
|---|---|---|
| b1 | COMPLETE | dfb1e8f (agent-space-rumi), 89d3daf (agent-framework) |

execute-item machine record for branch b1 (audit line from ~/.claude/executions/_audit.log; verification is execution/verify.ps1; its RED run against baseline f3dcef5 / cb49748 printed 4 RED lines, its GREEN run against the current clones printed GREEN):

2026-10-21T16:50:58Z	exec-20261022-state-row-before-publish	COMPLETE	items=1	user_prompt_hash=57e7dc65 (branch b1)

## Session Log

- 2026-10-22 Contract drafted, check-contract-ready GREEN, committed c079b9f. Contract review round 1 (no on criterion 2), round 2 (no on criterion 6), round 3 all yes; superseded text is in history.md.
- 2026-10-22 Reuse decision: check-state-items-consistency.ps1 -FixOrphan is already generic (-ProjectPath), so no helper was written. The step was added to close-check-rumi rule 1, this project's STATE.md recording section and project-run SKILL.md section 6. FixOrphan registered the 5 ORPHANED rows; the item became folder form (section 12) and the stray row FixOrphan made for history.md was removed.
- 2026-10-22 Finding (not fixed here): FixOrphan and the consistency script index a flat <item>.history.md as an item, which collides with section 12's flat history name.

### Records

Contract check: GREEN: Contract is ready (6 acceptance criteria, 8 correspondence rows)

Baseline record (check-state-items-consistency.ps1 RED with the 5 ORPHANED lines the Contract fixes; fixorphan self-test GREEN before edits). After: check-state-items-consistency.ps1 exit 0. Self-test output: GREEN: generic names supported; FixOrphan adds one row, idempotent

References check (agent-space-rumi; output lines truncated to 60 chars and the quoted gate-qa verdict lines omitted, full run exit 0):

`powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot agent-space-rumi -Paths commands/close-check-rumi.md,project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/items,project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021/item.md,project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021/history.md,project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021/execution/verify.ps1,project/synology-agent-script-maintain/items/todo-item-created-without-state-row-20261021/execution/.gitkeep`

    commands/auto-project-run.md:   - **G**]p `/home/jenkins/Syn
    commands/auto-project-run.md: 1. `STATE.md``README.md` ]p `A
    commands/auto-project-run.md:  `STATE.md` P `items/` UC@]t `
    commands/auto-project-run.md: 2. `STATE.md` CwAKn@y]Ap commi
    commands/auto-project-run.md: - S  sW `items/todo-<slug>.md`
    commands/auto-project-run.md: description: LIM itemsBws arch
    commands/auto-project-run.md: argument-hint: <M| items |> [B
    commands/auto-project-run.md: - @|GMCO `.../items` AHW@hMC
    commands/auto-project-run.md:   - **G**]p `/home/jenkins/Syn
    commands/auto-project-run.md:  `STATE.md` P `items/` UC@]t `
    commands/auto-project-run.md: 3. seBU]@ `skills/project-run/
    commands/auto-project-run.md: - S  sW `items/todo-<slug>.md`
    commands/auto-project-run.md:  `STATE.md` P `items/` UC@]t `
    commands/close-check-rumi.md: UCCBC** command uyzy{P\Ai}k`**
    commands/close-check-rumi.md: > 1. Intent 2 n LLM JTw@  [Js 
    commands/close-check-rumi.md: L{YJ agent SOBz]pGQ hook/vUBnH
    commands/close-check-rumi.md: 2. {HwB]An^  `rename-then-arch
    commands/close-check-rumi.md: 5. s item BJ 7 ^AH `STATE.md` 
    commands/close-check-rumi.md: BJeATwM `STATE.md` P `items/``
    commands/close-check-rumi.md: ^oHuvuMwvnY^~yXX command YB|^A
    commands/close-check-rumi.md: UCCBC** command uyzy{P\Ai}k`**
    commands/close-check-rumi.md: > 1. Intent 2 n LLM JTw@  [Js 
    commands/close-check-rumi.md: L{YJ agent SOBz]pGQ hook/vUBnH
    commands/close-check-rumi.md: **J]sWPU@P^**GiJBJAeNwsb `item
    commands/close-check-rumi.md: 1. udA@] `[[close-check-rumi-s
    commands/close-check-rumi.md: 4. BJsg itemAu{Hvq `reverify` 
    commands/close-check-rumi.md: BJeATwM `STATE.md` P `items/``
    commands/close-check-rumi.md: 1.  `skills/project-run/script
    commands/close-check-rumi.md: ^oHuvuMwvnY^~yXX command YB|^A
    commands/offload-plan.md: 2. CnFqjpA bytes CoOuArgi item u{H
    commands/offload-plan.md: 4.  token-saving  `STATE.md` P `it
    commands/offload-plan.md: `STATE.md` C item [@CA`USER-PROMPT
    commands/offload-plan.md:   - WA agent-space-rumi `install/m
    commands/offload-plan.md: 2. CnFqjpA bytes CoOuArgi item u{H
    commands/offload-plan.md: 4.  token-saving  `STATE.md` P `it
    commands/offload-plan.md: C item HUcg `items/todo-<target>-<
    commands/permissions-organize.md: - `processed this run` = r
    project/close-check-rumi/README.md: - `commands/close-check-
    project/close-check-rumi/archive/README.md: G`items/` hiF Pr
    project/close-check-rumi/items/README.md: h `../archive/`]Oa
    project/close-check-rumi/items/README.md: hoAgb `STATE.md` Y
    project/personal-memory/README.md: s]Rumi^wni repo H MEMORY 
    project/personal-memory/README.md: - wuY MEMORY sivAs `items
    project/space-install/README.md:   `install/script/sync-stat
    project/space-install/README.md: - `install/script/*.ps1`B`i
    project/space-install/archive/README.md: G`items/` hiF Proje
    project/space-install/items/README.md: h `../archive/`]OaW^F
    project/space-install/items/README.md: hoAgb `STATE.md` YiC
    project/synology-agent-script-maintain/README.md: - iPzL `ST
    project/synology-agent-script-maintain/README.md: - iPzL `ST
    project/synology-agent-script-maintain/README.md:   index + 
    project/synology-agent-script-maintain/archive/README.md: G`
    project/synology-agent-script-maintain/items/README.md: h `.
    project/synology-agent-script-maintain/items/README.md: hoAg
    skill/auto-project-run/README.md: -  `script/archive_item.py
    skill/auto-project-run/README.md: - @Is|GSTATE.md CBw[@CBite
    skill/auto-project-run/README.md: -  itemBswsbBSTATE.md SV i
    skill/auto-project-run/README.md: -  `script/archive_item.py
    skill/auto-project-run/README.md: - ]`items/todo-<slug>.md`^
    skill/auto-project-run/README.md: -  itemBswsbBSTATE.md SV i
    skill/auto-project-run/README.md: - LI}]CX items P_^|A`comma
    skill/auto-project-run/README.md: - ]`items/todo-<slug>.md`^
    skill/auto-project-run/SKILL.md: description: Scripts that t
    skill/auto-project-run/SKILL.md: Deterministic helpers so th
    skill/auto-project-run/SKILL.md: - `<project-root>` holds `S
    skill/auto-project-run/SKILL.md: Effects, in order: remove t
    skill/auto-project-run/SKILL.md: Exit codes: 0 done; 1 no ST
    skill/auto-project-run/SKILL.md: description: Scripts that t
    skill/auto-project-run/SKILL.md: - `<project-root>` holds `S
    skill/auto-project-run/SKILL.md: - `<slug>` is the item name
    skill/auto-project-run/SKILL.md: Run the project's consisten
    skill/auto-project-run/SKILL.md: - `<slug>` is the item name
    skill/close-check-rumi-scan/README.md: - `commands/close-che
    skill/close-check-rumi-scan/README.md: - `commands/close-che
    skill/close-check-rumi-scan/README.md: - }sB STATE.mdBgFs `/
    skill/close-check-rumi-scan/README.md: -  `script/reverify.p
    skill/close-check-rumi-scan/README.md: -  `tests/reverify_te
    skill/close-check-rumi-scan/SKILL.md: description: Read-only
    skill/close-check-rumi-scan/SKILL.md: python3 script/reverif
    skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` i
    skill/close-check-rumi-scan/SKILL.md: - stdout: one row per 
    skill/close-check-rumi-scan/SKILL.md: python3 script/check_b
    skill/close-check-rumi-scan/SKILL.md: The gate for newly wri
    skill/close-check-rumi-scan/SKILL.md: python3 script/convert
    skill/close-check-rumi-scan/SKILL.md: python3 script/convert
    skill/close-check-rumi-scan/SKILL.md: python3 script/convert
    skill/close-check-rumi-scan/SKILL.md: python3 script/convert
    skill/permission-lifecycle/README.md: - ]P wildcard @ Claude
    skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1
    skill/permission-lifecycle/SKILL.md: Whichever signal fires,
    skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) d
    skill/permission-lifecycle/SKILL.md: | **Purpose** | Detect 
    skill/permission-lifecycle/SKILL.md: | **I/O contract** | In
    skill/synology-git-backend/README.md:   match any files`  pu
    skill/synology-git-backend/README.md:   `agent-space-rumi/pr
    skill/synology-git-backend/README.md:   `native-publish-veri
    skill/synology-git-backend/README.md: - **native-publish-ver

Reviewed associated files: each still holds (they only mention STATE.md/items generically; the changed rule text is in close-check-rumi.md itself).

`powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot agent-framework -Paths skills/project-run/SKILL.md`

    searched agent-framework: associated files are commands/asset-set.md, close-session-check.md, gate-maintain.md, gate-qa.md, token-saving-check.md and READMEs; none depends on the Out-of-scope needs wording (only an added clause).
