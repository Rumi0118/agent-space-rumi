---
name: feedback-permission-lifecycle-force-keyword-yunxu
description: permission-lifecycle hook 擋 -Force 時，真正要求的授權關鍵字是「允許」（非「強制」），且必須是使用者直接在對話框打字的訊息，AskUserQuestion 的選項答案不算數
metadata:
  node_type: memory
  type: feedback
  originSessionId: e9ca90ef-d191-4429-be05-2638fdf0b1a1
  modified: 2026-09-30T04:29:09.407Z
---

任何 Bash 指令帶 `-Force`（例如 `deploy-item.ps1 -Op create ... -Force`、`Remove-Item -Force`）都會被 `permission-lifecycle` 的 PreToolUse hook（`hook-pretooluse-block.ps1` rule b, v1.12.0+）攔下，要求「使用者在本輪對話中明確輸入包含關鍵字、超過 5 字元」的授權文字才放行。

實際比對邏輯（讀 source 確認）：關鍵字是 **「允許」**，不是「強制」或其他望文生義的字。且 hook 是讀 transcript_path 裡最近一則「真人」訊息文字去比對，透過 `AskUserQuestion` 工具收到的選項答案（即使文字裡包含「允許」或「強制」）不會被算作這輪的授權訊息——只有使用者直接在聊天框輸入的原始文字才算數。

**Why**：hook 原始碼註解自述這是刻意的不對稱設計（寧可誤擋、不可誤放，因為漏放等於整個 stale-baseline guard 被繞過）；曾在 2026-09-30 的 agent-space-rumi 安裝任務中因為先猜錯關鍵字（以為是「強制」）浪費使用者一次重打。

**How to apply**：任何需要對使用者要求 `-Force` 授權的場合，直接請使用者輸入「允許...」開頭、超過 5 字的句子，不要用 AskUserQuestion 代替、也不要自己猜別的關鍵字。若 hook 版本更新導致關鍵字或比對邏輯改變，以 `~/.claude/hooks/permission-lifecycle/hooks/hook-pretooluse-block.ps1` 原始碼為準重新確認，不要依賴這則記憶裡的舊字面。關聯 [[feedback_cp_keyword_match_user_friction]]（同一類「別逼使用者重打」的教訓）。
