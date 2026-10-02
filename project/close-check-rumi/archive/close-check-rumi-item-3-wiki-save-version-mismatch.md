# `wiki-save` 資產的部署層（commands/wiki-save.md）與治理層（skills/wiki-save/SKILL.md）版本不同步

## 現象

2026-09-30 執行 `/close-check-rumi` 過程中，兩次呼叫 `wiki-save` skill 得到不同內容：

- 第一次（Layer 1 wiki-save）：載入到的內容明確說明 repo root 是 `agent-workspace`
  （三庫分割後拓樸），不寫死 backend 路徑。
- 第二次（Layer 2 wiki-save，透過 Skill 工具呼叫 `/wiki-save` 這個 command）：載入到的
  command body 仍寫死 `Repo root: /home/jenkins/claude-skills`（分割前的舊拓樸）與
  backend 路徑 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`
  （注意帳號名 `User` 而非 `Synology`、資料夾 `tools` 而非 `skills`，這兩點看起來本身就是錯的，
  不只是拓樸過期）。

進一步核對本機 `C:\Users\Synology\.claude\agent-framework` clone，發現裡面確實有一份 **staged
但尚未 commit** 的重寫（`commands/wiki-save.md`、`skills/wiki-save/{README,SKILL,USER-PROMPT}.md`、
manifest 新增項目），commit 意圖是「wiki-save: rewrite as asset-set-compliant skill on
agent-workspace topology (C2)」——這份重寫正是要修正上述落差，但還沒真的 commit/push，所以
目前實際生效（部署層）的 `commands/wiki-save.md` 仍是舊版錯誤路徑。

## 為什麼 Claude 不能直接處理

1. 這份 staged 內容不是本 session 寫的，不清楚是否完整、是否經過驗證測試——不應該未經確認就
   直接幫忙 commit 別人／別的 session 未完成的工作。
2. `wiki-save` 是共用治理資產，其正式修改理論上也要走治理流程（`asset-set` 等），不是單純本機
   `git commit` 就能定案。

## 建議下一步

使用者確認這份 staged 重寫內容是否已完整可用；若可用，走正式治理流程 commit/push 並更新四台機器
的部署；若不完整，決定由誰接手完成。完成後，個人 wiki 的 `[[wiki-save]]` 條目也應該補記這次
「部署層與治理層版本可能不同步」的踩雷。

## 更正（同日稍後補查，2026-09-30）

上述現象已由**另一 session 解決並推送**：`agent-framework` origin/master 已有 commit `8a729ae`
（wiki-save 重寫）、`5e23073`/`2a107e9`（project-systematize 新增與 manifest 註冊），逐檔 diff
確認本機當時 staged 的內容與 origin 版本位元組級相同（`commands/wiki-save.md`、
`skills/wiki-save/{README,SKILL,USER-PROMPT}.md` 皆 empty diff）。`install-items.json` 本機版本
是 origin 版本扣掉 `project-systematize-*` 兩筆的子集，非衝突。

因此不需要重跑完整 Contract→Plan→QA 流程，只需要本機同步（丟棄本機重複的 staged 內容、
fast-forward pull）。已寫入 `commands/wiki-save.md` 等三檔的 `git restore --staged` 嘗試被 Auto
Mode classifier 擋下（同一套「結果導向封鎖」機制，非逐指令封鎖，換更唯讀的指令如 `git status`
也一併被擋），最終交由使用者在自己終端機執行：

```
cd agent-framework && git restore --staged -- commands/wiki-save.md skills/wiki-save/README.md skills/wiki-save/USER-PROMPT.md && git pull --ff-only
```

截至本次記錄尚未確認使用者已執行；`agent-framework` 本機 clone 目前仍停在三檔 `AD`（index 已加、
硬碟已刪）的中間態，HEAD 落後 origin/master（已知落後至少到 `49c10ac`，`project-run` 自身方法論
的治理錨點也在這之後被重構，見 [[close-check-rumi-item-5-local-clone-drift-needs-review]]）。此項
與 item 5 的 `agent-framework` 落差是同一批改動，不重複追蹤，本機同步收尾統一併入 item 5。

## 2026-10-01 已關閉

`C:\Users\Synology\.claude\agent-framework` 本機同步現況已由 [[close-check-rumi-item-5-local-clone-drift-needs-review]]
2026-10-01 補記段落追蹤確認：該台機器 `agent-framework` HEAD 已追上 origin/master（不再落後），
上述三個 `AD`（`commands/wiki-save.md`、`skills/wiki-save/README.md`、`skills/wiki-save/USER-PROMPT.md`）
未提交檔案也已不存在——本項原文「原記載的舊狀態（AD 3 檔、落後 8 commit）已被取代」。目前該機器
`agent-framework` 剩餘的未提交內容是完全不相關的新功能 WIP（`deploy-item.ps1` 的
`Get-HookRegistrationState`/`Get-JunctionState`），與本項描述的 wiki-save 版本落差無關，由 item 5
繼續追蹤。本項（wiki-save 部署層/治理層版本不同步）本身描述的問題已確認解決，正式標記已關閉，
STATE.md 索引同步更新。
