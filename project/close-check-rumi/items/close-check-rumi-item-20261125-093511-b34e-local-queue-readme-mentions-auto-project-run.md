# local-queue README 第 30 行提到 /auto-project-run（個人 command 出現在共用 skill）

來源：2026-11-24 session（佇列網頁、ts-12 與 close-check-rumi）。

## 現象

agent-framework `skills/local-queue/README.md` 第 30 行寫著「`split-all` 遇到有待裁決未勾選項……一律略過，與 `/auto-project-run` 同一判準」。`/auto-project-run` 是 agent-space-rumi 的個人 command，agent-framework 是共用 repo，共用 skill 的 README 不應依賴個人 command。

```reverify
check: grep -n auto-project-run C:/Users/Synology/.claude/agent-framework/skills/local-queue/README.md
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

README.md 是 governed asset，修改要走 /asset-set + /execute-division，收尾流程不能直接編輯後發布。另外，要改成什麼措辭（刪掉這段比較，或改指向共用的 project-run 判準）屬於內容取捨。

## 建議下一步

走 /asset-set + /execute-division 修改 local-queue README 第 30 行：把「與 `/auto-project-run` 同一判準」改成引用共用來源（例如 `[[project-run]]` 的待裁決判準）或直接刪除，並同步 tests/run-all.sh 裡對 README 的檢查（如果有的話）。
