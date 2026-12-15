# ~/.claude 部署目錄的孤兒檔（orphan-scan）與 C:\tmp 暫存待清理

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-11）。歸屬：本機 clone 狀態與本機暫存待清理屬本專案。

## 現象

1. framework／space orphan-scan 回報部署目錄下沒有 manifest 對應的檔案：`commands/offload-plan.md`、`commands/project-run-local.md`、`commands/smb-update.md`、`commands/local-queue-add.md`；`skills/3rd-party-pkg-test`、`skills/contract-check`、`skills/project-run-local`、`skills/poka-plugin-5.0.0.zip`、`skills/windows-bsod-diagnosis.md`。皆為本次之前就存在，本次未動。
2. 本次 `deploy-item -Op create` 修復 framework-install／space-install 時產生的 `.bak` 已移到 `C:\ClaudeCode\tmp\.trash\20261211\`，本機已無殘留。
3. `C:\tmp` 約 734 MB 工作暫存（`awm-*`、`am-*` 等）仍在，未確認是否被其他 session 引用。

```reverify
check: ls C:/Users/rumilu/.claude/commands/offload-plan.md
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

孤兒檔可能是使用者手工放的資產或尚未入 manifest 的新資產，無法判定零價值（規則 3）；`C:\tmp` 內容無法確認是否仍被其他 session 或排程依賴。

## 建議下一步

下個 session：逐一判定孤兒檔——該入 manifest 的補進 `install-items.json`，無用的用 `synology-agent-script` `archive-move` 封存後清掉；`C:\tmp` 確認無引用後 `mv` 到 `C:\ClaudeCode\tmp\.trash\<當日>\c-tmp\`（太大或被占用就用 `archive-move`）。

## 2026-12-15 補充（/close-check-rumi 收尾，機器 Synology 帳號）

此機器同類殘留：

- 已處理：`~/.claude/tmp/pi/lay/.../todo-project-item-skill-unify-item-classification-20261211/`（遞迴強制刪除被 hook 擋下，不繞過）與 `~/.claude/commands/project-run.md.bak`（project-run-command 修復時自動留下）已移到 `C:\ClaudeCode\tmp\.trash\20261215\`，未刪除，確認無用後再清。
- 未處理：`~/.claude/commands/` 既有 `auto-project-run.md.bak`、`close-check-rumi.md.bak`、`framework-install.md.bak`、`space-install.md.bak`。
- orphan-scan DEPLOYED-ONLY：`commands/{token-saving-check,gate-plan,gate-qa,sgb-spec-gate}.md`、`agents/.agent-install-manifest.json`、`skills/{contract-check,gate,grill-me,tdd,test-echo-demo,token-saving-check,_retired,poka-plugin-5.0.0.zip}`、`hooks/{background-git-pull,execute-core,execute-item-purpose-gate,workplus-confirm,hook-stop-project-run-guard.ps1.bak}`（space-verify 輸出被截斷，可能不全）。多為已退役 gate／contract-check 遺留。

處理方式不變，見上方「建議下一步」。
