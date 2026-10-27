# archive_item.py 的 --rename 只改連結路徑，不改連結標籤文字，改名後 STATE.md 的標籤仍是舊名

來源：2026-10-27 project-run `synocam/synocam-web-ui-autotest` 的 `todo-archive-tooling-runtime-items-layout`（封存工具與一致性檢查支援 runtime/items 結構）分支 3 留下的未決，分支 6 實跑時確認。

現象：用 `archive_item.py --rename` 把 `done-todo-phase3-rc56-redetermination` 改名為 `done-phase3-rc56-redetermination` 後，STATE.md 的連結路徑已改成新路徑，但連結的標籤文字（方括號內）仍寫舊名，要另外手動修正標籤，Contract 準則 12「STATE.md 全檔無該舊字串」才成立。實跑時是手動補修標籤後一起發布。

要做：由規則審查者決定 `--rename` 是否也改標籤中的舊名（只改完全等於舊檔名或舊資料夾名的標籤，不碰說明文字），或維持只改路徑並在工具輸出中列出仍含舊字串的行，讓呼叫方補修。工具本體的修正要和上游 project-running-maintain 的 4b1e、7d2e 一起看。

範圍外：不在 `todo-archive-tooling-runtime-items-layout` 內改 `archive_item.py` 的函式；該 item 只記錄現象。相關：agent-workspace 的 `synocam/synocam-web-ui-autotest/runtime/items/todo-archive-tooling-runtime-items-layout/item.md` 的 `[B6-12]`。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：auto-project-run 的 command 與 skill（含 archive_item.py）都在 agent-space-rumi；使用者 2026-10-27 回答：「移到 /home/jenkins/agent-space-rumi/project/space-install」。本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install`。

## 2026-10-27 相關 item（/auto-project-run 步驟 3）

- project-run §9 結案指向 archive_item.py 的 item：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/close-check-rumi-item-20261023-131500-7d2e-project-run-closeout-not-using-archive-item-py.md`
