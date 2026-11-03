# 32 個已三層同步的分支仍有 authored commit 內容不在 master，且都和 master 後來的修改衝突

## 現象

- 2026-11-03 `/close-check-rumi` 步驟 3（`/git-fix` v0.4.4 Part A 第 9 步）：四個 repo 三層分支數一致（agent-framework 17／agent-knowledge 1／agent-workspace 27／agent-space-rumi 55，缺漏 0、SHA 不一致 0）。但 agent-framework 5 個、agent-workspace 14 個、agent-space-rumi 13 個分支，`git cherry master <branch>` 有非 `backup:`／`sync:` 開頭的 commit。
- `git merge-tree --write-tree master <branch>` 對這 32 個分支全部回報衝突：master 之後又改過相同的行。
- 用 `skill/git-fix/script/branch-absorb.py <clone>` 量每個 commit 新增的行，有多少已逐字出現在 master 同一檔裡。結果如下（100% 的分支已省略；gone-files 是 master 已不存在的檔案）：
  - 多數分支在 94–99%：內容大多已由後續 commit 重新落地，剩下的多半是之後被改寫的行。
  - 偏低的分支要逐一判斷：agent-framework `backup/pre-sync-20261102-110252`（2%）、`backup/pre-sync-20261008-163146`（22%）、`_sync-asset-archive-9dd15a5`（67%，含一個 Revert）；agent-workspace `backup/pre-sync-20261015-110310`（0%，10 行中 14 個檔已不存在）、`backup/pre-sync-20261102-110252`（74%）、`backup/pre-sync-20261103-013500`（78%）；agent-space-rumi `backup/pre-rebase-20261102-031132`（50%）、`backup/pre-sync-20261021-175919`（76%）。
  - agent-space-rumi `backup/pre-sync-20261103-094914`（0%）已由 [[close-check-rumi-item-20261103-095500-b7e1-git-fix-backup-pre-sync-20261103-094914-local-space-clone]] 追蹤。

