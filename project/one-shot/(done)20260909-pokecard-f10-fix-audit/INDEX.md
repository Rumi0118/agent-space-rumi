# PokeCard F10 Fix Audit — INDEX

> **一次性專案（進行中）**：稽核 Claude 在同一個 session 剛完成的 PokeCard F10 三輪修復（`d88628a`→`bb3216d`→`c05a187`）＋三次獨立審核＋文件更新，是否合規、有沒有 overclaim。
> 骨架建立 2026-09-09 ｜ 觸發：`/project-run 審核一下你剛剛的解法是不是合法 你聲稱完成了真的有完成驗證嗎`

## 這個資料夾怎麼讀

| 檔案 | 放什麼 | 什麼時候讀 |
|---|---|---|
| `INDEX.md` | 本頁，導覽 | 第一次接觸本專案 |
| `requirements-raw.md` | 使用者原始需求（verbatim） | 需求有歧義時回頭查原話 |
| `agent/AGENT.md` | **新 session 進入點**，含紅線 | 每個新 session 的第一份 |
| `agent/PROJECT.md` | 稽核對象基準快照、範圍界線 | 要動手核對前 |
| `runtime/RESUME.md` | **最權威的進度／下一步** | 想知道「現在做到哪」 |
| `runtime/PROCESS_LOG.md` | 逐 session 紀錄（append-only） | 追溯某個判定是怎麼下的 |

Contract + Evidence 見 `plans/pokecard-f10-fix-audit/pokecard-f10-fix-audit.md`；原始證據檔案見同目錄 `evidence/`。

## 讀取順序

```
新 session 開場   → agent/AGENT.md → runtime/RESUME.md
要核對稽核細節   → agent/PROJECT.md + plans/pokecard-f10-fix-audit/pokecard-f10-fix-audit.md + evidence/
收尾             → 依 commands/close-one-shot.md
```

## 真相優先序

```
plans/pokecard-f10-fix-audit/evidence/ 的逐字原始證據     ← 最高，任何摘要與此不符以此為準
  > plans/pokecard-f10-fix-audit/pokecard-f10-fix-audit.md 的 Contract/Evidence 段落
  > runtime/RESUME.md 的判定摘要
```
