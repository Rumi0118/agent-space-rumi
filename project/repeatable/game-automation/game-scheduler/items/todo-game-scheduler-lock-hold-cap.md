# game-scheduler-lock-hold-cap（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-lock-hold-cap`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-scheduler-lock-hold-cap/`（6 個文字檔）。
- 個資已換成佔位符。

---

## Contract
objective: Nikke／GF2 持鎖超過上限時，排程器停掉持鎖那一支、經 RemoteReboot 重開遠端筆電後放鎖；拿掉「0–4 點不觸發」。
inherits: project/repeatable/game-automation/game-scheduler/items/todo-lock-hold-cap-force-recover-20261214.md（步驟與使用者裁示原話）
targets:
  - <DROPBOX-ROOT>\Game\game-scheduler\{SKILL.md,game-scheduler.ps1,deploy.ps1,CHANGELOG.md}
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\RemoteReboot.sikuli\RemoteReboot.py
  - project/repeatable/game-automation/game-scheduler/**
  - plans/game-scheduler-lock-hold-cap/**
outcomes:
  - id: O1
    kind: audit
    statement: item「超過上限之後」的 5 步與「拿掉 hour<4」在離線／dry-run 下逐項檢查
    scope: 6 項（步驟 1–5、拿掉 hour<4）
    verification: 每項有一筆 dry-run 或解析結果；不殺真行程、不重開筆電
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 部署後排程器存活且正常 tick，部署當下在跑的遊戲行程不受影響
    verification: 部署輸出「部署完成」、log 有新的 Tick、部署前後遊戲 java PID 相同
completion: all outcomes GREEN

## Evidence
- O1 GREEN：`evidence/dryrun-output.txt`（dryrun.ps1，26 PASS／0 FAIL，步驟 1–5 與拿掉 hour<4；行程與啟動皆為假的）；`evidence/takeover-test.txt`（RemoteReboot 接手與一般模式單跑，OpenRemote 分支停用、BasePath 指向暫存）。
- O2 GREEN：`evidence/deploy-output.txt`（「部署完成」）、`evidence/first-tick.txt`（11:57:13 Tick start → 11:57:14 Tick done）、`evidence/after-processes.txt`（Nikke 7844、Ankulua 16320、fix1214 12156 與部署前相同）。
- 未涵蓋：真實超時的停止與重開遠端筆電尚未發生過。
