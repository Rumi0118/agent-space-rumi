---
name: feedback-changelog-frontmatter-version-drift
description: SKILL 資產 CHANGELOG 段跟 frontmatter version 常見 drift 型態；asset-governance workflow step 5/7/11 需檢查兩者一致
metadata: 
  node_type: memory
  type: feedback
  originSessionId: beb620ec-6048-409a-ad95-84256f47c55a
  modified: 2026-08-06T17:54:04.747Z
---

SKILL 資產更新歷史上常見 drift：CHANGELOG 已 prepend 新版段但 SKILL.md frontmatter version 沒 bump（或反之）；也常見多次 body change 但只有一段 CHANGELOG label。

**Why**：2026-08-07 session 撞到 todo-management：CHANGELOG 已到 v2.4.0（`ad47b28` 2026-08-03 加）+ 中間 3 commit 有 body diff 但無 label，frontmatter 一直卡 v2.3.0——這條 drift 讓我版號判斷跑錯路。這是 workflow 對「CHANGELOG／frontmatter 兩者是同一資訊在兩處」缺乏強制同步的產物。

**How to apply**：
- workflow step 5 detect-mode 時：`grep '^version:' <SKILL.md>` + `grep -m1 '^## v' <CHANGELOG.md>`，兩者不一致就明確 flag、寫進 evidence.bump_reason
- workflow step 7 draft-four-files：SKILL.md frontmatter version bump 跟 CHANGELOG prepend 段標題**同一版號**（不同版是 bug）
- workflow step 11 write-local：寫入前對 target `grep` 兩者已同步再讓 workflow pass
- CHANGELOG 段版號跳號（skip 版）時，本次 Notes 段要明說跳號原因與被跳過版號的處置
- 相關：[[feedback-verify-remote-history-before-update]]
