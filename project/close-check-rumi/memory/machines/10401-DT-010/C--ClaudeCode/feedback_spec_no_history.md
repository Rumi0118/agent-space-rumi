---
name: feedback-spec-no-history
description: 寫 SPEC 只寫現行規則，不寫歷程（日期、使用者原話引用、改了什麼、拿掉什麼）
metadata:
  node_type: memory
  type: feedback
  originSessionId: 05fe28c4-f35f-42c0-a9bc-d942f76b5020
  modified: 2026-11-02T03:25:09.726Z
---

SPEC 只寫現行規則本身，不寫歷程：不放「2026-xx-xx 裁示」、使用者原話引用、「改成／拿掉先前的…」這類敘述。出處與歷程放 item、USER-PROMPT.md 或 Session Log。

**Why:** 2026-11-02 預覽 token-saving SPEC 改寫時，使用者回「SPEC 不寫歷程 / 你又忘記了」——已經講過不只一次。

**How to apply:** 擬 SPEC 條文（含 AskUserQuestion 預覽）前先把日期、引號原話、變更說明全部拿掉；需要出處時寫進對應 item。相關：[[feedback-dont-restate-info-already-documented-elsewhere]]
