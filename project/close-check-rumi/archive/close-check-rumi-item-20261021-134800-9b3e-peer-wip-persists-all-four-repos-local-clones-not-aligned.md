# 2026-10-21 13:48 close-check-rumi：agent-workspace／agent-space-rumi NAS 端他人 WIP 未清，三個本機 clone 無法對齊，framework／space install 皆因 DIRTY 拒絕

## 現象
步驟 2 結果（NAS 端 `git status`、`git rev-parse` 實查）：
- agent-framework：NAS HEAD＝origin＝`0b5407e`，乾淨。本機 clone 落後 5 commit 且有 5 個未提交檔案（`commands/gate-qa.md`、`skills/gate/SKILL.md`、`skills/gate/tests/self/self-test-no-names-unmet-requirement.ps1`、`skills/project-run/SKILL.md`、`skills/project-run/tests/self/self-test-contract-review-and-nonoverlap-stop.ps1`）。無法快轉，未動。
- agent-knowledge：NAS／本機／上游同為 `1c1f6a6`，乾淨，完全同步。
- agent-workspace：NAS HEAD＝origin＝`965ae24c`。NAS 工作樹有他人未提交內容，全在 `synocam/synocam-web-ui-autotest/runtime/`（4 個已修改、十餘個未追蹤，含 round-20261021a／21c），同時 NAS 上 synoci docker 測試（round-20261021c，12:22 啟動）仍在跑，判為仍在寫，全部跳過。本機 clone 領先 13／落後 345，且 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md` 有未提交修改（`git diff --stat` 19 增 23 刪，內容是 10-16 舊版 Contract 時期的修改，非本 session 內容），工作區不乾淨所以不備份分支、不 `checkout -B`。
- agent-space-rumi：NAS 原本落後 origin 1 commit（`ba39c05`，只動 `skill/synology-git-backend/`，與髒檔無重疊），已用 `merge --ff-only` 對齊，NAS＝origin＝`ba39c05`。NAS 仍有他人未提交：`project/close-check-rumi/STATE.md`、`project/synology-agent-script-maintain/STATE.md`（各為索引列增減，12:45／12:14 修改）與兩個 10:11 建立的未追蹤 item、`skill/close-check-rumi-scan/script/__pycache__/`，歸屬無法確認，全部跳過。本機 clone 落後 1 commit，並有 `skill/synology-git-backend/` 五個已修改檔與未追蹤 `tests/merge-ff.tests.ps1`（與 `ba39c05` 內容重疊，ff 會衝突），未動。
步驟 3、4：`sync-status.ps1`（space 版帶 IgnorePatterns）兩者皆回 `DIRTY`，依規則拒絕 install，clone 與部署目標都沒動；space 的 hook 註冊三項皆 `REGISTERED`。
步驟 5 重驗：`reverify.py` 對 NAS 77 筆 item 的結果 STILL-TRUE 13、MANUAL 56、ERROR 6、NO-BLOCK 2、RESOLVED 0，無可自行封存者。
本輪 agent-workspace、agent-space-rumi 以「有他人 WIP，未完全同步」計；本機 clone 三個未對齊。

```reverify
check: git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
- NAS 端髒檔別的 session 可能仍在寫（docker 測試運行中、STATE.md 有近 2 小時內修改），規則是不 commit、不 stash、不 reset、不 pull --rebase。
- 本機 clone 的未提交內容（framework 的 gate／project-run 修改、workspace 的舊 SPEC 修改、space 的 synology-git-backend 修改）作者不明或屬其他 session 進行中的工作，強制覆蓋會丟失內容；是否保留、要不要經 NAS 端重做，需要人判斷。
- 因 `close-check-rumi/STATE.md` 含他人未提交修改，不跑 `-FixOrphan`，本項不補索引列，避免寫進他人 dirty 檔。

## 建議下一步
1. 等 round-20261021c synoci 測試結束後，由該 session 或使用者決定 synocam runtime 成品要 commit 或清掉；之後 agent-workspace 才做 NAS 端同步。
2. 由 `gray-zone-fix`／`project-run-local`／`sgb v2.19.0` 的原 session 把本機 clone 的未提交內容 commit 並發布到 NAS（或明說作廢）；之後本機 framework、space 以 `fetch` + `merge --ff-only` 收斂，再跑 `/framework-install`、`/space-install`。
3. 本機 agent-workspace clone 的 13 個本地 commit 與舊 SPEC 修改：確認內容是否已進 NAS 端（多半是），確認後備份分支再 `checkout -B master origin/master`。
4. 補本項與 `...-a2b4-...`、`...-f1a9-...` 等的 `STATE.md` 索引列：他人髒檔清掉後跑 `check-state-items-consistency.ps1 -FixOrphan`。