```text
=== /c/Users/rumilu/.claude/agent-framework
 67% _sync-asset-archive-9dd15a5 lines=123/183 gone-files=0
      805a48af 54/108 project-systematize v0.2.1: archive closeout is rename-then-
      f9fa2fec 0/4 Revert "project-systematize v0.2.1: archive closeout is rena
      a9aecd35 69/71 project-systematize v0.2.1: archive closeout is rename-then-
 22% backup/pre-sync-20261008-163146 lines=2/9 gone-files=0
      5e94bb43 2/9 framework-lifecycle: register asset-set command in manifest;
 98% backup/pre-sync-20261030-111741 lines=169/171 gone-files=0
      f13ac1cb 143/145 asset-set tests/self: 修復既有失敗（路徑、repo 外讀取、遠端斷言、過期斷言），升版 v0.28
  2% backup/pre-sync-20261102-110252 lines=1/37 gone-files=1
      26e42f21 0/16 local-queue v0.8.4: match item keys ignoring surrounding whi
      af4b1bea 1/21 WIP delegate.sh: fm/dflt via bash builtins (backup, unpublis
 96% pr-range-evidence lines=200/207 gone-files=1
      11e3489c 188/192 project-run: accept 'to' in pointer ranges, flag unpinned ou
      f501dff8 12/15 project-run v3.5.1: README bullet, USER-PROMPT, cov-project-
=== /c/ClaudeCode/agent-workspace
 85% backup-pre-sync-20261015 lines=97/114 gone-files=3
      72cf7328 97/113 background-git-pull-usage-readme: item folder conversion, pr
      8bf963bc 0/1 background-git-pull-usage-readme: fix STATE.md link target a
  0% backup/pre-sync-20261015-110310 lines=0/10 gone-files=14
      23a6d21f 0/1 framework-commands-stale-bgp-ref: STATE link to folder item
      50bb0cf6 0/6 claude-fail-count: language-not-chinese 第 20 則 (2026-10-10)
      0989e61c 0/1 contract: archive-shape-gap revision 3, folder conversion, S
      c514522c 0/1 agent-workspace-maintain: save current status of both paused
      470aa483 0/1 project-running-maintain: record todo contract-scope-creep-b
 99% backup/pre-sync-20261028-062745 lines=2588/2603 gone-files=22
      7bb4e58d 2588/2603 asset-maintenance: /auto-project-run 2026-10-28 archive 13, 
 79% backup/pre-sync-20261028-075640 lines=87/109 gone-files=3
      2cb727b0 0/1 asset-maintenance: convert state-index-link-format item to f
      cd2f89ff 87/108 asset-maintenance: STATE index rows to markdown links; follo
 99% backup/pre-sync-20261028-081556 lines=112/113 gone-files=0
      51bf2ed8 112/113 asset-maintenance 2026-10-28 auto-project-run round 2: merge
 99% backup/pre-sync-20261028-100453 lines=121/122 gone-files=1
      b6cf8115 121/122 asset-maintenance: merge README scope-line item into stale-r
 99% backup/pre-sync-20261029-015806 lines=1009/1019 gone-files=20
      e165115a 1009/1019 asset-maintenance: /auto-project-run round 5 queue collect, 
 97% backup/pre-sync-20261029-231500 lines=2054/2104 gone-files=5
      e38909f9 2054/2104 agent-workspace-maintain: review-4 split tasks for 16 items 
 94% backup/pre-sync-20261029-apr lines=56/59 gone-files=5
      41f465a0 56/59 agent-workspace-maintain: /auto-project-run review 2026-10-2
 74% backup/pre-sync-20261102-110252 lines=66/89 gone-files=23
      c0edbda1 14/18 asset-maintenance: collect c4-r3 local task result
      9ba18acb 0/1 asset-maintenance: convert synocam item to folder
      b03da77b 0/6 asset-maintenance: synocam item gate qa round 1 FAIL (qa-18)
      f1aaab42 3/8 asset-maintenance: convert asset-set selftests item to folde
      32354868 20/22 asset-maintenance: asset-set selftests 分診項 DONE（gate-qa PASS
      e563daf5 0/1 asset-maintenance: convert execute-check reference item to f
      7a2ee34f 29/33 execute-check reference item: gate-qa PASS, closeout, gate n
 78% backup/pre-sync-20261103-013500 lines=1037/1317 gone-files=163
      168a92ed 1037/1317 rescue: uncommitted WIP in NAS main tree (asset-maintenance 
 98% trash/20261102-ts-review-pub lines=1910/1943 gone-files=2
      b2e56ded 1909/1942 token-saving: /auto-project-run review 2026-10-31～11-01 (arc
=== /c/Users/rumilu/.claude/agent-space-rumi
 86% backup-sgb-read-ref-run-20261021 lines=26/30 gone-files=9
      c92393c7 3/4 sgb read-ref test: add SPEC section 8 markers, shrink gate b
      b123939f 0/1 sgb read-ref markers run: record publish, COMPLETE line, fil
      e2e93bfb 23/25 sgb read-ref markers run: closeout STATE row and closeout re
 99% backup/pre-align-20261103 lines=406/407 gone-files=8
      4e5218f6 0/1 item: convert sgb reclaim-uploads item to folder
 89% backup/pre-item51-option3-reset-20261004-121135 lines=2128/2370 gone-files=18
      f931f4b5 0/2 synology-agent-script-maintain: 新增待辦 - close-check-rumi 步驟2機
      2f0fce6a 1052/1098 sync-script mechanization: git-sync-status classifier, local
      2b84b5ce 483/514 sync-script mechanization: local-ahead upload glue (git-sync
      8dd036f0 5/16 sync-script mechanization: docs and version sync (final bran
      e9cbb5ba 2/8 Fix stale synology-git-backend README.md facts after Branch 
      1811d0a3 0/17 Record execution results in close-check-rumi sync-script ite
      47c02f24 2/8 synology-agent-script-maintain: 新增待辦 - git-sync-status 系列動作缺
      416b4478 461/562 Land synology-git-backend v2.12.0 + synology-agent-script v1
      45d6772b 123/132 fix(synology-agent-script): add NAS_UNREACHABLE classificati
      310bc50e 0/13 Preserve concurrent peer-session close-check-rumi findings b
 99% backup/pre-rebase-20261029-1400 lines=224/226 gone-files=1
      96204e67 224/226 close-check-rumi: 2026-10-29 收尾——MEMORY 計畫表、封存 3004、新增待辦 9e4
 50% backup/pre-rebase-20261102-031132 lines=1/2 gone-files=0
      d3420a43 1/2 close-check-rumi step2: 10202-DT-005 snapshot refresh 2026-1
 76% backup/pre-sync-20261021-175919 lines=291/382 gone-files=2
      aa383b03 228/314 sgb spec-gate: baseline mode (SUBJECT/NEW/STALE) + committed
      7ddb2867 57/60 sgb spec-gate: enforce baseline via tests/self + docs (b2)
      f011d584 6/8 sgb spec-gate: merge b2 docs onto origin v2.20.0, file read-
 86% backup/pre-sync-20261022-close-check lines=45/52 gone-files=5
      6f68dcee 45/50 Add /memory-consolidate command
      965f0cb1 0/2 Add memory-consolidate project
 88% backup/pre-sync-20261023-1 lines=163/184 gone-files=2
      9ba60447 163/184 count-header item: close out (gate qa PASS round 3), archive
 98% backup/pre-sync-20261027-1730 lines=125/127 gone-files=0
      4cb8af2e 2/3 todo-report: record Office doc write limitation and HTML pas
      c9d452a6 117/118 todo-report: write Rumi progress into Auto Oct meeting doc
 99% backup/pre-sync-20261028-134900 lines=2882/2899 gone-files=2
      522cde5b 10/11 Record Contract review PASS in State Tracker
      0cc1943f 1/3 Record baseline before first branch
      be40937c 20/24 Record execute-division Reuse/Plan/branch split for fetch-up
      844c0005 2697/2700 sgb b1: fetch-upstream-ref compares main-tree tip with real 
      225838d6 124/131 sgb: gate round 1 rework - record RED outputs, criterion 13/
  0% backup/pre-sync-20261103-094914 lines=0/5 gone-files=0
      0fe56fb9 0/5 git-fix: snapshot of local clone uncommitted content before 
 94% cnt-header lines=173/183 gone-files=16
      67519ab7 0/1 script-maintain: Contract for state-table-header-count item;
      82bff022 0/1 script-maintain: convert state-table-header-count item to fo
      7508f391 0/1 script-maintain: fix STATE link target after folder conversi
      d00beae1 1/2 Contract amendment: allow cov-project-run-bullets.txt in tes
      3168d66b 0/2 script-maintain: record gate-qa round 1 (qa-16 no) and file 
      1b68c878 112/113 script-maintain: amend Contract (archive_item.py in scope af
      d22be144 59/61 auto-project-run: archive_item.py syncs table heading counts
      4ebc6cac 1/2 auto-project-run: SKILL and README say seven functions / fiv
 99% pub-reclaim lines=406/407 gone-files=8
      587aeb05 0/1 item: convert sgb reclaim-uploads item to folder
 92% sgb-fetch-ref-identity lines=84/91 gone-files=3
      02d50648 0/1 sgb-fetch-upstream-ref-requires-identity-config: convert ite
      3536e5ce 56/61 sgb v2.22.1: fetch-upstream-ref recognised before identity c
      01bdaf18 28/29 item closeout: gate qa PASS, archive done-, STATE.md, two ga
 93% sgb-publish-clean-clone lines=193/207 gone-files=9
      6394cdcc 0/1 script-maintain: convert item sgb-publish-recipe-leaves-loca
      b5d65176 158/165 script-maintain: T, restore function, hook-in, v2.23.0, veri
      b8da0d50 34/40 Close out sgb-publish-recipe-leaves-local-clone-dirty: final
```

