# hook 的 synology-git-backend 常駐授權會放行整串複合指令，不只 backend 那一段

## 現象

2026-11-09 /close-check-rumi 步驟 7（/permissions-organize）跑 `whitelist-log-groups`，`synology-git-backend-standing-auth` 這一組有 31 筆。其中有些放行的指令是複合指令，除了 backend 那一段，還帶著別的段落，例如 `python -I -c` 寫 filemap.json、`echo '[...]' > fm-wiki.json && ...`、`cat > $TEMP/aac-fm1.json <<EOF`。

原因在 `agent-space-rumi/skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1` 第 126–164 行。規則 (b) 先比對 `-Force`（`elseif ($cmd -match '(?<![\w-])-Force\b')`），再呼叫 `Test-StandingForceAuth $cmd`。這個函式拿整串 `$cmd` 判斷，判定通過就把整串設成 `$authorized = $true`，並記錄 `whitelistReason='synology-git-backend-standing-auth'`。結果是只要整串裡有一段符合常駐授權，其他段落也一起放行，不會再個別檢查。

```reverify
check: grep -c Test-StandingForceAuth C:/Users/Synology/.claude/agent-space-rumi/skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1
still-true-if: contains 2
```

## 為什麼 agent 不能直接處理

hook-pretooluse-block.ps1 是 permission-lifecycle 的 governed asset，修改要走 /asset-set＋/execute-division。另外要決定授權範圍怎麼收窄：要逐段判斷，還是限定整串只能有 backend 一段。這會影響既有的發布流程，屬於設計取捨，收尾 session 不能代為決定。目前觀察到被一起放行的段落都是寫暫存 JSON，沒有破壞性。

## 建議下一步

1. 走 /asset-set＋/execute-division 修改 `Test-StandingForceAuth`：把指令依 `;`、`&&`、`||`、`|` 和換行切段，只有含 `-Force` 的那一段需要符合常駐授權。其餘段落交回一般的 deny 規則判斷，不能因為同一串有 backend 段就一起放行。
2. 加回歸測試，至少要有這兩個案例：(a) backend 段落接一個遞迴強制刪除段落，必須擋下；(b) 只有 backend 段落，必須放行。
3. 修完後跑 `whitelist-log-groups`，確認新的放行紀錄都只有 backend 段落。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：permission-lifecycle hook 的 Test-StandingForceAuth 會把整串複合指令一起放行，要改成逐段判斷
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
