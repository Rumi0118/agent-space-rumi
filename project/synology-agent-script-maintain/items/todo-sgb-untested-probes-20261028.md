---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 尚未測的探測（退化 -Paths／注入、15 個 action ssh 失敗、permission hook 提示）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- N1：退化的 `-Paths`（空、含空白、含 shell 特殊字元）與注入探測。
- 15 個 mutating action 在 ssh 失敗下的 stub 探測。
- 探測腳本含字面 `-Force` 會被 permission hook 擋；補一份不含該字面的探測寫法說明（不繞過 hook）。
