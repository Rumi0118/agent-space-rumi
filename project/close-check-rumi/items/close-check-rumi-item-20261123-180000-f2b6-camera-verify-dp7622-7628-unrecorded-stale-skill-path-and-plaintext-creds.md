# surveillance-device-pack-camera-verify：DP#7622/7628 案例未記入 STATE、README 的 SKILL 路徑失效、WorkPlus issue 內含明文帳密

## 現象

2026-11-23 使用者要求用 `/home/jenkins/agent-workspace/svs/surveillance-device-pack-camera-verify` 檢查 WorkPlus DP#7622、DP#7628（MATRIX SATATYA MIDR80FL28CWP）與三份 Office 文件（`1AjiQW6nucx0iS78kZawzdMaPrHVm3RX`、`1AlTvffEkxGOKL5OLEtcOawcQSRPjxY2`、`1AlU2fvWajrgAwdWSgAM5tLT7vPRpClE`）有沒有問題。分析已在該 session 回報，但留下三件事：

1. 該專案 `STATE.md` 的「已完成」只有案例 1（DP#7550 / DP#7564），沒有這次 DP#7622 / DP#7628 的案例與結論；本次 session 沒有寫入該專案（不是 close-check-rumi 的專案，歸屬屬 svs）。
2. 該專案 README 引用的 SKILL 路徑 `claude-skills/03-skills/...` 不存在，實際位置是 `/home/jenkins/agent-knowledge/issue-verify/...`，下次依 README 載入會失敗。
3. DP#7622 / DP#7628 的 issue 與留言內含測試機明文帳密。本次匯出的暫存檔已移到 `C:\ClaudeCode\tmp\.trash\20261123\tmp-cam`（含帳密，勿提交、勿外傳）。

```reverify
check: nas grep -c 03-skills /home/jenkins/agent-workspace/svs/surveillance-device-pack-camera-verify/README.md
still-true-if: nonempty
manual: STATE.md 是否已補 DP#7622/7628 案例、issue 內帳密是否已清除，需讀專案內容與 WorkPlus 判斷
```

## 為什麼 agent 不能直接處理

- 案例結論的收錄與 README 修路徑屬 svs 專案的內容異動，收尾流程只負責記錄，不在其他專案內動手；案例的「待釐清」判斷需要熟悉該機型的人確認。
- 明文帳密在 WorkPlus issue 上，要不要請提交者改密碼、編輯 issue，是使用者與測試環境管理者的決定；agent 不替他們改 issue 或密碼。

## 建議下一步

1. 在 svs 專案開 session，把 DP#7622 / DP#7628 的比對結果（以 camera-capability-checklist-gap 的三向交叉驗證為準）補進 `STATE.md` 的「已完成」，同時把 README 的 SKILL 路徑改成 `/home/jenkins/agent-knowledge/issue-verify/...`。
2. 通知 DP#7622 / DP#7628 的提交者：issue 內有明文帳密，建議改密碼並編輯 issue；確認後把 `C:\ClaudeCode\tmp\.trash\20261123\tmp-cam` 以 `archive-move` 處理或刪除。

## 附註：一致性腳本既有誤報

`check-state-items-consistency.ps1` 對本專案固定輸出 `LEFTOVER: items/README.md` 並 exit 1：`items/README.md` 與 `archive/README.md` 同名，被 `Get-LeftoverKey` 判為「已封存的殘留」。SKILL 宣稱排除 `README.md`，但 LEFTOVER 判斷（腳本約第 98–112 行）沒有排除。與本 item 無關，為腳本缺陷；建議下一步：在 LEFTOVER 掃描加上略過 `README.md` 與 `_` 開頭檔案（project-run skill）。STATE 補列與 DANGLING/ORPHANED 檢查本身已通過。
