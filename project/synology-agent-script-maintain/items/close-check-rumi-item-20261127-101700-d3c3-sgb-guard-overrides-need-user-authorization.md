# synology-git-backend 的強制旗標與忽略噪音旗標被 hook 擋下，收尾自動流程遇到 BASELINE_REFUSED／NOISE_REFUSED 只能走替代路徑

## 現象

2026-11-27 /close-check-rumi 步驟 3：`nas-commit-native` 回 `NOISE_REFUSED`（NAS 有 `__pycache__` 等噪音）；`snapshot-backup -Align` 對齊後再發布回 `BASELINE_REFUSED`，加強制旗標被 permission-lifecycle hook 攔截（需使用者在對話中明確授權），改用 `-BaseCommit <HEAD>` 成功。忽略噪音旗標同樣需使用者授權，本輪未使用。結果無資料遺失，但流程多繞兩次。

```reverify
check: grep -c BaseCommit C:/Users/rumilu/.claude/skills/synology-git-backend/SKILL.md
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

這兩個旗標會繞過 backend 的保護（基準漂移、噪音偵測），hook 設計為必須使用者明確授權；收尾時沒有人可授權，agent 不得自行繞過。

## 建議下一步

在 git-fix SKILL 的 Part A 步驟 3 補一行：遇 `BASELINE_REFUSED` 先用 `-BaseCommit <當前 HEAD>`（確認為 upstream-only 變動），遇 `NOISE_REFUSED` 先 `snapshot-backup -Align` 清噪音；不要嘗試強制或忽略噪音旗標。由 synology-git-backend 維護 session 評估是否讓 `nas-commit-native` 對已知噪音（`__pycache__`）自動略過。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：sgb 的 BASELINE_REFUSED／NOISE_REFUSED 強制旗標被 hook 擋下，建議改 git-fix SKILL Part A 流程；屬 git-fix 與 backend 流程缺陷
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
