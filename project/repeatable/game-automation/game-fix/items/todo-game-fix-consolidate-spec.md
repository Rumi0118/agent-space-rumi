# game-fix-consolidate-spec（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-fix-consolidate-spec`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# game-fix-consolidate-spec（2026-12-13）

來源 item：`project/repeatable/game-automation/game-fix/items/todo-consolidate-scattered-spec-while-fixing-20261213.md`
分類（project-run 0.5）：game-fix 屬既有 `project/repeatable/game-automation/game-fix/`，沿用，不另建目錄。
依 game-fix 規則，workflow-backup 不做 git commit。

## Contract

objective: 把使用者 2026-12-13 的要求「處理問題的當下就要把 SPEC 等等一併整理好」寫進 game-fix 的規則，讓下次 `/game-fix` 照做。

targets:
  - skills/game-fix/SKILL.md
  - skills/game-fix/history/requirements-raw.md
  - project/repeatable/game-automation/game-fix/SPEC-game-fix.md
  - project/repeatable/game-automation/game-fix/items/*consolidate-scattered-spec-while-fixing-20261213.md
  - plans/game-fix-consolidate-spec/**
  - ~/.claude/skills/game-fix/SKILL.md
  - ~/.claude/skills/game-fix/history/requirements-raw.md

outcomes:
  - id: O1
    kind: audit
    statement: 盤點 game-fix 現有規則與文件中是否已有「收攏散落 SPEC／裁示」的要求或與之衝突的敘述
    scope: 3 個檔（skills/game-fix/SKILL.md、SPEC-game-fix.md、commands/game-fix.md），逐檔列出結果
    verification: checked=3，每檔附 grep／行號結果
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: SKILL.md 規則 13 末尾加一句（不另開新規則、不加新 script）：「/game-fix 處理某功能時，發現它的 SPEC 或使用者指示散在多處，就在這一次處理中一併整理進該專案的常駐文件」，附使用者原話；該原話逐字寫入 requirements-raw.md；SPEC 第 2 節規則 13 那一列同步
    verification: (a) SKILL.md 規則 13 含該句與原話；(b) 原話與 item 內原話逐字相同並出現在 requirements-raw.md；(c) SPEC 第 28 行附近規則 13 列含整理要求與 2026-12-13；(d) `diff -rq ~/.claude/skills/game-fix skills/game-fix` 無差異
  - id: O3
    kind: audit
    statement: 改完後的 game-fix 整體跑 /simply-check game-fix（simply-1）
    scope: targets 2 檔（skills/game-fix/SKILL.md、SPEC-game-fix.md）；sources＝requirements-raw.md、game-fix 專案 USER-PROMPT.md（如有）、來源 item
    verification: fresh read-only subagent 回覆 `simply-1 | yes`；no 則刪掉無出處者或補上使用者原話後重跑到 yes
  - id: O4
    kind: fix
    audit_ref: O3
    covers: all-fix-disposition
    statement: item 寫入處理結果並改名為 done-
    verification: done-consolidate-scattered-spec-while-fixing-20261213.md 存在、todo- 版不存在、內文有「處理」段引用規則 13

completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 3
  enumeration: |
    改動前以 `一併整理|收攏|散在|散落|四散|整理|常駐文件|SPEC` 搜尋三檔（行號為改動前）。
    1. skills/game-fix/SKILL.md：命中第 31、32、33、64 行。第 31 行（規則 13）只要求「修完／查完的運作細節同樣要整理進該專案的常駐文件」；第 32 行是規則 15（SPEC 出處）；第 33、64 行的「整理」指結案成效與裁示題目。
    2. project/repeatable/game-automation/game-fix/SPEC-game-fix.md：命中第 1、3、4、28、30、46 行。只有第 28 行（規則 13 列）與本要求相關，內容同 SKILL.md 規則 13。
    3. commands/game-fix.md（24 行）：無命中（grep rc=1）。
  findings:
    - id: F1
      location: skills/game-fix/SKILL.md:31、SPEC-game-fix.md:28
      issue: 沒有「處理某功能時把散在多處的 SPEC／指示收攏」的要求；三檔的命中行中沒有與之衝突的敘述
      disposition: fix
- outcome: O2
  evidence: |
    (a) skills/game-fix/SKILL.md:31 規則 13 末尾含新增句與 2026-12-13 原話（`grep -n '一併整理進'` 命中第 31 行）。
    (b) `grep -nF <原話全句>` 同時命中來源 item、skills/game-fix/history/requirements-raw.md:648、skills/game-fix/SKILL.md:31。
    (c) SPEC-game-fix.md:28 規則 13 列含「就在這一次一併整理進常駐文件」與「2026-12-13」。
    (d) `diff -rq ~/.claude/skills/game-fix skills/game-fix` 無輸出，diff_rc=0。
    註：`~/.claude/skills` 是指向 `<LEGACY-BACKUP-REPO>\skills` 的 Junction（`Get-Item` LinkType=Junction），live 路徑與 repo 路徑是同一份檔案，不需另行複製。

- outcome: O3
  checked: 2
  enumeration: |
    fresh read-only subagent 跑兩輪 /simply-check game-fix。
    第 1 輪：simply-1 | no（SKILL.md:25 離線比對句、:48「本次新寫」、:45 與 SPEC:36 的 flow-check 時點、SPEC:56 過時條）。
    四項開檔核對後刪除／改正，第 2 輪：simply-1 | yes | evidence: SKILL.md:20-35、43-52、56-71，SPEC-game-fix.md §1-§4、§6 | deviation: （空）
  findings:
    - id: F2
      location: skills/game-fix/SKILL.md:25、45、48；SPEC-game-fix.md:36、56
      issue: 4 項無出處或過時的限制
      disposition: fix
    - id: F3
      location: SPEC-game-fix.md:22、23、25
      issue: 第 2 輪附帶指出規則 6／7／10 列漏寫 SKILL 較新的內容（不影響 simply-1）
      disposition: defer（回報使用者）
- outcome: O4
  evidence: |
    items/done-consolidate-scattered-spec-while-fixing-20261213.md 存在、todo- 版不存在，含「## 處理（2026-12-13）」段引用規則 13。

## 修訂記錄

- 2026-12-13：targets 增列 `skills/game-fix/CHANGELOG.md`（該 SKILL 改規則時的既有慣例，只加一節紀錄；outcome 未變）。
