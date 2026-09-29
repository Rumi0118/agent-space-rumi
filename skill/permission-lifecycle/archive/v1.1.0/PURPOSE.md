## 使用者原文

「我想要建立一個 SKILL 來管理 allow once 和 always allow 的困擾
因為現在執行一直在點 allow 非常的惱人
想要有一個 SKILL 來處理這件事情

首先第一步
想法是會重複的動作統一寫一隻 script 來運作他
這樣 allow 就是統一入口只需要允許那隻 script
然後接下來可能如果有不同地方不同操作
有幾種發展方向
可能是不同地方不同 script
或者統一都集中在同一個解決全部

第二步
就是有些在 script 以外的步驟免不了
會需要有統整歸納跟分析
等累積到一定程度的話就把他想辦法整理成 script

第三步
根據經驗有很多 allow rule 可能是一次性的
過去就用不到了
這種就要想辦法把他從 allow rule 移除

核心目標就是一句話
想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄

我們現在應該會有一些可以參考的內建作法
在 synology git 上面應該也會有
這些就是參考，因為就我知道那些都是小範圍的
我要做一個全新的可以涵蓋全範圍的」

（追加，2026-07-23）
「要硬強制（Claude 不小心還是嘗試），可以加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑
這個想要加」

---

## 背景

Permission prompt 頻繁中斷工作。有兩種類型：
1. **一般操作**：可以 always-allow，但沒有統一入口，規則散亂、累積越來越多
2. **allow-once only 操作**：Claude Code 不允許永久 allow（破壞性指令、寫入系統路徑等），每次都跳出來

現有工具（built-in `fewer-permission-prompts` skill、repo 的 `permissions-audit-hook`）範疇小，沒有統整管理。

---

## 目標

1. 讓 allow rule 不跳出來中斷工作
2. 運行要有整理記錄（每日快照、稽核流程）
3. 識別並清理一次性、不再用的 stale rule
4. allow-once only 操作由 hook 硬攔截，讓 Claude 主動改走替代路徑

---

## 非目標

- 多機通用設計（單機，其他機器要用請自行載入並解矛盾）
- 完全自動化（稽核步驟保留人工確認，不自動刪 rule）

---

## 設計決策

- **Script Gateway**：`C:\ClaudeCode\work-script\` 已有 blanket allow rule，新 script 進去就不需要另加 rule
- **行為規範優先，hook 作硬保底**：SKILL.md 的 allow-once 清單要求 Claude 主動迴避；PreToolUse hook 作最後攔截防線
- **Session-based staleness**：快照以 session 為單位（每日去重），判斷 stale 用「最近 20 筆快照是否出現」
- **watermark 本機存放**：不依賴 workflow-backup 或多機共用設定，watermark.json 存在本機 work-script/permission-lifecycle/
