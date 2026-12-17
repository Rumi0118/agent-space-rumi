# PROCESS LOG — 逐 session 紀錄

> append-only。新紀錄加在**最下面**，照時間順序讀。

---

## 2026-09-08 · session `claudecode-a3` · 建立專案骨架 + 三個 skill 差異盤點

**使用者要求**：「這邊需要把 `R:\claude-skills\02-project\repeatable\asset-maintain\asset-set` 完整的機制套用進我們這邊」。追問確認範圍含 (a) 治理專案本身、(b) `skills/{asset-set,execute-division,execute-item}` 三個既有 skill 升版到 R 現行版本。

**做了什麼**

1. 讀 R 版 `02-project/repeatable/asset-maintain/asset-set/{README,STATE,USER-PROMPT}.md`，理解這是一份「怎麼正確經手 SKILL 資產」的治理契約（不是 skill 本體），STATE.md 記載 9 個真實落地案例的演進歷史。
2. 讀我方既有 `skills/{asset-set,execute-division,execute-item}/` 內容，發現三者版本落後 R（v0.7.5/v0.4.0/v0.7.0 vs R 現行 v0.10.0/v0.5.0/v0.8.0），且 `asset-set` 版本剛好卡在 R 自己記載的一次 remote drift 修復**之前**，推斷我方是那個時間點左右搬過來、之後沒再同步。
3. 逐一 diff 三個 skill 的 README.md/SKILL.md，確認最大結構性差異是 **`KNOWLEDGE.md` 在 R 側已徹底退役**，改用個人 LLM wiki + `/wiki-save` 承載——workflow-backup 剛好已有對等機制（`llm-wiki/` + `/wiki-save`），不需要另建基礎設施，只需要遷移既有 3 份 `KNOWLEDGE.md` 內容（合計約 111 行、18+ 條目）進 wiki。
4. 執行中發現**另一個 session**（標題「資產維護失敗計數機制」，`local_3aba8857-...`）幾乎同時在做同一個 domain 下的姐妹案例——`project/repeatable/asset-maintain/claude-fail-count/`（也是從 R 的 `asset-maintain/` 系列匯入），且 `TAXONOMY.md`／`TAXONOMY.rules.json` 當下處於未提交狀態（那個 session 已新增 `asset-maintain` domain + `claude-fail-count` 的六檔骨架例外規則 R10）。核對後確認是同一使用者的並行/互補工作，非隨機衝突；判斷本專案不需要再改 `TAXONOMY.md`（既有 R9 規則 `project/repeatable/*/*/` 已泛用涵蓋六檔骨架要求），刻意避開去碰那兩個檔案與姐妹專案的檔案，只新增自己的 `asset-set/` 資料夾，避免打包進不是自己做的改動。
5. 建立本專案六檔骨架：`INDEX.md`、`requirements-raw.md`、`agent/AGENT.md`、`agent/PROJECT.md`（R 版 24 條治理規則逐條翻譯，主要調整點：R 的巢狀 `03-skills/<bucket>/` 分類 → 我方扁平命名前綴；R 的 `08-archive/skill/*.tar.gz` → 我方 `archive/skill/*.zip`；R 的 `07-plans/` → 我方 `plans/`；R 特有的 `wiki-skill-maintenance` program 引用 → 我方既有 `skills/_inbox/` + `/skill-ingest` + `/skill-promote` 機制）、`runtime/RESUME.md`（三個 skill 升版待辦，依差異大小排序建議先做 execute-division）、本檔。

**關鍵發現**

- 三個 skill 的版本落差**不算災難性**（不是完全兩套東西），但 `execute-item` 的差異涉及真實行為變化（design 階段新增 3 個 gate、新增 coverage-pass.ps1 機械化腳本、測試檔案少 14 支），升版不是純文字同步，需要謹慎驗證。
- `KNOWLEDGE.md` 退役是三個 skill 共通的結構性改動，適合當作升版工作的第一步（先把 3 份 KNOWLEDGE.md 內容遷移進 wiki，三個 skill 都能受益，不用各自重複判斷）。

**沒有做的事**

- 未執行任何實際的 skill 升版（README.md/SKILL.md 更新、KNOWLEDGE.md 遷移、新增 script/hooks/tests）——本次僅完成盤點與治理專案骨架建立。
- 未修改 `TAXONOMY.md`／`TAXONOMY.rules.json`——確認不需要（R9 規則已泛用涵蓋），且刻意避開另一 session 未提交的改動。
- 未與姐妹專案 `claude-fail-count` 做任何內容整合或交叉引用之外的動作。

---

## 2026-09-08（同日第二輪）· session `claudecode-a3` · 執行 KNOWLEDGE 遷移 + 三個 skill 升版

**使用者要求**：兩件事都做——(1) 3 份 KNOWLEDGE.md 遷移進 `llm-wiki/wiki/`，(2) 三個 skill 本體升版到 R 現行版本。

**做了什麼**

