# 2026-11-26 步驟 3：agent-framework 與 agent-workspace 各留一條 backup/pre-sync-20261126 備份分支，待原 session 認領

## 現象

/git-fix 對齊時，把他人未發布內容備份到分支後才對齊：
- agent-framework：`backup/pre-sync-20261126-031333`（d19245eb），只含 `skills/project-run/script/__pycache__/archive_item.cpython-311.pyc`（NAS 端跑 Python 產生的 .pyc，無價值）。
- agent-workspace：`backup/pre-sync-20261126-031419`（92663bbc），7 個檔，在 `synocam/synocam-web-ui-autotest/` 的 runtime/round-20261125b 與 script/__pycache__；可能是仍在跑的 synocam CI 的執行期檔案。
三層主 branch 皆已對齊、乾淨。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch -a --list *backup/pre-sync-20261126-031333*
still-true-if: contains backup/pre-sync-20261126-031333
```

## 為什麼 agent 不能直接處理

刪備份分支屬不可逆動作且被 hook 擋；agent-workspace 那條的 runtime 檔案是否仍有價值要原 synocam session 判斷。

## 建議下一步

framework 那條只有 .pyc：確認後用 git-delete-branches -Bundle 關閉。workspace 那條：由 synocam session 確認 round-20261125b 已落地後同樣 -Bundle 關閉；兩條都消失後本 item 轉 RESOLVED。
