---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 文件與訊息字面對齊（-Force、safe_next_action、autostash 歷史、AC6、--stat 陷阱）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- `-Force` 字面：Contract AC12 vs SPEC 的 `-Force` 處理（item AC18 CONFLICT 3，本輪 SPEC 優先、不改產品）；通用 `safe_next_action` 與「pass -Force」類訊息（QA F4、F5）；README／SKILL 的「wrapper always passes -Force」。
- `--autostash` 歷史文字：`synology-git-backend.ps1:36`、`:48`、`README.md:13`。
- AC6 字面 vs 範圍限定的 `git add -A -- <paths>`（讓 Contract 字面與實作一致）。
- companion 退役後遺失的 `--stat`／`--numstat` 截斷陷阱說明，補回 SKILL。
完成條件：上述各處字面與 SPEC 一致，`tests/self` 與 `check-sgb-spec.ps1` 仍綠。
