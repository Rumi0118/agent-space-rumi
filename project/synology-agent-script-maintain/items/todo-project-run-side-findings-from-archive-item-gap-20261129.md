# project-run / 本專案：archive_item 缺口那輪順手發現的側項目

來源：2026-11-29 archive_item.py 日期｜摘要｜檔案 缺口 item 的 gate-qa 第 2 輪 note 與本輪觀察。每條都不影響該輪結果，需另行處理。

## 執行指示

逐條處理：確認現況、修正或回報不成立的條目；修改 agent-framework 的部分先寫 Contract。

## 待處理

1. project-run `tests/self` 有一個既有 red：`self-test-framework-no-personal-command.ps1`（`skills/local-queue/README.md` 出現個人指令名稱）。
2. 本專案 STATE.md 列出 `items/README.md`，但 `check_state_items_consistency.py` 對它回報 LEFTOVER（歸檔前後相同），讓一致性檢查永遠 exit 1。
3. project-run SKILL 第 9 節只描述兩欄已完成表，沒提日期｜摘要｜檔案三欄寫法。
4. `append_done_row` 對任何有日期欄的三欄表都設 has_item，範圍比日期+摘要+檔案寬。
5. project-run 與 execute-item 的 authority 自動測試超過 10 分鐘，`new-context` / `close-context` 常被一般 timeout 打斷。
6. local-queue 的 authority 路徑與已部署的 `skills/local-queue` 不符（沒有 `tests/self`），coverage pass 讀不到。
7. Git Bash 下呼叫 wrapper 的 `-RemoteRoot` 需 `MSYS_NO_PATHCONV=1`，文件沒寫。
8. `archive_item.py` 封存資料夾形式的 item 後，`items/` 留下空資料夾 `todo-gitbash-python3-shim-pythonhome-20261102`（與 `.basehash`），一致性檢查永遠列 LEFTOVER；封存時應一併清掉空資料夾。（2026-12-04 由 tid16 item 的基準線發現，改動前就存在。）
