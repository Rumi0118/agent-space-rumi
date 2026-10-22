# todo：把「Jenkins 參數化 job 觸發／輪詢／取 console」固化成通用腳本（2026-10-22）

## 現象
synocam-web-ui-autotest 第 2 階段（2026-10-22）觸發並追蹤 Jenkins job `SynoCam_web_ui_autotest` build #1 時，每一步都是手寫的 ssh + curl 組合：從 jenkins-maintain `runtime/ENV.md` 取 token（不印出）、取 crumb（crumbIssuer xpath）、`buildWithParameters` POST（期待 201）、輪詢 `lastBuild/api/json?tree=building,result,duration`、抓 `consoleText` 存檔再 grep 失敗段。另外 `createItem` POST config.xml 回 500 時改走 `createItem?mode=copy&from=...` 也是手組。全程不需要 LLM 判斷，換 session 就要重寫，耗 token；中途還踩到 `sleep 600` 超過工具 10 分鐘上限被中斷。
- 重驗方式：`ls /home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain/` 目前只有 INDEX.md、agent、runtime，沒有 script 目錄；固化後應能在 jenkins-maintain 或 synology-agent-script 找到對應 verb（如 jenkins-trigger／jenkins-wait／jenkins-console）。

## 為什麼 agent 不能直接處理
close-session-check 規定「加入待辦」與「動手固化」是兩件事；固化要不要做、放在 jenkins-maintain 專案內還是 synology-agent-script 的 verb、token 讀取方式是否允許包進腳本，需使用者裁示。

## 建議下一步
1. 定 verb 介面：trigger（job 名＋參數 → 回 queue／build 號）、wait（build 號＋逾時，背景輪詢、每次呼叫不超過工具上限）、console（build 號 → 存檔路徑＋失敗段摘要）、copy-job（來源 job → 新 job，繞開 createItem 500）。
2. token 一律從 ENV.md 讀、不輸出到 stdout。
3. 參考 build #1 的實際操作紀錄：agent-workspace `synocam/synocam-web-ui-autotest/runtime/items/todo-phase2-jenkins-entry.md` 檔尾「目前狀態」節。
相關：[[todo-solidify-synoci-log-parse-script-20261017]]（console 解析可共用）。

## 追加（2026-10-23，/auto-project-run 第 12 輪，步驟 4 使用者裁示）

- 問：Jenkins 觸發／輪詢／取 console 要不要固化、放 jenkins-maintain 還是 synology-agent-script 的 verb、token 能不能由腳本從 jenkins-maintain `runtime/ENV.md` 讀？
- 使用者回答（逐字）：「你是不是又開始把環境搞混了
這裡有兩套環境」
- 追問：是否指 synology-agent-script（rumi725p NAS 的 agent repo 操作）與測試環境是兩套、本項該歸 jenkins-maintain？
- 使用者回答（逐字）：「不對
兩套網段不一樣，jenkins 主機不一樣，攝影機不同台
徹徹底底的是兩套」
- 結論：測試環境本身有兩套，網段、Jenkins 主機、攝影機都不同。本項「現象」把 build #1 的 job、token 來源、crumb／createItem 行為寫成單一環境，沒有標明各自屬於哪一套，本項的固化範圍與放置位置要先釐清這點才能決定。
- 本地佇列：本輪未切 task。介面（哪一套環境、主機與 token 來源怎麼帶入）還沒定，屬判斷，不是固定規則。
- 下一步：先查清 build #1 操作紀錄（agent-workspace `synocam/synocam-web-ui-autotest/runtime/items/todo-phase2-jenkins-entry.md`）與 jenkins-maintain `runtime/ENV.md` 各自對應哪一套環境，把對照寫進本項，再請使用者裁示固化與否與放置位置。
