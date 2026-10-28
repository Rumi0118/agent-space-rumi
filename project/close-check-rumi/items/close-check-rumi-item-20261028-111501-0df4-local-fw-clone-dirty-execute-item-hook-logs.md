# 本機 agent-framework clone 因 execute-item hook 執行期 log 未追蹤而 DIRTY，`/framework-install` 拒絕

## 現象
- 2026-10-28 `/close-check-rumi` 步驟 2：本機 `C:/Users/rumilu/.claude/agent-framework` fetch＋`merge --ff-only` 後 HEAD＝origin/master＝NAS＝上游 0acad438b7657f8a6566099a3b3ba2bb3677a42f，唯一異動是兩個未追蹤檔：`skills/execute-item/hooks/allow-log.jsonl`（1424 B，最後修改 10-28 05:39:34）、`skills/execute-item/hooks/deny-log.jsonl`（961 B，10-28 05:39:27）；`git check-ignore` 顯示兩者未被忽略。
- 因此步驟 3 `/framework-verify` 的 sync-status＝DIRTY，`/framework-install` 依規則對 DIRTY 拒絕執行，部署層未檢查、未補建。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-framework status --porcelain
still-true-if: contains hooks/allow-log.jsonl
```

## 為什麼 agent 不能直接處理
- 兩檔是 execute-item hook 在 clone 內寫的執行期 log，來源 session 不明（05:39，非本 session）；依「他人併發內容不碰」不刪不搬。
- 根本修法是改 agent-framework（把 log 移出 clone 或加 `.gitignore`），本地 clone 是唯讀鏡像，修改須在 NAS 端走該 skill 的維護流程，不屬收尾範圍。

## 建議下一步
1. 在 agent-framework 的 execute-item 維護流程中：hook log 改寫到 clone 外的資料目錄（比照 permission-lifecycle 的 data dir 作法），或於 `.gitignore` 加 `skills/execute-item/hooks/*.jsonl`，並經 NAS 發布。
2. 發布後本機 ff，確認 `/framework-verify` 回 OK，再跑一次 `/framework-install` 檢查部署層。
