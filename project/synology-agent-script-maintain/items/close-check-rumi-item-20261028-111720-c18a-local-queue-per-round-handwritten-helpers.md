# /auto-project-run 步驟 4 每輪都手寫一次性 helper 腳本（classify 建 task、Stuck 重上佇列）

## 現象
- 2026-10-28 `/auto-project-run` 第 7 輪（`/home/jenkins/agent-workspace/asset-maintain/token-saving`）步驟 4，在本機臨時寫了 5 支一次性腳本才做完固定動作：
  - `cls7.py`：對每個待辦 item 建 SPEC 3.2「分」的 classify task 目錄（拿掉 Session Log／歷史／simply-check／本地佇列段後截尾到 9000 bytes，寫 `task.md`、`check.sh` C1–C4、`input/item.md`）。
  - `recut7.py`：掃每個 item `## 本地佇列` 段的 BLOCKED 葉節點，複製 `delegate/<id>` 為 `<id>-r7`（不帶 out/、.prl/、result.md、review.tsv、prl-run.log），改 task-id、把 `/tmp` 字樣改寫成 prl lint 能過的說法，附加「Failure reason」段。
  - `reasons7.py`、`sect7.py`、`append_simply.py`：收集失敗原因、改寫 item 段落、把 simply-check 答案行追加到 item 文末。
- 這些都是不需要 LLM 判斷的固定動作，前幾輪也各自重寫過一次（腳本名帶輪次編號）。腳本已用 `archive-move` 封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\C--tmp-round7-helpers.zip`（2026-10-28，SHA256 E29B5DB71F64C9C82F837CEF3E78D1A8FE6EC08C451E7DC0A909E86D091C25F3），供實作時參考。
- 相關：token-saving 的 `todo-local-queue-failure-pattern-feedback`（Stuck 重上佇列）與 `todo-local-dispatch-mechanism`（分派機制）已記錄同一機制缺口的需求面；本項記錄的是「腳本已存在、但沒有落到 local-queue skill」。

```reverify
check: nas ls /home/jenkins/agent-framework/skills/local-queue/script
still-true-if: not-contains requeue
```

## 為什麼 agent 不能直接處理
- 要把這些動作變成 `local-queue` 的正式指令（例如 `queue.py requeue`、classify task 產生器），會改 governed asset（`local-queue` SKILL.md 與 script），必須走 `/asset-set` + `/execute-division`；收尾 session 不能直接改。
- 是否以新指令處理、或併入 token-saving 既有 item 處理，需由該 item 的 `/project-run` 依 SPEC 3.2 決定（token-saving 的 simply-check 對 `todo-local-queue-failure-pattern-feedback` 曾判 `--item`／`--by` 旗標無出處）。

## 建議下一步
- 由 token-saving `todo-local-queue-failure-pattern-feedback` 的 `/project-run` 一併處理：以封存的 `recut7.py`、`cls7.py` 為參考實作，把「BLOCKED 葉節點複製成新 id 並附失敗原因」與「建 classify task」收斂成 local-queue 既有 `script/` 下的一支指令（不新增 SPEC 沒有出處的旗標）。
- 驗收：下一輪 `/auto-project-run` 步驟 4 不再於本機另寫 helper 腳本即可完成「分」與 Stuck 重上佇列。
