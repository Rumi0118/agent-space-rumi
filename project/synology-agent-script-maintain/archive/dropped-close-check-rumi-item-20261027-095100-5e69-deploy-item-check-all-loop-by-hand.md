# deploy-item.ps1 沒有一次檢查全部 manifest 項目的模式，verify 要逐項迴圈呼叫

## 現象
- 2026-10-27 `/framework-verify` 要對 `manifest/install-items.json` 的 41 個項目逐一 `deploy-item.ps1 -Op check -ItemId <id>`，`/space-verify` 另有 12 個；每次都是一個新的 powershell 程序，兩邊共 53 次啟動，且每輪都要先用 python 另外把 id 清單從 manifest 讀出來。
- 這是不需要判斷的固定動作：輸入是 manifest，輸出只需要「非 OK 的項目與狀態」加一行總數。

```reverify
check: nas grep -F "Op check -All" /home/jenkins/agent-framework/skills/framework-lifecycle/SKILL.md
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- `deploy-item.ps1` 與 `framework-lifecycle` SKILL 是共用治理資產（agent-framework），收尾 session 不能直接改；要走 `/asset-set` + `/execute-division`，並且 `/framework-verify`、`/space-verify` 兩個 command 的流程文字要同步改。

## 建議下一步
- `deploy-item.ps1` 的 `-Op check` 新增 `-All`：在同一個程序內讀 manifest，逐項檢查，只印非 `OK` 的行與 `checked=N nonOK=M`，有非 `OK` 時結束碼非 0；保留原本單項行為不變。
- `/framework-verify`、`/space-verify` 步驟 2 改成呼叫 `-Op check -All`。
- 驗收：對現有 41／12 項各跑一次，結果與逐項迴圈相同；故意讓一項 MISMATCH 時被列出且結束碼非 0。

## 2026-10-27 捨棄（/auto-project-run 第 13 輪）

使用者 2026-10-27 裁示刪除。
