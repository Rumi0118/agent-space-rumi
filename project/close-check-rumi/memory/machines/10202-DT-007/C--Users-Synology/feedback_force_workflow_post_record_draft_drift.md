---
name: feedback-force-workflow-post-record-draft-drift
description: force-workflow SKILL 的 step-done 後若再改 draft 檔案，state.json 快照與 disk 現況會產生 drift；director script 只允許 currentStep 向前不能回改，須另定「以 disk 為準 + audit_notes 註記」的補救準則
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f851c800-51aa-4b17-976d-c3585ec00df5
  modified: 2026-08-06T02:04:08.486Z
---

Force-workflow 型 SKILL（asset-governance / permission-lifecycle 等）用 director script + `_state/*.json` 存 evidence 快照。**問題**：step-N `step-done` 記入 state 後，若後續發現 draft 檔案漏了東西再回頭改 disk，state.json 內的 evidence 快照就與 disk 現況 drift；下次 step-done 只能給 step-N+1（`Step order violation: expected step N+1, got -Step N`），無法回填 step-N。

**Why**：本 session 撞到——asset-governance v2.4.0 update 走到 Step 11 才發現 draft-README.md 漏了 `## Contract` 段（Step 3 evidence.contract 非空應觸發插入）；已 record 的 Step 10 evidence 快照裡 readme_md 就是舊版。currentStep 已推進到 11，`-Action step-done -Step 10` 直接被 script 拒絕。強制回頭只能 `-Action reset`（重跑 1-10 全部）。

**How to apply**：
- **起草時要一次到位**：Step 10 draft 檢查 evidence.contract 非空 → README 有沒有 ## Contract；evidence.extra_files 含 .ps1 → BOM 是否處理；等等，全部在 step-done 之前 self-audit 完
- **若真的 drift 了**：兩條路
  - (a) `-Action reset` 從頭跑（乾淨但貴）
  - (b) 承認 state.json 快照過舊，Step 12 write-to-staging 用 disk 上的**最新** draft（因為實際產出以 staging 為準），並在 Step 11 audit_notes 明文寫「Step 10 快照 vs disk 現況的 drift + 為何 disk 版本為準」——保留稽核軌跡
- **Step 10 draft 建議放檔案不放 evidence.drafts 字串**：evidence 帶 file-ref 更新只改檔不改 state。（但 asset-governance 現行 schema 要求 inline 字串，這是後續 minor bump 可考慮的方向。）

**通用性**：任何「director script + checkpoint state + 順序推進」型 SKILL 都會遇到——不是 asset-governance 特有 bug，是這類 workflow 的通用取捨。

**相關**：搭配 [[feedback-governance-updates-walk-own-workflow]] 使用；本觀察落點於 07-plans/workflow-observations-collector.md「觀察 P」。
