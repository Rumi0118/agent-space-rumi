# item 83：`project-running-maintain` 的 `todo-cov-tests-conflict-with-skill-md-current-text` 卡在 Plan QA Gate：M3 與 m1–m4 待裁示，item 檔案 State Tracker 內容已過期

來源：`/close-check-rumi` 2026-10-07 步驟 5，彙整同一 session 前段 `/project-run` 的未完成狀態。

## 現象

- 該 item（Tier 1 heavy path，目標：讓 RED 測試 `cov-execute-item-8`、`cov-agent-framework-12` 轉 GREEN，改 `agent-framework/skills/project-run/SKILL.md` §2 並升版 v2.12.2，不放寬任何測試）已完成 Contract、Plan、Plan QA Gate 的機械檢查（`check-plan-covers-contract.ps1` 綠）與 `qa-coverage-verifier` 審查；M1、M2 已裁示並落地到 Plan。
- 尚未裁示：
  - M3：何時 push（建議：本機修改與 commit，全部測試綠後給使用者看摘要，同意才 push），以及 regression／publish 兩個子項需要 RED／GREEN 判別方式。使用者對此 AskUserQuestion 回覆「等下一個指示」，未答覆。
  - m1–m4：次要缺口尚未逐條回報。
- Execute 階段尚未開始，agent-framework 仍在 `4106c13`，`SKILL.md` 仍為 v2.12.1。
- 該 item 檔案 `items/todo-cov-tests-conflict-with-skill-md-current-text/item.md` 的 State Tracker 仍寫「待決定：無」「下一步：build-execute-target → Plan QA Gate」，與實況不符。

## 為什麼 agent 不能直接處理

- M3 牽涉對共用治理檔案（agent-framework）的發布授權，屬 `project-run` §6 規定必須先問使用者的情境；使用者兩度未答覆，agent 不可自行推定。
- Plan QA Gate 規則：一次只向使用者回報一個缺口，不自動改寫 Plan。
- 使用者另有指示：投影片相關項目先不要動；§10 持久化相關項目維持不動。

## 建議下一步

1. 下一次 `/project-run` 進入該 item 時，先讀其 item.md，第一件事把 State Tracker 改成「待決定：M3、m1–m4」，再向使用者逐一詢問 M3（附上建議做法）。
2. M3 裁示後依序：更新 Plan 並 commit、重跑 `check-plan-covers-contract.ps1`、Execute（SKILL.md 三處修改＋升 v2.12.2、五個版本測試更新、USER-PROMPT.md 附加使用者原話、regression 對 `4106c13` 快照、publish 僅在使用者同意後）、QA（`check-references.ps1`、`qa-coverage-verifier` 事後審查、§11 重跑）、收尾（改名 `done-`、移入 `archive/`、更新 STATE.md、發布 agent-workspace）。
3. 收尾時向使用者說明：slides DANGLING 列與 §10 持久化項目依其指示未動。

## 解決紀錄（2026-10-07）

使用者在後續 `/project-run` 授權 commit＋push 並裁示 slides 相關一律不動；該 item 已走完 Execute／QA／收尾：agent-framework `924e76f`（project-run SKILL v2.12.2），agent-workspace `46bcb5f`（item 封存於 `project-running-maintain/archive/done-cov-tests-conflict-with-skill-md-current-text/`）。本項的「待裁示」前提已不存在，結案。
