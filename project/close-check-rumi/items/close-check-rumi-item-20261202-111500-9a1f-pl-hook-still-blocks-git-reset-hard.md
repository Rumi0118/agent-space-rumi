# permission-lifecycle hook 仍攔截 git reset --hard，與 SKILL v1.14.0「已移除」不符

## 現象

2026-12-02 `/close-check-rumi` 步驟 7（機器 10206-DT-016）讀 deny-log 時，看到 2026-11-30T15:00 有一筆 `git reset --hard` 被擋。查證：

- `skill/permission-lifecycle/SKILL.md` §B 註記：「v1.14.0: `git reset --hard`, `git clean -f`/`git clean -df`, and `git push --force`/`-f` were removed from this hard-deny table (and from the hook's Job 1 regex chain) at the user's explicit request」。
- 現行 `skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1` 第 97-104 行仍有三條 `elseif`：`git reset --hard`、`git clean -f`、`git push --force|-f`，都會輸出 deny。

```reverify
check: grep -n "git reset --hard discards" C:/Users/Synology/.claude/agent-space-rumi/skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

- 改 hook 屬治理資產版本變更（要走 asset-governance／version bump 與 tests/self），不在收尾流程的權限內。
- 方向需要使用者確認：是 hook 回退時漏刪（照 SKILL 刪掉三條），還是 SKILL 註記已不代表使用者現在的意思（改 SKILL 恢復這三條為 hard-deny）。v1.17.0 合併時曾帶回舊內容（同檔 whitelist `git-clean-gitignored-only` 也是這樣回來的），前者可能性較高。

## 建議下一步

- 以 permission-lifecycle 維護流程處理：若依 SKILL，刪除 hook 第 97-104 行的 `git reset --hard`、`git clean -f`、`git push --force` 三個分支，並跑 `tests/self` 迴歸；若使用者改變主意，則改 SKILL §B 表與 v1.14.0 註記。
- 處理後 bump minor version，發布 agent-space-rumi。