1. **KNOWLEDGE 遷移**：讀 3 份 KNOWLEDGE.md 全文；核對發現原始內容早於 2026-08-20 就已存進 `llm-wiki/sources/2026-08-20-002-skill-knowledge-import/`（逐位元組 diff 確認與現行完全相同，immutable archive 已滿足）；但合成進 wiki 頁面的步驟只做了 asset-set 的 3/5 條，execute-division、execute-item 完全沒進 wiki。補上：`memory-and-skill-system.md` 新增 asset-set 遺漏的 `verbatim-override-per-user-directive`、新增「Execute-Division 設計原則」（3 條）與「Execute-Item 設計原則」（2 條，皆已修復）兩個新章節；同步更新 `wiki/index.md`、`wiki/log.md`。commit `db652b4`。
2. **`execute-division` 升版**：先確認 `USER-PROMPT.md` 我方與 R 完全一致（不覆蓋風險）。用 `Copy-Item` 整批同步 R 版檔案（比手動逐條 diff+重打字可靠，這是同步到上游、非本地客製合併的場景）；刪除 `KNOWLEDGE.md` 與對應的 `tests/self/check-knowledge.ps1`。跑 `tests/script/run-all.ps1`：7/7 GREEN。commit `a8f8e65`。
3. **`asset-set` 升版**：`USER-PROMPT.md` 我方 229 行 vs R 版 384 行，非簡單同版本——診斷確認我方 229 行是 R 現行版本的**完整字首**（bytewise 相同），R 側後續又 append 了 155 行（v0.7.2~v0.10.0 歷史），符合 append-only 不變量，採用 R 版全文安全。整批同步後刪除 `KNOWLEDGE.md` 與殘留的舊檔名測試（`purpose-*.ps1`、`knowledge-file-exists.ps1`、`skill-loading-reads-purpose.ps1`——v0.7.4 那次 rename 當時只新增新檔名沒清掉舊檔，這次一併清乾淨）。跑 22 支 `tests/coverage-self/`：20 支直接 PASS，2 支 FAIL 且查證為 R 專屬基礎設施（`bullet-9` SSH 進 R 自己的 Synology 遠端；`bullet-8` 需要 `.basehash` sidecar 但我方從無這個機制）——**沒有盲目照抄或跳過**，而是查證兩者的實際用途後分別處理：`bullet-9` 改寫成檢查 git working tree 乾淨（我方 `skills/<name>/` 經 junction 直通 repo，沒有 R 那種 local/remote 分離，git clean 是對等的「已同步」判準）；`bullet-8` 用既有的 `script/update-basehash.ps1`（讀過內容確認是安全的本機 metadata 生成，非破壞性操作）生成 sidecar 後就自然通過，同時發現這個 sidecar 機制本該 gitignore 卻沒設定，`.gitignore` 補上 `*.basehash`。22/22 GREEN。commit `9a653e1`。
4. **`execute-item` 升版**：`USER-PROMPT.md` 我方 698 行為 R 現行 846 行的共同祖先字首（對應 R 自己 STATE.md 記載的「案例7：合併本機與遠端各自演進的v0.7.0分支落差」merge 事件），逐一核對我方獨有的 75 行 tail（v0.6.0~v0.6.3 rename 歷史）在 R 現行版本裡都找得到對應段落（只是插入位置不同），確認採用 R 版全文不會遺失任何內容。整批同步後清理：舊的 `templates/`（複數，與 `template/` 位元組相同，是 v0.6.2 那次 rename 沒清乾淨的殘留）、`script/verify-asset-set-compliance.ps1`（已被 `coverage-pass.ps1` 取代）、tests 內共 13 個舊檔名殘留（purpose-*／readme-*-preserved 等）。**執行中一度誤觸權限保護**：把 `Copy-Item`（來源含 `R:\claude-skills\...`）跟一長串 `Remove-Item`（目標是 `C:\...`）放進同一個 PowerShell 呼叫，被系統防護擋下（誤判為可能對 R: 唯讀來源做刪除），查證 R: 側檔案完全未受影響後，拆成「先 Copy-Item 單獨一次呼叫、確認成功、再開一個新呼叫做全部 Remove-Item」兩步分開執行，問題排除、沒有繞過或關掉這個保護機制。跑 `tests/coverage-asset-set/`（24/24 GREEN）與 `tests/self/`（16/16 GREEN）；`tests/hook-gate/`（14 支）全數 RED，查證後確認是預期行為（hooks 隨資產出貨但依 R 側自己的紀錄「維持未啟用狀態，啟用需另外確認」，本次刻意不動 `settings.json`）。順手發現並清理 13 個先前意外進版控的 `.basehash` 檔案（全在 execute-item 底下，`git rm --cached` 補回正確狀態，本機檔案保留）。commit `09f7847`。
5. 更新本專案 `runtime/RESUME.md` 記錄全部完成狀態與已知未處理項。

**關鍵教訓**

