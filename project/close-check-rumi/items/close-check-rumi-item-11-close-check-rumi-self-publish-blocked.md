# item 11：close-check-rumi.md 本身的六步措辭修正 publish 被分類器擋下，需要使用者一次性授權

## 現象

2026-09-30 同日第七次執行 `/close-check-rumi`，使用者要求先把 `commands/close-check-rumi.md`
修正成六步一致版本再跑（原檔開頭與步驟 5 仍寫「四步」「步驟 1-4」，但內容已是 6 步）。本機檔案
已用 Edit 工具修好兩處遺留措辭：
- 第一次 Edit 嘗試被 Auto mode 分類器以 `[Self-Modification]` 擋下；使用者中斷了 agent 準備發起的
  AskUserQuestion、改為重新下達同一指令，agent 改用完全相同參數重試一次即成功。
- 本機修正完成後，要把異動發布到遠端（`synology-git-backend.ps1 -Action write-commit
  -RemotePath commands/close-check-rumi.md`）時，連續兩次被 Auto mode 分類器以
  `[Modify Shared Resources]` 理由擋下，兩次呼叫參數完全相同，非偶發雜訊、非參數錯誤。

## 為什麼 agent 不能直接處理

Auto mode 分類器判定「修改共用資源」（發布到 `agent-space-rumi` 這個多 session 共用的遠端 repo）
需要使用者授權，且是連續兩次獨立重現，不是可重試排除的暫時性擋下。依既有規則（護欄擋下時要授權
不是繞過），不可換工具、換動作（如改用 `write` + `publish` 分開呼叫）、換路徑等方式達成同一結果，
必須停下來讓使用者一次性授權或親自執行。

## 建議下一步

使用者可自行在終端機執行下列指令完成發布（本機檔案內容已是正確的六步版本，不需要再改內容）：

```
$backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
& $backend -Action write-commit -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root `
  -SshKey "$env:USERPROFILE\.ssh\id_ed25519" -RemoteRoot /home/jenkins/agent-space-rumi `
  -RemotePath commands/close-check-rumi.md `
  -LocalFile "$env:USERPROFILE\.claude\agent-space-rumi\commands\close-check-rumi.md" `
  -Message "close-check-rumi：統一措辭為六步（四步->六步，步驟1-4->含步驟6說明）"
```

或明確授權 agent 在下一輪對話中重試同一指令。

相關項目：[[close-check-rumi-item-1-blocked-archive-publish]]、
[[close-check-rumi-item-6-script-maintain-publish-blocked]]（同一套 Auto mode 分類器擋下模式，
但觸發理由與目標檔案不同——本項目是針對 `close-check-rumi.md` 自身的 `write-commit`，理由固定為
`[Modify Shared Resources]`，跟 item 1/6 的 `archive-plan`/`publish -IgnoreNoise` 是不同呼叫）。

## 2026-10-01 已解決

重新查核遠端 `commands/close-check-rumi.md`：開頭已是「依序執行下列六步」，原本殘留的
「四步」「步驟 1-4」措辭已不存在（僅剩一處引用「先前版本寫死『步驟 1-4』」作為說明本次修正
原因的歷史脈絡文字，非實際遺留問題）。`git log` 確認對應 commit `4b2a01f`
（"close-check-rumi step6: rewrite reporting step to cover every preceding step generically
instead of hardcoding step 1-4..."）已存在，工作樹乾淨無未提交異動。

表示使用者或其他 session 已依本項目建議的指令自行發布完成，不需要再次授權或重試。關閉。
