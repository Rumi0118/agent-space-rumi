# O1 (2) 計畫單位（S1）逐項對照
來源：evidence/plan.snapshot.md（`git show 96f22ae^:plans/game-automation-ops-skill.md`，去 CR sha256 `5ef0c480…60ec`，55 行）。
現況：`skills/_inbox/game-automation-ops/`（SKILL.md＝S，KNOWLEDGE.md＝K）。行號均由本次 `grep -n` 取得。
判定：落地／部分落地／未落地。bat 資料列要素＝bat 名稱、cd /d、完整路徑、Done echo、特殊；cd /d 與完整路徑由 S:48-49（S:45 起的「Standard bat pattern」）（`cd /d …\SKL\` 與 `"…\runsikulix.cmd" -r ..\<Name>.sikuli`）統一承載，S:45 標題「Standard bat pattern (all games)」說明適用「all games」。

| 單位 | 計畫行 | 計畫原文（摘） | 現況對應 | 判定 |
|---|---|---|---|---|
| U01 目標 | 5 | 建立 SKILL（asset-set functional kind），整合 bat 修復方法、排程未啟動診斷 SOP、finish semaphore | S:17-39「Diagnosis SOP」、S:41-69「Bat Fix Checklist」、S:71-96「Finish Semaphore」；4 檔 asset-set 結構見 U21–U24。**可載入性**（作為 Skill 被叫用）不屬於本單位的要素，歸 U24 | 落地 |
| U02 | 13 | Nikke.bat ✓ ✓ ✓ D:\GF2.txt exit /b | S:56 `Nikke.bat \| Yes (echo … >> D:\GF2.txt) \| exit /b`；cd/路徑 S:48-49 | 落地 |
| U03 | 14 | GF2.bat ✓ ✓ ✓ D:\GF2.txt exit /b | S:57 | 落地 |
| U04 | 15 | Bahamut.bat ✓ ✓ ✗ exit /b | S:58 `No \| exit /b` | 落地 |
| U05 | 16 | Ankulua.bat ✓ ✓ ✗ exit /b | S:59 | 落地 |
| U06 | 17 | PokeCard.bat ✓ ✓ ✗ exit /b | S:60 | 落地 |
| U07 | 18 | RebootV4.bat ✓ ✓ ✗ call + pause | S:61 `No \| call keyword + pause` | 落地 |
| U08 | 23 | Nikke：runcmd-cmd-window-dependency | S:113 | 落地 |
| U09 | 24 | Nikke：undefined-function-infinitepassgetcheck | S:114 | 落地 |
| U10 | 25 | Nikke：exitapp-rightclick-no-timeout-fixed（2026-08-14、tmp>10） | S:115 `…fixed 2026-08-14 with tmp > 10 guard` | 落地 |
| U11 | 28 | GF2：manual-task-toggle-block-not-a-diff-error | S:123 | 落地 |
| U12 | 29 | GF2：unexplained-short-run-not-necessarily-a-bug | S:124 | 落地 |
| U13 | 32 | 共用：D:\GF2.txt 1 秒內 Done＝SikuliX 未啟動（僅 Nikke/GF2） | S:19-29、S:54-66；K:52（gf2txt-1sec-diagnosis，K:52 「適用範圍」） | 落地 |
| U14 | 33 | 共用：Finish semaphore `Detail\<Project>_<Project>_<date>_Log.txt` | S:75（路徑）、S:79-83（重複兩次的辨識規則）、K:38-46 | 落地 |
| U15 | 34 | 共用：Semaphore deadlock：2026-08-08 修復，scheduler 端移除先寫鎖，改由 process tracking 管理 | 要素 (a) 日期 2026-08-08 與 (b)「deadlock」：K:46 一句帶過（「2026-08-08 semaphore deadlock 修復時刻意未移除」，主題是 Bahamut finish_path，不是修復內容）。要素 (c)「先寫鎖」、(d)「process tracking」：見下方 grep，**零命中** | **部分落地**（缺 c、d） |
| U16 | 40 | 分工：game-automation-ops（本計畫）診斷、修復、機制說明 | S:247 | 落地 |
| U17 | 41 | 分工：game-sikulix-skl-deploy 打包 .skl、git deploy | S:248（`[[game-sikulix-skl-deploy]]` Package .skl, git commit/push deployment） | 落地（該 SKILL 現況不存在，見 O1_out_of_scope.md） |
| U18 | 42 | 分工：game-sikulix-run-validate 驗證腳本執行結果 | S:249 | 落地 |
| U19 | 43 | 分工：game-scheduler 設定與排程管理 | S:250 | 落地（該 SKILL 現況在 `_inbox`，見 O1_out_of_scope.md） |
| U20 | 50 | README.md（goal-form bullets） | `skills/_inbox/game-automation-ops/README.md` 存在，首行 `# 目的` 後為 `- ` 條列（8 條）| 落地 |
| U21 | 51 | SKILL.md（英文，含 bat 修復 checklist、診斷 SOP、finish semaphore 機制、KNOWLEDGE INDEX） | S 存在；標題 `## Diagnosis SOP`(S:17)、`## Bat Fix Checklist`(S:41)、`## Finish Semaphore`(S:71)、`## KNOWLEDGE INDEX`(S:254) | 落地 |
| U22 | 52 | KNOWLEDGE.md（各遊戲特有知識條目） | K 存在，含 bat-fix-2026-08-04、finish-semaphore-pattern、nikke-runcmd-dependency、gf2-task-toggle…、screenshot-naming…、openbox-behavior 等節 | 落地 |
| U23 | 53 | USER-PROMPT.md（使用者原始文字） | `USER-PROMPT.md` 存在，內容 `2026-08-19` ＋使用者原話一行 | 落地 |
| U24 | 55 | 目標路徑：`~/.claude/skills/game-automation-ops/` | `ls ~/.claude/skills \| grep -c game-automation-ops` ＝ 0（`~/.claude/skills` 是指向 `workflow-backup/skills` 的 symlink）；4 檔實際在 `skills/_inbox/game-automation-ops/`；SKILL.md 首 3 行 frontmatter 只有 `version: v1.0.0`，缺 `name`／`description`；commit `2807673` 以 R100 搬入 `_inbox/` | **未落地**（現況位置不等於計畫目標路徑；SKILL 不可由 Skill 工具載入） |

