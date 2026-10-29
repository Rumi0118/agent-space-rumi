---
name: feedback-no-ai-commit-synocam-source-repos
description: AI 禁止對 /home/jenkins/SynoCam/source/ 下三個 repo（python-synocamlib、python-synowebapi、python-synodeploy）提交 commit；公司規定，使用者本人負責提交
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d1c721a4-86f3-43fc-ba83-647a8f0b3fc5
  modified: 2026-09-20T17:38:30.108Z
---

`/home/jenkins/SynoCam/source/` 下三個 repo 一律禁止 AI（含任何被派出的 subagent）直接 `git commit`/`git push`：
- `python-synocamlib`（`origin` 個人 fork 與 `upstream` 官方 repo 皆同）
- `python-synowebapi`
- `python-synodeploy`

**Why:** 使用者明確告知這是公司規定（受追究風險），不是單一 repo 的個別限制。第一次違反發生於 `python-synocamlib` commit `ca520d5`（已 push），使用者要求 `git revert` 退回（見 [[project_synocam_svs_camera_api_mismatch_handoff]] 相關 SynoCam 專案脈絡）；隨後使用者明確擴大範圍至另外兩個 repo，並說明正確工作方式是：**先在 DS725+（Jenkins CI master，見 [[reference-synocam-test-env]]）本機把修復改好/驗證**，再由使用者本人決定何時/如何提交到這三個 repo，AI 絕不代為提交。

**How to apply:**
- 任何涉及這三個 repo 的程式碼修復，一律只在 DS725+ 本機工作目錄修改檔案（不 `git add`/`commit`/`push`），或以 diff／patch／文字說明形式交付使用者，由使用者自行決定何時提交。
- `/project-run` 或任何 subagent 針對這三個 repo 撰寫 Contract／Plan 時，outcome 措辭需明確排除「commit 到該 repo」這個動作本身；verification／evidence 可用「DS725+ 本機檔案已改好、靜態比對／單元驗證通過」，不可用「commit XXX 已 push」作為完成證據。
- 若任務範圍原本預期要 commit 到這三個 repo 之一，視為與此規則衝突，應中止並回報使用者，不能自行改用其他 repo 或跳過提交假裝完成。
- 派工背景 agent 時，若任務涉及這三個 repo，必須在派工 prompt 中明確寫入本禁令，不能只靠 agent 自行發現。