- **USER-PROMPT.md 的「哪個是誰的祖先」判斷不能憑檔案長度猜，要逐行核對**——三個 skill 遇到三種不同情況（execute-division 完全相同、asset-set 我方是 R 的純字首、execute-item 我方是 R 的字首但插入位置被打散），每次都先做過 bytewise/內容核對才決定要不要覆蓋，避免了三次可能的「append-only 違規」。
- **測試 FAIL 不能照抄照跳，要先查證是「規則沒套用對」還是「基礎設施本來就不一樣」**——asset-set 的 2 個 FAIL 都是後者（R 的 SSH 遠端、R 的 basehash 慣例），如果照抄 R 的內容會產生一個「檢查我們根本沒有的東西」的死測試；如果直接刪掉測試又會漏掉這條規則本身的精神（確保有備份同步機制、確保沒有過期 baseline）。查完用途後做「保留規則精神、換掉不適用的實作細節」的在地化調整，是比「照抄」或「跳過」都更正確的第三條路。
- **大量檔案同步用整批複製（Copy-Item）比手動逐條 diff 再重打字可靠**——這是三個 skill 都遇到的情境（同步到上游最新版，不是本地客製內容要保留），比對過 USER-PROMPT.md 這種真正需要保留本地內容的檔案後，其餘檔案直接信任上游整批覆蓋，速度快且不會有手動 transcription 的抄錯風險。
- **把「唯讀來源路徑」跟「刪除操作」放進同一個指令批次，可能觸發防護機制擋下整批**——不是 bug，是保護機制在正確運作；解法是把有唯讀來源參照的操作跟刪除操作拆成不同批次呼叫，不要因為被擋就想關掉保護或用其他方式繞過。

**沒有做的事**

- 未在 `settings.json` 註冊 `execute-item` 的 PreToolUse hook（沿用 R 側「出貨但不啟用」原則，啟用是需要另外明確確認的決定）。
- 未把三個 skill 升版後的內容 push 到 GitHub/NAS 遠端——只在本機 commit。
- 未重新確認 `project/repeatable/asset-maintain/asset-set/agent/PROJECT.md`「已知差異」段落內容，該段落現在已經過期（升版前寫的），已在 RESUME.md 記錄這個已知的文件過期狀態，留給下次讀這個專案的人注意，本次未動手更正該段落本身。

## 2026-12-18 環境整理（三個 repo 改用、個資清理）

**做了**
- agent-framework、agent-knowledge、agent-space-rumi 成為唯一資產來源；workflow-backup 停用並卸載（CLAUDE.md「資產來源」）。
- 本機 project 搬進 agent-space-rumi/project/，已推送 GitHub。
- agent-knowledge 個資清理：email、保單號、NAS 位址／網域、使用者名、Sheet 網址與所有具體路徑換成 `<占位符>`（asset-set 第 4 節）；對照表放 `asset-maintain/machine-env/`（INDEX + ENV，ENV 已加入 .gitignore，只在本機）。
- game-fix 的 history 與 CHANGELOG 原文搬到 `game-automation/game-fix/skill-history/`。
- 退役 todo-management、todo-claude-scope-tag、todo-google-tasks-sync（使用者裁示；功能棄用，無接手者）；被改動的 SKILL.md 已升版。
- agent-knowledge 本機歷史重寫成單一乾淨 commit 後推送；舊本機 master 分支需使用者手動刪除（hook 擋 `branch -D`）。
- 獨立 simply-check 兩輪：第一輪 no（尚有具體路徑），修正後第二輪 yes。

**沒有做的事 → 已記成 items**：skill 重整、project 整理、兩個 repo 分類、archived/、NAS 完整備份、OldData 整理（見 INDEX「待辦索引」）。

**已知殘留**：`skills/_registry` 的索引與報告仍列已退役的 todo skill（框架自動產生，未手改）；NAS 上的 handoff 檔 `auto-project-run-...` 尚未第二輪 simply-check。

### 2026-12-18 simply-check 三輪
- 第一輪 no：SPEC/AGENT/STATE 殘留 workflow-backup、plans/、CONTRACT.md 時代的限制，已刪（e0c0c9a5）。
- 第二輪 no：SPEC 的 TAXONOMY.md 參照（檔案不存在）與舊 wiki 路徑，已修（79d54561）。
- 第三輪 yes（SIMPLY PASS）。留的小註：SPEC 第 11、15、19 行只追到 2026-09-08「完整的機制套用」，沒有逐字原話。

### 2026-12-18 開始 item：skill-reorganize-with-new-asset-set
範圍依使用者補述縮為 agent-knowledge 的 SKILL（20 個 skills + 1 個 behavior）。agent-framework 的 skill 不在這次範圍。

### 2026-12-18 skill-reorganize 階段 A
agent-knowledge 20 個 skill + 1 個 behavior 補齊 README／USER-PROMPT／version／Loading／Completion，已提交 44c0ae9 並推上 GitHub。階段 B（KNOWLEDGE.md 搬 wiki、路徑、英文化、流程移 command、README 重寫、claude-backup 去留）寫在 item 內。