## U15 要素 grep（逐詞，範圍 `skills/_inbox/game-automation-ops/`）
$ grep -rn -i 'deadlock' skills/_inbox/game-automation-ops/ | wc -l  → 1
$ grep -rn -i '先寫鎖' skills/_inbox/game-automation-ops/ | wc -l  → 0
$ grep -rn -i 'process tracking' skills/_inbox/game-automation-ops/ | wc -l  → 0
$ grep -rn -i 'semaphore' skills/_inbox/game-automation-ops/ | wc -l  → 21

$ grep -rn -i deadlock …
skills/_inbox/game-automation-ops/KNOWLEDGE.md:46:**Bahamut 特殊**：Bahamut 的 `finish_path` finish semaphore 保留（跟 running semaphore 不同），2026-08-08 semaphore deadlock 修復時刻意未移除。

$ grep -rn 先寫鎖\|process tracking …
0

## 其他計算
head -5 SKILL.md:
---
version: v1.0.0
---

# game-automation-ops
$ ls ~/.claude/skills | grep -c game-automation-ops
0
$ ls skills/_inbox/game-automation-ops/
total 33
drwxr-xr-x 1 <HOME-MACHINE> 197121     0 Aug 23 10:25 .
drwxr-xr-x 1 <HOME-MACHINE> 197121     0 Aug 27 11:37 ..
-rw-r--r-- 1 <HOME-MACHINE> 197121  6920 Aug 23 10:25 KNOWLEDGE.md
-rw-r--r-- 1 <HOME-MACHINE> 197121   990 Aug 20 11:32 README.md
-rw-r--r-- 1 <HOME-MACHINE> 197121 11649 Aug 23 10:25 SKILL.md
-rw-r--r-- 1 <HOME-MACHINE> 197121   119 Aug 20 00:45 USER-PROMPT.md
$ grep -c "^- " README.md
8
units=24
