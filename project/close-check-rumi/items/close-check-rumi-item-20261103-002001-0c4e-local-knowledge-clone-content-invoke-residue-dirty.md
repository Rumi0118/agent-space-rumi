# 本機 agent-knowledge clone 的 wiki index.md／log.md 有 `</content></invoke>` 殘渣未提交改動，framework-install 對 agent-knowledge-clone 回 REFUSED: DIRTY

## 現象

2026-11-03 00:15 執行 `/close-check-rumi` 步驟 3～4：

- 本機 clone `C:\Users\Synology\.claude\agent-knowledge` HEAD=`32dc66c`，與 NAS、上游一致（ahead 0／behind 0），但工作區有 2 個已追蹤檔案被修改：
  - `00-SNQ-wiki/index.md`：檔尾多 2 行 `</content>`、`</invoke>`
  - `00-SNQ-wiki/log.md`：中段多 1 行 `</content>`，並少了上游的 2026-10-30T07:30:40Z lint 紀錄（該紀錄寫明「`</content></invoke>` residue removed from index.md and log.md」）
- 兩檔 mtime 皆為 2026-10-23 03:44:11，是當時某次工具寫入把 XML 尾標寫進檔案留下的殘渣；上游已於 2026-10-30 lint 清除，本機改動只是把殘渣帶回來，沒有其他內容。
- `/framework-verify` 部署層 `agent-knowledge-clone` 為 `DIRTY`；`/framework-install` 回 `REFUSED: DIRTY: tracked files have uncommitted changes`，本輪未動該目錄。

```reverify
check: git -C C:/Users/Synology/.claude/agent-knowledge status --porcelain
still-true-if: contains 00-SNQ-wiki
```

## 為什麼 agent 不能直接處理

- 收尾流程規定本機 clone 有未提交內容時不強制清除，要列出清單交使用者決定。
- `framework-install` 對 clone 項目不接受 `-Force`，也不可代使用者還原既有目錄。

## 建議下一步

1. 確認兩檔 diff 只有上述殘渣（`git -C C:/Users/Synology/.claude/agent-knowledge diff`）。
2. 確認後執行 `git -C C:/Users/Synology/.claude/agent-knowledge checkout -- 00-SNQ-wiki/index.md 00-SNQ-wiki/log.md` 還原成上游版本。
3. 重跑 `/framework-verify`，確認 `agent-knowledge-clone` 回 `OK` 後封存本 item。
