---
description: Rumi 個人版 session 收尾：/close-session-check 疊加個人化收尾規則，加驗 4 個 repo 的 clone 乾淨度，並串接 framework-verify 與 space-verify。
---

# /close-check-rumi

依序執行下列四步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。

## 1. 個人化 session 收尾檢查

執行 `/close-session-check`。其既有四個 intent 的判斷邏輯不變，只在本次執行疊加下列「Session 收尾要求」作為補充規則——規則對應到既有 intent，不新增 `§X` 段落：

> 【Session 收尾要求】
> 1. Intent 2 中不需要 LLM 介入的固定動作，加入待辦存到 `/home/jenkins/agent-workspace/personal/Rumi/synology-agent-script-maintain`。
> 2. 封存後才刪：殘留檔（Plan/Evidence/Draft）有保留價值 → 依規定封存；不知道存哪裡可以存 `/home/jenkins/agent-space-rumi/archived`。刪除原始檔＋新增 tarball 路徑必須同一個 commit 發布。
> 3. 只刪零價值本地檔：本地檔無額外價值，或已完成封存 → 才可刪除。「遠端已有 commit」不算零價值的理由。
> 4. 刪除被擋 → 不跳過：Hook 攔截或指令失敗 → 移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`，之後再清。
> 5. `/wiki-save` 兩層，各自獨立觸發：
>    - 第一層：每個具體發現，當下直接存檔，不用等其他事做完。
>    - 第二層：Intent 1-4 掃描一輸出完，立刻做整串對話的通盤回顧＋ `/wiki-save`。不等使用者回覆、不等 Intent 4 項目處理完，這層沒有前提條件。

## 2. 四個 repo 的 clone 乾淨度檢查

對下列四個 repo 各自檢查：本地無未提交異動、與遠端同步（非 dirty、非落後/領先於 remote）：

- `/home/jenkins/agent-framework`
- `/home/jenkins/agent-knowledge`
- `/home/jenkins/agent-workspace`
- `/home/jenkins/agent-space-rumi`

有 repo 不乾淨時列出該 repo 與其髒污內容，不代為修復。

## 3. agent-framework 部署驗證

執行 `/framework-verify`。

## 4. agent-space-rumi 部署驗證

執行 `/space-verify`。

## 5. 回報

彙整步驟 1-4 的結果為一份結構化報告，回報給使用者。本 command 全程只讀，不修改任何內容。
