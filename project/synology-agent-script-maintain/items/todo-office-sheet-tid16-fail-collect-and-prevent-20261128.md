---
狀態: 待辦
日期: 2026-11-28
---

# 蒐集試算表 tid=16 裡的 FAIL，並讓這些 FAIL 不再出現

## 來源

使用者 2026-11-28 原話：

```
在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 加一個 item
就是蒐集
https://office.synology.com/oo/r/16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu#tid=16
裡面的 FAIL，並想辦法讓 Fail 不要再出現，而且方法要經過 /home/jenkins/agent-knowledge/behaviors/initiative 檢查
```

## 要做的事

1. 用 synoagentcli 讀取試算表 `16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu` 的分頁 tid=16，列出每一筆 FAIL（列號、內容、失敗原因）。
2. 依失敗原因歸類，每類找出根本原因。依本專案「處理機制，不直接處理問題」原則，針對機制提出修正方法，讓同類 FAIL 不再出現；不在本專案範疇的類別，移到負責的專案並在本項記下移往何處。
3. 每個方法都要先過 `/home/jenkins/agent-knowledge/behaviors/initiative` 的檢查（SKILL 的 General rule 與 Pre-closeout self-check）：卡住的地方要自己調查、補資料並解決，不能只記錄、分類或略過；真的解決不了，要寫明驗證了什麼、為什麼解決不了、建議怎麼做。
4. 修正後重跑原本會 FAIL 的情境，確認不再出現。

## 驗收

- 本項列出 tid=16 全部 FAIL 與歸類，每一類都有已落地的修正（附 commit 或檔案路徑）或已移出的去處。
- 每個方法都附上 initiative 檢查結果：沒有只記錄或略過的阻礙。
- 修正後重跑的結果：原本的 FAIL 不再出現。

## 執行指示

（2026-11-28，使用者新增 item 時指定）

# 第 1 段：蒐集 tid=16 的 FAIL，從機制上修正，讓它們不再出現

- 目標：蒐集試算表 tid=16 的 FAIL，從機制上修正，讓它們不再出現。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa；每個方法都要經過 `/home/jenkins/agent-knowledge/behaviors/initiative`（本機 `~/.claude/agent-knowledge/behaviors/initiative/SKILL.md`）的檢查。
- 已裁決：
  - 使用者 2026-11-28 原話見「## 來源」。
