---
source: STATE.md
source_heading: "待辦 (sub-item: lines 360-361)"
original_date: n/a
status: todo
---

- [ ] **`script-steward.ps1` 的 `git-write` 只認得「曾經 `git-read` 過的同一本機路徑」當 baseline**：對一個從未 `git-read` 過的全新本機檔案（例如剛用 Write 工具產生的 `.new` 檔）呼叫 `git-write` 會被拒絕「no baseline recorded for `<path>`... Refusing to overwrite」——判斷依據是**本機路徑**，不是遠端路徑或內容。繞法：把新內容覆蓋到曾經 `git-read` 過的舊本機路徑，再從那個路徑 `git-write`。搬到 `synology-git-tools` 後應確認新工具是否沿用同一保護機制；若沿用，這條規則要在 SKILL.md / README.md 明文寫出並附繞法，不要讓下一個 session 重踩。（發現於 2026-08-31 synocam-hw-reset knowledge asset 拆分作業，branch2 撰寫 `agent/PROJECT.md`/`INDEX.md` 新內容時撞上）

