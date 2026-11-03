# 把待裁決條目寫進 item 的 `## 待裁決` 段是固定動作，應做成 auto-project-run 腳本

## 現象

- 2026-11-03 `/auto-project-run … --run`：每個卡住的 item 都要在文末 `## 待裁決` 段插入一條 `- [ ] <日期> …` 條目；手寫時曾把條目插到段外。本 session 臨時寫了 `C:\tmp\addruling.py` 才穩定做到。
- 動作不需 LLM 判斷：找到（或建立）`## 待裁決` 段，在段內末尾插入一行，格式依 `commands/auto-project-run.md` 交接段。條目內文才需要 agent 寫。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理

- 腳本要放在 `agent-space-rumi/skill/auto-project-run/script/`，並補 tests、更新 SKILL.md；依本專案規則，動手做腳本本身要另行裁示，收尾只記錄動作存在。

## 建議下一步

1. 在 `auto-project-run` skill 新增 `add_ruling.py <item> <條目文字>`：只在 `## 待裁決` 段內插入，段不存在則建立於文末，冪等；附 unittest。
2. `commands/auto-project-run.md` run-4／run-5 改為呼叫該腳本。
3. `C:\tmp\addruling.py` 為草稿，可作為起點。
