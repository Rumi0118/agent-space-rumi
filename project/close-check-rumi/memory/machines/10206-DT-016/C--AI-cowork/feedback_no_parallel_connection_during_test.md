---
name: feedback-no-parallel-connection-during-test
description: 背景互動式測試 session 跑起來時，不要對同一台受測機器另開第二條連線做診斷，會打斷正在跑的連線
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f2d05e70-5c25-4739-b6ee-f0454814ce21
---

當一個互動式 SSH（或其他 stateful）session 正在對某台機器跑背景測試時，**不要另外再開第二條連線去同一台機器做狀態診斷（`ps`、檢查程序等）**。

**Why**：曾經在一個跑到一半的 VPN 連線測試（[[srm-vpn-plus-server]] 的第 53 項，traceroute 階段）還在執行時，另外開了一條新的 SSH 連線上去想確認程序是否卡住，結果這個動作本身就把原本正在跑的連線／session 狀態打斷了，導致測試中斷、後續輸出停滯，誤以為是測試邏輯本身的問題，實際是自己的診斷動作造成的。

**How to apply**：
- 背景任務跑起來後，只透過同一條已建立的連線讀取進度（例如持續讀取它寫出的 log 檔），不要再開新連線去同一台機器戳它
- 真的需要診斷時，先等這一輪測試完整結束（看到明確的完成或失敗訊息）再連
- 這條規則不限於 VPN 測試，任何長時間跑的互動式 remote session（SSH shell、telnet、序列埠等）都適用
