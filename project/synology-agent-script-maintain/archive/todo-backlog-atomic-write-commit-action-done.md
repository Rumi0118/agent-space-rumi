---
source: STATE.md
source_heading: "待辦 (sub-item: lines 466-494)"
original_date: n/a
status: done
---

### [DONE] 新增「單檔原子讀取-比對-覆寫-commit」動作，防止多 session 併發改同一檔案的內容衝突

**已完成（2026-09-05）**：`write-commit` action 已新增到 `synology-git-backend.ps1` 兩個 git-tracked
部署點（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`），走 `/project-run`
流程（Contract 5 輪 QA 審核後核准，見 `07-plans/synology-agent-workspace-atomic-write-commit/
synology-agent-workspace-atomic-write-commit.md`，含完整 Evidence）。下方需求 1-5 條全數落實，
含端到端測試（happy path、交錯重現原始故障、真實併發搶鎖含 LOCK_TIMEOUT、push 失敗只警告、
taxonomy 不可被 -Force 繞過）與 18 項既有 action 回歸稽核全數 PASS。本機可達性透過既有
clone+Junction 機制達成，未新增任何本機獨立檔案或 wrapper（過程中曾一度計畫替本機非 git 管控的
`C:\ClaudeCode\work-script\synology-git-backend\` 副本與 `script-steward.ps1` 加新能力，QA 審核
發現與該檔案自身的既有駁回紀錄同構，改用 AskUserQuestion 問使用者後改向，兩份本機檔案的去留
另案處理，見 spawn_task task_adfc8d9e）。

**背景**：2026-09-05 一輪對話（起因是另一個 governed asset `permission-lifecycle` 被誤在未經 `asset-set` 治理下直接改成「全域封鎖 commit/push」，已被使用者要求 revert 並重新設計）中，使用者提出根本問題不是「該不該擋 commit」，而是「多個 session 同時對同一個檔案做內容編輯」才是真正的衝突根因——對不同檔案編輯只要不 `add -all` 就能簡單避開。原本設想用「lock 檔＋agent 主動查/登記/事後解除」的模型，但使用者明確否決：「agent 主動查、登記、事後解除，這件事情辦不到，所以走這條路注定是死路，hook 鎖死只能走 script，「script 呼叫期間內部自動拿放」才是真的解決」——也就是保護必須整個包在單一 script 呼叫內部完成，不能依賴 agent 跨 turn 記得做某件事。

透過 `/grill-me` 逐輪確認：這個問題的正確歸屬是 `synology-agent-workspace-maintain`（`synology-git-backend.ps1` 本來就是本專案唯一入口），不是 `permission-lifecycle`；且 `write` action 現有的 baseline-hash sidecar 保護（remote 內容變了就拒絕覆寫，`-Force` 才能繞過）已經是這個機制的雛形，這次要做的是把它從「單檔 write 的被動檢查」延伸成「fetch 最新內容 → 比對 baseline → 套用 agent 提供的新完整內容 → 寫入 → commit(+push) 一次呼叫全包」的主動原子動作。

**需求**（逐項已由使用者 Q&A 確認，非本輪臆測）：

1. **範圍**：只限 `claude-skills` 這個 repo（本資產本來的範圍），不擴及其他 repo 或任意本機檔案。
2. **輸入介面**：跟現有 `write -LocalFile` 一樣吃**完整新檔案內容**，不是 diff/patch。
3. **衝突處理**：一旦偵測到 remote 內容自 agent 上次讀取後已變動（baseline hash 不符），**整個呼叫 hard-fail**，把最新 remote 內容回傳給 agent 重新讀取、重新編輯、重新呼叫——**不做自動 merge、不自動重試**，因為內容合併的正確性只有 agent／使用者能判斷。
4. **`-Force` 逃生門保留**，但每次使用都必須是使用者當下的真實授權，且使用者輸入的授權文字長度必須**超過 5 個字**（避免一個空泛的「好」被誤判為授權）——這個長度檢查如何落地見下方「相依項目」。
5. **單檔為單位**：一次呼叫只處理一個檔案（比照現有 `write`），不做 batch 多檔案。commit/push 語意比照現有 `publish`：push 失敗（例如上游維護窗口）只警告、不影響本地 commit 的成立。

**相依項目（另案，不在本項目範圍內執行，但需銜接）**：`permission-lifecycle` 需要**另開自己的 `/project-run` Contract**（非本專案 Contract 底下的子項），新增兩條 §B 硬 deny hook 規則：(a) 擋任何繞過這支新動作、直接 raw ssh 對 claude-skills repo 做 git commit/push 的行為；(b) 硬性檢查呼叫端使用 `-Force` 時，是否有對應的使用者當輪輸入且長度 >5 字（技術上透過 PreToolUse hook 讀 `transcript_path` 取得最近一句使用者輸入來檢查，非行為準則、非本 script 自己判斷）。這條 hook 規則的內容需要引用本項目新增動作的實際命名/呼叫方式，因此**執行順序**是本項目的動作先做出來，permission-lifecycle 那條 Contract 才能真的把規則寫對。

---

