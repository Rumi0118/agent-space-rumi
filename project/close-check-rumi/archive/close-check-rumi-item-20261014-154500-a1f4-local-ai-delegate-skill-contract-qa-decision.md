# local-ai-delegate SKILL 骨架已發布並實測通過，但是否跑 Contract/QA、是否在真實 Plan 試標可委派段尚待使用者裁示

## 現象
- 2026-10-14 依使用者「只用 asset-set 先把檔案骨架寫出來」的路線，`skills/local-ai-delegate/` 已發布到 agent-framework（commit `fffc0cd`），Mac mini 環境筆記發布到 agent-knowledge（commit `6c8f4e7`）；Mac mini 端到端實測：ollama runner PASS、opencode＋fallback PASS、錯誤路徑 exit 1／exit 2 皆正確。已部署到本機 `~/.claude/skills/local-ai-delegate`（本輪 /framework-install 補建 junction，37 項 verify 全 OK）。
- 依使用者裁示未走 Contract／gate／QA；完整紀錄見 `agent-workspace/asset-maintain/token-saving/items/todo-local-ai-delegate-skill.md` 的 State Tracker（commit `608fd360`）。「尚未做」只剩：(1) Plan 標記可委派段尚未在真實專案試過；(2) 是否補跑 Contract/QA。
- 已知小問題：`opencode/big-pickle` 曾有一次沒產生 result.md（原因不明，run.log 被 fallback 覆蓋）；免費模型清單與額度會變。
- 重驗方式：`grep -n "尚未做" -A6 /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-ai-delegate-skill.md`（NAS）；`ls ~/.claude/skills/local-ai-delegate/SKILL.md`。

## 為什麼 agent 不能直接處理
- 是否補跑 Contract/QA 是治理流程取捨（使用者已一次選擇略過，改變需另行裁示）；SKILL.md 屬 governed asset，修改須走 /asset-set + /execute-division。
- 在真實專案 Plan 試標可委派段需要一個真實專案與使用者同意把工作交給免費／本地模型。

## 建議下一步
1. 下次有適合的 /project-run 專案（大輸入、低判斷量的分段）時，Plan 階段試標一段可委派段並走 delegate.sh，把結果寫回上述 todo 的 State Tracker。
2. 試用過後由使用者決定是否補 Contract/QA；若裁示補，依 /project-run 流程開 Contract。
3. 另可將本輪踩雷（backend 修改既有檔須 `read -LocalFile` 取 baseline、引號路徑內 `$2` 陷阱、`read -LocalFile` 會正規化為 LF）經 /wiki-save 入 wiki（本輪已於 close-session-check Intent 2 處理）。
