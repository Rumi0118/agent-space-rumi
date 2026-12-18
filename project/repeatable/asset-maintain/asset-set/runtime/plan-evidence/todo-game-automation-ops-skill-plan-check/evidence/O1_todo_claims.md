# O1 (3) TODO 單位（S2）逐項對照
來源：evidence/TODO.before.md（`TODO.md` 第 261–266 行，6 行）。

| 單位 | TODO 行 | 逐字引用 | 現況證據 | 判定 |
|---|---|---|---|---|
| T1 ① | 263 | 「game-automation-ops SKILL 已建立」 | `skills/_inbox/game-automation-ops/` 4 檔存在（下方 ls）；建立 commit `ef5575b`（O1_commit_basis.md）；`TODO.md:40` 已有 `- [x] 建立 game-automation-ops SKILL（2026-08-20）` | 成立 |
| T2 ② | 263 | 「且在 skill list 出現」 | 下方：`ls ~/.claude/skills \| grep -c game-automation-ops` ＝ 0；`SKILL.md` 首 5 行 frontmatter 只有 `version`，缺 `name`／`description`；`skills/game-sikulix-index/SKILL.md:201` 標題「Parked in `skills/_inbox/` — NOT loadable via `Skill()` (2026-08-27)」。該句在 TODO 撰寫當時（2026-08-21，SKILL 尚在 `skills/game-automation-ops/`）為真，於 `2807673`（2026-08-27）停放後不再成立 | **不成立** |
| T3 ③ | 263 | 「計畫文件可能已過時」 | 計畫檔已於 `96f22ae`（2026-08-23）自 `plans/` 刪除並封存（plan_history.txt）；內容與封存副本相同 | 成立 |
| T4 ④ | 264 | 「確認計畫內容是否完整落地」 | 本案 `O1_plan_claims.md`：24 單位中 22 落地、1 部分落地（U15）、1 未落地（U24） | 已有結論（非完整落地，見 findings） |
| T5 ⑤ | 264 | 「若是則刪除」 | 計畫檔已不在 `plans/`：`ls plans/game-automation-ops-skill.md` 見下方；封存副本 `work-script/_retired/plans-2026-08-20/game-automation-ops-skill.md` 屬 `_retired` 封存區，且結論不是「完整落地」，本案不刪（範圍外） | 已有結論 |
| T6 ⑥ | 264 | 「若有殘留事項則拆出新 TODO」 | 殘留：U15、U24（及 T2、T7 的過時描述）；處置見 `O1_findings.md`：U24／T2 已被 `TODO.md:617–622` 承接（accept）；U15、T7 無承接（defer，不新增 TODO 項目，依 Contract 於最終回報使用者） | 已有結論 |
| T7 ⑦ | 265 | 「計畫文件：workflow-backup/plans/game-automation-ops-skill.md」 | 下方：該路徑不存在；歷史見 plan_history.txt（`96f22ae` D）；現行位置為 `work-script/_retired/plans-2026-08-20/` | **不成立** |

units=7

## 命令與輸出
$ ls ~/.claude/skills | grep -c game-automation-ops
0
$ ls -la skills/_inbox/game-automation-ops/
total 33
drwxr-xr-x 1 <HOME-MACHINE> 197121     0 Aug 23 10:25 .
drwxr-xr-x 1 <HOME-MACHINE> 197121     0 Aug 27 11:37 ..
-rw-r--r-- 1 <HOME-MACHINE> 197121  6920 Aug 23 10:25 KNOWLEDGE.md
-rw-r--r-- 1 <HOME-MACHINE> 197121   990 Aug 20 11:32 README.md
-rw-r--r-- 1 <HOME-MACHINE> 197121 11649 Aug 23 10:25 SKILL.md
-rw-r--r-- 1 <HOME-MACHINE> 197121   119 Aug 20 00:45 USER-PROMPT.md
$ head -5 skills/_inbox/game-automation-ops/SKILL.md
---
version: v1.0.0
---

# game-automation-ops
$ ls plans/game-automation-ops-skill.md
ls: cannot access 'plans/game-automation-ops-skill.md': No such file or directory
$ sed -n 201,210p skills/game-sikulix-index/SKILL.md
### Parked in `skills/_inbox/` — NOT loadable via `Skill()` (2026-08-27)

These four have broken frontmatter (no `name`/`description`, or the file is a
raw script), so they were parked pending repair. **Read the file directly by
path; `Skill("<name>")` will not resolve.**

| Parked SKILL | Capability | Read at |
|---|---|---|
| `game-automation-ops` | Scheduling diagnosis SOP, bat fix checklist, finish semaphore explanation, per-game known issues, SikuliX screenshot naming 
| `game-sikulix-nikke` | Nikke.py KNOWLEDGE INDEX + function-level CODE INDEX (1321 lines) | `skills/_inbox/game-sikulix-nikke/SKILL.md` |
$ ls work-script/_retired/plans-2026-08-20/ | grep ops-skill
game-automation-ops-skill.md
$ sed -n 40,41p TODO.md
- [x] **[遊戲點擊][Claude] 建立 game-automation-ops SKILL**（2026-08-20）
  涵蓋：排程未啟動診斷 SOP、finish semaphore 機制、bat 修復 checklist
$ sed -n 617,622p TODO.md
- [ ] **[maintenance][Claude] 4 個 skill frontmatter 損壞，停放在 _inbox 待修** <sonnet>
  Notes:
  game-automation-ops、game-sikulix-gf2、game-sikulix-nikke：frontmatter 只有 version，缺 name 與 description。
  game-scheduler：SKILL.md 本身就是 PowerShell 原始碼（deploy.ps1 會把它產生成 ps1），結構特殊。
  現況：已移到 skills 的 _inbox，registry 卡片已移除，Skill 工具叫不到（兩層深不被掃描）。game-sikulix-index 的工具表已標示為 Parked、改用路徑讀取。
  修好後要重新 promote 回正式區並加回 registry 卡片。