```reverify
manual: 在四個 clone 跑 python ~/.claude/agent-space-rumi/skill/git-fix/script/branch-absorb.py <clone>，確認上列分支是否仍低於 100%
```

## 為什麼 agent 不能直接處理

- 每個分支都和 master 後來的修改衝突。照分支內容硬合，可能把 master 較新的內容改回舊版；分支上的版本與 master 的版本哪個才是要的，要看當時的意圖，屬人工合併判斷。
- 內容分屬多個專案（asset-maintenance、agent-workspace-maintain、synology-agent-script-maintain、project-run、local-queue 等），找不到單一擁有者，所以集中記在本專案。
- 所有分支在本機 clone、NAS、上游三層都已存在且 SHA 一致，內容沒有遺失風險。

## 建議下一步

1. 從偏低的分支開始（上方列表）。逐個 commit 執行 `git show <commit>`，對照 master 的現況：
   - 缺的內容 master 仍需要 → cherry-pick 到 master，手動解衝突後發布（agent-space-rumi／agent-workspace 在 NAS 原生 commit；agent-framework 走 `git-sync-upload-ahead`）。
   - 已被後續修改取代 → 不處理。
2. 94–99% 的分支，看完少數缺的行，確認是後續改寫的就結案。
3. 判完的分支要不要刪除，由使用者決定（刪分支由 hook 擋，須使用者手動執行）。刪除時三層一起刪，不要只留一層。

## 裁決

- [x] 與 master 衝突、不再合併的分支怎麼收尾
  裁決（2026-11-03）：好，第 2、3 項現在就補（收尾方式：三層改名為 `archive/<b>`，內容保留）

## 進度（2026-11-03）

- 已有工具：synology-agent-script v1.6.0 `git-archive-branches -Branches <b1,b2>`（backend v2.30.0 `archive-branch`），git-fix v0.5.0 步驟 9 已改成衝突分支用它收尾並在 item 列出；`branch-absorb.py` 略過 `archive/*`。
- 下一步：上列 32 個分支跑一次 git-fix 步驟 9（先 `branch-absorb.py` 重量，仍低於 100% 且衝突者 `git-archive-branches`），結果寫回本項後結案。
