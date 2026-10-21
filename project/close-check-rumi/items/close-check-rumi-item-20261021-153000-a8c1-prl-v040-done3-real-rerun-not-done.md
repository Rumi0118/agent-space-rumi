# project-run-local v0.4.0 已交付，但 NAS item 的 Done 第 3 條（真實失敗任務重跑並記每輪平均時間）尚未完成

## 現象
agent-framework `skills/project-run-local` v0.4.0（NAS commit `0923a00`，兩跳 verify-published 一致）已發布：同一任務內記住 unusable 免費模型、免費段用 `PRL_FREE_STALL_SEC`（預設 90）放棄沒輸出的模型、輸出與 `record.txt` 區分「不能用」與「做錯」、排隊不接手行為不變；離線自測（`tests/run-all.sh`，含新增 11 項）全綠。NAS item `/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-project-run-local-round-wait-too-long.md` 的 Done 第 1、2、4 條已有自測證據，第 3 條（用真實會失敗的任務重跑，把每輪平均時間寫進該 item 的 Session Log）本輪沒做，item 也尚未改名封存。agent-framework 另有他 session 的 v0.5.0 變更，重跑要以現行部署版本為準。

```reverify
manual: needs a live free-model and ollama rerun plus a Session Log edit on the NAS item; no mechanical check
```

## 為什麼 agent 不能直接處理
真實重跑要消耗免費模型額度與本地 ollama 排隊時間（每輪可能數分鐘到十幾分鐘），且需要挑一個「真的會失敗」的任務，屬使用者要不要花這個成本與挑哪個任務的裁示；NAS item 位於 agent-workspace，該 repo 目前有他人 WIP，agent 不在這輪動它。

## 建議下一步
1. 使用者指定一個既有的失敗任務（例如先前 BLOCKED 的 `20261021-003-ascii-scan-blocked`），在 v0.4.0（或現行部署版）下跑 `prl.sh run`，從 `.prl/<executor>/round-<n>/record.txt` 取每輪秒數算平均。
2. 把結果與 v0.3.0 時的 5～10 分鐘空等對照，寫進 item 的 Session Log；Done 四條都有證據後依 rename-then-archive 封存該 item。
3. 若 v0.4.0 下仍出現空等，回頭檢查 `free-unusable=` 是否有被記錄、`PRL_FREE_STALL_SEC` 是否生效。
